module word_checker(
    input logic clk,
    input logic [7:0] character,
    input logic char_ready,
    input logic reset,
    input logic clear_check,

    output logic word_correct
);

    localparam int TARGET_LEN = 5;
    localparam logic [8 * TARGET_LEN - 1:0] TARGET = "MARCO";

    logic [31:0] index = 0;
    logic mismatch = 0;
    logic char_correct;

    logic [7:0] symbol_to_compare;
    // don't try to index past end
    assign symbol_to_compare = (index < TARGET_LEN) ? TARGET[8 * (TARGET_LEN - 1 - index) +: 8] : 8'h00;

    always_ff @(posedge clk) begin
        if (reset || clear_check) begin
            index <= 0;
            mismatch <= 0;
        end else
            if (char_ready) begin
                if (index >= TARGET_LEN || character != symbol_to_compare) 
                    mismatch <= 1;
                if (index <= TARGET_LEN)
                    index <= index + 1;
            end
    end

    assign word_correct = !mismatch && (index == TARGET_LEN);
endmodule