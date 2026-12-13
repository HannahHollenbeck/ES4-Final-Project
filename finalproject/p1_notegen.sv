// Maps a 4-bit index (0..14) to a MIDI note number. Index 15 repeats the top note
// instead of C, so no note is picked twice as often as the others.
module note_lut(
    input  logic [3:0] i,
    output logic [6:0] n
);
    always_comb begin
        case (i)
            4'd0:    n = 7'd48;   // C1
            4'd1:    n = 7'd50;   // D1
            4'd2:    n = 7'd52;   // E1
            4'd3:    n = 7'd53;   // F1
            4'd4:    n = 7'd55;   // G1
            4'd5:    n = 7'd57;   // A1
            4'd6:    n = 7'd59;   // B1
            4'd7:    n = 7'd60;   // C2
            4'd8:    n = 7'd62;   // D2
            4'd9:    n = 7'd64;   // E2
            4'd10:   n = 7'd65;   // F2
            4'd11:   n = 7'd67;   // G2
            4'd12:   n = 7'd69;   // A2
            4'd13:   n = 7'd71;   // B2
            default: n = 7'd72;   // C3 (index 14 and 15)
        endcase
    end
endmodule

module notegen(
    input  logic       clk,
    input  logic       new_note,     // rising edge picks 4 new notes
    output logic [6:0] note1,
    output logic [6:0] note2,
    output logic [6:0] note3,
    output logic [6:0] note4
);
    // 16-bit LFSR, free-running (must never be all zeros)
    logic [15:0] r = 16'hACE1;
    always_ff @(posedge clk)
        r <= {r[14:0], r[15] ^ r[14] ^ r[12] ^ r[3]};

    // rising-edge detect on new_note
    logic new_prev = 1'b0;
    always_ff @(posedge clk) new_prev <= new_note;
    logic trigger;
    assign trigger = new_note & ~new_prev;

    // On trigger, snapshot the LFSR, then fill the four notes one per clock
    // through ONE shared note_lut (instead of four parallel copies).
    // The notes are all valid 4 clocks after the trigger.
    logic [15:0] snap = 16'h0;
    logic [1:0]  k = 2'd0;
    logic        loading = 1'b0;

    logic [3:0] nib;
    always_comb begin
        case (k)
            2'd0:    nib = snap[3:0];
            2'd1:    nib = snap[7:4];
            2'd2:    nib = snap[11:8];
            default: nib = snap[15:12];
        endcase
    end

    logic [6:0] pick;
    note_lut lut(.i(nib), .n(pick));

    logic [6:0] n1 = 7'd60, n2 = 7'd60, n3 = 7'd60, n4 = 7'd60;

    always_ff @(posedge clk) begin
        if (trigger) begin
            snap    <= r;
            k       <= 2'd0;
            loading <= 1'b1;
        end else if (loading) begin
            case (k)
                2'd0: n1 <= pick;
                2'd1: n2 <= pick;
                2'd2: n3 <= pick;
                2'd3: begin
                    n4      <= pick;
                    loading <= 1'b0;
                end
            endcase
            k <= {k[1] ^ k[0], ~k[0]};   // +1 without an adder
        end
    end

    assign note1 = n1;
    assign note2 = n2;
    assign note3 = n3;
    assign note4 = n4;
endmodule