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
    // for bomb 
    logic mistake;

    // for phase 2, specifically 
    logic [3:0] secret1 = 4'd5; // change if needed
    logic [3:0] secret2 = 4'd3; // change if needed
    
    logic clk; 
    logic [3:0] digit1, digit2; 
    logic [6:0] display1, display2;

    logic [25:0] counter = 0;
    integer BIT = 15;

    assign dig1_enable = ~counter[BIT];
    assign dig2_enable =  counter[BIT];

    logic ledEnablePressed;
    assign ledEnablePressed = ~led_enable;

    // counter
    always_ff @(posedge clk) begin
        counter <= counter + 1;
    end

    // HSOSC component -> On chip oscillator 48 MHz
    /* verilator lint_off PINMISSING */
    SB_HFOSC #(         
        .CLKHF_DIV("0b00")
    ) osc (
        .CLKHFPU(1'b1), // Power up
        .CLKHFEN(1'b1), // Enable
        .CLKHF(clk) // Clock output
    );
        /* verilator lint_on PINMISSING */

    // right rotary encoder
    encoder_to_seg7 right_encoder (
        .clk(clk),
        .pinA(pinA1), 
        .pinB(pinB1), 
        .digit(digit1),
        .seg7(display1)
    ); 

    // left rotary encoder
    encoder_to_seg7 left_encoder (
        .clk(clk),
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
        if (ledEnablePressed) begin   
            case (digit1) 
                secret1: {ledR1, ledY1, ledG1} = 3'b001; 
                secret2: {ledR1, ledY1, ledG1} = 3'b010; 
                default: {ledR1, ledY1, ledG1} = 3'b100; 
            endcase

            case (digit2) 
                secret2: {ledR2, ledY2, ledG2} = 3'b001; 
                secret1: {ledR2, ledY2, ledG2} = 3'b010; 
                default: {ledR2, ledY2, ledG2} = 3'b100; 
            endcase
        end else begin          
            {ledR1, ledY1, ledG1} = 3'b000; 
            {ledR2, ledY2, ledG2} = 3'b000; 
        end
    end

    always_comb begin
        // reset logic
        if (reset) begin
            {ledR1, ledY1, ledG1} = 3'b000; 
            {ledR2, ledY2, ledG2} = 3'b000; 
            mistake_trigger <= 1'b0;
        
        // active logic
        end else if (active == 1) begin
            if (ledEnablePressed) begin   
                case (digit1) 
                    secret1: {ledR1, ledY1, ledG1} = 3'b001; 
                    secret2: {ledR1, ledY1, ledG1} = 3'b010; 
                    default: {ledR1, ledY1, ledG1} = 3'b100; 
                endcase

                case (digit2) 
                    secret2: {ledR2, ledY2, ledG2} = 3'b001; 
                    secret1: {ledR2, ledY2, ledG2} = 3'b010; 
                    default: {ledR2, ledY2, ledG2} = 3'b100; 
                endcase
            end else begin          
                {ledR1, ledY1, ledG1} = 3'b000; 
                {ledR2, ledY2, ledG2} = 3'b000; 
            end
            
            // made a mistake, set mistake = 1
            mistake = 1;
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
