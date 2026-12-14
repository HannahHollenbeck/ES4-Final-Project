module phase1 (
    input logic active, // when this is on, this phase is activated.
    input logic exploded,
    input logic finishgame, // when this is on, play the success jingle
    input logic clk,
    input  logic midi_rx, // input from MIDI
    output logic audio, 
    output logic success,
    output logic mistake_trigger
);

    logic active_d = 1'b0;
    always_ff @(posedge clk) active_d <= active;

    // `active` delayed 5 clocks so the generator has finished filling its 4 notes
    // before play_note_seq starts.
    logic [4:0] act_sr = 5'b0;
    always_ff @(posedge clk) act_sr <= {act_sr[3:0], active};
    logic seq_start;
    assign seq_start = act_sr[4];

    logic [7:0] b;
    logic v;
    logic [6:0] note, note1, note2, note3, note4, curr_note;
    logic ready; 
    logic finished = 1'b0;
    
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

    assign note1 = 7'd60; // C2
    assign note2 = 7'd57; // A1
    assign note3 = 7'd60; // C2
    assign note4 = 7'd65; // F2

    // ONE sequencer shared by normal playback, the explosion sound, and the success jingle.
    // On the clock where `exploded` or `finishgame` first goes high, start is forced low
    // for one cycle so the sequencer drops its old sequence and reloads.
    logic exploded_d = 1'b0;
    logic finishgame_d = 1'b0;
    always_ff @(posedge clk) begin
        exploded_d   <= exploded;
        finishgame_d <= finishgame;
    end

    logic restart;
    assign restart = (exploded & ~exploded_d) | (finishgame & ~finishgame_d);

    logic seq_go;
    assign seq_go = (seq_start || exploded || finishgame) && !restart;

    // exploded currently plays the same jingle, just fast (as in your test setup)
    play_note_seq seq (
        .clk(clk), .start(seq_go),
        .jingle(finishgame), .boom(exploded),
        .fast(finishgame),
        .n1(note1), .n2(note2), .n3(note3), .n4(note4),
        .ready(ready), .notetoplay(curr_note)
    );

    logic [6:0] speaker_note;

    always_comb begin
        if (exploded || finishgame) speaker_note = curr_note;  // explosion or success, active or not
        else if (!active_d || finished) speaker_note = '0;     // phase off: silent
        else if (!ready) speaker_note = curr_note;             // playing back the random sequence
        else speaker_note = note;                              // player's turn: play what they press
    end
    // register the note once so the lookup chain and the audio decode chain
    // are not in the same clock cycle (adds a 1-clock delay, inaudible)
    logic [6:0] speaker_note_r = 7'd0;
    always_ff @(posedge clk) speaker_note_r <= speaker_note;

    note_audio speaker_audio (
        .clk(clk),
        .note(speaker_note_r),
        .audio(audio)
    );

    logic read_mistake;
    handle_notes notehandler(
        .active(active_d),
        .clk(clk),
        .note1(note1),
        .note2(note2),
        .note3(note3),
        .note4(note4),
        .currNote(note),
        .success(success),
        .mistake_trigger(read_mistake));
    assign mistake_trigger = read_mistake && ready;

    // When this ends the last note stops playing no matter what and no input from MIDI is read.
    logic [21:0] curr = '0;
    always_ff @(posedge clk) begin
        if (success) begin
            if (curr[21]) finished <= 1'b1;
            curr <= curr + 1'b1;
        end
    end

endmodule