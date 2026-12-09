module vga (
    input logic clk,
    input logic rst,
    output logic HSYNC,
    output logic VSYNC,
    output logic active,
    output logic [9:0] x,
    output logic [9:0] y
);
    always @(posedge clk) begin
        if (rst) begin
            x <= 10'b0;
            y <= 10'b0;
        end else if (x == 10'd799) begin
            x <= 10'b0;
            if (y == 10'd524)
                y <= 10'd0;
            else
                y <= y + 10'd1;
        end else begin
            x <= x + 10'd1;
        end
    end

    always_comb begin
        HSYNC = ~(x >= 10'd656 && x < 10'd752);
        VSYNC = ~(y >= 10'd490 && y < 10'd492);
        active =  (x < 10'd640  && y < 10'd480);
    end

endmodule