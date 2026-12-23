module top(
    input logic reset,
    input logic [7:0] p5_wires,
    output logic [5:0] TEST_p5_states // for visualizing outputs
);
    logic trigger5;
    int mistake_count; 
    logic clk;
    logic mistake_all;

    // all phases
    logic [4:0] phase_vector; // 10000 == phase 5

    // *********************************************
    logic [4:0] TEST_p5;
    logic [23:0] mistake_flash_register;
    logic mistake_flag;
    logic success5;
    assign phase_vector = 5'b10000;
    // *********************************************

    // keeps track of mistake count
    always_comb begin
        mistake_all = trigger5; 
    end

    always_ff @(negedge clk) begin
        if (mistake_all) begin
            mistake_count += 1;
        end
    end

    // *********************************************
    assign TEST_p5_states[5:1] = TEST_p5;
    assign TEST_p5_states[0]   = (mistake_flash_register != 24'b0);
    logic mistake_detected;

    // always_ff @(negedge clk) begin
    //     if (reset) begin
    //         mistake_detected <= 1'b0;
    //         mistake_count <= 0;
    //     end else begin
    //         mistake_detected <= mistake_all;

    //         if (mistake_all) begin
    //             mistake_count <= mistake_count + 1;
    //         end
    //     end
    // end

    always_ff @(negedge clk) begin
        if (reset)
            mistake_detected <= 1'b0;
        else
            mistake_detected <= mistake_all;
    end


    always_ff @(posedge clk) begin
        if (reset) begin
            mistake_flash_register <= 24'b0;
            mistake_flag <= 1'b0;
        end else if (mistake_detected) begin
            mistake_flash_register <= 24'b0;
            mistake_flag <= 1'b1;
        end else if (mistake_flash_register == 24'hFFFFFF) begin
            mistake_flag <= 1'b0;
            mistake_flash_register <= 24'b0;
        end else if (mistake_flag) begin
            mistake_flash_register <= mistake_flash_register + 1'b1;
        end
    end 
    // *********************************************

    clock U_clock(
        .clk(clk)
    );

    phase5 U_phase5(
        .active(phase_vector[4]),
        .clk(clk), 
        .reset(reset),
        .wires(p5_wires), 
        .success(success5),
        .mistake_trigger(trigger5),
        .TEST_state(TEST_p5)
    );

    
endmodule