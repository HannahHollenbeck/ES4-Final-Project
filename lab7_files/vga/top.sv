/* 
module: top
inputs:
1. clk -> used to make custom clock of ~25 MHz
outputs:
1. rgb -> [5:4] red, [3:2] green, [1:0] blue to output for VGA display
2. hsync/vsync -> output for VGA display
*/
module top (
    input logic clk, 
    output logic [5:0] rgb,
    output logic hsync,
    output logic vsync
    );


    logic pixel_clk;
    logic [9:0] column, row;

    mypll pll(.clock_in(clk),.clock_out(pixel_clk),.locked()); // makes clock of 25 something MHz for VGA
    vga my_vga(.clk(pixel_clk), .hsync(hsync), .vsync(vsync), .column(column), .row(row)); // uses ~25MHz clock to determine which pixel we're at and hsync/vsync signals
    pattern_gen pgen(.column(column), .row(row), .hsync(hsync), .vsync(vsync), .rgb(rgb)); // takes in hsync/vsync to determine whether we're displaying given pixel
endmodule