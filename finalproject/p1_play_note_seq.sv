module play_note_seq #(
    parameter int MAX_STEPS = 12,             // widen if you need more
    parameter int STEP_BIT  = 22              // 12 MHz: bit 22 -> ~0.35 s per step
)(
    input  logic                     clk,
    input  logic                     start,   // level: high while phase is active
    input  logic [MAX_STEPS*7-1:0]   seq,     // step 0 (played first) in [6:0]; 0 = rest
    input  logic [4:0]               len,     // how many steps to play (1..MAX_STEPS)
    output logic                     ready = 1'b0,
    output logic [6:0]               notetoplay
);

    logic [MAX_STEPS*7-1:0] sr = '0;
    logic [4:0]             left = '0;
    logic [23:0]            count = '0;
    logic                   loaded = 1'b0;

    always_ff @(posedge clk) begin
        if (!start) begin
            loaded <= 1'b0;
            ready  <= 1'b0;
            count  <= '0;
        end else if (!loaded) begin
            sr     <= seq;
            left   <= len;
            count  <= '0;
            loaded <= 1'b1;
        end else if (!ready) begin
            if (count[STEP_BIT]) begin
                count <= '0;
                sr    <= {7'd0, sr[MAX_STEPS*7-1:7]};
                left  <= left - 1'b1;
                if (left <= 5'd1) ready <= 1'b1;
            end else count <= count + 1'b1;
        end
    end

    assign notetoplay = (loaded && !ready) ? sr[6:0] : 7'd0;

endmodule