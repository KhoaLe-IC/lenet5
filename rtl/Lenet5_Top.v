`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: Lenet5_Top
// Fixed: Using simple filenames for Synthesis compatibility.
//////////////////////////////////////////////////////////////////////////////////

(* DONT_TOUCH = "yes" *)
module Lenet5_Top(
    input clk,
    input reset,
    input signed [7:0] pixel_input,
    input valid_input,
    output [3:0] prediction,
    output done
);

    // No paths here, just filenames
    wire [72*6-1:0] convolution1_weights_flattened;
    wire [72*96-1:0] convolution2_weights_flattened;

    Conv_Weights_ROM #(.DATA_WIDTH(72), .DEPTH(6), .INIT_FILE("conv1_weight.hex")) convolution1_read_only_memory (.clk(clk), .all_weights(convolution1_weights_flattened));
    Conv_Weights_ROM #(.DATA_WIDTH(72), .DEPTH(96), .INIT_FILE("conv2_weight.hex")) convolution2_read_only_memory (.clk(clk), .all_weights(convolution2_weights_flattened));

    wire signed [7:0] layer1_output [0:5];
    wire layer1_valid;
    wire signed [7:0] layer2_output [0:15];
    wire layer2_valid;
    wire signed [7:0] fully_connected1_output;
    wire fully_connected1_valid;
    wire signed [7:0] fully_connected2_output;
    wire fully_connected2_valid;
    wire signed [7:0] fully_connected3_output;
    wire fully_connected3_valid;
    wire [7:0] fully_connected3_neuron_index;

    Layer1_Top #(.IMAGE_WIDTH(28)) layer1_instance (
        .clk(clk), .reset(reset), .pixel_input(pixel_input), .valid_input(valid_input),
        .filter_0_weights(convolution1_weights_flattened[72*0 +: 72]), .filter_1_weights(convolution1_weights_flattened[72*1 +: 72]), .filter_2_weights(convolution1_weights_flattened[72*2 +: 72]),
        .filter_3_weights(convolution1_weights_flattened[72*3 +: 72]), .filter_4_weights(convolution1_weights_flattened[72*4 +: 72]), .filter_5_weights(convolution1_weights_flattened[72*5 +: 72]),
        .layer1_output_0(layer1_output[0]), .layer1_output_1(layer1_output[1]), .layer1_output_2(layer1_output[2]), .layer1_output_3(layer1_output[3]), .layer1_output_4(layer1_output[4]), .layer1_output_5(layer1_output[5]),
        .layer1_valid_output(layer1_valid)
    );

    wire [431:0] convolution2_weights [0:15];
    genvar filter_index;
    generate
        for (filter_index = 0; filter_index < 16; filter_index = filter_index + 1) begin
            assign convolution2_weights[filter_index] = {convolution2_weights_flattened[72*(filter_index*6+0) +: 72], convolution2_weights_flattened[72*(filter_index*6+1) +: 72], convolution2_weights_flattened[72*(filter_index*6+2) +: 72],
                                                        convolution2_weights_flattened[72*(filter_index*6+3) +: 72], convolution2_weights_flattened[72*(filter_index*6+4) +: 72], convolution2_weights_flattened[72*(filter_index*6+5) +: 72]};
        end
    endgenerate

    Layer2_Top #(.IMAGE_WIDTH(13)) layer2_instance (
        .clk(clk), .reset(reset), 
        .input_channel_0(layer1_output[0]), .input_channel_1(layer1_output[1]), .input_channel_2(layer1_output[2]), 
        .input_channel_3(layer1_output[3]), .input_channel_4(layer1_output[4]), .input_channel_5(layer1_output[5]), 
        .valid_input(layer1_valid),
        .filter_0_weights(convolution2_weights[0]),   .filter_1_weights(convolution2_weights[1]), .filter_2_weights(convolution2_weights[2]),   .filter_3_weights(convolution2_weights[3]),
        .filter_4_weights(convolution2_weights[4]),   .filter_5_weights(convolution2_weights[5]), .filter_6_weights(convolution2_weights[6]),   .filter_7_weights(convolution2_weights[7]),
        .filter_8_weights(convolution2_weights[8]),   .filter_9_weights(convolution2_weights[9]), .filter_10_weights(convolution2_weights[10]), .filter_11_weights(convolution2_weights[11]),
        .filter_12_weights(convolution2_weights[12]), .filter_13_weights(convolution2_weights[13]), .filter_14_weights(convolution2_weights[14]), .filter_15_weights(convolution2_weights[15]),
        .layer2_output_0(layer2_output[0]),   .layer2_output_1(layer2_output[1]),   .layer2_output_2(layer2_output[2]),   .layer2_output_3(layer2_output[3]), .layer2_output_4(layer2_output[4]),   .layer2_output_5(layer2_output[5]),   .layer2_output_6(layer2_output[6]),   .layer2_output_7(layer2_output[7]),
        .layer2_output_8(layer2_output[8]),   .layer2_output_9(layer2_output[9]),   .layer2_output_10(layer2_output[10]), .layer2_output_11(layer2_output[11]), .layer2_output_12(layer2_output[12]), .layer2_output_13(layer2_output[13]), .layer2_output_14(layer2_output[14]), .layer2_output_15(layer2_output[15]),
        .layer2_valid_output(layer2_valid)
    );

    FC1_Top #(.NUM_INPUTS(400), .NUM_NEURONS(120)) fc1_instance (
        .clk(clk), .reset(reset), 
        .input_0(layer2_output[0]),   .input_1(layer2_output[1]),   .input_2(layer2_output[2]),   .input_3(layer2_output[3]), 
        .input_4(layer2_output[4]),   .input_5(layer2_output[5]),   .input_6(layer2_output[6]),   .input_7(layer2_output[7]),
        .input_8(layer2_output[8]),   .input_9(layer2_output[9]),   .input_10(layer2_output[10]), .input_11(layer2_output[11]), 
        .input_12(layer2_output[12]), .input_13(layer2_output[13]), .input_14(layer2_output[14]), .input_15(layer2_output[15]),
        .valid_input(layer2_valid), .fully_connected1_output(fully_connected1_output), .fully_connected1_valid(fully_connected1_valid), .neuron_count()
    );

    FC2_Top #(.NUM_INPUTS(120), .NUM_NEURONS(84)) fc2_instance (.clk(clk), .reset(reset), .fully_connected1_input(fully_connected1_output), .fully_connected1_valid(fully_connected1_valid), .fully_connected2_output(fully_connected2_output), .fully_connected2_valid(fully_connected2_valid), .neuron_count());
    FC3_Top #(.NUM_INPUTS(84), .NUM_NEURONS(10)) fc3_instance (.clk(clk), .reset(reset), .fully_connected2_input(fully_connected2_output), .fully_connected2_valid(fully_connected2_valid), .fully_connected3_output(fully_connected3_output), .fully_connected3_valid(fully_connected3_valid), .neuron_count(fully_connected3_neuron_index));
    Argmax argmax_instance (.clk(clk), .reset(reset), .data_input(fully_connected3_output), .valid_input(fully_connected3_valid), .neuron_count(fully_connected3_neuron_index), .prediction(prediction), .done(done));

endmodule
