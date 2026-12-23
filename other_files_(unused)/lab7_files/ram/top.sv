module top (
    input  logic w_enable,
    input  logic yellow_button, 
    input  logic red_button, 
    input  logic white_button, 
    input  logic green_button, 
    output logic yellow_led, 
    output logic red_led, 
    output logic white_led, 
    output logic green_led
);
    localparam int ADDR_WIDTH = 3; 
    localparam int WORD_SIZE = 4;
    localparam int N_WORDS = 8;

    logic clk; 
    logic [24:0] fast_counter   = 0; // rolls over once per loop sample
    logic [ADDR_WIDTH - 1:0] sample_counter = 0;
    logic [ADDR_WIDTH - 1:0] sample_counter_prev;

    logic w_enable_prev; 
    logic just_pressed; 
    logic just_released;

    // logic [ADDR_WIDTH - 1:0] r_addr; 
	// logic [ADDR_WIDTH - 1:0] w_addr;
	// logic [WORD_SIZE - 1:0]  r_data; 
    // logic [WORD_SIZE - 1:0]  w_data; 
    
    // HSOSC component -> On chip oscillator 48 MHz
    SB_HFOSC #(         
        .CLKHF_DIV("0b00")
    ) osc (
        .CLKHFPU(1'b1), // Power up
        .CLKHFEN(1'b1), // Enable
        .CLKHF(clk) // Clock output
    );

    ramdp #(
        .WORD_SIZE(WORD_SIZE), 
        .N_WORDS(N_WORDS), 
        .ADDR_WIDTH(ADDR_WIDTH)
    ) ram (
        .clk(clk), 
        .r_addr(sample_counter), 
        .r_data(
            {
                yellow_led, 
                red_led, 
                white_led, 
                green_led
            }
        ), 
        .w_addr(sample_counter), 
        .w_data(
            {
                yellow_button, 
                red_button, 
                white_button, 
                green_button
            }
        ), 
        .w_enable(w_enable)
    );

    always_comb begin 
        // just_pressed = !w_enable_prev && w_enable;
        // just_released = w_enable_prev && !w_enable;

        just_released = !w_enable_prev && w_enable; // writing
        just_pressed = w_enable_prev && !w_enable; // reading
    end

    // counter
    always_ff @(posedge clk) begin
        fast_counter <= fast_counter + 1;

        if (just_pressed || sample_counter == N_WORDS) begin
            sample_counter <= 0;
        end

        if (fast_counter == 25'b0) begin
            sample_counter <= sample_counter + 1; 
        end

        w_enable_prev <= w_enable;
        
    end


endmodule