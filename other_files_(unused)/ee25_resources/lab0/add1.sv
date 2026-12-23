`timescale 1ns/1ps

module ADD1 (
    // Adds two unsigned 1-bit inputs and a 1-bit carry-in
    // out = in0 + in1 + carry_in
    input  logic carry_in,
    input  logic in0,
    input  logic in1,
    output logic out,
    output logic carry_out
);

    assign out = (in0 ^ in1) ^ carry_in; 
    assign carry_out = (in0 & in1) | (in1 & carry_in) | (carry_in & in0); 

endmodule

