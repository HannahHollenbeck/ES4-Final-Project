// Maps a 4-bit index (0..14) to a MIDI note number. Index 15 repeats the top note.
module note_lut(
    input  logic [3:0] i,
    output logic [6:0] n
);
    // entry 0 is in the lowest 7 bits
    localparam logic [111:0] TBL = {
        7'd72, 7'd72, 7'd71, 7'd69, 7'd67, 7'd65, 7'd64, 7'd62,
        7'd60, 7'd59, 7'd57, 7'd55, 7'd53, 7'd52, 7'd50, 7'd48
    };
    always_comb begin
        n = 7'd0;
        for (int j = 0; j < 16; j++)
            n = n | ({7{i == j}} & TBL[j*7 +: 7]);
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

    // On trigger, snapshot the LFSR. Then, for 4 clocks, look up the low nibble
    // and shift it into n4 while the notes move n4 -> n3 -> n2 -> n1.
    // After 4 clocks n1 holds the first pick and n4 the last (same order as before).
    logic [15:0] snap = 16'h0;
    logic [3:0]  ld   = 4'b0;        // one bit per remaining pick

    logic [6:0] pick;
    note_lut lut(.i(snap[3:0]), .n(pick));

    logic [6:0] n1 = 7'd60, n2 = 7'd60, n3 = 7'd60, n4 = 7'd60;

    always_ff @(posedge clk) begin
        if (trigger) begin
            snap <= r;
            ld   <= 4'b1111;
        end else if (ld[0]) begin
            snap <= {4'd0, snap[15:4]};
            ld   <= {1'b0, ld[3:1]};
            n4   <= pick;
            n3   <= n4;
            n2   <= n3;
            n1   <= n2;
        end
    end

    assign note1 = n1;
    assign note2 = n2;
    assign note3 = n3;
    assign note4 = n4;
endmodule