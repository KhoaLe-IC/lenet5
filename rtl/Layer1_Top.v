`timescale 1ns/1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: Layer1_Top
// Fixed: Port mapping using clk instead of clock for all sub-modules.
//////////////////////////////////////////////////////////////////////////////////

module Layer1_Top #(
    parameter IMAGE_WIDTH = 28
)(
    input clk,
    input reset,

    input signed [7:0] pixel_input,
    input valid_input,

    input [71:0] filter_0_weights,
    input [71:0] filter_1_weights,
    input [71:0] filter_2_weights,
    input [71:0] filter_3_weights,
    input [71:0] filter_4_weights,
    input [71:0] filter_5_weights,

    output signed [7:0] layer1_output_0,
    output signed [7:0] layer1_output_1,
    output signed [7:0] layer1_output_2,
    output signed [7:0] layer1_output_3,
    output signed [7:0] layer1_output_4,
    output signed [7:0] layer1_output_5,
    
    output layer1_valid_output
);

    wire signed [19:0] convolution_0, convolution_1, convolution_2, convolution_3, convolution_4, convolution_5;     
    wire signed [19:0] relu_0, relu_1, relu_2, relu_3, relu_4, relu_5;     
    wire signed [19:0] pooling_0, pooling_1, pooling_2, pooling_3, pooling_4, pooling_5;     
    wire convolution_valid;
    wire [5:0] pooling_valid;

    Conv1_Layer #(.IMAGE_WIDTH(IMAGE_WIDTH)) convolution1_instance (
        .clk(clk), .reset(reset), .pixel_input(pixel_input), .valid_input(valid_input),
        .filter_0_weights(filter_0_weights), .filter_1_weights(filter_1_weights), .filter_2_weights(filter_2_weights),
        .filter_3_weights(filter_3_weights), .filter_4_weights(filter_4_weights), .filter_5_weights(filter_5_weights),
        .convolution_output_0(convolution_0), .convolution_output_1(convolution_1), .convolution_output_2(convolution_2), 
        .convolution_output_3(convolution_3), .convolution_output_4(convolution_4), .convolution_output_5(convolution_5),
        .valid_output(convolution_valid)
    );

    ReLU relu_instance_0 (.data_input(convolution_0), .data_output(relu_0));
    Max_Pool1 #(.IN_WIDTH(26), .DATA_WIDTH(20)) pooling_instance_0 (.clk(clk), .reset(reset), .data_input(relu_0), .valid_input(convolution_valid), .data_output(pooling_0), .valid_output(pooling_valid[0]));
    
    ReLU relu_instance_1 (.data_input(convolution_1), .data_output(relu_1));
    Max_Pool1 #(.IN_WIDTH(26), .DATA_WIDTH(20)) pooling_instance_1 (.clk(clk), .reset(reset), .data_input(relu_1), .valid_input(convolution_valid), .data_output(pooling_1), .valid_output(pooling_valid[1]));
    
    ReLU relu_instance_2 (.data_input(convolution_2), .data_output(relu_2));
    Max_Pool1 #(.IN_WIDTH(26), .DATA_WIDTH(20)) pooling_instance_2 (.clk(clk), .reset(reset), .data_input(relu_2), .valid_input(convolution_valid), .data_output(pooling_2), .valid_output(pooling_valid[2]));
    
    ReLU relu_instance_3 (.data_input(convolution_3), .data_output(relu_3));
    Max_Pool1 #(.IN_WIDTH(26), .DATA_WIDTH(20)) pooling_instance_3 (.clk(clk), .reset(reset), .data_input(relu_3), .valid_input(convolution_valid), .data_output(pooling_3), .valid_output(pooling_valid[3]));
    
    ReLU relu_instance_4 (.data_input(convolution_4), .data_output(relu_4));
    Max_Pool1 #(.IN_WIDTH(26), .DATA_WIDTH(20)) pooling_instance_4 (.clk(clk), .reset(reset), .data_input(relu_4), .valid_input(convolution_valid), .data_output(pooling_4), .valid_output(pooling_valid[4]));
    
    ReLU relu_instance_5 (.data_input(convolution_5), .data_output(relu_5));
    Max_Pool1 #(.IN_WIDTH(26), .DATA_WIDTH(20)) pooling_instance_5 (.clk(clk), .reset(reset), .data_input(relu_5), .valid_input(convolution_valid), .data_output(pooling_5), .valid_output(pooling_valid[5]));

    assign layer1_valid_output = pooling_valid[0];

    function signed [7:0] quantize;
        input signed [19:0] value;
        reg signed [19:0] rounded;
        begin
            rounded = (value + 32) >>> 6; 
            if (rounded > 127) quantize = 127;
            else if (rounded < -128) quantize = -128;
            else quantize = rounded[7:0];
        end
    endfunction

    assign layer1_output_0 = quantize(pooling_0);
    assign layer1_output_1 = quantize(pooling_1);
    assign layer1_output_2 = quantize(pooling_2);
    assign layer1_output_3 = quantize(pooling_3);
    assign layer1_output_4 = quantize(pooling_4);
    assign layer1_output_5 = quantize(pooling_5);

endmodule
