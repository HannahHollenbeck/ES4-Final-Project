module phase_text_render (
    input  logic [9:0] x,
    input  logic [9:0] y,
    input  logic pinA1, 
    input  logic pinB1, 
    input  logic pinA2, 
    input  logic pinB2, 
    input  logic write_enable, 
    input  logic clk,
    output logic [5:0] rgb
);
    // ******************************************
    // VARIABLES FOR VGA
    // ******************************************
    localparam X0 = 80;    // column F  (5 * 16)
    localparam Y0 = 64;    // row 6     
    localparam COLS = 32;  // 30 -> 32, so it's a power of 2
    localparam ROWS = 20;

    localparam IDX_W = $clog2(COLS*ROWS);  // 10 
    localparam CX_W  = $clog2(COLS);       // 5
    localparam CY_W  = $clog2(ROWS);       // 5

    logic [7:0] start [0:COLS*ROWS-1];
    logic [7:0] phase [0:COLS*ROWS-1];

    logic [5:0] rgb_R = 6'b000001; 
    logic [5:0] rgb_Y = 6'b000111; 
    logic [5:0] rgb_G = 6'b101100; 

    logic [9:0] idx1, idx2; 
    localparam L1_IDX   =  4 * COLS + 2; // attempt 1
    localparam L2_IDX   =  4 * COLS + 1; // attempt 1
    localparam L1_IDX_2 = 11 * COLS + 2; // attempt 2
    localparam L2_IDX_2 = 11 * COLS + 1; // attempt 2
    localparam L1_IDX_3 =  4 * COLS + 15 + 2; // attempt 3
    localparam L2_IDX_3 =  4 * COLS + 15 + 1; // attempt 3
    localparam L1_IDX_4 = 11 * COLS + 15 + 2; // attempt 4
    localparam L2_IDX_4 = 11 * COLS + 15 + 1; // attempt 4
    localparam L1_IDX_5 =  4 * COLS + 26 + 2; // attempt 5
    localparam L2_IDX_5 =  4 * COLS + 26 + 1; // attempt 5
    localparam L1_IDX_6 = 11 * COLS + 26 + 2; // attempt 6
    localparam L2_IDX_6 = 11 * COLS + 26 + 1; // attempt 6

    // ******************************************
    // VARIABLES FOR ROTARY ENCODER
    // ******************************************
    logic ledR1;
    logic ledY1;
    logic ledG1; 
    logic ledR2;
    logic ledY2;
    logic ledG2;

    logic [3:0] secret1 = 4'd5;
    logic [3:0] secret2 = 4'd3;
    
    logic [3:0] digit1, digit2; 
    logic [7:0] letter1, letter2; 
    logic [7:0] a1, a2, b1, b2, c1, c2, d1, d2, e1, e2, f1, f2; 

    logic [25:0] counter = 0;
    integer BIT = 20;

    logic writeEnablePressed;
    assign writeEnablePressed = ~write_enable;
    logic just_released;
    logic w_enable_prev;

    // typedef enum logic [1:0] {ATTEMPT, DEFUSED, FAILED} statetype; 
    // statetype state, nextstate;
    logic [3:0] attempt_no = 0; 
    logic [3:0] phase_no = 0; 

    logic test_phase_switch = 1'b0;

    
    // ******************************************
    // VGA IMPLEMENTATION
    // ******************************************
    initial begin 

        integer r, c;
        for (r = 0; r < ROWS; r++) begin 
            for (c = 0; c < COLS; c++) begin 
                start[r * COLS + c] = 8'b0; 
                phase[r * COLS + c] = 8'b0; 
            end
        end
        
        // start screen
        start[7 * COLS + 10] = "t"; 
        start[7 * COLS + 11] = "h"; 
        start[7 * COLS + 12] = "e"; 

        start[8 * COLS + 10] = 1;
        start[8 * COLS + 11] = 8'b0;
        start[8 * COLS + 12] = 8'b0;
        start[8 * COLS + 13] = 8'b0;
        start[8 * COLS + 14] = 8'b0;
        start[8 * COLS + 15] = 8'b0;
        start[8 * COLS + 16] = 8'b0;
        start[8 * COLS + 17] = 8'b0;
        start[8 * COLS + 18] = 2;
        start[8 * COLS + 19] = 1;
        start[8 * COLS + 20] = 8'b0;
        start[8 * COLS + 21] = 8'b0;

        start[9 * COLS + 10] = 4;
        start[9 * COLS + 11] = 5;
        start[9 * COLS + 12] = 6;
        start[9 * COLS + 13] = 16;
        start[9 * COLS + 14] = 19;
        start[9 * COLS + 15] = 23;
        start[9 * COLS + 16] = 27;
        start[9 * COLS + 17] = 30;
        start[9 * COLS + 18] = 34;
        start[9 * COLS + 19] = 4;
        start[9 * COLS + 20] = 5;
        start[9 * COLS + 21] = 6;

        start[10 * COLS + 10] = 7;
        start[10 * COLS + 11] = 10;
        start[10 * COLS + 12] = 13;
        start[10 * COLS + 13] = 17;
        start[10 * COLS + 14] = 20;
        start[10 * COLS + 15] = 24;
        start[10 * COLS + 16] = 28;
        start[10 * COLS + 17] = 32;
        start[10 * COLS + 18] = 35;
        start[10 * COLS + 19] = 7;
        start[10 * COLS + 20] = 10;
        start[10 * COLS + 21] = 13;

        start[11 * COLS + 10] = 8;
        start[11 * COLS + 11] = 11;
        start[11 * COLS + 12] = 14;
        start[11 * COLS + 13] = 17;
        start[11 * COLS + 14] = 21;
        start[11 * COLS + 15] = 25;
        start[11 * COLS + 16] = 28;
        start[11 * COLS + 17] = 33;
        start[11 * COLS + 18] = 35;
        start[11 * COLS + 19] = 8;
        start[11 * COLS + 20] = 11;
        start[11 * COLS + 21] = 14;

        start[12 * COLS + 10] = 9;
        start[12 * COLS + 11] = 12;
        start[12 * COLS + 12] = 15;
        start[12 * COLS + 13] = 18;
        start[12 * COLS + 14] = 22;
        start[12 * COLS + 15] = 26;
        start[12 * COLS + 16] = 29;
        start[12 * COLS + 17] = 8'b0;
        start[12 * COLS + 18] = 35;
        start[12 * COLS + 19] = 9;
        start[12 * COLS + 20] = 12;
        start[12 * COLS + 21] = 15;

        // tile 36: row just below the art (reference row 6, col 8)
        start[13 * COLS + 18] = 36;

        // row 14 is blank (reference row 7)

        start[15 * COLS + 10] = "p";
        start[15 * COLS + 11] = "r";
        start[15 * COLS + 12] = "e";
        start[15 * COLS + 13] = "s";
        start[15 * COLS + 14] = "s";
        start[15 * COLS + 15] = 8'b0;
        start[15 * COLS + 16] = "b";
        start[15 * COLS + 17] = "u";
        start[15 * COLS + 18] = "t";
        start[15 * COLS + 19] = "t";
        start[15 * COLS + 20] = "o";
        start[15 * COLS + 21] = "n";

        start[16 * COLS + 10] = 8'b0;
        start[16 * COLS + 11] = 8'b0;
        start[16 * COLS + 12] = "t";
        start[16 * COLS + 13] = "o";
        start[16 * COLS + 14] = 8'b0;
        start[16 * COLS + 15] = "s";
        start[16 * COLS + 16] = "t";
        start[16 * COLS + 17] = "a";
        start[16 * COLS + 18] = "r";
        start[16 * COLS + 19] = "t";
        start[16 * COLS + 20] = 8'b0;
        start[16 * COLS + 21] = 8'b0;

       

        // phase screen - general
        phase[0]  = "p";
        phase[1]  = "h";
        phase[2]  = "a";
        phase[3]  = "s";
        phase[4]  = "e";
        phase[5]  = 8'b0;
        phase[6]  = "x";
        
        phase[18 * COLS + 0]  = "l";
        phase[18 * COLS + 1]  = "i";
        phase[18 * COLS + 2]  = "v";
        phase[18 * COLS + 3]  = "e";
        phase[18 * COLS + 4]  = "s";
        phase[18 * COLS + 5]  = 8'b0;
        phase[18 * COLS + 6]  = "l";
        phase[18 * COLS + 7]  = "e";
        phase[18 * COLS + 8]  = "f";
        phase[18 * COLS + 9]  = "t";

        phase[19 * COLS + 0]  = "x";
        phase[19 * COLS + 1]  = "x";
        phase[19 * COLS + 2]  = "x";
        phase[19 * COLS + 3]  = "x";
        phase[19 * COLS + 4]  = "x";
        phase[19 * COLS + 5]  = "x";
        phase[19 * COLS + 6]  = "x";
        phase[19 * COLS + 7]  = "x";
        phase[19 * COLS + 8]  = "x";
        phase[19 * COLS + 9]  = "x";
        
        // phase screen - 2
        phase[ 4 * COLS + 0]  = "a";

        phase[11 * COLS + 0]  = "b";

        phase[ 4 * COLS + 15] = "c";

        phase[11 * COLS + 15] = "d";

        phase[ 4 * COLS + 26] = "e";

        phase[11 * COLS + 26] = "f";

    end
    // ******************************************
    // BUTTON SYNC & DEBOUNCE
    // ******************************************
    logic btn_sync0, btn_sync1;
    logic btn_stable, btn_stable_prev;
    logic [19:0] db_cnt = 0;           // ~10 ms at 100 MHz; adjust for your clk

    always_ff @(posedge clk) begin
        btn_sync0 <= writeEnablePressed;
        btn_sync1 <= btn_sync0;

        if (btn_sync1 == btn_stable)
            db_cnt <= 0;
        else begin
            db_cnt <= db_cnt + 1'b1;
            if (db_cnt == 20'hFFFFF) begin
                btn_stable <= btn_sync1;
                db_cnt     <= 0;
            end
        end

        btn_stable_prev <= btn_stable;
    end

    logic btn_pressed_edge, btn_released_edge;
    assign btn_pressed_edge  =  btn_stable & ~btn_stable_prev;
    assign btn_released_edge = ~btn_stable &  btn_stable_prev;

    // --- screen switch + attempt counter ---
    always_ff @(posedge clk) begin
        if (btn_released_edge) begin
            if (!test_phase_switch)
                test_phase_switch <= 1'b1;            // first press: just change screens
            else if (attempt_no < 4'd5)
                attempt_no <= attempt_no + 1'b1;      // later presses: next attempt slot
        end
    end

    // always_comb begin 
    //     just_released = !w_enable_prev && write_enable; // writing
    // end 

    // always_ff @(posedge clk) begin
    //     w_enable_prev <= write_enable;

    //     if (writeEnablePressed) 
    //         test_phase_switch <= 1'b1;   // stays 1 once pressed
    //     if (test_phase_switch && just_released) 
    //         attempt_no <= attempt_no + 1'b1; 
    // end

    // logic btn_sync0, btn_sync1, btn_prev;
    // logic btn_rise;

    // always_ff @(posedge clk) begin
    //     btn_sync0 <= writeEnablePressed;
    //     btn_sync1 <= btn_sync0;
    //     btn_prev  <= btn_sync1;
    // end

    // assign just_released = btn_sync1 & ~btn_prev;

    // always_ff @(posedge clk) begin
    //     if (just_released) 
    //         test_phase_switch <= 1'b1;          // stays 1 once pressed
    //     if (just_released && test_phase_switch)   
    //         attempt_no <= attempt_no + 4'd1;    // only count guesses in the phase screen
    // end

    logic [7:0] char_code;

    always_comb begin
        if (test_phase_switch) begin
            char_code = phase[char_index];

            case (attempt_no)
                4'd0: 
                    if (char_index == IDX_W'(L1_IDX))
                        char_code = letter1;
                    else if (char_index == IDX_W'(L2_IDX))
                        char_code = letter2;
                4'd1: 
                    if (char_index == IDX_W'(L1_IDX_2))
                        char_code = letter1;
                    else if (char_index == IDX_W'(L2_IDX_2))
                        char_code = letter2;
                4'd2: 
                    if (char_index == IDX_W'(L1_IDX_3))
                        char_code = letter1;
                    else if (char_index == IDX_W'(L2_IDX_3))
                        char_code = letter2;
                4'd3: 
                    if (char_index == IDX_W'(L1_IDX_4))
                        char_code = letter1;
                    else if (char_index == IDX_W'(L2_IDX_4))
                        char_code = letter2;
                4'd4: 
                    if (char_index == IDX_W'(L1_IDX_5))
                        char_code = letter1;
                    else if (char_index == IDX_W'(L2_IDX_5))
                        char_code = letter2;
                4'd5: 
                    if (char_index == IDX_W'(L1_IDX_6))
                        char_code = letter1;
                    else if (char_index == IDX_W'(L2_IDX_6))
                        char_code = letter2;
                default: // 0
                    if (char_index == IDX_W'(L1_IDX))
                        char_code = letter1;
                    else if (char_index == IDX_W'(L2_IDX))
                        char_code = letter2;
            endcase

                // if (char_index == IDX_W'(L1_IDX))
                //     char_code = letter1;
                // else if (char_index == IDX_W'(L2_IDX))
                //     char_code = letter2;
            
        end else begin
            char_code = start[char_index];
        end
    end


    logic pixel;
    logic [3:0] char_pixel_row, char_pixel_col;
    logic [CX_W-1:0] char_x;
    logic [CY_W-1:0] char_y;
    logic [IDX_W-1:0] char_index;
    logic [9:0] x_next;

    assign x_next = x + 10'd2; //////////

    assign char_pixel_col = 4'(32'(x_next) - X0); //////////
    assign char_x = CX_W'((32'(x_next) - X0) / 16); //////////

    assign char_pixel_row = 4'(32'(y) - Y0); //////////
    assign char_y = CY_W'((32'(y) - Y0) / 16); //////////
    assign char_index = IDX_W'(32'(char_x) + 32'(char_y) * COLS); //////////

    rom_interface U_rom_interface (
        .character(char_code),            
        .row(char_pixel_row),
        .col(char_pixel_col),
        .pix(pixel),
        .clk(clk)
    );

    always_comb begin
        if (x < X0 || x >= X0 + COLS * 16 || y < Y0 || y >= Y0 + ROWS * 16)
            rgb = 6'b0;
        else
            rgb = pixel ? 6'b111111 : 6'b000000;

        // TODO: 
        // 1. set bounds for each of the 12 digits
        // 2. use state to find the right digit to color
        // 3. color the digit 
    end


    // ******************************************
    // ROTARY IMPLEMENTATION
    // ******************************************
    // counter
    always_ff @(posedge clk) begin
        counter <= counter + 1;
    end

    // right rotary encoder
    encoder_to_seg7 right_encoder (
        .clk(clk),
        .pinA(pinA1), 
        .pinB(pinB1), 
        .digit(digit1)
    ); 

    digit_to_letter right_letter (
        .digit(digit1), 
        .letter(letter1)
    );

    // left rotary encoder
    encoder_to_seg7 left_encoder (
        .clk(clk),
        .pinA(pinA2), 
        .pinB(pinB2), 
        .digit(digit2)
    ); 

    digit_to_letter left_letter (
        .digit(digit2), 
        .letter(letter2)
    );
    
    always_comb begin 
        if (writeEnablePressed) begin   
            case (digit1) 
                secret1: {ledR1, ledY1, ledG1} = 3'b001; 
                secret2: {ledR1, ledY1, ledG1} = 3'b010; 
                default: {ledR1, ledY1, ledG1} = 3'b100; 
            endcase

            case (digit2) 
                secret2: {ledR2, ledY2, ledG2} = 3'b001; 
                secret1: {ledR2, ledY2, ledG2} = 3'b010; 
                default: {ledR2, ledY2, ledG2} = 3'b100; 
            endcase

            // case (state) 
            //     ATTEMPT: 
            //         if (attempt_no <= 4'd6) begin 
            //             if (ledG1 && ledG2) begin 
            //                 nextstate = DEFUSED; 
            //             end else begin 
            //                 nextstate = ATTEMPT; 
            //             end
            //         end else begin 
            //             nextstate = FAILED; 
            //         end 
            //     DEFUSED: nextstate = ATTEMPT; 
            //     FAILED: nextstate = ATTEMPT; 
            //     default: nextstate = ATTEMPT; 
            // endcase

        end else begin          
            
            {ledR1, ledY1, ledG1} = 3'b000; 
            {ledR2, ledY2, ledG2} = 3'b000; 

        end
    end

    // always_ff @(posedge clk) begin
    // // if (reset)
    // //     state <= ONE;
    // // else
    //     state <= nextstate;
    // end

endmodule