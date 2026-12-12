module hex_7display ( 
   input logic [3:0] hex_number,
   output logic [6:0] display
);

    // 0 = HIGH, 1 = LOW
    always_comb begin
        case(hex_number)
            4'h0:
                display = 7'b0000001;
            4'h1:
                display = 7'b1001111;
            4'h2:
                display = 7'b0010010;
            4'h3:
                display = 7'b0000110;
            4'h4:
                display = 7'b1001100;
            4'h5:
                display = 7'b0100100;
            4'h6:
                display = 7'b0100000;
            4'h7:
                display = 7'b0001111;
            4'h8:
                display = 7'b0000000;
            4'h9:
                display = 7'b0001100;
            4'hA:
                display = 7'b0001000;
            4'hB:
                display = 7'b1100000;
            4'hC:
                display = 7'b0110001;
            4'hD:
                display = 7'b1000010;
            4'hE:
                display = 7'b0110000;
            4'hF:
                display = 7'b0111000;
            default:
                display = 7'b1;
        endcase
    end
  
endmodule