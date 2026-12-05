`timescale 1ns/1ps

module and2_tb;
    logic in0 = 0;
    logic in1 = 0;
    logic out; 
    integer failures = 0; 

    AND2 uut (.in0(in0), .in1(in1), .out(out));

    task automatic check(
        input logic next_in0, 
        input logic next_in1,
        input logic expected_out
    );
        begin 
            in0 = next_in0; 
            in1 = next_in1; 
            #10; 
            if (out != expected_out) begin 
                $error("%b AND %b: expected %b, got %b", 
                    in0, in1, expected_out, out);
                    failures++; 
            end
        end
    endtask

    initial begin 
        $dumpfile("and2.vcd");
        $dumpvars(0, and2_tb);

        // in0, in1, out
        check(0, 0, 0);
        check(0, 1, 0); 
        check(1, 0, 0); 
        check(1, 1, 1); 

        if (failures == 0) 
            $display("All AND2 tests passed.");
        else 
            $fatal(1,"%0d test(s) failed.", failures); 
        $finish(0);
    end
endmodule