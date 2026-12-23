module morse_ROM (
  input logic clk,
  input logic [6:0] addr,
  output logic data
);

    logic [5:0] data_comb;

    always_ff @(posedge clk) begin
        data <= data_comb;
    end


    always_comb begin
        case (addr)
            // P .--.
            7'd0: data_comb = 1'b1;

            7'd1: data_comb = 1'b0;

            7'd2: data_comb = 1'b1;
            7'd3: data_comb = 1'b1;
            7'd4: data_comb = 1'b1;
            
            7'd5: data_comb = 1'b0;

            7'd6: data_comb = 1'b1;
            7'd7: data_comb = 1'b1;
            7'd8: data_comb = 1'b1;

            7'd9: data_comb = 1'b0;

            7'd10: data_comb = 1'b1;

            // char space
            7'd11: data_comb = 1'b0;
            7'd12: data_comb = 1'b0;
            7'd13: data_comb = 1'b0;

            // R  .-.
            7'd14: data_comb = 1'b1;

            7'd15: data_comb = 1'b0;

            7'd16: data_comb = 1'b1;
            7'd17: data_comb = 1'b1;
            7'd18: data_comb = 1'b1;

            7'd19: data_comb = 1'b0;

            7'd20: data_comb = 1'b1;

            // char space
            7'd21: data_comb = 1'b0;
            7'd22: data_comb = 1'b0;
            7'd23: data_comb = 1'b0;

            // O  ---

            7'd24: data_comb = 1'b1;
            7'd25: data_comb = 1'b1;
            7'd26: data_comb = 1'b1;

            7'd27: data_comb = 1'b0;

            7'd28: data_comb = 1'b1;
            7'd29: data_comb = 1'b1;
            7'd30: data_comb = 1'b1;

            7'd31: data_comb = 1'b0;

            7'd32: data_comb = 1'b1;
            7'd33: data_comb = 1'b1;
            7'd34: data_comb = 1'b1;

            // char space
            7'd35: data_comb = 1'b0;
            7'd36: data_comb = 1'b0;
            7'd37: data_comb = 1'b0;

            // F  ..-.
            7'd38: data_comb = 1'b1;

            7'd39: data_comb = 1'b0;

            7'd40: data_comb = 1'b1;

            7'd41: data_comb = 1'b0;

            7'd42: data_comb = 1'b1;
            7'd43: data_comb = 1'b1;
            7'd44: data_comb = 1'b1;

            7'd45: data_comb = 1'b0;

            7'd46: data_comb = 1'b1;

            // char space
            7'd47: data_comb = 1'b0;
            7'd48: data_comb = 1'b0;
            7'd49: data_comb = 1'b0;

            // ?  ..--..
            7'd50: data_comb = 1'b1;

            7'd51: data_comb = 1'b0;

            7'd52: data_comb = 1'b1;

            7'd53: data_comb = 1'b0;

            7'd54: data_comb = 1'b1;
            7'd55: data_comb = 1'b1;
            7'd56: data_comb = 1'b1;

            7'd57: data_comb = 1'b0;

            7'd58: data_comb = 1'b1;
            7'd59: data_comb = 1'b1;
            7'd60: data_comb = 1'b1;

            7'd61: data_comb = 1'b0;

            7'd62: data_comb = 1'b1;

            7'd63: data_comb = 1'b0;

            7'd64: data_comb = 1'b1;

            default: data_comb = 1'b0;
        endcase
    end

endmodule