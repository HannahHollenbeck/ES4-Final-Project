module lives_text_render (
    input logic [9:0] x,
    input logic [9:0] y,
    input logic clk,
    output logic [5:0] rgb
);

    localparam X0 = 80;    // column F  (5 * 16)
    localparam Y0 = 352;   // row 24 -  (24 - 2) × 16 = 22 × 16 = 352     
    localparam COLS = 30;
    localparam ROWS = 20;

    logic [7:0] start [0:COLS*ROWS-1]; //////////
    initial begin
        start[0]  = "l";
        start[1]  = "i";
        start[2]  = "v";
        start[3]  = "e";
        start[4]  = "s";
        start[5]  = 8'b0;
        start[6]  = "l";
        start[7]  = "e";
        start[8]  = "f";
        start[9]  = "t";

        start[10]  = "x";
        start[11]  = "x";
        start[12]  = "x";
        start[13]  = "x";
        start[14]  = "x";
        start[15]  = "x";
        start[16]  = "x";
        start[17]  = "x";
        start[18]  = "x";
        start[19]  = "x";
    end

    logic pixel;
    logic [3:0] char_pixel_row, char_pixel_col;
    logic [3:0] char_x;
    logic [3:0] char_y;
    logic [6:0] char_index;
    logic [9:0] x_next;

    assign x_next = x + 10'd2;

    assign char_pixel_col = 4'(32'(x_next) - X0);
    assign char_x = 4'((32'(x_next) - X0) / 16);

    assign char_pixel_row = 4'(32'(y) - Y0);
    assign char_y = 4'((32'(y) - Y0) / 16);
    assign char_index = 7'(32'(char_x) + 32'(char_y) * COLS);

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