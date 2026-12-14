module handle_notes(
    input  logic       active,    // connect to `ready`: high during the player's turn
    input  logic       clk,
    input  logic [6:0] note1, note2, note3, note4,
    input  logic [6:0] currNote,  // 0 = nothing pressed
    output logic       success         = 1'b0,
    output logic       mistake_trigger = 1'b0   // 1-clock pulse on each wrong note
);
    localparam int SUCCESS_DELAY = 6_000_000;   // 0.5 s at 12 MHz: how long the last note rings

    logic [1:0]  idx       = 2'd0;   // which note of the sequence is expected next
    logic [6:0]  prev_note = 7'd0;
    logic        pending   = 1'b0;   // last note was correct, waiting out the delay
    logic [22:0] delay_cnt = '0;

    logic [6:0] expected;
    always_comb begin
        case (idx)
            2'd0:    expected = note1;
            2'd1:    expected = note2;
            2'd2:    expected = note3;
            default: expected = note4;
        endcase
    end

    logic new_press;
    assign new_press = (currNote != 7'd0) && (currNote != prev_note);

    always_ff @(posedge clk) begin
        mistake_trigger <= 1'b0;
        prev_note       <= currNote;

        if (!active) begin
            idx       <= 2'd0;
            success   <= 1'b0;
            pending   <= 1'b0;
            delay_cnt <= '0;
        end else if (pending) begin
            // ignore all key presses while the last note rings
            if (delay_cnt == SUCCESS_DELAY - 1) begin
                success <= 1'b1;
                pending <= 1'b0;
            end else
                delay_cnt <= delay_cnt + 1'b1;
        end else if (!success && new_press) begin
            if (currNote == expected) begin
                if (idx == 2'd3) begin
                    pending   <= 1'b1;
                    delay_cnt <= '0;
                end else
                    idx <= {idx[1] ^ idx[0], ~idx[0]};
            end else begin
                mistake_trigger <= 1'b1;
                idx             <= 2'd0;
            end
        end
    end
endmodule