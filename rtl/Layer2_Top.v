`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: Layer2_Top
// Fixed: Corrected port mapping for Max_Pool1 and Conv2_Layer.
//////////////////////////////////////////////////////////////////////////////////

module Layer2_Top #(
    parameter IMAGE_WIDTH = 13
)(
    input clk,
    input reset,

    input signed [7:0] input_channel_0, input_channel_1, input_channel_2, input_channel_3, input_channel_4, input_channel_5,
    input valid_input,

    input [431:0] filter_0_weights,  input [431:0] filter_1_weights,
    input [431:0] filter_2_weights,  input [431:0] filter_3_weights,
    input [431:0] filter_4_weights,  input [431:0] filter_5_weights,
    input [431:0] filter_6_weights,  input [431:0] filter_7_weights,
    input [431:0] filter_8_weights,  input [431:0] filter_9_weights,
    input [431:0] filter_10_weights, input [431:0] filter_11_weights,
    input [431:0] filter_12_weights, input [431:0] filter_13_weights,
    input [431:0] filter_14_weights, input [431:0] filter_15_weights,

    output signed [7:0] layer2_output_0,  output signed [7:0] layer2_output_1,
    output signed [7:0] layer2_output_2,  output signed [7:0] layer2_output_3,
    output signed [7:0] layer2_output_4,  output signed [7:0] layer2_output_5,
    output signed [7:0] layer2_output_6,  output signed [7:0] layer2_output_7,
    output signed [7:0] layer2_output_8,  output signed [7:0] layer2_output_9,
    output signed [7:0] layer2_output_10, output signed [7:0] layer2_output_11,
    output signed [7:0] layer2_output_12, output signed [7:0] layer2_output_13,
    output signed [7:0] layer2_output_14, output signed [7:0] layer2_output_15,

    output layer2_valid_output
);

    wire signed [23:0] convolution_0, convolution_1, convolution_2, convolution_3, convolution_4, convolution_5, convolution_6, convolution_7, convolution_8, convolution_9, convolution_10, convolution_11, convolution_12, convolution_13, convolution_14, convolution_15;
    wire convolution_valid;
    wire signed [23:0] pooling_0, pooling_1, pooling_2, pooling_3, pooling_4, pooling_5, pooling_6, pooling_7, pooling_8, pooling_9, pooling_10, pooling_11, pooling_12, pooling_13, pooling_14, pooling_15;
    wire [15:0] pooling_valid;

    Conv2_Layer #(
        .IMAGE_WIDTH(IMAGE_WIDTH)
    ) convolution2_instance (
        .clk(clk), .reset(reset), 
        .input_channel_0(input_channel_0), .input_channel_1(input_channel_1), .input_channel_2(input_channel_2), 
        .input_channel_3(input_channel_3), .input_channel_4(input_channel_4), .input_channel_5(input_channel_5),
        .valid_input(valid_input),
        .filter_0_weights(filter_0_weights),   .filter_1_weights(filter_1_weights),
        .filter_2_weights(filter_2_weights),   .filter_3_weights(filter_3_weights),
        .filter_4_weights(filter_4_weights),   .filter_5_weights(filter_5_weights),
        .filter_6_weights(filter_6_weights),   .filter_7_weights(filter_7_weights),
        .filter_8_weights(filter_8_weights),   .filter_9_weights(filter_9_weights),
        .filter_10_weights(filter_10_weights), .filter_11_weights(filter_11_weights),
        .filter_12_weights(filter_12_weights), .filter_13_weights(filter_13_weights),
        .filter_14_weights(filter_14_weights), .filter_15_weights(filter_15_weights),
        .convolution_output_0(convolution_0),   .convolution_output_1(convolution_1),   .convolution_output_2(convolution_2),   .convolution_output_3(convolution_3),
        .convolution_output_4(convolution_4),   .convolution_output_5(convolution_5),   .convolution_output_6(convolution_6),   .convolution_output_7(convolution_7),
        .convolution_output_8(convolution_8),   .convolution_output_9(convolution_9),   .convolution_output_10(convolution_10), .convolution_output_11(convolution_11),
        .convolution_output_12(convolution_12), .convolution_output_13(convolution_13), .convolution_output_14(convolution_14), .convolution_output_15(convolution_15),
        .valid_output(convolution_valid)
    );

    function signed [23:0] relu;
        input signed [23:0] data;
        begin relu = (data > 0) ? data : 24'd0; end
    endfunction

    Max_Pool1 #(.IN_WIDTH(11), .DATA_WIDTH(24)) pooling_instance_0 (.clk(clk), .reset(reset), .data_input(relu(convolution_0)), .valid_input(convolution_valid), .data_output(pooling_0), .valid_output(pooling_valid[0]));
    Max_Pool1 #(.IN_WIDTH(11), .DATA_WIDTH(24)) pooling_instance_1 (.clk(clk), .reset(reset), .data_input(relu(convolution_1)), .valid_input(convolution_valid), .data_output(pooling_1), .valid_output(pooling_valid[1]));
    Max_Pool1 #(.IN_WIDTH(11), .DATA_WIDTH(24)) pooling_instance_2 (.clk(clk), .reset(reset), .data_input(relu(convolution_2)), .valid_input(convolution_valid), .data_output(pooling_2), .valid_output(pooling_valid[2]));
    Max_Pool1 #(.IN_WIDTH(11), .DATA_WIDTH(24)) pooling_instance_3 (.clk(clk), .reset(reset), .data_input(relu(convolution_3)), .valid_input(convolution_valid), .data_output(pooling_3), .valid_output(pooling_valid[3]));
    Max_Pool1 #(.IN_WIDTH(11), .DATA_WIDTH(24)) pooling_instance_4 (.clk(clk), .reset(reset), .data_input(relu(convolution_4)), .valid_input(convolution_valid), .data_output(pooling_4), .valid_output(pooling_valid[4]));
    Max_Pool1 #(.IN_WIDTH(11), .DATA_WIDTH(24)) pooling_instance_5 (.clk(clk), .reset(reset), .data_input(relu(convolution_5)), .valid_input(convolution_valid), .data_output(pooling_5), .valid_output(pooling_valid[5]));
    Max_Pool1 #(.IN_WIDTH(11), .DATA_WIDTH(24)) pooling_instance_6 (.clk(clk), .reset(reset), .data_input(relu(convolution_6)), .valid_input(convolution_valid), .data_output(pooling_6), .valid_output(pooling_valid[6]));
    Max_Pool1 #(.IN_WIDTH(11), .DATA_WIDTH(24)) pooling_instance_7 (.clk(clk), .reset(reset), .data_input(relu(convolution_7)), .valid_input(convolution_valid), .data_output(pooling_7), .valid_output(pooling_valid[7]));
    Max_Pool1 #(.IN_WIDTH(11), .DATA_WIDTH(24)) pooling_instance_8 (.clk(clk), .reset(reset), .data_input(relu(convolution_8)), .valid_input(convolution_valid), .data_output(pooling_8), .valid_output(pooling_valid[8]));
    Max_Pool1 #(.IN_WIDTH(11), .DATA_WIDTH(24)) pooling_instance_9 (.clk(clk), .reset(reset), .data_input(relu(convolution_9)), .valid_input(convolution_valid), .data_output(pooling_9), .valid_output(pooling_valid[9]));
    Max_Pool1 #(.IN_WIDTH(11), .DATA_WIDTH(24)) pooling_instance_10 (.clk(clk), .reset(reset), .data_input(relu(convolution_10)), .valid_input(convolution_valid), .data_output(pooling_10), .valid_output(pooling_valid[10]));
    Max_Pool1 #(.IN_WIDTH(11), .DATA_WIDTH(24)) pooling_instance_11 (.clk(clk), .reset(reset), .data_input(relu(convolution_11)), .valid_input(convolution_valid), .data_output(pooling_11), .valid_output(pooling_valid[11]));
    Max_Pool1 #(.IN_WIDTH(11), .DATA_WIDTH(24)) pooling_instance_12 (.clk(clk), .reset(reset), .data_input(relu(convolution_12)), .valid_input(convolution_valid), .data_output(pooling_12), .valid_output(pooling_valid[12]));
    Max_Pool1 #(.IN_WIDTH(11), .DATA_WIDTH(24)) pooling_instance_13 (.clk(clk), .reset(reset), .data_input(relu(convolution_13)), .valid_input(convolution_valid), .data_output(pooling_13), .valid_output(pooling_valid[13]));
    Max_Pool1 #(.IN_WIDTH(11), .DATA_WIDTH(24)) pooling_instance_14 (.clk(clk), .reset(reset), .data_input(relu(convolution_14)), .valid_input(convolution_valid), .data_output(pooling_14), .valid_output(pooling_valid[14]));
    Max_Pool1 #(.IN_WIDTH(11), .DATA_WIDTH(24)) pooling_instance_15 (.clk(clk), .reset(reset), .data_input(relu(convolution_15)), .valid_input(convolution_valid), .data_output(pooling_15), .valid_output(pooling_valid[15]));

    assign layer2_valid_output = pooling_valid[0];

    function signed [7:0] quantize;
        input signed [23:0] value;
        reg signed [23:0] rounded;
        begin
            rounded = (value + 24'sd32) >>> 6;
            if (rounded > 127) quantize = 127;
            else if (rounded < -128) quantize = -128;
            else quantize = rounded[7:0];
        end
    endfunction

    assign layer2_output_0 = quantize(pooling_0);   assign layer2_output_1 = quantize(pooling_1);
    assign layer2_output_2 = quantize(pooling_2);   assign layer2_output_3 = quantize(pooling_3);
    assign layer2_output_4 = quantize(pooling_4);   assign layer2_output_5 = quantize(pooling_5);
    assign layer2_output_6 = quantize(pooling_6);   assign layer2_output_7 = quantize(pooling_7);
    assign layer2_output_8 = quantize(pooling_8);   assign layer2_output_9 = quantize(pooling_9);
    assign layer2_output_10 = quantize(pooling_10); assign layer2_output_11 = quantize(pooling_11);
    assign layer2_output_12 = quantize(pooling_12); assign layer2_output_13 = quantize(pooling_13);
    assign layer2_output_14 = quantize(pooling_14); assign layer2_output_15 = quantize(pooling_15);

endmodule
