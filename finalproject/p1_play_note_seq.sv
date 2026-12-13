module play_note_seq(
    input  logic       clk,
    input  logic       start,          // level: high while phase is active
    input  logic [6:0] note1, note2, note3, note4,
    output logic       ready = 1'b0,   // stays high once playback is done
    output logic [6:0] notetoplay
);

    typedef enum logic [1:0] {IDLE, GAP, PLAY, DONE} state_t;
    state_t state = IDLE;

    logic [1:0]  idx   = '0;
    logic [23:0] count = '0;           // 12 MHz: bit 22 -> ~0.35 s per step
    logic [6:0]  n1 = '0, n2 = '0, n3 = '0, n4 = '0;

    always_ff @(posedge clk) begin
        if (!start) begin
            // phase inactive: reset everything so it can run again
            state <= IDLE;
            ready <= 1'b0;
            idx   <= '0;
            count <= '0;
        end else begin
            case (state)
                IDLE: begin
                    // first cycle after start goes high: capture the notes
                    {n1, n2, n3, n4} <= {note1, note2, note3, note4};
                    idx   <= '0;
                    count <= '0;
                    state <= GAP;
                end

                GAP: begin                      // silent gap before each note
                    if (count[22]) begin
                        count <= '0;
                        state <= PLAY;
                    end else count <= count + 1'b1;
                end

                PLAY: begin                     // note is audible
                    if (count[22]) begin
                        count <= '0;
                        if (idx == 2'd3) begin
                            state <= DONE;
                            ready <= 1'b1;
                        end else begin
                            idx   <= idx + 1'b1;
                            state <= GAP;
                        end
                    end else count <= count + 1'b1;
                end

                DONE: ;                         // hold until start drops
            endcase
        end
    end

    always_comb begin
        notetoplay = 7'd0;                      // default: silent (no latch)
        if (state == PLAY) begin
            case (idx)
                2'd0: notetoplay = n1;
                2'd1: notetoplay = n2;
                2'd2: notetoplay = n3;
                2'd3: notetoplay = n4;
            endcase
        end
    end

endmodule