`timescale 1ns/1ps 

module add1_tb;
    logic carry_in = 0; 
    logic in0 = 0;
    logic in1 = 0;
    logic out; 
    logic carry_out;
    integer failures = 0; 

    ADD1 uut (.carry_in(carry_in), .in0(in0), .in1(in1), .out(out), .carry_out(carry_out));

    task automatic check(
        input logic next_carry_in,
        input logic next_in0, 
        input logic next_in1,
        input logic expected_out,
        input logic expected_carry_out
    );
        begin 
            carry_in = next_carry_in;
            in0 = next_in0; 
            in1 = next_in1; 
            #10; 
            if ((out !== expected_out) || (carry_out !== expected_carry_out)) begin 
                $error("%b ADD1 %b ADD1: expected %b and %b, got %b and %b", 
                    carry_in, in0, in1, expected_out, expected_carry_out, out, carry_out);
                    failures++; 
            end
        end
    endtask

    initial begin 
        $dumpfile("add1.vcd");
        $dumpvars(0, add1_tb);

        // C_in, in0, in1, out, C_out
        check(0, 0, 0, 0, 0);
        check(0, 0, 1, 1, 0);
        check(0, 1, 0, 1, 0); 
        check(0, 1, 1, 0, 1);
        check(1, 0, 0, 1, 0);
        check(1, 0, 1, 0, 1);
        check(1, 1, 0, 0, 1); 
        check(1, 1, 1, 1, 1);
        

        if (failures == 0) 
            $display("All ADD1 tests passed.");
        else 
            $fatal(1,"%0d test(s) failed.", failures); 
        $finish(0);
    end
endmodule