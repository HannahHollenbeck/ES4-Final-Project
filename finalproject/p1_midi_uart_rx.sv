module midi_uart_rx #(
    parameter int CLK_HZ = 12_000_000,
    parameter int BAUD   = 31_250
)(
    input  logic       clk,
    input  logic       rx,        // serial line, idles high
    output logic [7:0] data,      // received byte
    output logic       valid      // one-clock pulse when data is new
);
    localparam int CLKS_PER_BIT = CLK_HZ / BAUD;   // 384 at 12 MHz

    // Synchronize the async input to clk
    logic [1:0] sync = 2'b11;
    always_ff @(posedge clk) sync <= {sync[0], rx};
    logic rx_s;
    assign rx_s = sync[1];

    logic [8:0] cnt   = '0;
    logic [3:0] bitn  = '0;
    logic       busy  = 1'b0;
    logic [7:0] shreg = '0;

    always_ff @(posedge clk) begin
        valid <= 1'b0;

        if (!busy) begin
            if (!rx_s) begin                        // falling edge = start bit
                busy <= 1'b1;
                cnt  <= 9'(CLKS_PER_BIT/2 - 1);     // wait half a bit
                bitn <= 4'd0;
            end
        end else if (cnt == 9'd0) begin
            cnt <= 9'(CLKS_PER_BIT - 1);            // then one full bit each time

            if (bitn == 4'd0) begin                 // middle of start bit
                if (rx_s) busy <= 1'b0;             // glitch, not a real start
                else      bitn <= 4'd1;
            end else if (bitn <= 4'd8) begin        // 8 data bits, LSB first
                shreg <= {rx_s, shreg[7:1]};
                bitn  <= bitn + 4'd1;
            end else begin                          // stop bit
                busy <= 1'b0;
                if (rx_s) begin                     // stop bit must be high
                    data  <= shreg;
                    valid <= 1'b1;
                end
            end
        end else begin
            cnt <= cnt - 9'd1;
        end
    end
endmodule