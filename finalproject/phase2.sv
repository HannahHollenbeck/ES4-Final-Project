module phase2 (
    input  logic active, 
    input  logic clk, 
    input  logic reset, 
    input  logic pinA1, 
    input  logic pinB1, 
    input  logic pinA2, 
    input  logic pinB2, 
    input  logic led_enable, 
    output logic dig1_enable, 
    output logic dig2_enable,
    output logic [6:0] seg7,
    output logic ledR1, 
    output logic ledY1, 
    output logic ledG1, 
    output logic ledR2, 
    output logic ledY2, 
    output logic ledG2,
    output logic success, 
    output logic mistake_trigger
); 
    logic mistake;

    logic [3:0] secret1 = 4'd5;
    logic [3:0] secret2 = 4'd3;
    
    logic clk; 
    logic [3:0] digit1, digit2; 
    logic [6:0] display1, display2;

    logic [25:0] counter = 0;
    integer BIT = 15;

    assign dig1_enable = ~counter[BIT];
    assign dig2_enable =  counter[BIT];

    // counter
    always_ff @(posedge clk) begin
        counter <= counter + 1;
    end

    // right rotary encoder
    encoder_to_seg7 right_encoder (
        .clk(clk),
        .enable(enable),
        .pinA(pinA1), 
        .pinB(pinB1), 
        .digit(digit1),
        .seg7(display1)
    ); 

    // left rotary encoder
    encoder_to_seg7 left_encoder (
        .clk(clk),
        .enable(enable),
        .pinA(pinA2), 
        .pinB(pinB2), 
        .digit(digit2),
        .seg7(display2)
    ); 

    // displays digits from both left and right encoders
    MUX7 mux (
        .in0(display1), 
        .in1(display2), 
        .sel(counter[BIT]), 
        .out(seg7)
    );

    always_comb begin
        if (reset) begin
            // reset logic
        end else if (active == 1) begin
            if (led_enable) begin   // button pressed 
                {ledR1, ledY1, ledG1} = 3'b111; 
                {ledR2, ledY2, ledG2} = 3'b111; 
            end else begin          // button not pressed
                case (digit1) 
                    secret1: {ledR1, ledY1, ledG1} = 3'b110; 
                    secret2: {ledR1, ledY1, ledG1} = 3'b101; 
                    default: {ledR1, ledY1, ledG1} = 3'b011; 
                endcase

                case (digit2) 
                    secret2: {ledR2, ledY2, ledG2} = 3'b110; 
                    secret1: {ledR2, ledY2, ledG2} = 3'b101; 
                    default: {ledR2, ledY2, ledG2} = 3'b011; 
                endcase
            end

            // made a mistake, set mistake = 1
            mistake = 1
        end
    end

    // phase controls their trigger
    always_ff @(posedge clk) begin 
        if (mistake) begin
            mistake_trigger <= 1;
            mistake <= 0;
        end else if (mistake_trigger) mistake_trigger <= 0;
    end

endmodule
