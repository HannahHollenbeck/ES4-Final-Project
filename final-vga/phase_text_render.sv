module phase_text_render (
    input  logic [9:0] x,
    input  logic [9:0] y,
    input  logic pinA1, 
    input  logic pinB1, 
    input  logic pinA2, 
    input  logic pinB2, 
    input  logic button, 
    input  logic clk,
    output logic [5:0] rgb
);

    // ******************************************
    // VARIABLES FOR ROTARY ENCODER
    // ******************************************
    logic ledR1;
    logic ledY1;
    logic ledG1; 
    logic ledR2;
    logic ledY2;
    logic ledG2;

    logic [3:0] secret1 = 4'd1; // range from 1-9
    logic [3:0] secret2 = 4'd8; // range from 1-9
    
    logic [3:0] digit1, digit2; 
    logic [7:0] letter1, letter2; 
    logic [7:0] all_dig1 [0:5];
    logic [7:0] all_dig2 [0:5];

    initial begin
        for (int i = 0; i < 6; i++) begin 
            all_dig1[i] = "x"; 
            all_dig2[i] = "x"; 
        end
    end

    logic [25:0] counter = 0;
    integer BIT = 20;

    logic btn_pressed;
    assign btn_pressed = ~button;

    // typedef enum logic [1:0] {ATTEMPT, DEFUSED, FAILED} statetype; 
    // statetype state, nextstate;
    logic [3:0] attempt_no = 0; 
    logic [3:0] phase_no = 0; 

    // logic phase_switch = 1'b0; // for testing
    logic phase_2_success;
    assign phase_2_success = (digit1 == secret1) && (digit2 == secret2);

    // text lookup pipeline - stage 2
    logic [5:0] col1_now, col2_now;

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

    // TIMING: the text lookup is now pipelined (see "TEXT LOOKUP PIPELINE" below).
    // LAT = 2 (original ROM compensation) + 3 (address reg, sync read, char_code reg).
    // If you add another register stage, increase LAT by 1 and delay row/col too.
    // NOTE: win_sr and clr_sr (see "WINDOW + COLOR PIPELINE") must also grow with LAT.
    localparam LAT = 5; 

    logic [7:0] start [0:COLS*ROWS-1];
    logic [7:0] phase1 [0:COLS*ROWS-1];
    logic [7:0] phase2 [0:COLS*ROWS-1];
    logic [7:0] phase3 [0:COLS*ROWS-1];
    logic [7:0] phase4 [0:COLS*ROWS-1];  
    logic [7:0] phase5 [0:COLS*ROWS-1];

    logic [5:0] rgb_R = 6'b000001; 
    logic [5:0] rgb_Y = 6'b000111; 
    logic [5:0] rgb_G = 6'b101100; 

    logic [9:0] idx1, idx2; 
    // localparam L1_IDX   =  5 * COLS + 2; // attempt 1
    // localparam L2_IDX   =  5 * COLS + 3; 
    // localparam L1_IDX_2 =  7 * COLS + 2; // attempt 2
    // localparam L2_IDX_2 =  7 * COLS + 3; 
    // localparam L1_IDX_3 =  9 * COLS + 2; // attempt 3
    // localparam L2_IDX_3 =  9 * COLS + 3; 
    // localparam L1_IDX_4 = 11 * COLS + 2; // attempt 4
    // localparam L2_IDX_4 = 11 * COLS + 3; 
    // localparam L1_IDX_5 = 13 * COLS + 2; // attempt 5
    // localparam L2_IDX_5 = 13 * COLS + 3; 
    // localparam L1_IDX_6 = 15 * COLS + 2; // attempt 6
    // localparam L2_IDX_6 = 15 * COLS + 3; 
    
    // ******************************************
    // VGA IMPLEMENTATION
    // ******************************************
    initial begin 

        integer r, c;
        for (r = 0; r < ROWS; r++) begin 
            for (c = 0; c < COLS; c++) begin 
                start[r * COLS + c] = 8'b0; 
                phase1[r * COLS + c] = 8'b0; 
                phase2[r * COLS + c] = 8'b0; 
                phase3[r * COLS + c] = 8'b0; 
                phase4[r * COLS + c] = 8'b0; 
                phase5[r * COLS + c] = 8'b0; 
            end
        end
        
        // ******************************************
        // START SCREEN
        // ******************************************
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

        start[13 * COLS + 18] = 36;

        // row 14 is blank 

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

        // ******************************************
        // PHASE 1 SCREEN
        // ******************************************
        phase1[0]  = "p";
        phase1[1]  = "h";
        phase1[2]  = "a";
        phase1[3]  = "s";
        phase1[4]  = "e";
        phase1[5]  = 8'b0;
        phase1[6]  = 8'd49;
        
        // phase1[18 * COLS + 0]  = "l";
        // phase1[18 * COLS + 1]  = "i";
        // phase1[18 * COLS + 2]  = "v";
        // phase1[18 * COLS + 3]  = "e";
        // phase1[18 * COLS + 4]  = "s";
        // phase1[18 * COLS + 5]  = 8'b0;
        // phase1[18 * COLS + 6]  = "l";
        // phase1[18 * COLS + 7]  = "e";
        // phase1[18 * COLS + 8]  = "f";
        // phase1[18 * COLS + 9]  = "t";

        // phase1[19 * COLS + 0]  = "x";
        // phase1[19 * COLS + 1]  = "x";
        // phase1[19 * COLS + 2]  = "x";
        // phase1[19 * COLS + 3]  = "x";
        // phase1[19 * COLS + 4]  = "x";
        // phase1[19 * COLS + 5]  = "x";
        // phase1[19 * COLS + 6]  = "x";
        // phase1[19 * COLS + 7]  = "x";
        // phase1[19 * COLS + 8]  = "x";
        // phase1[19 * COLS + 9]  = "x";

        phase1[ 2 * COLS + 0]  = "t";
        phase1[ 2 * COLS + 1]  = "u";
        phase1[ 2 * COLS + 2]  = "n";
        phase1[ 2 * COLS + 3]  = "e";
        phase1[ 2 * COLS + 4]  = 8'b0;
        phase1[ 2 * COLS + 5]  = "o";
        phase1[ 2 * COLS + 6]  = "r";
        phase1[ 2 * COLS + 7]  = 8'b0;
        phase1[ 2 * COLS + 8]  = "b";
        phase1[ 2 * COLS + 9]  = "o";
        phase1[ 2 * COLS + 10] = "o";
        phase1[ 2 * COLS + 11] = "m";
        phase1[ 2 * COLS + 12] = 8'd45;

        phase1[ 3 * COLS + 0]  = "d";
        phase1[ 3 * COLS + 1]  = "r";
        phase1[ 3 * COLS + 2]  = 8'd46; 
        phase1[ 3 * COLS + 3]  = 8'b0;
        phase1[ 3 * COLS + 4]  = "e";
        phase1[ 3 * COLS + 5]  = "v";
        phase1[ 3 * COLS + 6]  = "i";
        phase1[ 3 * COLS + 7]  = "l";
        phase1[ 3 * COLS + 8]  = 8'b0;
        phase1[ 3 * COLS + 9]  = "h";
        phase1[ 3 * COLS + 10] = "a";
        phase1[ 3 * COLS + 11] = "s";
        phase1[ 3 * COLS + 12] = 8'b0;
        phase1[ 3 * COLS + 13] = "p";
        phase1[ 3 * COLS + 14] = "l";
        phase1[ 3 * COLS + 15] = "a";
        phase1[ 3 * COLS + 16] = "n";
        phase1[ 3 * COLS + 17] = "t";
        phase1[ 3 * COLS + 18] = "e";
        phase1[ 3 * COLS + 19] = "d";
        phase1[ 3 * COLS + 20] = 8'b0;
        phase1[ 3 * COLS + 21] = "a";
        phase1[ 3 * COLS + 22] = 8'b0;
        phase1[ 3 * COLS + 23] = "b";
        phase1[ 3 * COLS + 24] = "o";
        phase1[ 3 * COLS + 25] = "m";
        phase1[ 3 * COLS + 26] = "b";
        phase1[ 3 * COLS + 27] = 8'd46; 

        phase1[ 4 * COLS + 0]  = "t";
        phase1[ 4 * COLS + 1]  = "o";
        phase1[ 4 * COLS + 2]  = 8'b0;
        phase1[ 4 * COLS + 3]  = "d";
        phase1[ 4 * COLS + 4]  = "e";
        phase1[ 4 * COLS + 5]  = "f";
        phase1[ 4 * COLS + 6]  = "u";
        phase1[ 4 * COLS + 7]  = "s";
        phase1[ 4 * COLS + 8]  = "e";
        phase1[ 4 * COLS + 9]  = 8'b0;
        phase1[ 4 * COLS + 10] = "t";
        phase1[ 4 * COLS + 11] = "h";
        phase1[ 4 * COLS + 12] = "e";
        phase1[ 4 * COLS + 13] = 8'b0;
        phase1[ 4 * COLS + 14] = "b";
        phase1[ 4 * COLS + 15] = "o";
        phase1[ 4 * COLS + 16] = "m";
        phase1[ 4 * COLS + 17] = "b";
        phase1[ 4 * COLS + 18] = ",";
        phase1[ 4 * COLS + 19] = 8'b0;
        phase1[ 4 * COLS + 20] = "y";
        phase1[ 4 * COLS + 21] = "o";
        phase1[ 4 * COLS + 22] = "u";
        phase1[ 4 * COLS + 23] = 8'b0;
        phase1[ 4 * COLS + 24] = "m";
        phase1[ 4 * COLS + 25] = "u";
        phase1[ 4 * COLS + 26] = "s";
        phase1[ 4 * COLS + 27] = "t";

        phase1[ 5 * COLS + 0]  = "c";
        phase1[ 5 * COLS + 1]  = "o";
        phase1[ 5 * COLS + 2]  = "m";
        phase1[ 5 * COLS + 3]  = "p";
        phase1[ 5 * COLS + 4]  = "l";
        phase1[ 5 * COLS + 5]  = "e";
        phase1[ 5 * COLS + 6]  = "t";
        phase1[ 5 * COLS + 7]  = "e";
        phase1[ 5 * COLS + 8]  = 8'b0;
        phase1[ 5 * COLS + 9]  = "f";
        phase1[ 5 * COLS + 10] = "o";
        phase1[ 5 * COLS + 11] = "u";
        phase1[ 5 * COLS + 12] = "r";
        phase1[ 5 * COLS + 13] = 8'b0;
        phase1[ 5 * COLS + 14] = "p";
        phase1[ 5 * COLS + 15] = "h";
        phase1[ 5 * COLS + 16] = "a";
        phase1[ 5 * COLS + 17] = "s";
        phase1[ 5 * COLS + 18] = "e";
        phase1[ 5 * COLS + 19] = "s";
        phase1[ 5 * COLS + 20] = 8'b0;
        phase1[ 5 * COLS + 21] = "o";
        phase1[ 5 * COLS + 22] = "r";
        phase1[ 5 * COLS + 23] = 8'b0;
        phase1[ 5 * COLS + 24] = "b";
        phase1[ 5 * COLS + 25] = "o";
        phase1[ 5 * COLS + 26] = "o";
        phase1[ 5 * COLS + 27] = "m";
        phase1[ 5 * COLS + 28] = 8'd45;
        phase1[ 5 * COLS + 29] = 8'd45;

        phase1[ 7 * COLS + 0]  = "f";
        phase1[ 7 * COLS + 1]  = "o";
        phase1[ 7 * COLS + 2]  = "r";
        phase1[ 7 * COLS + 3]  = "t";
        phase1[ 7 * COLS + 4]  = "u";
        phase1[ 7 * COLS + 5]  = "n";
        phase1[ 7 * COLS + 6]  = "a";
        phase1[ 7 * COLS + 7]  = "t";
        phase1[ 7 * COLS + 8]  = "e";
        phase1[ 7 * COLS + 9]  = "l";
        phase1[ 7 * COLS + 10] = "y";
        phase1[ 7 * COLS + 11] = ",";
        phase1[ 7 * COLS + 12] = 8'b0;
        phase1[ 7 * COLS + 13] = "d";
        phase1[ 7 * COLS + 14] = "r";
        phase1[ 7 * COLS + 15] = 8'd46; 
        phase1[ 7 * COLS + 16] = 8'b0;
        phase1[ 7 * COLS + 17] = "e";
        phase1[ 7 * COLS + 18] = "v";
        phase1[ 7 * COLS + 19] = "i";
        phase1[ 7 * COLS + 20] = "l";
        phase1[ 7 * COLS + 21] = 8'b0;
        phase1[ 7 * COLS + 22] = "w";
        phase1[ 7 * COLS + 23] = "a";
        phase1[ 7 * COLS + 24] = "s";

        phase1[ 8 * COLS + 0]  = "g";
        phase1[ 8 * COLS + 1]  = "e";
        phase1[ 8 * COLS + 2]  = "n";
        phase1[ 8 * COLS + 3]  = "e";
        phase1[ 8 * COLS + 4]  = "r";
        phase1[ 8 * COLS + 5]  = "o";
        phase1[ 8 * COLS + 6]  = "u";
        phase1[ 8 * COLS + 7]  = "s";
        phase1[ 8 * COLS + 8]  = "l";
        phase1[ 8 * COLS + 9]  = "y";
        phase1[ 8 * COLS + 10]  = 8'b0;
        phase1[ 8 * COLS + 11]  = "g";
        phase1[ 8 * COLS + 12] = "i";
        phase1[ 8 * COLS + 13] = "v";
        phase1[ 8 * COLS + 14] = "e";
        phase1[ 8 * COLS + 15] = 8'b0;
        phase1[ 8 * COLS + 16] = "y";
        phase1[ 8 * COLS + 17] = "o";
        phase1[ 8 * COLS + 18] = "u";
        phase1[ 8 * COLS + 19] = 8'b0;
        phase1[ 8 * COLS + 20] = "t";
        phase1[ 8 * COLS + 21] = "e";
        phase1[ 8 * COLS + 22] = "n";
        phase1[ 8 * COLS + 23] = 8'b0;
        phase1[ 8 * COLS + 24] = "l";
        phase1[ 8 * COLS + 25] = "i";
        phase1[ 8 * COLS + 26] = "v";
        phase1[ 8 * COLS + 27] = "e";
        phase1[ 8 * COLS + 28] = "s";

        phase1[ 9 * COLS + 0]  = "s";
        phase1[ 9 * COLS + 1]  = "o";
        phase1[ 9 * COLS + 2]  = 8'b0;
        phase1[ 9 * COLS + 3]  = "u";
        phase1[ 9 * COLS + 4]  = "s";
        phase1[ 9 * COLS + 5]  = "e";
        phase1[ 9 * COLS + 6]  = 8'b0;
        phase1[ 9 * COLS + 7]  = "t";
        phase1[ 9 * COLS + 8]  = "h";
        phase1[ 9 * COLS + 9]  = "e";
        phase1[ 9 * COLS + 10] = "m";
        phase1[ 9 * COLS + 11] = 8'b0;
        phase1[ 9 * COLS + 12] = "w";
        phase1[ 9 * COLS + 13] = "i";
        phase1[ 9 * COLS + 14] = "s";
        phase1[ 9 * COLS + 15] = "e";
        phase1[ 9 * COLS + 16] = "l";
        phase1[ 9 * COLS + 17] = "y";
        phase1[ 9 * COLS + 18] = 8'd45;

        phase1[10 * COLS + 0]  = "f";
        phase1[10 * COLS + 1]  = "o";
        phase1[10 * COLS + 2]  = "r";
        phase1[10 * COLS + 3]  = 8'b0;
        phase1[10 * COLS + 4]  = "t";
        phase1[10 * COLS + 5]  = "h";
        phase1[10 * COLS + 6]  = "e";

        phase1[11 * COLS + 0]  = "f";
        phase1[11 * COLS + 1]  = "i";
        phase1[11 * COLS + 2]  = "r";
        phase1[11 * COLS + 3]  = "s";
        phase1[11 * COLS + 4]  = "t";
        phase1[11 * COLS + 5]  = 8'b0;
        phase1[11 * COLS + 6]  = "p";
        phase1[11 * COLS + 7]  = "h";
        phase1[11 * COLS + 8]  = "a";
        phase1[11 * COLS + 9]  = "s";
        phase1[11 * COLS + 10] = "e";
        phase1[11 * COLS + 11] = ",";
        phase1[11 * COLS + 12] = 8'b0;
        phase1[11 * COLS + 13] = "p";
        phase1[11 * COLS + 14] = "l";
        phase1[11 * COLS + 15] = "a";
        phase1[11 * COLS + 16] = "y";
        phase1[11 * COLS + 17] = 8'b0;
        phase1[11 * COLS + 18] = "t";
        phase1[11 * COLS + 19] = "h";
        phase1[11 * COLS + 20] = "e";
        phase1[11 * COLS + 21] = 8'b0;
        phase1[11 * COLS + 22] = "n";
        phase1[11 * COLS + 23] = "o";
        phase1[11 * COLS + 24] = "t";
        phase1[11 * COLS + 25] = "e";
        phase1[11 * COLS + 26] = "s";

        phase1[12 * COLS + 0]  = "b";
        phase1[12 * COLS + 1]  = "e";
        phase1[12 * COLS + 2]  = "l";
        phase1[12 * COLS + 3]  = "o";
        phase1[12 * COLS + 4]  = "w";
        phase1[12 * COLS + 5]  = 8'b0;
        phase1[12 * COLS + 6]  = "i";
        phase1[12 * COLS + 7]  = "n";
        phase1[12 * COLS + 8]  = 8'b0;
        phase1[12 * COLS + 9]  = "o";
        phase1[12 * COLS + 10] = "r";
        phase1[12 * COLS + 11] = "d";
        phase1[12 * COLS + 12] = "e";
        phase1[12 * COLS + 13] = "r";
        phase1[12 * COLS + 14] = 8'd46; 
        phase1[12 * COLS + 15] = 8'd46; 
        phase1[12 * COLS + 16] = 8'd46; 

        phase1[14 * COLS + 0]  = "c";
        phase1[14 * COLS + 1]  = 8'd52; // 4
        phase1[14 * COLS + 2]  = 8'b0;
        phase1[14 * COLS + 3]  = "a";
        phase1[14 * COLS + 4]  = 8'd51; // 3
        phase1[14 * COLS + 5]  = 8'b0;
        phase1[14 * COLS + 6]  = "c";
        phase1[14 * COLS + 7]  = 8'd52; // 4
        phase1[14 * COLS + 8]  = 8'b0;
        phase1[14 * COLS + 9]  = "f";
        phase1[14 * COLS + 10] = 8'd52; // 4
       
        // ******************************************
        // PHASE 2 SCREEN
        // ******************************************
        phase2[0]  = "p";
        phase2[1]  = "h";
        phase2[2]  = "a";
        phase2[3]  = "s";
        phase2[4]  = "e";
        phase2[5]  = 8'b0;
        phase2[6]  = 8'd50;
        
        // phase2[18 * COLS + 0]  = "l";
        // phase2[18 * COLS + 1]  = "i";
        // phase2[18 * COLS + 2]  = "v";
        // phase2[18 * COLS + 3]  = "e";
        // phase2[18 * COLS + 4]  = "s";
        // phase2[18 * COLS + 5]  = 8'b0;
        // phase2[18 * COLS + 6]  = "l";
        // phase2[18 * COLS + 7]  = "e";
        // phase2[18 * COLS + 8]  = "f";
        // phase2[18 * COLS + 9]  = "t";

        // phase2[19 * COLS + 0]  = "x";
        // phase2[19 * COLS + 1]  = "x";
        // phase2[19 * COLS + 2]  = "x";
        // phase2[19 * COLS + 3]  = "x";
        // phase2[19 * COLS + 4]  = "x";
        // phase2[19 * COLS + 5]  = "x";
        // phase2[19 * COLS + 6]  = "x";
        // phase2[19 * COLS + 7]  = "x";
        // phase2[19 * COLS + 8]  = "x";
        // phase2[19 * COLS + 9]  = "x";

        phase2[ 2 * COLS + 0]  = "t";
        phase2[ 2 * COLS + 1]  = "i";
        phase2[ 2 * COLS + 2]  = "c";
        phase2[ 2 * COLS + 3]  = "k";
        phase2[ 2 * COLS + 4]  = 8'b0;
        phase2[ 2 * COLS + 5]  = "t";
        phase2[ 2 * COLS + 6]  = "i";
        phase2[ 2 * COLS + 7]  = "c";
        phase2[ 2 * COLS + 8]  = "k";
        phase2[ 2 * COLS + 9]  = 8'b0;
        phase2[ 2 * COLS + 10] = "b";
        phase2[ 2 * COLS + 11] = "o";
        phase2[ 2 * COLS + 12] = "o";
        phase2[ 2 * COLS + 13] = "m";

        // row 3 blank 

        phase2[ 5 * COLS + 0]  = "a";
        phase2[ 5 * COLS + 2]  = "x";
        phase2[ 5 * COLS + 3]  = "x";

        phase2[ 7 * COLS + 0]  = "b";
        phase2[ 7 * COLS + 2]  = "x";
        phase2[ 7 * COLS + 3]  = "x";

        phase2[ 9 * COLS + 0]  = "c";
        phase2[ 9 * COLS + 2]  = "x";
        phase2[ 9 * COLS + 3]  = "x";

        phase2[11 * COLS + 0]  = "d";
        phase2[11 * COLS + 2]  = "x";
        phase2[11 * COLS + 3]  = "x";

        phase2[13 * COLS + 0]  = "e";
        phase2[13 * COLS + 2]  = "x";
        phase2[13 * COLS + 3]  = "x";

        phase2[15 * COLS + 0]  = "f";
        phase2[15 * COLS + 2]  = "x";
        phase2[15 * COLS + 3]  = "x";
        
        // phase2[ 4 * COLS + 0]  = "a";
        // phase2[11 * COLS + 0]  = "b";
        // phase2[ 4 * COLS + 15] = "c";
        // phase2[11 * COLS + 15] = "d";
        // phase2[ 4 * COLS + 26] = "e";
        // phase2[11 * COLS + 26] = "f";

        // ******************************************
        // PHASE 3 SCREEN
        // ******************************************
        phase3[0]  = "p";
        phase3[1]  = "h";
        phase3[2]  = "a";
        phase3[3]  = "s";
        phase3[4]  = "e";
        phase3[5]  = 8'b0;
        phase3[6]  = 8'd51;
        
        // phase3[18 * COLS + 0]  = "l";
        // phase3[18 * COLS + 1]  = "i";
        // phase3[18 * COLS + 2]  = "v";
        // phase3[18 * COLS + 3]  = "e";
        // phase3[18 * COLS + 4]  = "s";
        // phase3[18 * COLS + 5]  = 8'b0;
        // phase3[18 * COLS + 6]  = "l";
        // phase3[18 * COLS + 7]  = "e";
        // phase3[18 * COLS + 8]  = "f";
        // phase3[18 * COLS + 9]  = "t";

        // phase3[19 * COLS + 0]  = "x";
        // phase3[19 * COLS + 1]  = "x";
        // phase3[19 * COLS + 2]  = "x";
        // phase3[19 * COLS + 3]  = "x";
        // phase3[19 * COLS + 4]  = "x";
        // phase3[19 * COLS + 5]  = "x";
        // phase3[19 * COLS + 6]  = "x";
        // phase3[19 * COLS + 7]  = "x";
        // phase3[19 * COLS + 8]  = "x";
        // phase3[19 * COLS + 9]  = "x";

        phase3[ 2 * COLS + 0]  = "m";
        phase3[ 2 * COLS + 1]  = "o";
        phase3[ 2 * COLS + 2]  = "r";
        phase3[ 2 * COLS + 3]  = "s";
        phase3[ 2 * COLS + 4]  = "e";
        phase3[ 2 * COLS + 5]  = 8'b0;
        phase3[ 2 * COLS + 6]  = "e";
        phase3[ 2 * COLS + 7]  = "x";
        phase3[ 2 * COLS + 8]  = "p";
        phase3[ 2 * COLS + 9]  = "l";
        phase3[ 2 * COLS + 10] = "o";
        phase3[ 2 * COLS + 11] = "d";
        phase3[ 2 * COLS + 12] = "e";

        phase3[ 2 * COLS + 0]  = "m";
        phase3[ 2 * COLS + 1]  = "o";
        phase3[ 2 * COLS + 2]  = "r";
        phase3[ 2 * COLS + 3]  = "s";
        phase3[ 2 * COLS + 4]  = "e";
        phase3[ 2 * COLS + 5]  = 8'b0;
        phase3[ 2 * COLS + 6]  = "e";
        phase3[ 2 * COLS + 7]  = "x";
        phase3[ 2 * COLS + 8]  = "p";
        phase3[ 2 * COLS + 9]  = "l";
        phase3[ 2 * COLS + 10] = "o";
        phase3[ 2 * COLS + 11] = "d";
        phase3[ 2 * COLS + 12] = "e";

        phase3[ 4 * COLS + 0]  = "a";
        phase3[ 4 * COLS + 1]  = "s";
        phase3[ 4 * COLS + 2]  = 8'b0;
        phase3[ 4 * COLS + 3]  = "a";
        phase3[ 4 * COLS + 4]  = "l";
        phase3[ 4 * COLS + 5]  = "l";
        phase3[ 4 * COLS + 6]  = 8'b0;
        phase3[ 4 * COLS + 7]  = "e";
        phase3[ 4 * COLS + 8]  = "v";
        phase3[ 4 * COLS + 9]  = "i";
        phase3[ 4 * COLS + 10] = "l";
        phase3[ 4 * COLS + 11] = 8'b0;
        phase3[ 4 * COLS + 12] = "s";
        phase3[ 4 * COLS + 13] = "c";
        phase3[ 4 * COLS + 14] = "i";
        phase3[ 4 * COLS + 15] = "e";
        phase3[ 4 * COLS + 16] = "n";
        phase3[ 4 * COLS + 17] = "t";
        phase3[ 4 * COLS + 18] = "i";
        phase3[ 4 * COLS + 19] = "s";
        phase3[ 4 * COLS + 20] = "t";
        phase3[ 4 * COLS + 21] = "s";
        phase3[ 4 * COLS + 22] = 8'b0;
        phase3[ 4 * COLS + 23] = "k";
        phase3[ 4 * COLS + 24] = "n";
        phase3[ 4 * COLS + 25] = "o";
        phase3[ 4 * COLS + 26] = "w";

        phase3[ 5 * COLS + 0]  = "y";
        phase3[ 5 * COLS + 1]  = "o";
        phase3[ 5 * COLS + 2]  = "u";
        phase3[ 5 * COLS + 3]  = 8'b0;
        phase3[ 5 * COLS + 4]  = "m";
        phase3[ 5 * COLS + 5]  = "u";
        phase3[ 5 * COLS + 6]  = "s";
        phase3[ 5 * COLS + 7]  = "t";
        phase3[ 5 * COLS + 8]  = 8'b0;
        phase3[ 5 * COLS + 9]  = "a";
        phase3[ 5 * COLS + 10] = "l";
        phase3[ 5 * COLS + 11] = "w";
        phase3[ 5 * COLS + 12] = "a";
        phase3[ 5 * COLS + 13] = "y";
        phase3[ 5 * COLS + 14] = "s";
        phase3[ 5 * COLS + 15] = 8'b0;
        phase3[ 5 * COLS + 16] = "s";
        phase3[ 5 * COLS + 17] = "i";
        phase3[ 5 * COLS + 18] = "g";
        phase3[ 5 * COLS + 19] = "n";
        phase3[ 5 * COLS + 20] = 8'b0;
        phase3[ 5 * COLS + 21] = "y";
        phase3[ 5 * COLS + 22] = "o";
        phase3[ 5 * COLS + 23] = "u";
        phase3[ 5 * COLS + 24] = "r";

        phase3[ 6 * COLS + 0]  = "b";
        phase3[ 6 * COLS + 1]  = "o";
        phase3[ 6 * COLS + 2]  = "m";
        phase3[ 6 * COLS + 3]  = "b";
        phase3[ 6 * COLS + 4]  = "s";

        phase3[ 8 * COLS + 0]  = "d";
        phase3[ 8 * COLS + 1]  = "r";
        phase3[ 8 * COLS + 2]  = 8'd46; 
        phase3[ 8 * COLS + 3]  = 8'b0;
        phase3[ 8 * COLS + 4]  = "e";
        phase3[ 8 * COLS + 5]  = "v";
        phase3[ 8 * COLS + 6]  = "i";
        phase3[ 8 * COLS + 7]  = "l";
        phase3[ 8 * COLS + 8]  = 8'b0;
        phase3[ 8 * COLS + 9]  = "c";
        phase3[ 8 * COLS + 10] = "o";
        phase3[ 8 * COLS + 11] = "u";
        phase3[ 8 * COLS + 12] = "l";
        phase3[ 8 * COLS + 13] = "d";
        phase3[ 8 * COLS + 14] = 8'b0;
        phase3[ 8 * COLS + 15] = "n";
        phase3[ 8 * COLS + 16] = "o";
        phase3[ 8 * COLS + 17] = "t";
        phase3[ 8 * COLS + 18] = 8'b0;
        phase3[ 8 * COLS + 19] = "f";
        phase3[ 8 * COLS + 20] = "i";
        phase3[ 8 * COLS + 21] = "g";
        phase3[ 8 * COLS + 22] = "u";
        phase3[ 8 * COLS + 23] = "r";
        phase3[ 8 * COLS + 24] = "e";
        phase3[ 8 * COLS + 25] = 8'b0;
        phase3[ 8 * COLS + 26] = "o";
        phase3[ 8 * COLS + 27] = "u";
        phase3[ 8 * COLS + 28] = "t";

        phase3[ 9 * COLS + 0]  = "h";
        phase3[ 9 * COLS + 1]  = "o";
        phase3[ 9 * COLS + 2]  = "w";
        phase3[ 9 * COLS + 3]  = 8'b0;
        phase3[ 9 * COLS + 4]  = "t";
        phase3[ 9 * COLS + 5]  = "o";
        phase3[ 9 * COLS + 6]  = 8'b0;
        phase3[ 9 * COLS + 7]  = "u";
        phase3[ 9 * COLS + 8]  = "s";
        phase3[ 9 * COLS + 9]  = "e";
        phase3[ 9 * COLS + 10] = 8'b0;
        phase3[ 9 * COLS + 11] = "t";
        phase3[ 9 * COLS + 12] = "h";
        phase3[ 9 * COLS + 13] = "e";
        phase3[ 9 * COLS + 14] = 8'b0;
        phase3[ 9 * COLS + 15] = "v";
        phase3[ 9 * COLS + 16] = "g";
        phase3[ 9 * COLS + 17] = "a";
        phase3[ 9 * COLS + 18] = 8'b0;
        phase3[ 9 * COLS + 19] = "s";
        phase3[ 9 * COLS + 20] = "o";
        phase3[ 9 * COLS + 21] = 8'b0;
        phase3[ 9 * COLS + 22] = "h";
        phase3[ 9 * COLS + 23] = "e";
        phase3[ 9 * COLS + 24] = 8'b0;
        phase3[ 9 * COLS + 25] = "t";
        phase3[ 9 * COLS + 26] = "o";
        phase3[ 9 * COLS + 27] = "o";
        phase3[ 9 * COLS + 28] = "k";

        phase3[10 * COLS + 0]  = "i";
        phase3[10 * COLS + 1]  = "n";
        phase3[10 * COLS + 2]  = "s";
        phase3[10 * COLS + 3]  = "p";
        phase3[10 * COLS + 4]  = "i";
        phase3[10 * COLS + 5]  = "r";
        phase3[10 * COLS + 6]  = "a";
        phase3[10 * COLS + 7]  = "t";
        phase3[10 * COLS + 8]  = "i";
        phase3[10 * COLS + 9]  = "o";
        phase3[10 * COLS + 10] = "n";
        phase3[10 * COLS + 11] = 8'b0;
        phase3[10 * COLS + 12] = "f";
        phase3[10 * COLS + 13] = "r";
        phase3[10 * COLS + 14] = "o";
        phase3[10 * COLS + 15] = "m";
        phase3[10 * COLS + 16] = 8'b0;
        phase3[10 * COLS + 17] = "h";
        phase3[10 * COLS + 18] = "i";
        phase3[10 * COLS + 19] = "s";
        phase3[10 * COLS + 20] = 8'b0;
        phase3[10 * COLS + 21] = "f";
        phase3[10 * COLS + 22] = "a";
        phase3[10 * COLS + 23] = "v";
        phase3[10 * COLS + 24] = "o";
        phase3[10 * COLS + 25] = "r";
        phase3[10 * COLS + 26] = "i";
        phase3[10 * COLS + 27] = "t";
        phase3[10 * COLS + 28] = "e";

        phase3[11 * COLS + 0]  = "t";
        phase3[11 * COLS + 1]  = "e";
        phase3[11 * COLS + 2]  = "c";
        phase3[11 * COLS + 3]  = "h";
        phase3[11 * COLS + 4]  = 8'b0;
        phase3[11 * COLS + 5]  = "t";
        phase3[11 * COLS + 6]  = "h";
        phase3[11 * COLS + 7]  = "e";
        phase3[11 * COLS + 8]  = 8'b0;
        phase3[11 * COLS + 9]  = "t";
        phase3[11 * COLS + 10] = "e";
        phase3[11 * COLS + 11] = "l";
        phase3[11 * COLS + 12] = "e";
        phase3[11 * COLS + 13] = "g";
        phase3[11 * COLS + 14] = "r";
        phase3[11 * COLS + 15] = "a";
        phase3[11 * COLS + 16] = "p";
        phase3[11 * COLS + 17] = "h";
        phase3[11 * COLS + 18] = 8'd46; 

        phase3[13 * COLS + 0]  = "d";
        phase3[13 * COLS + 1]  = "e";
        phase3[13 * COLS + 2]  = "c";
        phase3[13 * COLS + 3]  = "o";
        phase3[13 * COLS + 4]  = "d";
        phase3[13 * COLS + 5]  = "e";
        phase3[13 * COLS + 6]  = 8'b0;
        phase3[13 * COLS + 7]  = "t";
        phase3[13 * COLS + 8]  = "h";
        phase3[13 * COLS + 9]  = "e";
        phase3[13 * COLS + 10] = 8'b0;
        phase3[13 * COLS + 11] = "f";
        phase3[13 * COLS + 12] = "l";
        phase3[13 * COLS + 13] = "a";
        phase3[13 * COLS + 14] = "s";
        phase3[13 * COLS + 15] = "h";
        phase3[13 * COLS + 16] = "i";
        phase3[13 * COLS + 17] = "n";
        phase3[13 * COLS + 18] = "g";
        phase3[13 * COLS + 19] = 8'b0;
        phase3[13 * COLS + 20] = "l";
        phase3[13 * COLS + 21] = "e";
        phase3[13 * COLS + 22] = "d";
        phase3[13 * COLS + 23] = 8'b0;
        phase3[13 * COLS + 24] = "a";
        phase3[13 * COLS + 25] = "n";
        phase3[13 * COLS + 26] = "d";

        phase3[14 * COLS + 0]  = "r";
        phase3[14 * COLS + 1]  = "e";
        phase3[14 * COLS + 2]  = "s";
        phase3[14 * COLS + 3]  = "p";
        phase3[14 * COLS + 4]  = "o";
        phase3[14 * COLS + 5]  = "n";
        phase3[14 * COLS + 6]  = "d";
        phase3[14 * COLS + 7]  = 8'b0;
        phase3[14 * COLS + 8]  = "i";
        phase3[14 * COLS + 9]  = "n";
        phase3[14 * COLS + 10] = 8'b0;
        phase3[14 * COLS + 11] = "m";
        phase3[14 * COLS + 12] = "o";
        phase3[14 * COLS + 13] = "r";
        phase3[14 * COLS + 14] = "s";
        phase3[14 * COLS + 15] = "e";
        phase3[14 * COLS + 16] = 8'b0;
        phase3[14 * COLS + 17] = "c";
        phase3[14 * COLS + 18] = "o";
        phase3[14 * COLS + 19] = "d";
        phase3[14 * COLS + 20] = "e";

        // ******************************************
        // PHASE 4 SCREEN
        // ******************************************

        phase4[0]  = "p";
        phase4[1]  = "h";
        phase4[2]  = "a";
        phase4[3]  = "s";
        phase4[4]  = "e";
        phase4[5]  = 8'b0;
        phase4[6]  = 8'd52;

        // row 2: "simons is careful"
        phase4[ 2 * COLS + 0]  = "s";
        phase4[ 2 * COLS + 1]  = "i";
        phase4[ 2 * COLS + 2]  = "m";
        phase4[ 2 * COLS + 3]  = "o";
        phase4[ 2 * COLS + 4]  = "n";
        phase4[ 2 * COLS + 5]  = 8'b0;
        phase4[ 2 * COLS + 6]  = "i";
        phase4[ 2 * COLS + 7]  = "s";
        phase4[ 2 * COLS + 8]  = 8'b0;
        phase4[ 2 * COLS + 9] = "c";
        phase4[ 2 * COLS + 10] = "a";
        phase4[ 2 * COLS + 11] = "r";
        phase4[ 2 * COLS + 12] = "e";
        phase4[ 2 * COLS + 13] = "f";
        phase4[ 2 * COLS + 14] = "u";
        phase4[ 2 * COLS + 15] = "l";

        // row 4: "dr.evil says simon should"
        phase4[ 4 * COLS + 0]  = "d";
        phase4[ 4 * COLS + 1]  = "r";
        phase4[ 4 * COLS + 2]  = 8'd46; 
        phase4[ 4 * COLS + 3]  = "e";
        phase4[ 4 * COLS + 4]  = "v";
        phase4[ 4 * COLS + 5]  = "i";
        phase4[ 4 * COLS + 6]  = "l";
        phase4[ 4 * COLS + 7]  = 8'b0;
        phase4[ 4 * COLS + 8]  = "s";
        phase4[ 4 * COLS + 9]  = "a";
        phase4[ 4 * COLS + 10] = "y";
        phase4[ 4 * COLS + 11] = "s";
        phase4[ 4 * COLS + 12] = 8'b0;
        phase4[ 4 * COLS + 13] = "s";
        phase4[ 4 * COLS + 14] = "i";
        phase4[ 4 * COLS + 15] = "m";
        phase4[ 4 * COLS + 16] = "o";
        phase4[ 4 * COLS + 17] = "n";
        phase4[ 4 * COLS + 18] = 8'b0;
        phase4[ 4 * COLS + 19] = "s";
        phase4[ 4 * COLS + 20] = "h";
        phase4[ 4 * COLS + 21] = "o";
        phase4[ 4 * COLS + 22] = "u";
        phase4[ 4 * COLS + 23] = "l";
        phase4[ 4 * COLS + 24] = "d";

        // row 5: "follow along to the instruction"
        phase4[ 5 * COLS + 0]  = "f";
        phase4[ 5 * COLS + 1]  = "o";
        phase4[ 5 * COLS + 2]  = "l";
        phase4[ 5 * COLS + 3]  = "l";
        phase4[ 5 * COLS + 4]  = "o";
        phase4[ 5 * COLS + 5]  = "w";
        phase4[ 5 * COLS + 6]  = 8'b0;
        phase4[ 5 * COLS + 7]  = "a";
        phase4[ 5 * COLS + 8]  = "l";
        phase4[ 5 * COLS + 9]  = "o";
        phase4[ 5 * COLS + 10] = "n";
        phase4[ 5 * COLS + 11] = "g";
        phase4[ 5 * COLS + 12] = 8'b0;
        phase4[ 5 * COLS + 13] = "t";
        phase4[ 5 * COLS + 14] = "o";
        phase4[ 5 * COLS + 15] = 8'b0;
        phase4[ 5 * COLS + 16] = "i";
        phase4[ 5 * COLS + 17] = "n";
        phase4[ 5 * COLS + 18] = "s";
        phase4[ 5 * COLS + 19] = "t";
        phase4[ 5 * COLS + 20] = "r";
        phase4[ 5 * COLS + 21] = "u";
        phase4[ 5 * COLS + 22] = "c";
        phase4[ 5 * COLS + 23] = "t";
        phase4[ 5 * COLS + 24] = "i";
        phase4[ 5 * COLS + 25] = "o";
        phase4[ 5 * COLS + 26] = "n";
        phase4[ 5 * COLS + 27] = "s";

        // row 6: "they are given..."
        phase4[ 6 * COLS + 0]  = "t";
        phase4[ 6 * COLS + 1]  = "h";
        phase4[ 6 * COLS + 2]  = "e";
        phase4[ 6 * COLS + 3]  = "y";
        phase4[ 6 * COLS + 4]  = 8'b0;
        phase4[ 6 * COLS + 5]  = "a";
        phase4[ 6 * COLS + 6]  = "r";
        phase4[ 6 * COLS + 7]  = "e";
        phase4[ 6 * COLS + 8]  = 8'b0;
        phase4[ 6 * COLS + 9]  = "g";
        phase4[ 6 * COLS + 10] = "i";
        phase4[ 6 * COLS + 11] = "v";
        phase4[ 6 * COLS + 12] = "e";
        phase4[ 6 * COLS + 13] = "n";
        phase4[ 6 * COLS + 14] = 8'd46; 
        phase4[ 6 * COLS + 15] = 8'd46; 
        phase4[ 6 * COLS + 16] = 8'd46; 

        // row 8: "lest they explode."
        phase4[ 8 * COLS + 0]  = "l";
        phase4[ 8 * COLS + 1]  = "e";
        phase4[ 8 * COLS + 2]  = "s";
        phase4[ 8 * COLS + 3]  = "t";
        phase4[ 8 * COLS + 4]  = 8'b0;
        phase4[ 8 * COLS + 5]  = "t";
        phase4[ 8 * COLS + 6]  = "h";
        phase4[ 8 * COLS + 7]  = "e";
        phase4[ 8 * COLS + 8]  = "y";
        phase4[ 8 * COLS + 9]  = 8'b0;
        phase4[ 8 * COLS + 10] = "e";
        phase4[ 8 * COLS + 11] = "x";
        phase4[ 8 * COLS + 12] = "p";
        phase4[ 8 * COLS + 13] = "l";
        phase4[ 8 * COLS + 14] = "o";
        phase4[ 8 * COLS + 15] = "d";
        phase4[ 8 * COLS + 16] = "e";
        phase4[ 8 * COLS + 17] = 8'd46; 

        // row 10: "for  level 3 dr.evil takes"
        phase4[10 * COLS + 0]  = "f";
        phase4[10 * COLS + 1]  = "o";
        phase4[10 * COLS + 2]  = "r";
        phase4[10 * COLS + 3]  = 8'b0;
        phase4[10 * COLS + 4]  = 8'b0;
        phase4[10 * COLS + 5]  = "l";
        phase4[10 * COLS + 6]  = "e";
        phase4[10 * COLS + 7]  = "v";
        phase4[10 * COLS + 8]  = "e";
        phase4[10 * COLS + 9]  = "l";
        phase4[10 * COLS + 10] = 8'b0;
        phase4[10 * COLS + 11] = 8'd51; 
        phase4[10 * COLS + 12] = 8'b0;
        phase4[10 * COLS + 13] = "d";
        phase4[10 * COLS + 14] = "r";
        phase4[10 * COLS + 15] = 8'd46; 
        phase4[10 * COLS + 16] = "e";
        phase4[10 * COLS + 17] = "v";
        phase4[10 * COLS + 18] = "i";
        phase4[10 * COLS + 19] = "l";
        phase4[10 * COLS + 20] = 8'b0;
        phase4[10 * COLS + 21] = "t";
        phase4[10 * COLS + 22] = "a";
        phase4[10 * COLS + 23] = "k";
        phase4[10 * COLS + 24] = "e";
        phase4[10 * COLS + 25] = "s";

        // row 11: "inspiraton from konami"
        phase4[11 * COLS + 0]  = "i";
        phase4[11 * COLS + 1]  = "n";
        phase4[11 * COLS + 2]  = "s";
        phase4[11 * COLS + 3]  = "p";
        phase4[11 * COLS + 4]  = "i";
        phase4[11 * COLS + 5]  = "r";
        phase4[11 * COLS + 6]  = "a";
        phase4[11 * COLS + 7]  = "t";
        phase4[11 * COLS + 8]  = "i";
        phase4[11 * COLS + 9]  = "o";
        phase4[11 * COLS + 10]  = "n";
        phase4[11 * COLS + 11] = 8'b0;
        phase4[11 * COLS + 12] = "f";
        phase4[11 * COLS + 13] = "r";
        phase4[11 * COLS + 14] = "o";
        phase4[11 * COLS + 15] = "m";
        phase4[11 * COLS + 16] = 8'b0;
        phase4[11 * COLS + 17] = "k";
        phase4[11 * COLS + 18] = "o";
        phase4[11 * COLS + 19] = "n";
        phase4[11 * COLS + 20] = "a";
        phase4[11 * COLS + 21] = "m";
        phase4[11 * COLS + 22] = "i";

        // row 13: "press start to start"

        phase4[13 * COLS + 0]  = "p";
        phase4[13 * COLS + 1]  = "r";
        phase4[13 * COLS + 2]  = "e";
        phase4[13 * COLS + 3]  = "s";
        phase4[13 * COLS + 4]  = "s";
        phase4[13 * COLS + 5]  = 8'b0;
        phase4[13 * COLS + 6]  = "s";
        phase4[13 * COLS + 7]  = "t";
        phase4[13 * COLS + 8]  = "a";
        phase4[13 * COLS + 9]  = "r";
        phase4[13 * COLS + 10]  = "t";
        phase4[13 * COLS + 11] = 8'b0;
        phase4[13 * COLS + 12] = "t";
        phase4[13 * COLS + 13] = "o";
        phase4[13 * COLS + 14] = 8'b0;
        phase4[13 * COLS + 15] = "s";
        phase4[13 * COLS + 16] = "t";
        phase4[13 * COLS + 17] = "a";
        phase4[13 * COLS + 18] = "r";
        phase4[13 * COLS + 19] = "t";

        // ******************************************
        // PHASE 5 SCREEN
        // ******************************************

        phase5[0]  = "p";
        phase5[1]  = "h";
        phase5[2]  = "a";
        phase5[3]  = "s";
        phase5[4]  = "e";
        phase5[5]  = 8'b0;
        phase5[6]  = 8'd53;
        
        // phase5[18 * COLS + 0]  = "l";
        // phase5[18 * COLS + 1]  = "i";
        // phase5[18 * COLS + 2]  = "v";
        // phase5[18 * COLS + 3]  = "e";
        // phase5[18 * COLS + 4]  = "s";
        // phase5[18 * COLS + 5]  = 8'b0;
        // phase5[18 * COLS + 6]  = "l";
        // phase5[18 * COLS + 7]  = "e";
        // phase5[18 * COLS + 8]  = "f";
        // phase5[18 * COLS + 9]  = "t";

        // phase5[19 * COLS + 0]  = "x";
        // phase5[19 * COLS + 1]  = "x";
        // phase5[19 * COLS + 2]  = "x";
        // phase5[19 * COLS + 3]  = "x";
        // phase5[19 * COLS + 4]  = "x";
        // phase5[19 * COLS + 5]  = "x";
        // phase5[19 * COLS + 6]  = "x";
        // phase5[19 * COLS + 7]  = "x";
        // phase5[19 * COLS + 8]  = "x";
        // phase5[19 * COLS + 9]  = "x";

        phase5[ 2 * COLS + 0]  = "w";
        phase5[ 2 * COLS + 1]  = "i";
        phase5[ 2 * COLS + 2]  = "r";
        phase5[ 2 * COLS + 3]  = "e";
        phase5[ 2 * COLS + 4]  = 8'b0;
        phase5[ 2 * COLS + 5]  = "c";
        phase5[ 2 * COLS + 6]  = "u";
        phase5[ 2 * COLS + 7]  = "t";
        phase5[ 2 * COLS + 8]  = "t";
        phase5[ 2 * COLS + 9]  = "i";
        phase5[ 2 * COLS + 10] = "n";
        phase5[ 2 * COLS + 11] = "g";

        // row 3 blank 

        phase5[ 4 * COLS + 0]  = "y";
        phase5[ 4 * COLS + 1]  = "o";
        phase5[ 4 * COLS + 2]  = "u";
        phase5[ 4 * COLS + 3]  = 8'b0;
        phase5[ 4 * COLS + 4]  = "m";
        phase5[ 4 * COLS + 5]  = "u";
        phase5[ 4 * COLS + 6]  = "s";
        phase5[ 4 * COLS + 7]  = "t";
        phase5[ 4 * COLS + 8]  = 8'b0;
        phase5[ 4 * COLS + 9]  = "c";
        phase5[ 4 * COLS + 10] = "u";
        phase5[ 4 * COLS + 11] = "t";
        phase5[ 4 * COLS + 12] = 8'b0;
        phase5[ 4 * COLS + 13] = "t"; 
        phase5[ 4 * COLS + 14] = "h"; 
        phase5[ 4 * COLS + 15] = "e"; 
        phase5[ 4 * COLS + 16] = 8'b0; 
        phase5[ 4 * COLS + 17] = "w";
        phase5[ 4 * COLS + 18] = "i";
        phase5[ 4 * COLS + 19] = "r";
        phase5[ 4 * COLS + 20] = "e";
        phase5[ 4 * COLS + 21] = "s";
        phase5[ 4 * COLS + 22] = 8'b0;
        phase5[ 4 * COLS + 23] = "i";
        phase5[ 4 * COLS + 24] = "n";
        phase5[ 4 * COLS + 25] = 8'b0;
        phase5[ 4 * COLS + 26] = "t";
        phase5[ 4 * COLS + 27] = "h";
        phase5[ 4 * COLS + 28] = "e";

        phase5[ 5 * COLS + 0]  = "r";
        phase5[ 5 * COLS + 1]  = "i";
        phase5[ 5 * COLS + 2]  = "g";
        phase5[ 5 * COLS + 3]  = "h";
        phase5[ 5 * COLS + 4]  = "t";
        phase5[ 5 * COLS + 5]  = 8'b0;
        phase5[ 5 * COLS + 6]  = "o";
        phase5[ 5 * COLS + 7]  = "r";
        phase5[ 5 * COLS + 8]  = "d";
        phase5[ 5 * COLS + 9]  = "e";
        phase5[ 5 * COLS + 10] = "r";
        phase5[ 5 * COLS + 11] = 8'b0;
        phase5[ 5 * COLS + 12] = "o";
        phase5[ 5 * COLS + 13] = "r"; 
        phase5[ 5 * COLS + 14] = 8'b0; 
        phase5[ 5 * COLS + 15] = "e"; 
        phase5[ 5 * COLS + 16] = "l";
        phase5[ 5 * COLS + 17] = "s";
        phase5[ 5 * COLS + 18] = "e";
        phase5[ 5 * COLS + 19] = 8'b0;
        phase5[ 5 * COLS + 20] = "s";
        phase5[ 5 * COLS + 21] = "u";
        phase5[ 5 * COLS + 22] = "f";
        phase5[ 5 * COLS + 23] = "f";
        phase5[ 5 * COLS + 24] = "e";
        phase5[ 5 * COLS + 25] = "r";
        phase5[ 5 * COLS + 26] = 8'b0; 
        phase5[ 5 * COLS + 27] = "t";
        phase5[ 5 * COLS + 28] = "h";
        phase5[ 5 * COLS + 29] = "e";

        phase5[ 6 * COLS + 0]  = "c";
        phase5[ 6 * COLS + 1]  = "o";
        phase5[ 6 * COLS + 2]  = "n";
        phase5[ 6 * COLS + 3]  = "s";
        phase5[ 6 * COLS + 4]  = "e";
        phase5[ 6 * COLS + 5]  = "q";
        phase5[ 6 * COLS + 6]  = "u";
        phase5[ 6 * COLS + 7]  = "e";
        phase5[ 6 * COLS + 8]  = "n";
        phase5[ 6 * COLS + 9]  = "c";
        phase5[ 6 * COLS + 10] = "e";
        phase5[ 6 * COLS + 11] = "s";
        phase5[ 6 * COLS + 12] = 8'd46; 
        phase5[ 6 * COLS + 13] = 8'd46; 
        phase5[ 6 * COLS + 14] = 8'd46; 

        // row 7 is blank 

        // row 13 is blank

        phase5[ 8 * COLS + 0]  = "l";
        phase5[ 8 * COLS + 1]  = "u";
        phase5[ 8 * COLS + 2]  = "c";
        phase5[ 8 * COLS + 3]  = "k";
        phase5[ 8 * COLS + 4]  = "i";
        phase5[ 8 * COLS + 5]  = "l";
        phase5[ 8 * COLS + 6]  = "y";
        phase5[ 8 * COLS + 7]  = 8'b0;
        phase5[ 8 * COLS + 8]  = "t";
        phase5[ 8 * COLS + 9]  = "h";
        phase5[ 8 * COLS + 10] = "e";
        phase5[ 8 * COLS + 11] = 8'b0;
        phase5[ 8 * COLS + 12] = "d";
        phase5[ 8 * COLS + 13] = "r";
        phase5[ 8 * COLS + 14] = 8'd46; 
        phase5[ 8 * COLS + 15] = 8'b0;
        phase5[ 8 * COLS + 16] = "e";
        phase5[ 8 * COLS + 17] = "v";
        phase5[ 8 * COLS + 18] = "i";
        phase5[ 8 * COLS + 19] = "l";
        phase5[ 8 * COLS + 20] = 8'b0;
        phase5[ 8 * COLS + 21] = "l";
        phase5[ 8 * COLS + 22] = "e";
        phase5[ 8 * COLS + 23] = "f";
        phase5[ 8 * COLS + 24] = "t";
        phase5[ 8 * COLS + 25] = 8'b0;
        phase5[ 8 * COLS + 26] = "h";
        phase5[ 8 * COLS + 27] = "i";
        phase5[ 8 * COLS + 28] = "s";

        phase5[ 9 * COLS + 0]  = "l";
        phase5[ 9 * COLS + 1]  = "o";
        phase5[ 9 * COLS + 2]  = "g";
        phase5[ 9 * COLS + 3]  = "i";
        phase5[ 9 * COLS + 4]  = "c";
        phase5[ 9 * COLS + 5]  = 8'b0;
        phase5[ 9 * COLS + 6]  = "d";
        phase5[ 9 * COLS + 7]  = "i";
        phase5[ 9 * COLS + 8]  = "a";
        phase5[ 9 * COLS + 9]  = "g";
        phase5[ 9 * COLS + 10] = "r";
        phase5[ 9 * COLS + 11] = "a";
        phase5[ 9 * COLS + 12] = "m";
        phase5[ 9 * COLS + 13] = 8'b0;
        phase5[ 9 * COLS + 14] = "o";
        phase5[ 9 * COLS + 15] = "u";
        phase5[ 9 * COLS + 16] = "t";
        phase5[ 9 * COLS + 17] = 8'd46; 
        phase5[ 9 * COLS + 18] = 8'b0;
        phase5[ 9 * COLS + 19] = "t";
        phase5[ 9 * COLS + 20] = "h";
        phase5[ 9 * COLS + 21] = "e";
        phase5[ 9 * COLS + 22] = 8'b0;
        phase5[ 9 * COLS + 23] = "w";
        phase5[ 9 * COLS + 24] = "i";
        phase5[ 9 * COLS + 25] = "r";
        phase5[ 9 * COLS + 26] = "e";
        phase5[ 9 * COLS + 27] = "s";

        phase5[10 * COLS + 0]  = "m";
        phase5[10 * COLS + 1]  = "u";
        phase5[10 * COLS + 2]  = "s";
        phase5[10 * COLS + 3]  = "t";
        phase5[10 * COLS + 4]  = 8'b0;
        phase5[10 * COLS + 5]  = "b";
        phase5[10 * COLS + 6]  = "e";
        phase5[10 * COLS + 7]  = 8'b0;
        phase5[10 * COLS + 8]  = "c";
        phase5[10 * COLS + 9]  = "u";
        phase5[10 * COLS + 10] = "t";
        phase5[10 * COLS + 11] = 8'b0;
        phase5[10 * COLS + 12] = "i";
        phase5[10 * COLS + 13] = "n";
        phase5[10 * COLS + 14] = 8'b0;
        phase5[10 * COLS + 15] = "t";
        phase5[10 * COLS + 16] = "h";
        phase5[10 * COLS + 17] = "e";
        phase5[10 * COLS + 18] = 8'b0;
        phase5[10 * COLS + 19] = "o";
        phase5[10 * COLS + 20] = "r";
        phase5[10 * COLS + 21] = "d";
        phase5[10 * COLS + 22] = "e";
        phase5[10 * COLS + 23] = "r";
        phase5[10 * COLS + 24] = 8'b0;
        phase5[10 * COLS + 25] = "t";
        phase5[10 * COLS + 26] = "h";
        phase5[10 * COLS + 27] = "a";
        phase5[10 * COLS + 28] = "t";

        phase5[11 * COLS + 0]  = "t";
        phase5[11 * COLS + 1]  = "h";
        phase5[11 * COLS + 2]  = "e";
        phase5[11 * COLS + 3]  = 8'b0;
        phase5[11 * COLS + 4]  = "p";
        phase5[11 * COLS + 5]  = "r";
        phase5[11 * COLS + 6]  = "o";
        phase5[11 * COLS + 7]  = "p";
        phase5[11 * COLS + 8]  = "a";
        phase5[11 * COLS + 9]  = "g";
        phase5[11 * COLS + 10] = "a";
        phase5[11 * COLS + 11] = "t";
        phase5[11 * COLS + 12] = "i";
        phase5[11 * COLS + 13] = "o";
        phase5[11 * COLS + 14] = "n";
        phase5[11 * COLS + 15] = 8'b0;
        phase5[11 * COLS + 16] = "d";
        phase5[11 * COLS + 17] = "e";
        phase5[11 * COLS + 18] = "l";
        phase5[11 * COLS + 19] = "a";
        phase5[11 * COLS + 20] = "y";
        phase5[11 * COLS + 21] = 8'b0;
        phase5[11 * COLS + 22] = "s";
        phase5[11 * COLS + 23] = "e";
        phase5[11 * COLS + 24] = "t";
        phase5[11 * COLS + 25] = "s";

        phase5[12 * COLS + 0]  = "w";
        phase5[12 * COLS + 1]  = "i";
        phase5[12 * COLS + 2]  = "r";
        phase5[12 * COLS + 3]  = "e";
        phase5[12 * COLS + 4]  = "s";
        phase5[12 * COLS + 5]  = 8'b0;
        phase5[12 * COLS + 6]  = "t";
        phase5[12 * COLS + 7]  = "o";
        phase5[12 * COLS + 8]  = 8'b0;
        phase5[12 * COLS + 9]  = "g";
        phase5[12 * COLS + 10] = "r";
        phase5[12 * COLS + 11] = "o";
        phase5[12 * COLS + 12] = "u";
        phase5[12 * COLS + 13] = "n";
        phase5[12 * COLS + 14] = "d";
        phase5[12 * COLS + 15] = 8'd46; 

        phase5[14 * COLS + 0]  = "g";
        phase5[14 * COLS + 1]  = "o";
        phase5[14 * COLS + 2]  = "o";
        phase5[14 * COLS + 3]  = "d";
        phase5[14 * COLS + 4]  = 8'b0;
        phase5[14 * COLS + 5]  = "l";
        phase5[14 * COLS + 6]  = "u";
        phase5[14 * COLS + 7]  = "c";
        phase5[14 * COLS + 8]  = "k";
        phase5[14 * COLS + 9]  = 8'd46; 
        phase5[14 * COLS + 10] = 8'd46; 
        phase5[14 * COLS + 11] = 8'd46;  
    end

    // ******************************************
    // DEFAULT SCREEN COLOR
    // ******************************************
    logic [5:0] sav_col1 [0:5];
    logic [5:0] sav_col2 [0:5];
    initial begin
        for (int i = 0; i < 6; i++) begin
            sav_col1[i] = 6'b111111;
            sav_col2[i] = 6'b111111;
        end
    end

    // ******************************************
    // BUTTON SYNC & DEBOUNCE
    // ******************************************
    logic btn_sync0, btn_sync1;
    logic btn_stable, btn_stable_prev;
    // logic [19:0] db_cnt = 0;           // ~10 ms at 100 MHz; adjust for your clk
    logic [17:0] db_cnt = 0;              // 18 bits: ~10 ms at 25 MHz, shorter carry chain

    always_ff @(posedge clk) begin
        btn_sync0 <= btn_pressed;
        btn_sync1 <= btn_sync0;

        if (btn_sync1 == btn_stable)
            db_cnt <= 0;
        else begin
            db_cnt <= db_cnt + 1'b1;
            // if (db_cnt == 20'hFFFFF) begin
            if (db_cnt == 18'h3FFFF) begin
                btn_stable <= btn_sync1;
                db_cnt     <= 0;
            end
        end

        btn_stable_prev <= btn_stable;
    end

    // ******************************************
    // SCREEN SWITCH + PHASE 2 ATTEMPT COUNTER
    // ******************************************
    logic btn_pressed_edge, btn_released_edge;
    assign btn_pressed_edge  =  btn_stable & ~btn_stable_prev;
    assign btn_released_edge = ~btn_stable &  btn_stable_prev;

    always_ff @(posedge clk) begin
        if (btn_released_edge) begin
            case (phase_no)
                4'd0: phase_no <= 4'd1;                 // start  -> phase 1
                4'd1: phase_no <= 4'd2;                 // phase 1 -> phase 2
                4'd2: begin                             // phase 2: guess attempts
                    if (attempt_no < 4'd6) begin
                        all_dig1[attempt_no[2:0]] <= letter1;
                        all_dig2[attempt_no[2:0]] <= letter2;
                        sav_col1[attempt_no[2:0]] <= col1_now;
                        sav_col2[attempt_no[2:0]] <= col2_now;
                        attempt_no <= attempt_no + 1'b1;
                        if (phase_2_success)
                            phase_no <= 4'd3;           // phase 2 -> phase 3 only on success
                    end else begin 
                        phase_no <= 4'd0; 
                        attempt_no <= 4'd0; 
                    end 
                end
                4'd3: phase_no <= 4'd4;                 // phase 3 -> phase 4
                4'd4: phase_no <= 4'd5;                 // phase 4 -> phase 5
                default: phase_no <= 4'd0;             
            endcase
        end
    end

    // ******************************************
    // TEXT LOOKUP PIPELINE
    // ******************************************
    // Original single-cycle path (too slow, ~20 MHz):
    //   x -> x_next -> char_x/char_y -> char_index -> 1024:1 async read of
    //   start[]/phase2[] -> overlay compares -> char_code -> rom_interface
    //
    // Now split into registered stages:
    //   stage 0 (comb) : bit-slice address math (X0 = 5*16, Y0 = 4*16, COLS = 32)
    //   stage 1 (reg)  : idx_r, row_r, col_r
    //   stage 2 (reg)  : synchronous read of start/phase1-4 (lets yosys infer BRAM)
    //                     row_q, col_q travel alongside the data
    //                     the guess-letter overlay (code + color) is computed from idx_r
    //                     IN PARALLEL with the BRAM read, and registered as ov_en_q /
    //                     ov_code_q / clr_q (this used to be stage 3's job)
    //   stage 3 (comb) : phase mux + one override mux -> char_code_d
    //   stage 4 (reg)  : char_code, row_s3, col_s3 -> rom_interface
    //
    // row/col are delayed with the data so they stay aligned with char_code.

    logic pixel;
    logic [3:0] char_pixel_row, char_pixel_col;
    logic [CX_W-1:0] char_x;
    logic [CY_W-1:0] char_y;
    logic [IDX_W-1:0] char_index;
    // logic [9:0] x_next;

    // assign x_next = x + 10'd2; //////////
    // assign x_next = x + 10'(LAT);

    // old (divides/subtracts with 32-bit casts):
    // assign char_pixel_col = 4'(32'(x_next) - X0); //////////
    // assign char_x = CX_W'((32'(x_next) - X0) / 16); //////////
    // assign char_pixel_row = 4'(32'(y) - Y0); //////////
    // assign char_y = CY_W'((32'(y) - Y0) / 16); //////////
    // assign char_index = IDX_W'(32'(char_x) + 32'(char_y) * COLS); //////////

    // old (two chained adders: x + LAT, then upper bits - 5):
    // assign char_pixel_col = x_next[3:0];
    // assign char_x         = x_next[8:4] - 5'd5;     // X0 / 16
    // assign char_pixel_row = y[3:0];
    // assign char_y         = y[8:4]      - 5'd4;     // Y0 / 16
    // assign char_index     = {char_y, char_x};       // == char_y * COLS + char_x

    // new: x + LAT - X0 folds into ONE constant adder (x - 75)
    logic [9:0] x_off;
    assign x_off = x + 10'(LAT) - 10'(X0);
    assign char_pixel_col = x_off[3:0];
    assign char_x         = x_off[8:4];
    assign char_pixel_row = y[3:0];
    assign char_y         = y[8:4]      - 5'd4;     // Y0 / 16
    assign char_index     = {char_y, char_x};       // == char_y * COLS + char_x

    // stage 1: register the address
    logic [IDX_W-1:0] idx_r;
    logic [3:0] row_r, col_r;
    always_ff @(posedge clk) begin
        idx_r <= char_index;
        row_r <= char_pixel_row;
        col_r <= char_pixel_col;
    end

    // stage 2 (overlay): decode "is this a guess-letter cell" from the registered address.
    // Doesn't depend on the BRAM output, so it runs in parallel with the read.
    logic [4:0] ov_row, ov_col;
    logic       ov_hit, ov_second;
    logic [2:0] ov_slot;
    assign ov_row = idx_r[9:5];
    assign ov_col = idx_r[4:0];
    always_comb begin
        // attempt rows are text rows 5,7,...,15; letter columns are text cols 2 and 3
        ov_hit    = ov_row[0] && (ov_row >= 5'd5) && (ov_row <= 5'd15) && (ov_col[4:1] == 4'd1);
        ov_slot   = ov_row[3:1] - 3'd2;      // rows 5,7,..15 -> 0..5
        ov_second = ov_col[0];               // col 2 = letter1, col 3 = letter2
    end

    logic       ov_en_c;
    logic [7:0] ov_code_c;
    logic [5:0] clr_c;
    always_comb begin
        ov_en_c   = 1'b0;
        ov_code_c = 8'd0;
        clr_c     = 6'b111111;      // default: white
        if (phase_no == 4'd2 && ov_hit) begin
            if (ov_slot < attempt_no) begin                         // saved guess
                ov_en_c   = 1'b1;
                ov_code_c = ov_second ? all_dig2[ov_slot] : all_dig1[ov_slot];
                clr_c     = ov_second ? sav_col2[ov_slot] : sav_col1[ov_slot];
            end else if (ov_slot == attempt_no) begin               // live guess
                ov_en_c   = 1'b1;
                ov_code_c = ov_second ? letter2 : letter1;
                if (btn_pressed) clr_c = ov_second ? col2_now : col1_now;   // live color while held
            end
        end
    end

    // stage 2: synchronous reads
    // logic [7:0] start_q, phase1_q, phase2_q, phase3_q, phase4_q, phase5_q;   // replaces the old declaration
    // logic [IDX_W-1:0] idx_q;
    // logic [5:0] hit1_q, hit2_q;   // pre-decoded: idx matches slot i, letter 1 / letter 2
    logic [7:0] start_q, phase1_q, phase2_q, phase3_q, phase4_q, phase5_q;
    logic [3:0] row_q, col_q;
    logic       ov_en_q;
    logic [7:0] ov_code_q;
    logic [5:0] clr_q;
    always_ff @(posedge clk) begin
        start_q  <= start[idx_r];
        phase1_q <= phase1[idx_r];
        phase2_q <= phase2[idx_r];
        phase3_q <= phase3[idx_r];
        phase4_q <= phase4[idx_r];
        phase5_q <= phase5[idx_r];
        // idx_q    <= idx_r;
        row_q    <= row_r;
        col_q    <= col_r;
        ov_en_q   <= ov_en_c;
        ov_code_q <= ov_code_c;
        clr_q     <= clr_c;
        // for (int i = 0; i < 6; i++) begin
        //     hit1_q[i] <= (idx_r == IDX_W'((5 + 2 * i) * COLS + 2));
        //     hit2_q[i] <= (idx_r == IDX_W'((5 + 2 * i) * COLS + 3));
        // end
    end

    // stage 3: phase mux + a single override (overlay was precomputed in stage 2)
    logic [7:0] char_code;     // registered version, goes to the ROM
    logic [7:0] char_code_d;   // combinational result

    always_comb begin
        // pick the screen for the current phase
        case (phase_no)
            4'd0:    char_code_d = start_q;
            4'd1:    char_code_d = phase1_q;
            4'd2:    char_code_d = phase2_q;
            4'd3:    char_code_d = phase3_q;
            4'd4:    char_code_d = phase4_q;
            4'd5:    char_code_d = phase5_q;
            default: char_code_d = phase5_q;
        endcase

        // guess letters only exist on the phase 2 screen (ov_en_q is only set there)
        if (ov_en_q) char_code_d = ov_code_q;

        // old: per-slot compare chain, all in this one stage
        // if (phase_no == 4'd2) begin
        //     for (int i = 0; i < 6; i++) begin
        //         if (i < int'(attempt_no)) begin
        //             // saved guess
        //             if      (hit1_q[i]) char_code_d = all_dig1[i];
        //             else if (hit2_q[i]) char_code_d = all_dig2[i];
        //         end else if (i == int'(attempt_no)) begin
        //             // live letters (current slot only)
        //             if      (hit1_q[i]) char_code_d = letter1;
        //             else if (hit2_q[i]) char_code_d = letter2;
        //         end
        //     end
        // end
    end

    // stage 4: register char_code (and row/col with it) before the ROM
    logic [3:0] row_s3, col_s3;
    always_ff @(posedge clk) begin
        char_code <= char_code_d;
        row_s3    <= row_q;
        col_s3    <= col_q;
    end

    rom_interface U_rom_interface (
        .character(char_code),            
        .row(row_s3),
        .col(col_s3),
        .pix(pixel),
        .clk(clk)
    );


    // ******************************************
    // PHASE 2 COLORS
    // ******************************************
    // color of the current guess (same rules as the LEDs, but not gated by the button)
    // (col1_now / col2_now are declared in VARIABLES FOR ROTARY ENCODER)
    always_comb begin
        case (digit1)
            secret1: col1_now = rgb_G;
            secret2: col1_now = rgb_Y;
            default: col1_now = rgb_R;
        endcase

        case (digit2)
            secret2: col2_now = rgb_G;
            secret1: col2_now = rgb_Y;
            default: col2_now = rgb_R;
        endcase
    end

    // ******************************************
    // WINDOW + COLOR PIPELINE
    // ******************************************
    // The color (clr_q, from stage 2 above) and the "inside the text window" flag are
    // delayed by the same LAT cycles as the character data, so the final rgb is just
    // one AND/mux. The window flag is computed for x + LAT (same as the address math)
    // and then delayed LAT cycles, so it lines up with `pixel`.
    //   clr_q is already 2 stages in, so it needs LAT - 2 = 3 more regs.
    //   win_sr needs LAT regs.
    logic [9:0] y_off;
    assign y_off = y - 10'(Y0);

    logic in_win_c;
    // x_off < 512 (bit 9 clear; also catches x + LAT < X0 via wraparound)
    // y_off < ROWS*16 (also catches y < Y0 via wraparound)
    assign in_win_c = ~x_off[9] && (y_off < 10'(ROWS*16));

    logic [LAT-1:0] win_sr;
    logic [5:0]     clr_sr [0:LAT-3];
    always_ff @(posedge clk) begin
        win_sr    <= {win_sr[LAT-2:0], in_win_c};
        clr_sr[0] <= clr_q;
        for (int i = 1; i <= LAT-3; i++)
            clr_sr[i] <= clr_sr[i-1];
    end

    // old: per-pixel tile/slot decode, saved-color mux and window compares, all combinational
    // logic [4:0] tile_x, tile_y;      // raw screen tile coords (x/16, y/16)
    // logic [3:0] slot;                // which attempt row, 0..5
    // logic       in_slot_row, in_slot_col;
    // logic [5:0] txt_color;
    //
    // always_comb begin
    //     tile_x = x[8:4];
    //     tile_y = y[8:4];
    //     slot   = tile_y[4:1] - 4'd4;          // 9->0, 11->1, ... 19->5
    //     // letter columns are text cols 2 and 3 
    //     in_slot_col = (tile_x == 5'd7) || (tile_x == 5'd8);
    //     // attempt rows are text rows 5,7,...,15 
    //     in_slot_row = tile_y[0] && (tile_y >= 5'd9) && (tile_y <= 5'd19);
    // end
    //
    // // color: default first, then override
    // always_comb begin
    //     txt_color = 6'b111111;      // default: white
    //     if ((phase_no == 4'd2) && in_slot_row && in_slot_col) begin
    //         if (slot < attempt_no) begin                                // committed attempt: saved color
    //             txt_color = (tile_x == 5'd7) ? sav_col1[slot[2:0]] : sav_col2[slot[2:0]];
    //         end else if (slot == attempt_no && btn_pressed) begin       // current attempt: live color while held
    //             txt_color = (tile_x == 5'd7) ? col1_now : col2_now;
    //         end
    //     end
    // end
    //
    // always_comb begin
    //     if (x < X0 || x >= X0 + COLS * 16 || y < Y0 || y >= Y0 + ROWS * 16)
    //         rgb = 6'b0;
    //     else
    //         rgb = pixel ? txt_color : 6'b000000;
    // end

    always_comb begin
        if (win_sr[LAT-1] && pixel)
            rgb = clr_sr[LAT-3];
        else
            rgb = 6'b000000;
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
        if (btn_pressed) begin   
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
        end else begin          
            {ledR1, ledY1, ledG1} = 3'b000; 
            {ledR2, ledY2, ledG2} = 3'b000; 
        end
    end

endmodule