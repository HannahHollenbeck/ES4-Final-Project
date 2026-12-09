module text_renderer (
    input logic [9:0] x,
    input logic [9:0] y,
    input logic clk,
    output logic [5:0] rgb
);
    // 27 characters is the maximum (at these margins) on a line
    logic [7:0] message [0:26];
    initial begin
        message[0] = "a";
        message[1] = "b";
        message[2] = "c";
        message[3] = "d";
        message[4] = "b";
        message[5] = "c";
        message[6] = "a";
        message[7] = "b";
        message[8] = "c";
        message[9] = "a";
        message[10] = "b";
        message[11] = "c";
        message[12] = "a";
        message[13] = "b";
        message[14] = "c";
        message[15] = "a";
        message[16] = "b";
        message[17] = "c";
        message[18] = "a";
        message[19] = "b";
        message[20] = "c";
        message[21] = "a";
        message[22] = "b";
        message[23] = "c";
        message[24] = "a";
        message[25] = "b";
        message[26] = "c";
    end

    logic pixel;
    logic [4:0] char_index;

    // TODO: this only indexes into one line message array 
    assign char_index = char_x;

    // nothing below needs to be changed I believe
    logic [3:0] char_pixel_row;
    logic [3:0] char_pixel_col;

    assign char_pixel_row = 4'((y - 10'd100) % 10'd16);
    assign char_pixel_col = 4'((x - 10'd100) % 10'd16);

    logic [4:0] char_x;
    logic [3:0] char_y;

    assign char_x = 5'((x - 10'd100) / 10'd16);
    assign char_y = 4'((y - 10'd100) / 10'd16);

    font_rom U_font_rom (
        .character(message[char_index]),
        .row(char_pixel_row),
        .col(char_pixel_col),
        .pix(pixel)
    );

    // offset == 100 x pixels and 100 y pixels
    // can always be changed
    // margins can also be changed
    always_comb begin
        if (x < 100 || y < 100) begin // is top or front margin
            rgb = 6'b0;
        end else if (x >= 532 || y >= 116) begin // is back or bottom margin
            rgb = 6'b0;
        end else begin
            // can add color here
            rgb = pixel ? 6'b111111 : 6'b000000;
        end
    end

endmodule
