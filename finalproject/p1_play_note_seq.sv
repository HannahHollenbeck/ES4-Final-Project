// Plays the 4 generated notes (7 steps), the success jingle (27 steps),
// or the explosion sequence (BOOM_LEN steps, up to 27).
module play_note_seq (
    input  logic       clk,
    input  logic       start,   // level; dropping it for 1 clock reloads the sequence
    input  logic       jingle,  // 1 = play success jingle
    input  logic       boom,    // 1 = play explosion sequence (wins over jingle)
    input  logic       fast,    // 1 = fast steps (used for jingle)
    input  logic [6:0] n1, n2, n3, n4,
    output logic       ready = 1'b0,
    output logic [6:0] notetoplay
);

    // ================= FILL IN YOUR EXPLOSION SEQUENCE HERE =================
    // Number of steps (max 27). Rests are 7'd0.
    localparam int BOOM_LEN = 10;

    logic [188:0] BOOM;
    always_comb begin
        BOOM = '0;                       // any step you don't set stays a rest
        BOOM[ 0*7 +: 7] = 7'd62;         // step 0 (played first)
        BOOM[ 1*7 +: 7] = 7'd0;
        BOOM[ 2*7 +: 7] = 7'd61;
        BOOM[ 3*7 +: 7] = 7'd0;
        BOOM[ 4*7 +: 7] = 7'd60;
        BOOM[ 5*7 +: 7] = 7'd0;
        BOOM[ 6*7 +: 7] = 7'd0;
        BOOM[ 7*7 +: 7] = 7'd59;
        BOOM[ 8*7 +: 7] = 7'd59;
        BOOM[ 9*7 +: 7] = 7'd59;
        // BOOM[10*7 +: 7] = 7'd0;       // add more steps like this, up to step 26
    end
    // =========================================================================

    logic [4:0]  idx      = '0;
    logic [22:0] count    = '0;
    logic        loaded   = 1'b0;
    logic        jingle_r = 1'b0;
    logic        boom_r   = 1'b0;
    logic        fast_r   = 1'b0;

    // 12 MHz: bit 20 ~0.09 s, bit 21 ~0.17 s, bit 22 ~0.35 s per step
    logic tick, last;
    assign tick = (fast_r & count[20])
                | (~fast_r &  jingle_r & count[21])
                | (~fast_r & ~jingle_r & count[22]);
    assign last = (boom_r   & (idx == 5'(BOOM_LEN - 1)))
                | (jingle_r & (idx == 5'd26))
                | (~boom_r & ~jingle_r & (idx == 5'd6));

    always_ff @(posedge clk) begin
        if (!start) begin
            loaded <= 1'b0;
            ready  <= 1'b0;
            count  <= '0;
            idx    <= '0;
        end else if (!loaded) begin
            boom_r   <= boom;
            jingle_r <= jingle & ~boom;   // explosion wins if both are high
            fast_r   <= fast;
            count    <= '0;
            idx      <= '0;
            loaded   <= 1'b1;
        end else if (!ready) begin
            if (tick) begin
                count <= '0;
                if (last) ready <= 1'b1;
                else      idx   <= idx + 5'd1;
            end else count <= count + 1'b1;
        end
    end

    // Success jingle table, step 0 (played first) in the lowest 7 bits, 0 = rest.
    // Play order: 72 0 72 0 72 0 72 72 72 0 0 68 68 0 0 70 70 0 0 72 0 0 71 0 72 72 72
    localparam logic [202:0] JINGLE = {
        7'd72, 7'd72, 7'd72, 7'd0, 7'd71, 7'd0, 7'd0, 7'd72, 7'd0, 7'd0, 7'd70,
        7'd70, 7'd70, 7'd0, 7'd0, 7'd68, 7'd68, 7'd68, 7'd0, 7'd0, 7'd72, 7'd72,
        7'd72, 7'd0, 7'd72, 7'd0, 7'd72, 7'd0, 7'd72
    };

    logic [6:0] rj, rb, rn;
    always_comb begin
        rj = 7'd0;
        rb = 7'd0;
        for (int j = 0; j < 29; j++) begin
            rj = rj | ({7{idx == j}} & JINGLE[j*7 +: 7]);
            rb = rb | ({7{idx == j}} & BOOM[j*7 +: 7]);
        end

        // generated notes: note1 0 note2 0 note3 0 note4
        rn = ({7{idx == 5'd0}} & n1) | ({7{idx == 5'd2}} & n2)
           | ({7{idx == 5'd4}} & n3) | ({7{idx == 5'd6}} & n4);
    end

    assign notetoplay = {7{loaded & ~ready}} &
                        (({7{boom_r}} & rb) | ({7{jingle_r}} & rj) |
                         ({7{~boom_r & ~jingle_r}} & rn));

endmodule