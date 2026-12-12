module text_renderer (
    input logic [9:0] x,
    input logic [9:0] y,
    input logic clk,
    output logic [5:0] rgb
);

    localparam X0 = 224;   // (640 - 192) / 2
    localparam Y0 = 160;   // (480 - 160) / 2
    localparam COLS = 12;
    localparam ROWS = 10;

    logic [7:0] start [0:COLS*ROWS-1]; //////////
    initial begin
        start[0]  = "t";
        start[1]  = "h";
        start[2]  = "e";
        start[3]  = 8'b0;
        start[4]  = 8'b0;
        start[5]  = 8'b0;
        start[6]  = 8'b0;
        start[7]  = 8'b0;
        start[8]  = 8'b0;
        start[9]  = 8'b0;
        start[10] = 8'b0;
        start[11] = 8'b0;

        start[12] = 1;
        start[13] = 8'b0;
        start[14] = 8'b0;
        start[15] = 8'b0;
        start[16] = 8'b0;
        start[17] = 8'b0;
        start[18] = 8'b0;
        start[19] = 8'b0;
        start[20] = 2;
        start[21] = 1;
        start[22] = 8'b0;
        start[23] = 8'b0;

        start[24] = 4;
        start[25] = 5;
        start[26] = 6;
        start[27] = 16;
        start[28] = 19;
        start[29] = 23;
        start[30] = 27;
        start[31] = 30;
        start[32] = 34;
        start[33] = 4;
        start[34] = 5;
        start[35] = 6;

        start[36] = 7;
        start[37] = 10;
        start[38] = 13;
        start[39] = 17;
        start[40] = 20;
        start[41] = 24;
        start[42] = 28;
        start[43] = 32;
        start[44] = 35;
        start[45] = 7;
        start[46] = 10;
        start[47] = 13;

        start[48] = 8;
        start[49] = 11;
        start[50] = 14;
        start[51] = 17;
        start[52] = 21;
        start[53] = 25;
        start[54] = 28;
        start[55] = 33;
        start[56] = 35;
        start[57] = 8;
        start[58] = 11;
        start[59] = 14;

        start[60] = 9;
        start[61] = 12;
        start[62] = 15;
        start[63] = 18;
        start[64] = 22;
        start[65] = 26;
        start[66] = 29;
        start[67] = 8'b0;
        start[68] = 35;
        start[69] = 9;
        start[70] = 12;
        start[71] = 15;

        start[72] = 8'b0;
        start[73] = 8'b0;
        start[74] = 8'b0;
        start[75] = 8'b0;
        start[76] = 8'b0;
        start[77] = 8'b0;
        start[78] = 8'b0;
        start[79] = 8'b0;
        start[80] = 36;
        start[81] = 8'b0;
        start[82] = 8'b0;
        start[83] = 8'b0;

        start[84] = 8'b0;
        start[85] = 8'b0;
        start[86] = 8'b0;
        start[87] = 8'b0;
        start[88] = 8'b0;
        start[89] = 8'b0;
        start[90] = 8'b0;
        start[91] = 8'b0;
        start[92] = 8'b0;
        start[93] = 8'b0;
        start[94] = 8'b0;
        start[95] = 8'b0;

        start[96]  = "p";
        start[97]  = "r";
        start[98]  = "e";
        start[99]  = "s";
        start[100] = "s";
        start[101] = 8'b0;
        start[102] = "b";
        start[103] = "u";
        start[104] = "t";
        start[105] = "t";
        start[106] = "o";
        start[107] = "n";

        start[108] = 8'b0;
        start[109] = 8'b0;
        start[110] = "t";
        start[111] = "o";
        start[112] = 8'b0;
        start[113] = "s";
        start[114] = "t";
        start[115] = "a";
        start[116] = "r";
        start[117] = "t";
        start[118] = 8'b0;
        start[119] = 8'b0;
    end

    logic pixel;
    logic [3:0] char_pixel_row, char_pixel_col;
    logic [3:0] char_x;   // 0-11
    logic [3:0] char_y;   // 0-7
    logic [6:0] char_index;  // 0-95
    logic [9:0] x_next; //////////

    assign x_next = x + 10'd2; //////////

    assign char_pixel_col = 4'(32'(x_next) - X0); //////////
    assign char_x = 4'((32'(x_next) - X0) / 16); //////////

    assign char_pixel_row = 4'(32'(y) - Y0); //////////
    assign char_y = 4'((32'(y) - Y0) / 16); //////////
    assign char_index = 7'(32'(char_x) + 32'(char_y) * COLS); //////////

    rom_interface U_rom_interface (
        .character(start[char_index]),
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

    end

endmodule