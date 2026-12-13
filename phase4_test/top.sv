module top (
    input  logic data_in, // NES
    output logic latch_q, // NES Reset signal 
    output logic clk_c
    output logic [7:0] store,
    output logic [7:0] leds,
    output logic success = 1'b0,
    output logic mistake_trigger
);
    logic active;
    logic clk;
    
    logic [19:0] counter = '0;  //20 bits for 22~ ms
    logic [7:0]  NEScount; // [16:9] counter
    logic        NESclk;
    logic [7:0]  registers;
    logic [7:0]  pressed;

    // -- trying a thing
    logic        pulse_frame; // one NESclk 8 set
    logic        one_button;
    logic        armed = 1'b1;
    logic [2:0]  rel = '0; // this is a count to make sure only 1 on
    //

    // logic [1:0]  act_sync = 0;
    logic [7:0]  A, B, UP, DOWN, LEFT, RIGHT, START, SELECT;

// -- Clock 48 --

    SB_HFOSC #(         
        .CLKHF_DIV("0b00")
    ) osc (
        .CLKHFPU(1'b1), // Power up
        .CLKHFEN(1'b1), // Enable
        .CLKHF(clk) // Clock output
    );

// -- NES read - small counter --
    // logic [19:0] counter = '0;  //20 bits for 22~ ms
    always_ff @(posedge clk) counter <= counter + 1;

// -- NES read - small counter --
    // logic [7:0]  NEScount; // [16:9] counter
    // logic        NESclk;

    always_comb begin 
        NESclk = counter[8]; 
        NEScount = counter[16:9];
        latch_q = (NEScount == 8'hFF);
        clk_c = NESclk && (NEScount < 8);
        pulse_frame = (NEScount == 9) && (counter[8:0] == 9'b000000)
    end 

// -- Read to Store --
    // logic [7:0]  registers;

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
        if (NEScount == 8) store <= registers;
    end

// -- Button def --

    always_comb begin
        A = 8'b1000_0000;
        B = 8'b0100_0000;
        SELECT = 8'b0010_0000;
        START =  8'b0001_0000;
        UP = 8'b0000_1000;
        DOWN = 8'b0000_0100;
        LEFT = 8'b0000_0010;
        RIGHT = 8'b0000_0001;
    end

// -- Detect only 1 button press, ignore new during press so only 1 on-- 

    always_comb begin
        one_button = (store == A) || (store == B) || (store == SELECT) || 
                     (store == START) || (store == UP) || (store == DOWN) || 
                     (store == LEFT) || (store == RIGHT);
    end

    always_ff @(posedge clk) begin
        pressed <= 8'b0000_0000;      // clear pressed
        if (pulse_frame) begin        // frame at end of 8 cycle
            if (store == 8'b0) begin  // nothing pressed
                if (rel == 3'b100) armed <= 1'b1;
                else rel <= rel + 1'b1; // prevent short misread  
            end else begin
                rel <= 3'b000;
                if (armed == 1'b1) begin
                    armed <= 1'b0;
                    if (one_button == 1'b1) pressed <= store;
                end
            end
        end
    end

// -- Outer State Machine 

    typedef enum logic [2:0] {INTRO, LVL1, LVL2, LVL3, WIN} game_lvls_t;
    game_lvls_t gstate = INTRO;
    logic [27:0] gdelay = 0;


// -- Inner State Machine

    typedef enum logic [1:0] {IDLE, DISPLAY, INPUT, CHECK} lvls_t;
    lvls_t lstate = IDLE;
    logic [3:0] step_len; //this is seq_len in lvl params;
    logic [7:0] lvl_leds = 0;
    logic [27:0] ldelay = 0;

// -- SM1 - SM2 Handler

    logic lvl_start = 0; // game -> lvl
    logic lvl_pass = 0; // lvl -> game
    logic lvl_fail = 0; // lvl -> game - might be able to simplify

// -- lvl params

    logic [3:0] seq_len;
    logic [27:0] led_on;
    logic [27:0] led_off;
    logic [10:0][7:0] seq;
    logic [10:0][7:0] seq_input = '0;

// -- Params --

    always_comb begin
        seq_len = 0;
        led_on = 0;
        led_off = 0;
        seq = '0;

        case(gstate)
            LVL1: begin
                    seq_len = 3;
                    led_on = 28'd48_000_000; // 1 sec
                    led_off = 28'd12_000_000; // .25 sec
                    seq[0] = UP;
                    seq[1] = B;
                    seq[2] = A;
                end
            LVL2: begin
                    seq_len = 6;
                    led_on = 28'd48_000_000;
                    led_off = 28'd12_000_000;
                    seq[0] = UP;
                    seq[1] = A;
                    seq[2] = A;
                    seq[3] = DOWN;
                    seq[4] = START;
                    seq[5] = SELECT;
                end
            LVL3: begin
                    seq_len = 11;
                    led_on = 28'd48_000_000;
                    led_off = 28'd12_000_000;
                    seq[0] = UP;
                    seq[1] = UP;
                    seq[2] = DOWN;
                    seq[3] = DOWN;
                    seq[4] = LEFT;
                    seq[5] = RIGHT;
                    seq[6] = LEFT;
                    seq[7] = RIGHT;
                    seq[8] = B;
                    seq[9] = A;
                    seq[10] = START;
                end
            default: ;
        endcase
    end

// -- Outer seq --

    always_ff @(posedge clk) begin
        gdelay <= gdelay + 1;
        lvl_start <= 0;
        mistake_trigger <= 0;
        
        if (!active) begin
            gstate <= INTRO;
            gdelay <= 0;
            leds <= 8'b00000000;
        end else begin
            case (gstate)
                INTRO: begin
                    // ------------------this needs to play custom screen ---------------
                    // ------------------start should take out of screen to play game ---------------
                    if (pressed & START) begin
                        gstate <= LVL1;
                        lvl_start <= 1;
                    end
                    // -------------------this needs to play custom screen ---------------
                end

                LVL1: begin
                    leds <= lvl_leds;
                    if (lvl_pass) begin
                        gstate <= LVL2;
                        lvl_start <= 1;
                    end else if (lvl_fail) begin
                        gstate <= LVL1;
                        lvl_start <= 1;
                        mistake_trigger <= 1;
                    end
                end

                LVL2: begin
                    leds <= lvl_leds;
                    if (lvl_pass) begin
                        gstate <= LVL3;
                        lvl_start <= 1;
                    end else if (lvl_fail) begin
                        gstate <= LVL2;
                        lvl_start <= 1;
                        mistake_trigger <= 1;
                    end
                end

                LVL3: begin
                    leds <= lvl_leds;
                    if (lvl_pass) begin
                        gstate <= WIN;
                        lvl_start <= 1;
                    end else if (lvl_fail) begin
                        gstate <= LVL3;
                        lvl_start <= 1;
                        mistake_trigger <= 1;
                    end
                end

                WIN: begin
                    sucess = 1'b1;
                end
                // ------------------ play screen, then go to top -----------------------
                ;

                default: gstate <= INTRO;
            endcase
        end
    end

// -- Inner seq --

    always_ff @(posedge clk) begin
        ldelay <= ldelay + 1;
        lvl_pass <= 0;
        lvl_fail <= 0;
        
        if (!active) begin
            lstate <= IDLE;
            step_len <= 0;
        end else begin
            case (lstate)
                IDLE: begin
                    if (lvl_start) begin
                        step_len <= 0;
                        ldelay <= 0;
                        seq_input <= 0;
                        lstate <= DISPLAY;
                    end
                end

                DISPLAY: begin
                    if (ldelay < led_off) 
                        lvl_leds <= 8'b00000000; // delay leds for as long as they are off
                    else 
                        lvl_leds <= seq[step_len]; // flash led at curr step

                    if (ldelay == led_on + led_off) begin // flash led per led hold + gap
                        ldelay <= 0;
                        if (step_len == seq_len - 1) begin
                            step_len <= 0;
                            lvl_leds <= 8'b00000000;
                            lstate <= INPUT; // now input
                        end else begin
                            step_len <= step_len + 1; // go to next step
                        end
                    end
                end

                INPUT: begin
                    lvl_leds <= store; //should be 0 init - show what player presses
                    if (pressed != 0) begin 
                        seq_input[step_len] <= pressed;
                        if (step_len == seq_len - 1) begin
                            lstate <= CHECK;
                        end else begin
                            step_len <= step_len + 1; // go to next step
                        end
                    end
                end

                CHECK: begin
                    lvl_leds <= 8'b00000000;
                    if (seq_input == seq) 
                        lvl_pass <= 1;
                    else lvl_fail <= 1;
                    lstate <= IDLE;
                end
                default: lstate <= IDLE;
            endcase
        end
    end

endmodule

