module digit_to_letter(
    input  logic [3:0] digit, 
    output logic [7:0] letter
); 

    always_comb begin 
        case(digit)
            4'd1: letter = 8'd49;
            4'd2: letter = 8'd50;
            4'd3: letter = 8'd51;
            4'd4: letter = 8'd52;
            4'd5: letter = 8'd53;
            4'd6: letter = 8'd54;
            4'd7: letter = 8'd55;
            4'd8: letter = 8'd56;
            // 4'd9: letter = "i"; 
            default: letter = 8'd57;

        endcase
    end 

endmodule