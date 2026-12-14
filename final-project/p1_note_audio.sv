// Turns a MIDI note number into a square wave. note 0 (or unknown) = silence.
module note_audio(
    input  logic       clk,
    input  logic [6:0] note,
    output logic       audio
);

    // top = (half-period in clocks) - 1. Entry 0 is in the lowest bits.
    // notes: 48 50 52 53 55 57 59 60 61 62 64 65 67 68 69 70 71 72
    localparam logic [125:0] NOTE_TBL = {
        7'd72, 7'd71, 7'd70, 7'd69, 7'd68, 7'd67, 7'd65, 7'd64, 7'd62,
        7'd61, 7'd60, 7'd59, 7'd57, 7'd55, 7'd53, 7'd52, 7'd50, 7'd48
    };
    localparam logic [287:0] TOP_TBL = {
        16'd11466, 16'd12148, 16'd12870, 16'd13635, 16'd14446, 16'd15305,
        16'd17180, 16'd18201, 16'd20430, 16'd21645, 16'd22933, 16'd24296,
        16'd27272, 16'd30612, 16'd34360, 16'd36404, 16'd40862, 16'd45866
    };

    logic [15:0] top;
    logic        en;

    always_comb begin
        top = 16'd0;
        en  = 1'b0;
        for (int j = 0; j < 18; j++) begin
            top = top | ({16{note == NOTE_TBL[j*7 +: 7]}} & TOP_TBL[j*16 +: 16]);
            en  = en  | (note == NOTE_TBL[j*7 +: 7]);
        end
    end

    logic [15:0] cnt  = '0;
    logic        wave = 1'b0;

    always_ff @(posedge clk) begin
        if (!en) begin
            cnt  <= '0;
            wave <= 1'b0;
        end else if (cnt == top) begin
            cnt  <= '0;
            wave <= ~wave;
        end else begin
            cnt <= cnt + 16'd1;
        end
    end

    assign audio = wave;
endmodule