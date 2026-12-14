module top(
    input logic start,
    // output logic explode,
    // output logic defused,
    // output logic mistake,

    // phase 1
    input logic midi_rx, // for phase1 MIDI input
    // input logic active, // temporary
    output logic audio, // for speaker for MIDI sound and fail/success sound
    
    // phase 2

    // phase 3
    input logic play_morse_button,
    input logic input_morse_button,
    output logic morse_led,

    output logic show_mistake,
    output logic phase1_led,
    output logic phase3_led,
    output logic defused_led,

    // phase 4

    // phase 5
    input logic [7:0] p5_wires

);
    logic clk;
    /* verilator lint_off PINMISSING */
    SB_HFOSC #(.CLKHF_DIV("0b10")) osc (
        .CLKHFPU(1'b1), .CLKHFEN(1'b1), .CLKHF(clk)
    );
    /* verilator lint_on PINMISSING */

    /***************************** DEBOUNCING ******************************/
    logic [7:0] start_metastable, start_sync, start_use;
    logic debouncing, debounce_read;
    logic [16:0] debounce_count;
    
    always_ff @(posedge clk) begin
        // if (reset) begin
        //     start_metastable <= 8'b1111_1111;
        //     start_sync <= 8'b1111_1111;
        //     start_use <= 8'b1111_1111;
        //     debounce_count <= 0;
        // end else 
        begin 
            start_metastable <= start;
            start_sync <= start_metastable;
    
            // when the synced output doesn't equal the output we want to use
            if (start_sync != start_use) begin 
                debounce_count <= debounce_count + 1'b1;
                // start debouncing
    
                // if at debounce threshhold
                if (debounce_count == 17'b1_1111_1111_1111_1111) begin
                    // set the wires to use to what we have
                    // reset debouncing
                    start_use <= start_sync;
                    debounce_count <= 0;
                end
            end else begin
                // in this case the synced wires equals the desired wires, early stopping
                debounce_count <= 0;
            end
        end 
    end
    /***********************************************************************/

    logic mistake_all; // is HIGH if there's a mistake
    logic trigger1, trigger2, trigger3, trigger4, trigger5;
    logic[1:0] mistake_count; 

    // state stuff
    typedef enum logic [7:0] {
        START    = 8'b0000_0001, 
        PHASE_1  = 8'b0000_0010, 
        PHASE_2  = 8'b0000_0100, 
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
                if (start_use) begin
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
            // PHASE_2: begin 
            //     if (success2) begin
            //         nextstate = PHASE_3;
            //     end else if (explode) begin
            //         nextstate = EXPLODED;
            //     end
            // end
            PHASE_3: begin 
                if (success3) begin
                    nextstate = PHASE_5;
                end else if (explode) begin
                    nextstate = EXPLODED;
                end
            end
            // PHASE_4: begin 
            //     if (success4) begin
            //         nextstate = PHASE_5;
            //     end else if (explode) begin
            //         nextstate = EXPLODED;
            //     end
            // end
            PHASE_5: begin
                if (success5) begin
                    nextstate = DEFUSED;
                end else if (explode) begin
                    nextstate = EXPLODED;
                end
             end
            EXPLODED: begin 
               if (start_use) begin
                    nextstate = START;
               end
            end
            DEFUSED: begin 
                if (start_use) nextstate = START;
            end
            default: nextstate = START;
        endcase
    end

    always_ff @(posedge clk) begin
        state <= nextstate;
    end

    // keeps track of mistake count
    always_comb begin
        mistake_all = trigger1 || trigger3 || trigger5; // || trigger2 || trigger3... etc
    end
    always_ff @(negedge clk) begin
        if (mistake_all) begin
            mistake_count <= {mistake_count[1] ^ mistake_count[0], ~mistake_count[0]};   // +1 without an adder
        end else if (start_use) begin
            mistake_count = '0;
        end
    end

    logic success1;
    logic success3;
    logic success5;

    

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
        .reset(start_use),
        .play_button(play_morse_button),
        .input_morse(input_morse_button),
        .morse_led(morse_led),
        .success(success3),
        .mistake_trigger(trigger3)
    );

    phase5 phase5(
        .active(state == PHASE_5), 
        .clk(clk),
        .reset(start_use),
        .wires(p5_wires),
        .success(success5), 
        .mistake_trigger(trigger5)
    );

    assign mistake_trigger = mistake_all;
    // hold show_mistake high for ~2^20 clocks after each mistake pulse
    logic [20:0] curr = '0;
    always_ff @(posedge clk) begin
        if (mistake_trigger) begin
            show_mistake <= 1'b1;
            curr         <= '0;
        end else if (show_mistake) begin
            if (curr[20]) show_mistake <= 1'b0;
            else          curr <= curr + 21'd1;
        end
    end
    // assign finishgame = success1 && state == PHASE_1;
    // phase2 phase2(
    //     .active(phase_vector[0]),
    //     .clk(clk),
    //     .mistake_trigger(trigger2)
    // ) 
    // phase3 phase3(...) // ||
    // phase4 phase4(...) // ||
    // phase5 phase5(...) // ||

    assign explode = (mistake_count == 3);
    assign phase1_led = (state == PHASE_1);
    assign phase3_led = (state == PHASE_3); 
    assign defused_led = (start_use);

    // always_ff @(posedge clk) begin
    //     case(phase_vector)
    //         4'h0 :  // waiting until start is activated.
    //         4'h1 :
    //     endcase
    // end
    
endmodule