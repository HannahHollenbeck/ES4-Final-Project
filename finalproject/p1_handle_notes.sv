module handle_notes(
    input  logic       active,    // connect to `ready`: high during the player's turn
    input  logic       clk,
    input  logic [6:0] note1, note2, note3, note4,
    input  logic [6:0] currNote,  // 0 = nothing pressed
    output logic       success         = 1'b0,
    output logic       mistake_trigger = 1'b0   // 1-clock pulse on each wrong note
);
    logic [1:0] idx       = 2'd0;   // which note of the sequence is expected next
    logic [6:0] prev_note = 7'd0;

    logic [6:0] expected;
    always_comb begin
        case (idx)
            2'd0:    expected = note1;
            2'd1:    expected = note2;
            2'd2:    expected = note3;
            default: expected = note4;
        endcase
    end

    // a new key press: something is held, and it's different from last clock
    logic new_press;
    assign new_press = (currNote != 7'd0) && (currNote != prev_note);
    logic success_trigger;

    always_ff @(posedge clk) begin
        mistake_trigger <= 1'b0;      // default: pulse lasts one clock
        prev_note       <= currNote;

        if (!active) begin
            idx     <= 2'd0;
            success <= 1'b0;
        end else if (!success && new_press) begin
            if (currNote == expected) begin
                if (idx == 2'd3) success_trigger <= 1'b1;
                else             idx     <= {idx[1] ^ idx[0], ~idx[0]};   // +1 without an adder
            end else begin
                mistake_trigger <= 1'b1;
                idx             <= 2'd0;   // wrong note: start over
            end
        end
    end

    logic [20:0] curr;
    always_ff @(posedge clk) begin
        if (success_trigger) curr <= curr + 1;
        else curr <= '0;
        if (curr[20]) success <= 1;
    end
endmodule