module decode_note(
    input logic clk,
    input logic [7:0] b,
    input logic v,
    output logic[6:0] note);

logic [7:0] status = '0;
logic [6:0] data1  = '0;
logic have1  = 1'b0;

always_ff @(posedge clk) begin
    if (v) begin
        if (b[7]) begin                               // status byte
            if (b < 8'hF8) begin                      // ignore realtime (F8-FF)
                status <= (b >= 8'hF0) ? 8'h00 : b;
                have1  <= 1'b0;
            end
        end else if (status[7:4] == 4'h9 || status[7:4] == 4'h8) begin
            if (!have1) begin
                data1 <= b[6:0];                      // first data byte: note number
                have1 <= 1'b1;
            end else begin
                have1 <= 1'b0;                        // second data byte: velocity
                if (status[7:4] == 4'h9 && b != 8'd0) begin
                    note <= data1;                    // note-on
                end else if (data1 == note) begin
                    note <= 7'd0;                     // note-off of the held note
                end
            end
        end
    end
end

endmodule