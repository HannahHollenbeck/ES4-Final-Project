module encoder_to_seg7 (
    input  logic       clk,
    input  logic       enable,
    input  logic       pinA,
    input  logic       pinB,
    output logic [3:0] digit, 
    output logic [6:0] seg7
);
    logic [4:0] digit_ext = 4'd0;   // extended digit

    // 2-FF synchronizers for the asynchronous encoder pins
    logic [1:0] a_sync, b_sync;
    logic       a_prev;

    always_ff @(posedge clk) begin
        a_sync <= {a_sync[0], pinA};
        b_sync <= {b_sync[0], pinB};
        a_prev <= a_sync[1];
    end

    wire a_now = a_sync[1];
    wire b_now = b_sync[1];

    always_ff @(posedge clk) begin
        if (a_now != a_prev) begin              // edge on A
            if (b_now != a_now) begin           // A changed first -> clockwise
                digit_ext <= ((digit_ext + 4'd1) == {4'd10, 1'b0}) ? 
                         {4'd0, 1'b0} : digit_ext + 4'd1;
            end else begin                      // counter-clockwise
                digit_ext <= ((digit_ext - 4'd1) == 5'b11111)      ? 
                         {4'd9, 1'b0} : digit_ext - 4'd1;
                
            end
        end

        // if (!enable) begin 
        //     if (digit == 4'd7) begin 
        //         {ledR, ledY} <= 2'b10;
        //     end else begin 
        //         {ledR, ledY} <= 2'b01; 
        //     end
        // end else begin 
        //     {ledR, ledY} <= 2'b00; 
        // end
    end

    always_comb begin 
        digit = digit_ext[4:1];
    end

    digit_to_seg7 hex_to_display (
        .digit(digit),
        .seg7(seg7)
    );

endmodule