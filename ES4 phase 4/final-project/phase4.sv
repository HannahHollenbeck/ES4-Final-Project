module phase4 (
    input  logic       active,    // NES active
    input  logic       clk,
    input  logic       data_in,   // NES
    output logic       latch_q,   // NES latch
    output logic       clk_c,     // NES clock
    output logic [2:0] pressed_leds,
    output logic       mux_en,
    output logic       NESsuccess
    // output logic       armed
);

// -- Base NES --
    // logic        clk;
    logic [18:0] counter = 19'b000_0000_0000_0000_0000;         
    logic [7:0]  NEScount;
    logic        NESclk;
    logic [7:0]  leds;
    logic [7:0]  store;
    logic [7:0]  store_prev;
    logic [7:0]  store_stable;
    logic [7:0]  registers;

// -- Forced Single Input --
    logic        one_button;
    // logic        armed;
    logic        disarmed;  // ~armed to make armed work
    logic        pulse_frame;
    logic [7:0]  pressed;
    logic [2:0]  rel;

// -- Button def --

    logic [7:0]  A;
    logic [7:0]  B;
    logic [7:0]  UP;
    logic [7:0]  DOWN;
    logic [7:0]  LEFT;
    logic [7:0]  RIGHT;
    logic [7:0]  START;
    logic [7:0]  SELECT;

    always_comb begin
        A      = 8'b1000_0000;
        B      = 8'b0100_0000;
        SELECT = 8'b0010_0000;
        START  = 8'b0001_0000;
        UP     = 8'b0000_1000;
        DOWN   = 8'b0000_0100;
        LEFT   = 8'b0000_0010;
        RIGHT  = 8'b0000_0001;
    end

/***************************** DEBOUNCING/ CLOCK SYNC - DONE - DON'T TOUCH THIS ******************************/

    // -- NES read - counter --

    always_ff @(posedge clk) begin
        if (!active) counter <= 19'b0; 
        else counter <= counter + 1;
        
    end

    // -- CLK at 48 set counter[8], and counter[16:9]
    // -- CLK at 12 set counter[6], and counter[14:7]

    always_comb begin
        NESclk      = counter[6]; // shifted right to account for 4x slower, everything runs on this so auto sync
        NEScount    = counter[14:7];
        pulse_frame = (NEScount == 8'd9);
    end

    always_ff @(posedge clk) begin
        latch_q <= (counter[14:7] == 8'hFF);
        clk_c   <= counter[6] && (counter[14:7] < 8);
    end

    always_ff @(posedge NESclk) begin
        if (NEScount <= 7) begin
            registers[0] <= ~data_in;
            registers[1] <= registers[0];
            registers[2] <= registers[1];
            registers[3] <= registers[2];
            registers[4] <= registers[3];
            registers[5] <= registers[4];
            registers[6] <= registers[5];
            registers[7] <= registers[6];
        end
    end

    always_ff @(posedge NESclk) begin
        if (NEScount == 8) begin
            store <= registers;
            store_prev <= store;
        end

        if (registers == store) begin
            store_stable <= registers;
        end
    end

    always_comb begin
        one_button = (store_stable != 8'b0) && ((store_stable & (store_stable - 1)) == 8'b0);
        armed = ~disarmed;
    end

    always_ff @(posedge NESclk or negedge active) begin
        if(!active) begin
            rel <= 3'b000;
            disarmed <= 1'b0; // set to 1 later
            pressed <= 8'b0;
        end else if (pulse_frame) begin
            // One button pressed => Turn on pressed
            if (store_stable == 8'b0) begin
                if (rel == 3'b100) begin
                    disarmed <= 1'b0;
                    pressed <= store_stable;
                end else begin
                    rel <= rel + 3'b001;
                end
                
            end else begin
                rel <= 3'b000;
                if (disarmed == 1'b0) begin
                    disarmed <= 1'b1;

                    if (one_button) begin
                        pressed <= store_stable;
                    end
                end
            end
        end
    end

// -- Mux set --

    always_comb begin
        case (leds)
            A:       pressed_leds = 3'b000;
            B:       pressed_leds = 3'b001;
            SELECT:  pressed_leds = 3'b010;
            START:   pressed_leds = 3'b011;
            UP:      pressed_leds = 3'b100;
            DOWN:    pressed_leds = 3'b101;
            LEFT:    pressed_leds = 3'b110;
            RIGHT:   pressed_leds = 3'b111;
            default: pressed_leds = 3'b000;
        endcase
    end

    assign mux_en = (leds == 8'b0);
    
// -- State Machine --
    logic success1;
    logic success2;
    logic success3;
    logic [7:0]  leds1;
    logic [7:0]  leds2;
    logic [7:0]  leds3;

    typedef enum logic [4:0] {
        IDLE     = 5'b00001, 
        LVL_1    = 5'b00010, 
        LVL_2    = 5'b00100, 
        LVL_3    = 5'b01000,
        DEFUSED  = 5'b10000
    } state_t;

    state_t state, nextstate;

// -- Give NESClk time to settle relative to state machine --

    logic [1:0] reset_count = 2'b00;
    logic reset_done;

    assign reset_done = (reset_count == 2'b11);

    always_ff @(posedge NESclk or negedge active) begin
        if(!active) begin
            reset_count = 2'b00;
        end else if ((NEScount == 8'd9) && (reset_count < 2'b11)) begin
            reset_count = reset_count + 1;
        end
    end

    always_comb begin
        nextstate = state;
        case (state)
            IDLE: begin 
                if (reset_done && pressed == START) begin
                    nextstate = LVL_1;
                end
            end
            LVL_1: begin 
                if (success1) begin
                    nextstate = LVL_2;
                end
            end
            LVL_2: begin 
                if (success2) begin
                    nextstate = LVL_3;
                end
            end
            LVL_3: begin
                if (success3) begin
                    nextstate = DEFUSED;
                end
             end
            default: nextstate = IDLE;
        endcase
    end

    always_ff @(posedge NESclk or negedge active) begin
        if(!active) state <= IDLE;
        else        state <= nextstate;
        
    end

    p4_lvl lvl_1(
        .active(state == LVL_1),
        .NESclk(NESclk),
        .level(2'd1),
        .pressed(pressed),
        .lvl_leds(leds1),
        .success(success1));

    p4_lvl lvl_2(
        .active(state == LVL_2),
        .NESclk(NESclk),
        .level(2'd2),
        .pressed(pressed),
        .lvl_leds(leds2),
        .success(success2));

    p4_lvl lvl_3(
        .active(state == LVL_3),
        .NESclk(NESclk),
        .level(2'd3),
        .pressed(pressed),
        .lvl_leds(leds3),
        .success(success3));

    always_comb begin
        leds = leds1 | leds2 | leds3; // || leds4;
        // leds = store;
    end

    assign NESsuccess = (state == DEFUSED);

endmodule