module top(
    input logic start,

    // phase 1
    input logic midi_rx, // for phase1 MIDI input
    output logic audio, // for speaker for MIDI sound and fail/success sound

    // phase 3
    input logic play_morse_button,
    input logic input_morse_button,
    output logic morse_led,

    // phase 4 -- 7 total
    input  logic       NES_data_in,      // NES - controller input
    output logic       NES_latch_q,      // NES latch - latch tells NES how to behave
    output logic       NES_clk_c,        // NES clock - clk_c tells NES how to behave
    output logic [2:0] NES_pressed_leds, // MUX output
    output logic       NES_mux_en,       // MUX enable
    // output logic       armed,  

    // phase 5
    input logic [7:0] p5_wires,

    // other output LEDs
    output logic mistake1_led,
    output logic mistake2_led,
    output logic phase1_led,
    output logic phase3_led,
    output logic phase4_led,
    output logic defused_led
);
    // clock logic
    logic clk;
    /* verilator lint_off PINMISSING */
    SB_HFOSC #(.CLKHF_DIV("0b10")) osc (
        .CLKHFPU(1'b1), .CLKHFEN(1'b1), .CLKHF(clk)
    );
    /* verilator lint_on PINMISSING */

    // start button logic
    logic [7:0] start_metastable, start_sync, start_use;
    logic debouncing, debounce_read;
    logic [16:0] debounce_count;
    
    always_ff @(posedge clk) begin
        begin 
            start_metastable <= start;
            start_sync <= start_metastable;
    
            // when the synced output doesn't equal the output we want to use
            if (start_sync != start_use) begin 
                debounce_count <= debounce_count + 1'b1;
                // start debouncing
    
                // if at debounce threshhold
                if (debounce_count == 17'b1_1111_1111_1111_1111) begin
                    // reset debouncing
                    start_use <= start_sync;
                    debounce_count <= 0;
                end
            end else begin
                // early stopping
                debounce_count <= 0;
            end
        end 
    end

    logic start_prev;
    logic start_pulse;

    always_ff @(posedge clk) start_prev <= |start_use;
    assign start_pulse = (|start_use) & ~start_prev;   // one-cycle pulse per press

    logic mistake_all; // is HIGH if there's a mistake
    logic trigger1, trigger2, trigger3, trigger4, trigger5;
    logic[1:0] mistake_count; 

    // state stuff
    typedef enum logic [7:0] {
        START    = 8'b0000_0001, 
        PHASE_1  = 8'b0000_0010, 
        PHASE_2  = 8'b0000_0100, // unused
        PHASE_3  = 8'b0000_1000, 
        PHASE_4  = 8'b0001_0000, 
        PHASE_5  = 8'b0010_0000, 
        EXPLODED = 8'b0100_0000, 
        DEFUSED  = 8'b1000_0000
    } state_t;


    state_t state, nextstate;

    always_comb begin
        nextstate = state;
        case (state)
            START: begin 
                if (start_pulse) begin
                    nextstate = PHASE_1;
                end
            end
            PHASE_1: begin 
                if (success1) begin
                    nextstate = PHASE_3;
                end else if (explode) begin
                    nextstate = EXPLODED;
                end
            end
            PHASE_3: begin 
                if (success3) begin
                    nextstate = PHASE_4;
                end else if (explode) begin
                    nextstate = EXPLODED;
                end
            end
            PHASE_4: begin 
                if (success4) begin
                    nextstate = PHASE_5;
                end
            end
            PHASE_5: begin
                if (success5) begin
                    nextstate = DEFUSED;
                end else if (explode) begin
                    nextstate = EXPLODED;
                end
             end
            
            // wait until start button has been pressed again to reset (for both exploded and defused)
            EXPLODED: begin 
               if (start_pulse) begin
                    nextstate = START;
               end
            end
            DEFUSED: begin 
                if (start_pulse) nextstate = START;
            end
            default: nextstate = START;
        endcase
    end

    always_ff @(posedge clk) begin
        state <= nextstate;
    end

    // keeps track of mistake count
    always_comb begin
        mistake_all = trigger1 || trigger3 || trigger5;
    end
    always_ff @(negedge clk) begin
        if (mistake_all) begin
            mistake_count <= {mistake_count[1] ^ mistake_count[0], ~mistake_count[0]};   // +1 without an adder
        end else if (start_pulse) begin
            mistake_count = '0;
        end
    end

    // keeps track of whether each phase was successful
    logic success1;
    logic success3;
    logic success4;
    logic success5;

    // phase logic
    phase1 phase1(
        .active(state == PHASE_1),
        .exploded(state == EXPLODED),
        .finishgame(state == DEFUSED),
        .clk(clk),
        .midi_rx(midi_rx),
        .audio(audio), 
        .success(success1), 
        .mistake_trigger(trigger1));
    
    phase3 phase3(
        .clk(clk),
        .active(state == PHASE_3),
        .reset(start_pulse),
        .play_button(play_morse_button),
        .input_morse(input_morse_button),
        .morse_led(morse_led),
        .success(success3),
        .mistake_trigger(trigger3)
    );

    phase4 phase4(
        .active(state == PHASE_4),
        .clk(clk),
        .data_in(NES_data_in),
        .latch_q(NES_latch_q),
        .clk_c(NES_clk_c),
        .pressed_leds(NES_pressed_leds),
        .mux_en(NES_mux_en),
        .NESsuccess(success4) // I used similar naming scheme internally my bad
        // .armed(armed)
        // mistake trigger
    );

    phase5 phase5(
        .active(state == PHASE_5), 
        .clk(clk),
        .reset(start_pulse),
        .wires(p5_wires),
        .success(success5), 
        .mistake_trigger(trigger5)
    );

    // phase complete / mistake LED logic
    assign explode = (mistake_count == 3); // explode after reaching 3 mistakes
    assign mistake1_led = (mistake_count == 1 || mistake_count == 2);
    assign mistake2_led = (mistake_count == 2);

    assign phase1_led = (state == PHASE_3 || state == PHASE_4 ||state == PHASE_5 || state == DEFUSED);
    assign phase3_led = (state == PHASE_4 || state == PHASE_5 || state == DEFUSED);
    assign phase4_led = (state == PHASE_5 || state == DEFUSED);
    assign defused_led = (state == DEFUSED);
    
endmodule