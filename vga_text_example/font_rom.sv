module font_rom (
    input logic [7:0] character,
    input logic [3:0] row, // 16 values 
    input logic [3:0] col,
    output logic pix 
);
    // 16 x 16 pixel characters as it allows for fast math on indexing
    // non power of two would be a nightmare

    logic [15:0] char_row;
    logic [3:0] index;

    // flipping the bits of col maps to the complement in terms of 16
    // this is needed because the memory actually displays backwards
    // so when we ask for column 6, really we want 9. 0 --> 15, etc.
    assign index = ~col;
    assign pix = char_row[index];


    // TODO: flesh out with more ascii characters
    // for memory's sake, I'm thinking lowercase for now
    // text alignment: 
        // 4 bits 0 on left
        // 4 bits 0 on right
        // 5 lines on 0 on bottom
        // line up upper arc of character with row 4
    always_comb begin
        case (character)
            97: begin // a
                    case (row)
                        0:  char_row = 16'b0000000000000000;
                        1:  char_row = 16'b0000000000000000;
                        2:  char_row = 16'b0000000000000000;
                        3:  char_row = 16'b0000000000000000;
                        4:  char_row = 16'b0000011111100000;
                        5:  char_row = 16'b0000110000110000;
                        6:  char_row = 16'b0000000000110000;
                        7:  char_row = 16'b0000011111110000;
                        8:  char_row = 16'b0000110000110000;
                        9:  char_row = 16'b0000110000110000;
                        10: char_row = 16'b0000011111110000;
                        11: char_row = 16'b0000000000000000;
                        12: char_row = 16'b0000000000000000;
                        13: char_row = 16'b0000000000000000;
                        14: char_row = 16'b0000000000000000;
                        15: char_row = 16'b0000000000000000;
                    endcase
                end
            98: begin // b
                    case (row)
                        0:  char_row = 16'b0000000000000000;
                        1:  char_row = 16'b0000000000000000;
                        2:  char_row = 16'b0000110000000000;
                        3:  char_row = 16'b0000110000000000;
                        4:  char_row = 16'b0000110111100000;
                        5:  char_row = 16'b0000111000110000;
                        6:  char_row = 16'b0000110000110000;
                        7:  char_row = 16'b0000110000110000;
                        8:  char_row = 16'b0000110000110000;
                        9:  char_row = 16'b0000110000110000;
                        10: char_row = 16'b0000111111100000;
                        11: char_row = 16'b0000000000000000;
                        12: char_row = 16'b0000000000000000;
                        13: char_row = 16'b0000000000000000;
                        14: char_row = 16'b0000000000000000;
                        15: char_row = 16'b0000000000000000;
                    endcase
                end
            99: begin // c
                    case (row)
                        0:  char_row = 16'b0000000000000000;
                        1:  char_row = 16'b0000000000000000;
                        2:  char_row = 16'b0000000000000000;
                        3:  char_row = 16'b0000000000000000;
                        4:  char_row = 16'b0000011111100000;
                        5:  char_row = 16'b0000110000110000;
                        6:  char_row = 16'b0000110000000000;
                        7:  char_row = 16'b0000110000000000;
                        8:  char_row = 16'b0000110000000000;
                        9:  char_row = 16'b0000110000000000;
                        10: char_row = 16'b0000011111110000;
                        11: char_row = 16'b0000000000000000;
                        12: char_row = 16'b0000000000000000;
                        13: char_row = 16'b0000000000000000;
                        14: char_row = 16'b0000000000000000;
                        15: char_row = 16'b0000000000000000;
                    endcase
                end
            100: begin // d
                    case (row)
                        0:  char_row = 16'b0000000000000000;
                        1:  char_row = 16'b0000000000000000;
                        2:  char_row = 16'b0000000000110000;
                        3:  char_row = 16'b0000000000110000;
                        4:  char_row = 16'b0000011110110000;
                        5:  char_row = 16'b0000110001110000;
                        6:  char_row = 16'b0000110000110000;
                        7:  char_row = 16'b0000110000110000;
                        8:  char_row = 16'b0000110000110000;
                        9:  char_row = 16'b0000110000110000;
                        10: char_row = 16'b0000011111110000;
                        11: char_row = 16'b0000000000000000;
                        12: char_row = 16'b0000000000000000;
                        13: char_row = 16'b0000000000000000;
                        14: char_row = 16'b0000000000000000;
                        15: char_row = 16'b0000000000000000;
                    endcase
                end
            default: char_row = 16'b1111_1111_1111_1111;
        endcase
    end
endmodule
