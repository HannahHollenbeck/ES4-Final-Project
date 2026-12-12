module MUX7 (
    input  logic [6:0] in0, 
    input  logic [6:0] in1, 
    input  logic       sel, 
    output logic [6:0] out
);

    assign out = sel ? in1 : in0; 

endmodule