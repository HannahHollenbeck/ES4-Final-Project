module phase5(
    input logic active, 
    input logic clk,
    input logic reset,
    input logic [7:0] wires,
    output logic success, 
    output logic mistake_trigger,

    output logic [4:0] TEST_state
);

// @brief fixing mistakes will double them: when a mistake is plugged back in, it registers a difference between wires and prev. This triggers the case statement. Must add checks for default for that phase in mistake check.

logic mistake;
logic [7:0] prev;
logic [7:0] start_correct, cut1_correct, cut2_correct, cut3_correct, cut4_correct;

typedef enum logic [2:0] {START, ONE_CUT, TWO_CUT, THREE_CUT, DEFUSED} statetype;
statetype state, nextstate;

assign start_correct = 8'b11111111; 
assign  cut1_correct = 8'b1111_1110;
assign  cut2_correct = 8'b1101_1110;
assign  cut3_correct = 8'b1001_1110;
assign  cut4_correct = 8'b1001_1100;


/***************************** DEBOUNCING ******************************/
logic [7:0] wires_metastable, wires_sync, wires_use;
logic debouncing, debounce_read;
logic [16:0] debounce_count;

always_ff @(posedge clk) begin
    if (reset) begin
        wires_metastable <= 8'b1111_1111;
        wires_sync <= 8'b1111_1111;
        wires_use <= 8'b1111_1111;
        debounce_count <= 0;
    end else begin 
        wires_metastable <= wires;
        wires_sync <= wires_metastable;

        // when the synced output doesn't equal the output we want to use
        if (wires_sync != wires_use) begin 
            debounce_count <= debounce_count + 1'b1;
            // start debouncing

            // if at debounce threshhold
            if (debounce_count == 17'b1_1111_1111_1111_1111) begin
                // set the wires to use to what we have
                // reset debouncing
                wires_use <= wires_sync;
                debounce_count <= 0;
            end
        end else begin
            // in this case the synced wires equals the desired wires, early stopping
            debounce_count <= 0;
        end
    end 
end
/***********************************************************************/


always_comb begin
    mistake = 1'b0;
    nextstate = state;

    if (active == 1 && reset != 1) begin
        // case: change was made
        if (wires_use != prev) begin
            case (state) 
                START: begin
                    if (wires_use == cut1_correct) begin
                        nextstate = ONE_CUT;
                    end else if (wires_use == start_correct) begin 
                        nextstate = state;
                    end else begin
                        nextstate = state;
                        mistake = 1'b1;
                    end
                end
                ONE_CUT: begin
                    if (wires_use == cut2_correct) begin
                        nextstate = TWO_CUT;
                    end else if (wires_use == cut1_correct) begin 
                        nextstate = state;
                    end else begin
                        nextstate = state;
                        mistake = 1'b1;
                    end
                end
                TWO_CUT: begin
                    if (wires_use == cut3_correct) begin
                        nextstate = THREE_CUT;
                    end else if (wires_use == cut2_correct) begin 
                        nextstate = state;
                    end else begin
                        nextstate = state;
                        mistake = 1'b1;
                    end
                end
                THREE_CUT: begin
                    if (wires_use == cut4_correct) begin
                        nextstate = DEFUSED;
                    end else if (wires_use == cut3_correct) begin 
                        nextstate = state;
                    end else begin
                        nextstate = state;
                        mistake = 1'b1;
                    end
                end
                default:
                    nextstate = state; // if state is defused or invalid, don't proceed     
            endcase
        end
    end
end

always_comb begin
    case (state)
        START: TEST_state     = 5'b00001;
        ONE_CUT: TEST_state   = 5'b00010;
        TWO_CUT: TEST_state   = 5'b00100;
        THREE_CUT: TEST_state = 5'b01000;
        DEFUSED: TEST_state   = 5'b10000;
        default: TEST_state   = 5'b00001;
    endcase
end

// phase controls their trigger
always_ff @(posedge clk) begin
    if (reset) begin
        prev <= 8'b1111_1111;
        mistake_trigger <= 1'b0;
    end else begin
        prev <= wires_use;

        if (mistake) begin
            mistake_trigger <= 1'b1;
        end else begin
            mistake_trigger <= 1'b0;
        end
    end
end

always_ff @(posedge clk) begin
    if (reset)
        state <= START;
    else
        state <= nextstate;
end

assign success = (state == DEFUSED);

endmodule
