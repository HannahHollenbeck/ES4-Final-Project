module phase1 (
    input logic active, // when this is on, this phase is activated.
    // input logic clk,
    input  logic midi_rx, // input from MIDI
    output logic audio, 
    // output logic[1:0] leds, // led[1] for INCORRECT (red), led[0] for CORRECT (green)
    output logic success,
    output logic mistake_trigger,
    output logic show_mistake = 1'b0
);
    logic clk;
    SB_HFOSC #(.CLKHF_DIV("0b10")) osc (
        .CLKHFPU(1'b1), .CLKHFEN(1'b1), .CLKHF(clk)
    );

        // wait DELAY clock cycles after `active` rises before starting the phase

    logic        active_d = 1'b0;
    always_ff @(posedge clk) active_d <= active;

    // `active` delayed 5 clocks so the generator has finished filling its 4 notes
    // before play_note_seq captures them.
    logic [4:0] act_sr = 5'b0;
    always_ff @(posedge clk) act_sr <= {act_sr[3:0], active};
    logic seq_start;
    assign seq_start = act_sr[4];

    logic [7:0] b;
    logic v;
    logic [6:0] note, note1, note2, note3, note4, curr_note;
    logic success;
    logic ready; // when the player's inputs will be read
    // logic switch;

    
    //reads in rx from midi
    midi_uart_rx rx_inst (
        .clk(clk), 
        .rx(midi_rx), 
        .data(b), 
        .valid(v)); 
    // takes in data and decodes to note
    decode_note decode_note(
        .clk(clk), 
        .b(b), 
        .v(v), 
        .note(note));
    
    // generates four random notes when phase1 is initially set to active
    // notegen generator(
    //     .clk(clk), 
    //     .new_note(active), 
    //     .note1(note1), 
    //     .note2(note2), 
    //     .note3(note3), 
    //     .note4(note4));
    
    play_note_seq note_seq(.clk(clk), .start(seq_start), .note1(note1), .note2(note2), .note3(note3), .note4(note4), .ready(ready), .notetoplay(curr_note));


    logic [6:0] speaker_note;

    always_comb begin
        if (!active_d)      speaker_note = '0;       // phase off: silent
        else if (!ready)  speaker_note = curr_note; // playing back the random sequence
        else              speaker_note = note;      // player's turn: play what they press
    end


    note_audio speaker_audio (
        .clk(clk),
        .note(speaker_note),
        .audio(audio)
    ); 
    

    // test first if it works with pre-set sequence
    assign note1 = 7'd60; // C2
    assign note2 = 7'd57; // A1
    assign note3 = 7'd60; // C2
    assign note4 = 7'd65; // F2

    logic read_mistake;
    handle_notes notehandler(
        .active(active_d), // after a delay once phase starts, after notes are displayed, phase1 will register player input
        .clk(clk),
        .note1(note1), // first generated note
        .note2(note2), // second ...
        .note3(note3), // third ...
        .note4(note4), // fourth ...
        .currNote(note), // player input. 0 if nothing is being played.
        .success(success), // if all notes are played correctly, success == 1
        .mistake_trigger(read_mistake)); // lets top know a mistake has occurred.
    assign mistake_trigger = read_mistake && ready;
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

endmodule