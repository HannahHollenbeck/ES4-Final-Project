/* 
module: pattern_gen
inputs:
1. column, row give current pixel to change the color of
2. hsync, vsync are booleans that determine whether we are on a changeable pixel
outputs:
1. rgb is the color we're giving the pixel
*/
module pattern_gen(input logic[9:0] column, row,
                    input logic hsync, vsync,
                    output logic[5:0]rgb);
    always_comb begin
        if (!hsync || !vsync) rgb = '0; // make the left half of the screen white
        else if (column < 320) rgb = 6'b111111; // red green blue
        else rgb = 6'd0;
    end
endmodule