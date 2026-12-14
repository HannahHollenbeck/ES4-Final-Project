module morse_decoder(
    input logic [9:0] morse_data,
    output logic [7:0] character,
);

    always_comb begin
        case (morse_data)
            10'b0110000000: character = "A"; // .-
            10'b1001010100: character = "B"; // -...
            10'b1001100100: character = "C"; // -.-.
            10'b1001010000: character = "D"; // -..
            10'b0100000000: character = "E"; // .
            10'b0101100100: character = "F"; // ..-.
            10'b1010010000: character = "G"; // --.
            10'b0101010100: character = "H"; // ....
            10'b0101000000: character = "I"; // ..
            10'b0110101000: character = "J"; // .---
            10'b1001100000: character = "K"; // -.-
            10'b0110010100: character = "L"; // .-..
            10'b1010000000: character = "M"; // --
            10'b1001000000: character = "N"; // -.
            10'b1010100000: character = "O"; // ---
            10'b0110100100: character = "P"; // .--.
            10'b1010011000: character = "Q"; // --.-
            10'b0110010000: character = "R"; // .-.
            10'b0101010000: character = "S"; // ...
            10'b1000000000: character = "T"; // -
            10'b0101100000: character = "U"; // ..-
            10'b0101011000: character = "V"; // ...-
            10'b0110100000: character = "W"; // .--
            10'b1001011000: character = "X"; // -..-
            10'b1001101000: character = "Y"; // -.--
            10'b1010010100: character = "Z"; // --..

            default: character = "?";
        endcase
    end

endmodule