// Turns a MIDI note number into a square wave. note 0 (or unknown) = silence.
module note_audio(
    input  logic       clk,
    input  logic [6:0] note,
    output logic       audio
);

    // top = (half-period in clocks) - 1, so the counter can just be compared with ==
    logic [15:0] top;
    logic        en;

    always_comb begin
        en = 1'b1;
        case (note)
            7'd48: top = 16'd45866;  // C1
            7'd50: top = 16'd40862;  // D1
            7'd52: top = 16'd36404;  // E1
            7'd53: top = 16'd34360;  // F1
            7'd55: top = 16'd30612;  // G1
            7'd57: top = 16'd27272;  // A1
            7'd59: top = 16'd24296;  // B1
            7'd60: top = 16'd22933;  // C2
            7'd61: top = 16'd21645;  // Db2
            7'd62: top = 16'd20430;  // D2
            7'd64: top = 16'd18201;  // E2
            7'd65: top = 16'd17180;  // F2
            7'd67: top = 16'd15305;  // G2
            7'd69: top = 16'd13635;  // A2
            7'd71: top = 16'd12148;  // B2
            7'd72: top = 16'd11466;  // C3
            default: begin top = 16'd0; en = 1'b0; end  // no sound
        endcase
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