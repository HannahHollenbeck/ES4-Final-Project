`timescale 1ns/1ps

module mux5_tb;
    logic [4:0] in0 = 0;
    logic [4:0] in1 = 0;
    logic       sel; 
    logic [4:0] out;
    integer failures = 0; 

    MUX5 uut (.in0(in0), .in1(in1), .sel(sel), .out(out));

    task automatic check(
        input logic [4:0] next_in0, 
        input logic [4:0] next_in1,
        input logic       next_sel,
        input logic [4:0] expected_out
    );
        begin 
            in0 = next_in0; 
            in1 = next_in1; 
            sel = next_sel;
            #10; 
            if (out !== expected_out) begin 
                $error("%b MUX %b, sel %b: expected %b, got %b", 
                    in0, in1, sel, expected_out, out);
                    failures++; 
            end
        end
    endtask

    initial begin 
        $dumpfile("mux5.vcd");
        $dumpvars(0, mux5_tb);

        // in0, in1, sel, out
        check(5'b0, 5'b1, 0, 5'b0); // when sel == 0
        check(5'b0, 5'b1, 1, 5'b1); // when sel == 1

        check(5'b10, 5'b11, 0, 5'b10); // when sel == 0
        check(5'b10, 5'b11, 1, 5'b11); // when sel == 1

        check(5'b110, 5'b101, 0, 5'b110); // when sel == 0
        check(5'b110, 5'b101, 1, 5'b101); // when sel == 1

        check(5'b1110, 5'b1101, 0, 5'b1110); // when sel == 0
        check(5'b1110, 5'b1101, 1, 5'b1101); // when sel == 1

        check(5'b01010, 5'b11011, 0, 5'b01010); // when sel == 0
        check(5'b01010, 5'b11011, 1, 5'b11011); // when sel == 1


        if (failures == 0) 
            $display("All MUX5 tests passed.");
        else 
            $fatal(1,"%0d test(s) failed.", failures); 
        $finish(0);
    end
endmodule