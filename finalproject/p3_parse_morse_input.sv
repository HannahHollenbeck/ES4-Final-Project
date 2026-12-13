module parse_morse_input(
    input logic clk,
    input logic button,
    input logic reset,

    output logic [9:0] morse_letter_out,
    output logic letter_done,
    output logic word_done
);

    localparam int CYCLES_PER_UNIT = 1_200_000; // unit = 0.1 seconds
    localparam int DASH_UNITS = 3; // 0.3 seconds
    localparam int END_LETTER_UNITS = 5; // 0.5 second
    localparam int END_WORD_UNITS = 20; // 2 seconds

    logic [31:0] fast_counter = 0;
    logic slow_clk;

    // clock divider
    always_ff @(posedge clk) begin
        if (reset) fast_counter <= 0;
        else fast_counter <= fast_counter == CYCLES_PER_UNIT - 1 ? 0 : fast_counter + 1;
    end
    
    assign slow_clk = (fast_counter == CYCLES_PER_UNIT - 1);

    // debouncing / synchronizing
    logic button_metastable = 0, button_sync = 0, button_use = 0;
    logic [16:0] debounce_count = 0;

    logic button_prev = 0;

    always_ff @(posedge clk) begin
        if (reset) begin
            button_metastable <= 0;
            button_sync <= 0;
            button_use <= 0;
            button_prev <= 0;
            debounce_count <= 0;
        end else begin
            button_metastable <= button;
            button_sync <= button_metastable;
            button_prev <= button_use;

            if (button_sync != button_use) begin
                if (debounce_count == 17'b1_1111_1111_1111_1111) begin
                    button_use <= button_sync;
                    debounce_count <= 0;
                end else debounce_count <= debounce_count + 1;
            end else debounce_count <= 0;
        end
    end

    // input logic
    logic [31:0] last_input_counter = 0; // time since last input
    logic [9:0] morse_data = 0;
    logic [2:0] index = 0; // index of morse symbol within character
    logic letter_sent = 0; // check if at least one letter has been sent before ending word

    logic released;
    logic letter_end;
    logic word_end;
    logic button_change;
    logic overflow = 0;

    assign released = !button_use && button_prev;
    assign button_change = button_use != button_prev;
    assign letter_end = slow_clk && !button_use && (last_input_counter == END_LETTER_UNITS - 1) && index != 0;
    assign word_end = slow_clk && !button_use && (last_input_counter == END_WORD_UNITS - 1) && letter_sent;

    always_ff @(posedge clk) begin
        letter_done <= 0;
        word_done <= 0;
        if (reset) begin
            last_input_counter <= 0;
            morse_data <= 0;
            morse_letter_out <= 0;
            index <= 0;
            letter_sent <= 0;
            overflow <= 0;
        end
        else begin
            // button state changes
            if (button_change) last_input_counter <= 0;
            else if (slow_clk && last_input_counter != '1) 
                last_input_counter <= last_input_counter + 1;
            
            // button just released
            if (released) begin
                if (index < 5) begin
                    // dot -> 01, dash -> 10
                    // if button has been held done long enough for a dash, use dash. otherwise dot
                    logic [1:0] sym;
                    sym = (last_input_counter >= DASH_UNITS) ? 2'b10 : 2'b01;
                    // inside `if (index < 5)`:
                    case (index)
                        3'd0: morse_data[9:8] <= sym;
                        3'd1: morse_data[7:6] <= sym;
                        3'd2: morse_data[5:4] <= sym;
                        3'd3: morse_data[3:2] <= sym;
                        3'd4: morse_data[1:0] <= sym;
                        default: ;
                    endcase
                    index <= index + 1;
                end else begin
                    // if character has more than 5 dots/dashes, overflow
                    overflow <= 1;
                end
            end

            // user finishes inputting a letter
            if (letter_end) begin
                morse_letter_out <= overflow ? 0 : morse_data;
                letter_done <= 1;
                morse_data <= 0;
                index <= 0;
                letter_sent <= 1;
                overflow <= 0;
            end

            // user finishes inputting a word
            if (word_end) begin 
                word_done <= 1;
                letter_sent <= 0;
            end
        end
    end

endmodule