module phase5(
    input logic active, 
    input logic clk,
    input logic reset,
    input logic [7:0] wires,
    output logic success, 
    output logic mistake_trigger
);

    logic mistake;
    logic [7:0] prev;
    logic [7:0] start_correct, cut1_correct, cut2_correct, cut3_correct, cut4_correct;
    
    typedef enum logic [2:0] {START, ONE_CUT, TWO_CUT, THREE_CUT, DEFUSED} statetype;
    statetype state, nextstate;
    
    assign start_correct = 8'b1111_1111;
    assign  cut1_correct = 8'b1111_1110;
    assign  cut2_correct = 8'b1101_1110;
    assign  cut3_correct = 8'b1001_1110;
    assign  cut4_correct = 8'b1001_1100;
    
    
    always_comb begin
        mistake = 1'b0;
        nextstate = state;
    
        if (active == 1 && reset != 1) begin
            // case: change was made
            if (prev != wires) begin
                case (state) 
                    START: begin
                        if (wires == cut1_correct) begin
                            nextstate = ONE_CUT;
                        end else if (wires == start_correct) begin 
                            nextstate = state;
                        end else begin
                            nextstate = state;
                            mistake = 1'b1;
                        end
                    end
                    ONE_CUT: begin
                        if (wires == cut2_correct) begin
                            nextstate = TWO_CUT;
                        end else if (wires == cut1_correct) begin 
                            nextstate = state;
                        end else begin
                            nextstate = state;
                            mistake = 1'b1;
                        end
                    end
                    TWO_CUT: begin
                        if (wires == cut3_correct) begin
                            nextstate = THREE_CUT;
                        end else if (wires == cut2_correct) begin 
                            nextstate = state;
                        end else begin
                            nextstate = state;
                            mistake = 1'b1;
                        end
                    end
                    THREE_CUT: begin
                        if (wires == cut4_correct) begin
                            nextstate = DEFUSED;
                        end else if (wires == cut3_correct) begin 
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
    
    // phase controls their trigger
    always_ff @(posedge clk) begin
        if (reset) begin
            prev <= 8'b1111_1111;
            mistake_trigger <= 1'b0;
        end else begin
            prev <= wires;
    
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
