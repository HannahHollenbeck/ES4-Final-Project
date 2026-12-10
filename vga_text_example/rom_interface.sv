module rom_interface (
    input logic [7:0] character,
    input logic [3:0] row, // 16 values 
    input logic [3:0] col,
    input logic       clk,
    output logic      pix 
);
    logic [255:0] char_bitmap;
    logic [7:0] pix_index;

    always_comb begin
        pix_index = 8'(row * 16) + 8'(col);
    end

    font_romv2 U_font_romv2(
        .clk(clk),
        .addr(character),
        .data_out(char_bitmap)
    );

    // always_ff @(posedge clk) begin
    //     pix <= char_bitmap[pix_index];
    // end

    logic [7:0] pix_index_q; //////////

    always_ff @(posedge clk) begin
        pix_index_q <= pix_index; //////////
        pix <= char_bitmap[pix_index_q]; //////////
    end

endmodule