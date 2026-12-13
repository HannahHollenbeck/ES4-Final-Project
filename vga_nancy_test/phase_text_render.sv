module phase_text_render (
    input logic [9:0] x,
    input logic [9:0] y,
    input logic clk,
    output logic [5:0] rgb
);

    localparam X0 = 80;    // column F  (5 * 16)
    localparam Y0 = 64;    // row 6     (same row numbering as the other file: 160 -> row 12)
    localparam COLS = 12;
    localparam ROWS = 1;
    localparam IDX_W = $clog2(COLS*ROWS);   // 4 bits for 12 entries

    logic [7:0] start [0:COLS*ROWS-1];
    initial begin
        start[0]  = "p";
        start[1]  = "h";
        start[2]  = "a";
        start[3]  = "s";
        start[4]  = "e";
        start[5]  = 8'b0;
        start[6]  = "x";
        start[7]  = 8'b0;
        start[8]  = 8'b0;
        start[9]  = 8'b0;
        start[10] = 8'b0;
        start[11] = 8'b0;
    end

    logic pixel;
    logic [3:0] char_pixel_row, char_pixel_col;
    logic [3:0] char_x;
    logic [3:0] char_y;
    logic [IDX_W-1:0] char_index;
    logic [9:0] x_next;

    assign x_next = x + 10'd2;

    assign char_pixel_col = 4'(32'(x_next) - X0);
    assign char_x = 4'((32'(x_next) - X0) / 16);

    assign char_pixel_row = 4'(32'(y) - Y0);
    assign char_y = 4'((32'(y) - Y0) / 16);
    assign char_index = IDX_W'(32'(char_x) + 32'(char_y) * COLS);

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