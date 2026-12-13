module encoder_7seg (
    input logic pinA, 
    input logic pinB, 
    output logic [6:0] seg7
);
    logic [3:0] encoder_count = 0;
    logic pinA_prev; 
    logic aVal; 
    logic bCW = 1'b0; // clockwise button

    always_comb begin 
        // knob is rotating
        if (aVal != pinA_prev) begin 
            // determine direction
            if (pinB != aVal) begin // pinA changed first -> clockwise
                encoder_count = encoder_count + 1; 
                bCW = 1'b1; 
            end else begin
                bCW = 1'b0; 
                encoder_count = encoder_count - 1; 
            end
        end

        // if (encoder_count > 4'b1001) begin
        //     encoder_count = 4'b0000; 
        // end

        digit = encoder_count;
    end 

    hex_7display hex_to_display (
        .hex_number(digit), 
        .display(display)
    );

endmodule