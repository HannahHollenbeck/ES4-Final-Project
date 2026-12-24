module phase2 (
    input  logic clk, 
    input  logic pinA1, 
    input  logic pinB1, 
    input  logic pinA2, 
    input  logic pinB2, 
    output logic [3:0] digit1, 
    output logic [7:0] letter1, 
    output logic [3:0] digit2, 
    output logic [7:0] letter2
);

    // right rotary encoder
    encoder_to_digit right_encoder (
        .clk(clk),
        .pinA(pinA1), 
        .pinB(pinB1), 
        .digit(digit1)
    ); 

    digit_to_letter right_letter (
        .digit(digit1), 
        .letter(letter1)
    );

    // left rotary encoder
    encoder_to_digit left_encoder (
        .clk(clk),
        .pinA(pinA2), 
        .pinB(pinB2), 
        .digit(digit2)
    ); 

    digit_to_letter left_letter (
        .digit(digit2), 
        .letter(letter2)
    );

endmodule