module text_renderer (
    input  logic [9:0] x,
    input  logic [9:0] y,
    input  logic       clk,
    input  logic [7:0] states,
    input  logic signed [31:0] mistake_count,
    output logic [5:0] rgb
);

    // localparam X0 = 224;   // (640 - 192) / 2
    // localparam Y0 = 160;   // (480 - 160) / 2
    // localparam COLS = 12;
    // localparam ROWS = 10;
    typedef enum logic [7:0] {
        START    = 8'b0000_0001, 
        PHASE_1  = 8'b0000_0010, 
        PHASE_2  = 8'b0000_0100, 
        PHASE_3  = 8'b0000_1000, 
        PHASE_4  = 8'b0001_0000, 
        PHASE_5  = 8'b0010_0000, 
        EXPLODED = 8'b0100_0000, 
        DEFUSED  = 8'b1000_0000
    } state_t; //////////

    logic [7:0] X0;
    logic [7:0] Y0;
    logic [5:0] COLS;
    logic [5:0] ROWS;

    localparam MAX_COLS = 40;
    localparam MAX_ROWS = 30; 
    localparam PHASE_COLS = 30; // 5 squares of margin on every side: 40 - 10 //////////
    localparam PHASE_ROWS = 20; // 30 - 10 //////////
    localparam PHASE_X0 = 80;   // 5 squares * 16 pixels //////////
    localparam PHASE_Y0 = 80;   //////////

    // start, defused, and exploded screen dimensions
    localparam REDUCED_COLS = 12;
    localparam REDUCED_ROWS = 10; 
    localparam REDUCED_X0 = 224; 
    localparam REDUCED_Y0 = 160;

    // the "lives left" text sits on the second to last phase row, hearts on the last one
    localparam LIVES_BASE = (PHASE_ROWS - 2) * PHASE_COLS; //////////
    localparam HEART = 37; // heart glyph address in the font rom //////////
    localparam NUM_HEARTS = 10; //////////

    // get the state once per frame so the screen won't change halfway down
    logic [7:0] states_q; 
    always_ff @(posedge clk) begin 
        if (x == 0 && y == 0) states_q <= states; 
    end

    logic [2:0] screen; // which text screen to read from, 0 = start ... 7 = defused

    // determine the number of cols and rows used and margin sizes for each phase
    always_comb begin
        case (states_q) //////////
            START: begin
                COLS = REDUCED_COLS;
                ROWS = REDUCED_ROWS;
                X0   = REDUCED_X0; 
                Y0   = REDUCED_Y0; 
                screen = 3'd0;
            end
            PHASE_1: begin
                COLS = PHASE_COLS;
                ROWS = PHASE_ROWS;
                X0   = PHASE_X0; 
                Y0   = PHASE_Y0; 
                screen = 3'd1; 
            end 
            PHASE_2: begin
                COLS = PHASE_COLS;
                ROWS = PHASE_ROWS;
                X0   = PHASE_X0; 
                Y0   = PHASE_Y0; 
                screen = 3'd2; 
            end 
            PHASE_3: begin
                COLS = PHASE_COLS;
                ROWS = PHASE_ROWS;
                X0   = PHASE_X0; 
                Y0   = PHASE_Y0; 
                screen = 3'd3;
            end 
            PHASE_4: begin
                COLS = PHASE_COLS;
                ROWS = PHASE_ROWS;
                X0   = PHASE_X0; 
                Y0   = PHASE_Y0; 
                screen = 3'd4; 
            end 
            PHASE_5: begin
                COLS = PHASE_COLS;
                ROWS = PHASE_ROWS;
                X0   = PHASE_X0; 
                Y0   = PHASE_Y0; 
                screen = 3'd5;
            end 
            EXPLODED: begin
                COLS = REDUCED_COLS;
                ROWS = REDUCED_ROWS;
                X0   = REDUCED_X0; 
                Y0   = REDUCED_Y0; 
                screen = 3'd6; 
            end 
            DEFUSED: begin
                COLS = REDUCED_COLS;
                ROWS = REDUCED_ROWS;
                X0   = REDUCED_X0; 
                Y0   = REDUCED_Y0; 
                screen = 3'd7;
            end
            default: begin // states_q is 0 before the first frame, fall back to the start screen 
                COLS = REDUCED_COLS; 
                ROWS = REDUCED_ROWS; 
                X0   = REDUCED_X0; 
                Y0   = REDUCED_Y0; 
                screen = 3'd0; 
            end 
        endcase
    end


    logic [7:0] start [0:7][0:MAX_COLS*MAX_ROWS-1]; 
    initial begin
        // blank every screen first, then fill in the text
        for (int s = 0; s < 8; s++) begin 
            for (int c = 0; c < MAX_COLS * MAX_ROWS; c++) begin 
                start[3'(s)][11'(c)] = 8'b0; 
            end 
        end 

        start[0][0]  = "t";
        start[0][1]  = "h";
        start[0][2]  = "e";
        start[0][3]  = 8'b0;
        start[0][4]  = 8'b0;
        start[0][5]  = 8'b0;
        start[0][6]  = 8'b0;
        start[0][7]  = 8'b0;
        start[0][8]  = 8'b0;
        start[0][9]  = 8'b0;
        start[0][10] = 8'b0;
        start[0][11] = 8'b0;

        start[0][12] = 1;
        start[0][13] = 8'b0;
        start[0][14] = 8'b0;
        start[0][15] = 8'b0;
        start[0][16] = 8'b0;
        start[0][17] = 8'b0;
        start[0][18] = 8'b0;
        start[0][19] = 8'b0;
        start[0][20] = 2;
        start[0][21] = 1;
        start[0][22] = 8'b0;
        start[0][23] = 8'b0;

        start[0][24] = 4;
        start[0][25] = 5;
        start[0][26] = 6;
        start[0][27] = 16;
        start[0][28] = 19;
        start[0][29] = 23;
        start[0][30] = 27;
        start[0][31] = 30;
        start[0][32] = 34;
        start[0][33] = 4;
        start[0][34] = 5;
        start[0][35] = 6;

        start[0][36] = 7;
        start[0][37] = 10;
        start[0][38] = 13;
        start[0][39] = 17;
        start[0][40] = 20;
        start[0][41] = 24;
        start[0][42] = 28;
        start[0][43] = 32;
        start[0][44] = 35;
        start[0][45] = 7;
        start[0][46] = 10;
        start[0][47] = 13;

        start[0][48] = 8;
        start[0][49] = 11;
        start[0][50] = 14;
        start[0][51] = 17;
        start[0][52] = 21;
        start[0][53] = 25;
        start[0][54] = 28;
        start[0][55] = 33;
        start[0][56] = 35;
        start[0][57] = 8;
        start[0][58] = 11;
        start[0][59] = 14;

        start[0][60] = 9;
        start[0][61] = 12;
        start[0][62] = 15;
        start[0][63] = 18;
        start[0][64] = 22;
        start[0][65] = 26;
        start[0][66] = 29;
        start[0][67] = 8'b0;
        start[0][68] = 35;
        start[0][69] = 9;
        start[0][70] = 12;
        start[0][71] = 15;

        start[0][72] = 8'b0;
        start[0][73] = 8'b0;
        start[0][74] = 8'b0;
        start[0][75] = 8'b0;
        start[0][76] = 8'b0;
        start[0][77] = 8'b0;
        start[0][78] = 8'b0;
        start[0][79] = 8'b0;
        start[0][80] = 36;
        start[0][81] = 8'b0;
        start[0][82] = 8'b0;
        start[0][83] = 8'b0;

        start[0][84] = 8'b0;
        start[0][85] = 8'b0;
        start[0][86] = 8'b0;
        start[0][87] = 8'b0;
        start[0][88] = 8'b0;
        start[0][89] = 8'b0;
        start[0][90] = 8'b0;
        start[0][91] = 8'b0;
        start[0][92] = 8'b0;
        start[0][93] = 8'b0;
        start[0][94] = 8'b0;
        start[0][95] = 8'b0;

        start[0][96]  = "p";
        start[0][97]  = "r";
        start[0][98]  = "e";
        start[0][99]  = "s";
        start[0][100] = "s";
        start[0][101] = 8'b0;
        start[0][102] = "b";
        start[0][103] = "u";
        start[0][104] = "t";
        start[0][105] = "t";
        start[0][106] = "o";
        start[0][107] = "n";

        start[0][108] = 8'b0;
        start[0][109] = 8'b0;
        start[0][110] = "t";
        start[0][111] = "o";
        start[0][112] = 8'b0;
        start[0][113] = "s";
        start[0][114] = "t";
        start[0][115] = "a";
        start[0][116] = "r";
        start[0][117] = "t";
        start[0][118] = 8'b0;
        start[0][119] = 8'b0;

        // "lives left" on every phase screen (the space is already blank)
        for (int s = 1; s <= 5; s++) begin 
            start[3'(s)][LIVES_BASE + 0] = "l"; 
            start[3'(s)][LIVES_BASE + 1] = "i"; 
            start[3'(s)][LIVES_BASE + 2] = "v"; 
            start[3'(s)][LIVES_BASE + 3] = "e"; 
            start[3'(s)][LIVES_BASE + 4] = "s"; 
            start[3'(s)][LIVES_BASE + 6] = "l"; 
            start[3'(s)][LIVES_BASE + 7] = "e"; 
            start[3'(s)][LIVES_BASE + 8] = "f"; 
            start[3'(s)][LIVES_BASE + 9] = "t"; 
        end 
    end

    logic pixel;
    logic [3:0] char_pixel_row, char_pixel_col;
    logic [5:0] char_x;   // 0-29 
    logic [4:0] char_y;   // 0-19 
    logic [10:0] char_index;  // 0-1199 
    logic [9:0] x_next; // using BRAM means we have to syncronize on the clock #sad so we have to prefetch the x value

    logic is_heart_area; 
    logic is_phase; 
    logic heart_on; 
    logic [3:0] lives_left; // hearts still showing 

    assign x_next = x + 10'd2; 

    assign char_pixel_col = 4'(32'(x_next) - 32'(X0)); 
    assign char_x = 6'((32'(x_next) - 32'(X0)) / 16); 

    assign char_pixel_row = 4'(32'(y) - 32'(Y0)); 
    assign char_y = 5'((32'(y) - 32'(Y0)) / 16); 
    assign char_index = 11'(32'(char_x) + 32'(char_y) * 32'(COLS)); 

    // hearts are the last row of a phase screen, so swap the text lookup for a heart (or a blank) there
    rom_interface U_rom_interface (
        .character(is_heart_area ? (heart_on ? 8'(HEART) : 8'd0) : start[screen][char_index]), 
        .row(char_pixel_row),
        .col(char_pixel_col),
        .pix(pixel),
        .clk(clk)
    );

    always_comb begin
        if (mistake_count >= NUM_HEARTS) // clamp here to prevent underflow
            lives_left = 4'd0; 
        else if (mistake_count <= 0)     
            lives_left = 4'(NUM_HEARTS); 
        else                             
            lives_left = 4'(NUM_HEARTS - mistake_count); 

        is_phase = (states_q > START && states_q < EXPLODED); 
        is_heart_area = is_phase && (32'(char_y) == PHASE_ROWS - 1) && (32'(char_x) < NUM_HEARTS); 
        heart_on = (char_x < 6'(lives_left)); 
    end

    always_comb begin
        if (32'(x) < 32'(X0) || 32'(x) >= 32'(X0) + 32'(COLS) * 16 || 32'(y) < 32'(Y0) || 32'(y) >= 32'(Y0) + 32'(ROWS) * 16) 
            rgb = 6'b0;
        else
            rgb = pixel ? 6'b111111 : 6'b000000;
    end

endmodule