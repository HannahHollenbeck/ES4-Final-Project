module state_to_idx(
    input  logic  [31:0] state,
    input  logic        digit_sel,
    output logic [9:0] idx
); 

    logic [9:0] COLS = 10'd32; 

    always_comb begin 
        case(state)
        32'd1: 
            idx = (digit_sel == 1'b0) ? 4 * COLS + 2 : 4 * COLS + 1; 
        32'd2: 
            idx = (digit_sel == 1'b0) ? 11 * COLS + 2 : 11 * COLS + 1; 
        32'd3: 
            idx = (digit_sel == 1'b0) ? 4 * COLS + 15 + 2 : 4 * COLS + 15 + 1; 
        32'd4: 
            idx = (digit_sel == 1'b0) ? 11 * COLS + 15 + 2 : 11 * COLS + 15 + 1; 
        32'd5: 
            idx = (digit_sel == 1'b0) ? 4 * COLS + 26 + 2 : 4 * COLS + 26 + 1; 
        32'd6: 
            idx = (digit_sel == 1'b0) ? 11 * COLS + 26 + 2 : 11 * COLS + 26 + 1; 
        default: 
            idx = 10'b1111111111; 
        endcase

    end

endmodule