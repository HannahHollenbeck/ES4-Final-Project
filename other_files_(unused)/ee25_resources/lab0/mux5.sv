`timescale 1ns/1ps

module MUX5 (  // Two-to-one mux with 5-bit inputs and output
    input  logic [4:0] in0,    // sel == 0
    input  logic [4:0] in1,    // sel == 1
    input  logic       sel,    // selects in0 or in1
    output logic [4:0] out 
);

    assign out = (sel == 0) ? in0 : in1;

endmodule

