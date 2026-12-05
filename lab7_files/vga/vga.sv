/* 
module: vga
inputs:
1. clk, to update which pixel we're on
outputs:
1. hsync, vsync are booleans on whether we're on a changeable pixel
3. column, row, determines which pixel we're on
*/
module vga(input logic clk,
            output logic hsync,
            output logic vsync,
            output logic[9:0] column, row);
    always_ff @(posedge clk) begin
        if (column == 10'd799) begin
            column <= 10'd0;
            if (row == 10'd524) row <= 10'd0;
            else                row <= row + 10'd1;
        end else begin
            column <= column + 10'd1;
        end
    end
    assign hsync = ~(column >= 656 & column <= 752); 
    assign vsync = ~(row >= 490 & row <= 492);

endmodule