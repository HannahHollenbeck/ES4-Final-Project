module font_romv2 (
    input  logic        clk,
    input  logic [7:0]  addr,
    output logic [255:0] data_out
);
    // data_width = 256 bits (16 x 16 bitmap)
    // address_width = 8 bits (following ascii style)

    // force to BRAM bc our fonts were in LUTs earlier
    (* ram_style = "block" *) logic [255:0] mem [0:255];

    // pre-load the ROM from a hex file
    initial begin
        $readmemh("../final-project/rom_data.hex", mem);
    end

    // synchronous read so compiler uses BRAM
    always_ff @(posedge clk) begin
        data_out <= mem[addr];
    end

endmodule
