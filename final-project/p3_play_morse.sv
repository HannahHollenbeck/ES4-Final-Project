module play_morse(
    input logic clk,
    input logic play_button,
    input logic reset,

    output logic playing,
    output logic led
);

    localparam int CYCLES_PER_UNIT = 3_600_000; // how many clock cycles to play each morse unit
    localparam int ADDR_WIDTH = 7; 
    localparam int N_WORDS = 65;

    logic play_button_metastable, play_button_sync, play_button_use, play_button_prev;
    logic play_button_pressed;
    
    // synchronizing play button
    always_ff @(posedge clk) begin
        if (reset) begin
            play_button_metastable <= 0;
            play_button_sync <= 0;
            play_button_use <= 0;
            play_button_prev <= 0;
        end else begin
            play_button_metastable <= play_button;
            play_button_sync <= play_button_metastable;
            play_button_use <= play_button_sync;
            play_button_prev <= play_button_use;
        end
    end

    assign play_button_pressed = play_button_use && !play_button_prev;

    logic [22:0] fast_counter   = 0; // log_2 (4,800,000) < 23
    logic [ADDR_WIDTH - 1:0] address_counter = 0;
    logic rom_data;

    // read from stored morse code ("prof?")
    morse_ROM u_rom (.clk, .addr(address_counter), .data(rom_data));

    always_ff @(posedge clk) begin
        if (reset) begin
            playing <= 0;
            fast_counter <= 0;
            address_counter <= 0;
        end

        else if (!playing) begin
            fast_counter <= '0;
            address_counter <= 0;
            // if play button is pressed, start playing morse
            if (play_button_pressed)
                playing <= 1;
        end

        else begin
            // if we have reached the correct number of cycles to play the next morse unit
            if (fast_counter == CYCLES_PER_UNIT - 1) begin
                fast_counter <= '0;
                if (address_counter == N_WORDS - 1) begin
                    // done playing morse
                    playing <= 0;
                end else
                    // otherwise increment address to read from
                    address_counter <= address_counter + 1;
            end else
                fast_counter <= fast_counter + 1;
        end
    end

    assign led = playing ? rom_data : 0; 

endmodule