module top(
    // input logic reset,
    output logic explode,
    // output logic defused,
    // output logic mistake,

    // phase 1
    input logic midi_rx, // for phase1 MIDI input
    input logic active, // temporary
    output logic audio, // for speaker for MIDI sound and fail/success sound
    
    // phase 2

    // phase 3
    input logic play_morse_button,
    input logic input_morse_button,
    output logic morse_led

    // phase 4

    // phase 5


);
    logic clk;
    SB_HFOSC #(.CLKHF_DIV("0b10")) osc (
        .CLKHFPU(1'b1), .CLKHFEN(1'b1), .CLKHF(clk)
    );

    logic mistake_all; // is HIGH if there's a mistake
    logic trigger1, trigger2, trigger3, trigger4, trigger5;
    logic[1:0] mistake_count; 

    // state stuff
    typedef enum logic [7:0] {
        START = 8'b0000_0001,
        PHASE_1 = 8'b0000_0010,
        PHASE_2 = 8'b0000_0100,
        PHASE_3 = 8'b0000_1000,
        PHASE_4 = 8'b0001_0000,
        PHASE_5 = 8'b0010_0000,
        EXPLODED = 8'b0100_0000,
        DEFUSED = 8'b1000_0000,
    } state_t;


    state_t state, nextstate;

    always_comb begin
        nextstate = state;
        case (state)
            START: begin 
                if (start_button) begin
                    nextstate = PHASE_1;
                end
            end
            PHASE_1: begin 
                if (success1) begin
                    nextstate = PHASE_2;
                end else if (explode) begin
                    nextstate = EXPLODED;
                end
            end
            PHASE_2: begin 
                if (success2) begin
                    nextstate = PHASE_3;
                end else if (explode) begin
                    nextstate = EXPLODED;
                end
            end
            PHASE_3: begin 
                if (success3) begin
                    nextstate = PHASE_3;
                end else if (explode) begin
                    nextstate = EXPLODED;
                end
            end
            PHASE_4: begin end
            PHASE_5: begin end
            EXPLODED: begin end
            DEFUSED: begin end
        endcase
    end

    // keeps track of mistake count
    always_comb begin
        mistake_all = trigger1; // || trigger2 || trigger3... etc
    end
    always_ff @(negedge clk) begin
        if (mistake_all) begin
            mistake_count <= {mistake_count[1] ^ mistake_count[0], ~mistake_count[0]};   // +1 without an adder
        end
    end

    logic success1;
    logic finishgame;

    phase1 phase1(
        .active(active),
        .exploded(explode),
        .finishgame(finishgame),
        .clk(clk),
        .midi_rx(midi_rx),
        .audio(audio), 
        .success(success1), 
        .mistake_trigger(trigger1));

    assign finishgame = success1 && active;
    // phase2 phase2(
    //     .active(phase_vector[0]),
    //     .clk(clk),
    //     .mistake_trigger(trigger2)
    // ) 
    // phase3 phase3(...) // ||
    // phase4 phase4(...) // ||
    // phase5 phase5(...) // ||

    assign explode = (mistake_count == 3);
    
    // always_ff @(posedge clk) begin
    //     case(phase_vector)
    //         4'h0 :  // waiting until start is activated.
    //         4'h1 :
    //     endcase
    // end
    
endmodule