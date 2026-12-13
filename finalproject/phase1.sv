module phase1 (
    input logic active, // when this is on, this phase is activated.
    input logic exploded,
    input logic clk,
    input  logic midi_rx, // input from MIDI
    output logic audio, 
    output logic success,
    output logic mistake_trigger
);
    

    logic active_d = 1'b0;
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
    logic ready; 
    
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
    notegen generator(
        .clk(clk), 
        .new_note(active), 
        .note1(note1), 
        .note2(note2), 
        .note3(note3), 
        .note4(note4));

    // // test first if it works with pre-set sequence
    // assign note1 = 7'd60; // C2
    // assign note2 = 7'd57; // A1
    // assign note3 = 7'd60; // C2
    // assign note4 = 7'd65; // F2
    
    // A 0 B 0 C 0 D  (7 slots, 1 step each)


    
    // ONE sequencer shared by the normal playback and the explosion sound.
    // On the clock where `exploded` first goes high, start is forced low for one
    // cycle so the sequencer drops its old sequence and loads the womp-womp.
    logic exploded_d = 1'b0;
    always_ff @(posedge clk) exploded_d <= exploded;
    logic restart;
    assign restart = exploded & ~exploded_d;

    logic seq_go;
    assign seq_go = (seq_start || exploded) && !restart;

    logic [69:0] seq_bits;
    logic [4:0]  seq_len;
    always_comb begin
        if (exploded) begin
            // D Db C (rest rest) B B B  -- step 0 is the rightmost
            seq_bits = {7'd59, 7'd59, 7'd59, 7'd0, 7'd0, 7'd60, 7'd0, 7'd61, 7'd0, 7'd62};
            seq_len  = 5'd10;
        end else begin
            // note1 0 note2 0 note3 0 note4
            seq_bits = {14'd0, 7'd0, note4, 7'd0, note3, 7'd0, note2, 7'd0, note1};
            seq_len  = 5'd7;
        end
    end

    play_note_seq #(.MAX_STEPS(10)) seq (
        .clk(clk), .start(seq_go),
        .seq(seq_bits), .len(seq_len),
        .ready(ready), .notetoplay(curr_note)
    );

    logic [6:0] speaker_note;

    always_comb begin
        if (active_d && exploded) speaker_note = curr_note;   // womp-womp
        else if (!active_d || finished || exploded) speaker_note = '0;       // phase off: silent
        else if (!ready)  speaker_note = curr_note; // playing back the random sequence
        else speaker_note = note;      // player's turn: play what they press
    end


    note_audio speaker_audio (
        .clk(clk),
        .note(speaker_note),
        .audio(audio)
    ); 
    

    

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

    // When this ends the last note stops playing no matter what and no input from MIDI is read.
    logic [21:0] curr = '0;
    logic finished = 1'b0;
    always_ff @(posedge clk) begin
        if (success) begin
            if (curr[21]) finished <= 1'b1;
            curr <= curr + 1'b1;
        end
    end

endmodule