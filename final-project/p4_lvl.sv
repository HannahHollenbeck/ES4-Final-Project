module p4_lvl (
    input  logic       active,
    input  logic       NESclk,
    input  logic [1:0] level,
    input  logic [7:0] pressed,
    output logic [7:0] lvl_leds,
    output logic       success
);

    localparam logic [7:0] A      = 8'b1000_0000,
                           B      = 8'b0100_0000,
                           SELECT = 8'b0010_0000,
                           START  = 8'b0001_0000,
                           UP     = 8'b0000_1000,
                           DOWN   = 8'b0000_0100,
                           LEFT   = 8'b0000_0010,
                           RIGHT  = 8'b0000_0001;

    localparam logic [16:0] LED_ON  = 17'd93750;  // 1.00 s
    localparam logic [16:0] LED_OFF = 17'd23437;

    // -- Level params --
    logic showing;
    logic [3:0]  seq_curr;
    logic [4:0]  seq_len;
    logic [16:0] ldelay;
    logic [7:0]  expected;
    logic [7:0]  pressed_prev;

    always_comb begin
        seq_len  = 4'd0;
        expected = 8'b0;

        if (level == 2'd1) begin
            seq_len = 4'd3;
            case (seq_curr)
                4'd0:    expected = UP;
                4'd1:    expected = B;
                4'd2:    expected = A;
                default: expected = 8'b0;
            endcase
        end else if (level == 2'd2) begin
            seq_len = 4'd6;
            case (seq_curr)
                4'd0:    expected = UP;
                4'd1:    expected = A;
                4'd2:    expected = A;
                4'd3:    expected = DOWN;
                4'd4:    expected = START;
                4'd5:    expected = SELECT;
                default: expected = 8'b0;
            endcase
        end else if (level == 2'd3) begin
            seq_len = 4'd11;
            case (seq_curr)
                4'd0:    expected = UP;
                4'd1:    expected = UP;
                4'd2:    expected = DOWN;
                4'd3:    expected = DOWN;
                4'd4:    expected = LEFT;
                4'd5:    expected = RIGHT;
                4'd6:    expected = LEFT;
                4'd7:    expected = RIGHT;
                4'd8:    expected = B;
                4'd9:    expected = A;
                4'd10:   expected = START;
                default: expected = 8'b0;
            endcase
        end
    end

    always_ff @(posedge NESclk or negedge active) begin
        if (!active) begin
            success <= 1'b0;
            pressed_prev <= 1'b0;
            showing <= 1'b1;
            seq_curr <= 4'd0;
            ldelay <= 17'd0;
            lvl_leds <= 8'b0;
        end else begin
            success <= 1'b0;
            pressed_prev <= pressed;
            if (showing) begin
                ldelay <= ldelay + 1;

                if (ldelay < LED_ON) lvl_leds <= expected;
                else                  lvl_leds <= 8'd0;
 
                if (ldelay == LED_ON + LED_OFF) begin
                    ldelay <= 17'd0;
                    if (seq_curr == seq_len - 4'd1) begin
                        showing  <= 1'b0;          // player's turn
                        seq_curr <= 4'd0;
                        lvl_leds <= 8'b0;
                    end else begin
                        seq_curr <= seq_curr + 4'd1;
                    end
                end
            end else begin
                if (pressed != 8'b0) begin
                    lvl_leds <= pressed;
                    if (pressed != pressed_prev) begin
                        if (pressed != expected) begin
                            showing  <= 1'b1;          // restart level
                            seq_curr <= 4'd0;
                            ldelay   <= 17'd0;
                            lvl_leds <= 8'b0;
                        end else if (seq_curr == seq_len - 4'd1) begin
                            success  <= 1'b1;  
                            showing  <= 1'b1;          // reset level settings - leave lvl
                            seq_curr <= 4'd0;
                            ldelay   <= 17'd0;
                            lvl_leds <= 8'b0;        
                        end else begin
                            seq_curr <= seq_curr + 4'd1;
                        end
                    end
                end else begin
                    lvl_leds <= 8'b0;
                end
            end
        end
    end

endmodule