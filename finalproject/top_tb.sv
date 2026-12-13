`timescale 1ns/1ps

// testbench for top.sv
module top_tb; 
    // logic variables 
    integer failures = 0; 
     
    // call top

    task automatic check (
        // check function inputs
    ); 
        begin 
            // insert checks 
        end 
    endtask 

    initial begin  
        $dumpfile("top.vcd"); 
        $dumpvars(0, top_tb);

        // add tests using 'check' function here

        if (failures == 0) 
            $display("All AND2 tests passed.");
        else 
            $fatal(1,"%0d test(s) failed.", failures); 
        $finish(0);
    end


endmodule 