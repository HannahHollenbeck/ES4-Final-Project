module digit_to_letter(
    input  logic [3:0] digit, 
    output logic [7:0] letter
); 

    always_comb begin 
        case(digit)
            4'd1: letter = "a"; 
            4'd2: letter = "b"; 
            4'd3: letter = "c"; 
            4'd4: letter = "d"; 
            4'd5: letter = "e"; 
            4'd6: letter = "f"; 
            4'd7: letter = "g"; 
            4'd8: letter = "h"; 
            // 4'd9: letter = "i"; 
            default: letter = "i"; // 9

        endcase
    end 

endmodule