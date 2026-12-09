module clock (
    output logic clk
);
    // HSOSC component -> On chip oscillator
    /* verilator lint_off PINMISSING */
    SB_HFOSC #(
        .CLKHF_DIV("0b10")
    ) osc (
        .CLKHFPU(1'b1), // Power up
        .CLKHFEN(1'b1), // Enable
        .CLKHF(clk) // Clock output
    );
    /* verilator lint_on PINMISSING */

endmodule