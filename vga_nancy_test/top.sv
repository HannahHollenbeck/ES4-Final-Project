module top (
    // input  logic [5:0] in,
    input logic button,
    output logic HSYNC,
    output logic VSYNC,
    output logic [5:0] rgb
);
    logic clk_12;
    logic locked;
    logic clk;
    logic active;
    logic [9:0] x;
    logic [9:0] y;

    clock U_clock(
        .clk(clk_12)
    );

    mypll U_mypll(
        .clock_in(clk_12), 
        .clock_out(clk), 
        .locked(locked)
    );

    vga U_vga(
        .clk(clk), 
        .rst(button), 
        .HSYNC(HSYNC), 
        .VSYNC(VSYNC), 
        .active(active), 
        .x(x), 
        .y(y)
    );

    // pattern generation equivalent
    // all vga design generators should have this interface 
    // text_renderer U_text_renderer(
    //     .x(x), 
    //     .y(y), 
    //     .clk(clk),
    //     .rgb(rgb)
    // );

    phase_text_render U_phase_text_render (
        .x(x), 
        .y(y), 
        .clk(clk), 
        .rgb(rgb)
    );

endmodule