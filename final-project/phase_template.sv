// // phaseX template
// module phaseX(
//     input logic active, 
//     input logic clk,
//     input logic reset,
//     // more inputs here
//     output logic success, 
//     output logic mistake_trigger
// );

// logic mistake;

// always_comb begin
//     if (reset) begin
//         // reset logic
//     end else if (active == 1) begin
//         // phase stuff

//         // made a mistake, set mistake = 1
//         mistake = 1
//     end
// end


// // phase controls their trigger
// always_ff @(posedge clk) begin 
//     if (mistake) begin
//         mistake_trigger <= 1;
//         mistake <= 0;
//     end else if (mistake_trigger) mistake_trigger <= 0;
// end
// endmodule
