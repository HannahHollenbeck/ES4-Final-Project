module top(
    // input logic clk, // for counter
    input logic midi_rx, // for phase1 MIDI input
    input logic active, // temporary
    output logic audio // for speaker for MIDI sound and fail/success sound
    // add more inputs here
    // add more outputs here
);
    logic clk;
    SB_HFOSC #(.CLKHF_DIV("0b10")) osc (
        .CLKHFPU(1'b1), .CLKHFEN(1'b1), .CLKHF(clk)
    );

    logic outoftime; // when we are out of time, will be HIGH
    logic[6:0] timer; // will be displayed on seven segment multiplexer
    logic mistake_all; // is HIGH if there's a mistake
    logic trigger1, trigger2, trigger3, trigger4, trigger5;
    int mistake_count; 

    // countdown countdown(clk, timer, outoftime); // for countdown

    // all phases
    logic [3:0] phase_vector; // 00001 - phase1, 00010 - phase 2,...,10000 - phase 5

    // keeps track of mistake count
    always_comb begin
        mistake_all = trigger1; // || trigger2 || trigger3... etc
    end
    always_ff @(negedge clk) begin
        if (mistake_all) begin
            mistake_count += 1;
        end
    end

    logic success1;

    phase1 phase1(
        .active(active),
        .clk(clk),
        .midi_rx(midi_rx),
        .audio(audio), 
        .success(success1), 
        .mistake_trigger(trigger1));

    // phase2 phase2(
    //     .active(phase_vector[0])
    //     .mistake_trigger(trigger2)
    // ) 
    // phase3 phase3(...) // ||
    // phase4 phase4(...) // ||
    // phase5 phase5(...) // ||

    // exploded exploded() // maybe display BOOM and some audio SFX if we have time, then back to startphase
    // defusedbomb defusedbomb() // maybe display message then go back to startphase
    
endmodule