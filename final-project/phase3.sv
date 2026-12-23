module phase3(
    input logic active,
    input logic reset,
    input logic play_button,
    input logic input_morse,
    input logic clk,

    output logic morse_led,
    output logic success,
    output logic mistake_trigger
);

    localparam int TIME_BETWEEN_ATTEMPTS = 12_000_000;
    localparam int FLASH_LETTER_DONE_TIME = 12_000_000;  // how long the LED flashes when a letter is done

    typedef enum logic [1:0] {INPUT, PLAY, DONE} statetype;
    statetype state = PLAY;
    statetype nextstate;
    statetype prev_state = INPUT;

    logic [31:0] restart_timer = 0;
    logic [31:0] flash_timer = 0;

    logic play_button_level = ~play_button;
    logic input_morse_level = ~input_morse;

    // play morse code
    logic playing;
    logic play_led;
    play_morse u_player (.clk, .play_button(play_button_level), .reset, .led(play_led), .playing);

    // parse morse code input
    logic [9:0] morse_letter;
    logic letter_done;
    logic word_done;
    parse_morse_input u_parser (.clk, .button(input_morse_level && state == INPUT), .reset, .morse_letter_out(morse_letter), .letter_done, .word_done);

    // decode letter
    logic [7:0] character;
    morse_decoder u_decoder (.morse_data(morse_letter), .character);

    // check if inputted word is correct
    logic word_correct;
    logic clear_check;
    word_checker u_checker (
        .clk, 
        .reset, 
        .clear_check, 
        .character, 
        .char_ready(letter_done && state == INPUT), 
        .word_correct
    );
    
    // state logic
    always_comb begin
        nextstate = state;
        if (active && !reset) begin
            case (state)
                INPUT: begin
                    if (playing) nextstate = PLAY;
                    else if (word_done) nextstate = DONE;
                end

                PLAY: begin
                    if (!playing) nextstate = INPUT;
                end

                DONE: begin
                    if (restart_timer == TIME_BETWEEN_ATTEMPTS - 1 && !word_correct) nextstate = INPUT;
                end
                default: nextstate = PLAY;
            endcase
        end
    end

    always_ff @(posedge clk) begin
        clear_check <= 0;

        if (reset) begin
            state <= INPUT;
            restart_timer <= 0;
            flash_timer <= 0;
        end else begin 
            state <= nextstate;
            if (state == DONE && !(restart_timer == TIME_BETWEEN_ATTEMPTS - 1)) begin
                restart_timer <= restart_timer + 1;
            end else
                restart_timer <= 0;

            if (letter_done && (state == INPUT)) begin
                flash_timer <= FLASH_LETTER_DONE_TIME;
            end else if (flash_timer != 0)
                flash_timer <= flash_timer - 1;
            if (state != INPUT && nextstate == INPUT) begin
                // reset the checker after playing/new attempt
                clear_check <= 1;
            end
        end
    end

    // either play morse code or flash when letter is done
    assign morse_led = active && ((state == PLAY) ? play_led : (flash_timer != 0));

    // phase controls their trigger
    always_ff @(posedge clk) begin
        prev_state <= state;
        mistake_trigger <= 1'b0;  // default low every cycle

        if (reset) begin
            mistake_trigger <= 1'b0;
        end else begin
            // one-cycle pulse on the first cycle in DONE with a wrong word
            if (state == DONE && prev_state != DONE && !word_correct) begin
                mistake_trigger <= 1'b1;
            end

            if ((state == DONE) && word_correct) begin
                success = 1;
            end else begin
                success = 0;
            end
        end
    end

endmodule