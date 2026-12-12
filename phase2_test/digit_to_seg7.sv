module digit_to_seg7 ( 
   input logic [3:0] digit,
   output logic [6:0] seg7
);

    // 0 = HIGH, 1 = LOW
    always_comb begin
        case(digit)
            4'h0:
                seg7 = 7'b0000001;
            4'h1:
                seg7 = 7'b1001111;
            4'h2:
                seg7 = 7'b0010010;
            4'h3:
                seg7 = 7'b0000110;
            4'h4:
                seg7 = 7'b1001100;
            4'h5:
                seg7 = 7'b0100100;
            4'h6:
                seg7 = 7'b0100000;
            4'h7:
                seg7 = 7'b0001111;
            4'h8:
                seg7 = 7'b0000000;
            4'h9:
                seg7 = 7'b0001100;
            4'hA:
                seg7 = 7'b0001000;
            4'hB:
                seg7 = 7'b1100000;
            4'hC:
                seg7 = 7'b0110001;
            4'hD:
                seg7 = 7'b1000010;
            4'hE:
                seg7 = 7'b0110000;
            4'hF:
                seg7 = 7'b0111000;
            default:
                seg7 = 7'b1;
        endcase
    end
  
endmodule