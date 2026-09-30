`timescale 1ns / 1ps

module ReLU(
    input signed [19:0] data_input,
    output signed [19:0] data_output
);
    assign data_output = (data_input > 0)? data_input : 20'd0;
endmodule
