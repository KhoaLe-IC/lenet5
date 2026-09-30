`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: Conv2_Layer
// Fixed: Corrected port mapping for Multi_Channel_PE_6 (channelX_weights).
//////////////////////////////////////////////////////////////////////////////////

module Conv2_Layer #(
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

    output signed [23:0] convolution_output_0,  output signed [23:0] convolution_output_1,
    output signed [23:0] convolution_output_2,  output signed [23:0] convolution_output_3,
    output signed [23:0] convolution_output_4,  output signed [23:0] convolution_output_5,
    output signed [23:0] convolution_output_6,  output signed [23:0] convolution_output_7,
    output signed [23:0] convolution_output_8,  output signed [23:0] convolution_output_9,
    output signed [23:0] convolution_output_10, output signed [23:0] convolution_output_11,
    output signed [23:0] convolution_output_12, output signed [23:0] convolution_output_13,
    output signed [23:0] convolution_output_14, output signed [23:0] convolution_output_15,

    output valid_output
);

    wire [71:0] window [0:5];
    wire [5:0] window_valid_bus;

    genvar channel_index;
    generate
        for (channel_index = 0; channel_index < 6; channel_index = channel_index + 1) begin : window_generation_block
            wire signed [7:0] current_pixel = (channel_index==0)?input_channel_0 : (channel_index==1)?input_channel_1 : (channel_index==2)?input_channel_2 :
                                          (channel_index==3)?input_channel_3 : (channel_index==4)?input_channel_4 : input_channel_5;
            Window_Generator_3x3 #(
                .IMG_WIDTH(IMAGE_WIDTH)
            ) window_instance (
                .clk(clk), .reset(reset),
                .pixel_input(current_pixel), .valid_input(valid_input),
                .w00(window[channel_index][71:64]), .w01(window[channel_index][63:56]), .w02(window[channel_index][55:48]),
                .w10(window[channel_index][47:40]), .w11(window[channel_index][39:32]), .w12(window[channel_index][31:24]),
                .w20(window[channel_index][23:16]), .w21(window[channel_index][15:8]),  .w22(window[channel_index][7:0]),
                .window_valid_output(window_valid_bus[channel_index])
            );
        end
    endgenerate

    wire [431:0] all_weights [0:15];
    assign all_weights[0] = filter_0_weights;   assign all_weights[1] = filter_1_weights;
    assign all_weights[2] = filter_2_weights;   assign all_weights[3] = filter_3_weights;
    assign all_weights[4] = filter_4_weights;   assign all_weights[5] = filter_5_weights;
    assign all_weights[6] = filter_6_weights;   assign all_weights[7] = filter_7_weights;
    assign all_weights[8] = filter_8_weights;   assign all_weights[9] = filter_9_weights;
    assign all_weights[10] = filter_10_weights; assign all_weights[11] = filter_11_weights;
    assign all_weights[12] = filter_12_weights; assign all_weights[13] = filter_13_weights;
    assign all_weights[14] = filter_14_weights; assign all_weights[15] = filter_15_weights;

    wire signed [23:0] processing_element_results [0:15];

    genvar pe_index;
    generate
        for (pe_index = 0; pe_index < 16; pe_index = pe_index + 1) begin : processing_element_6channel_generation
            Multi_Channel_PE_6 processing_element_6channel_instance (
                .clk(clk), .reset(reset),
                .channel0_pixels(window[0]), .channel1_pixels(window[1]), .channel2_pixels(window[2]),
                .channel3_pixels(window[3]), .channel4_pixels(window[4]), .channel5_pixels(window[5]),
                .channel0_weights(all_weights[pe_index][431:360]), .channel1_weights(all_weights[pe_index][359:288]),
                .channel2_weights(all_weights[pe_index][287:216]), .channel3_weights(all_weights[pe_index][215:144]),
                .channel4_weights(all_weights[pe_index][143:72]),  .channel5_weights(all_weights[pe_index][71:0]),
                .multi_channel_output(processing_element_results[pe_index])
            );
        end
    endgenerate

    assign convolution_output_0 = processing_element_results[0];   assign convolution_output_1 = processing_element_results[1];
    assign convolution_output_2 = processing_element_results[2];   assign convolution_output_3 = processing_element_results[3];
    assign convolution_output_4 = processing_element_results[4];   assign convolution_output_5 = processing_element_results[5];
    assign convolution_output_6 = processing_element_results[6];   assign convolution_output_7 = processing_element_results[7];
    assign convolution_output_8 = processing_element_results[8];   assign convolution_output_9 = processing_element_results[9];
    assign convolution_output_10 = processing_element_results[10]; assign convolution_output_11 = processing_element_results[11];
    assign convolution_output_12 = processing_element_results[12]; assign convolution_output_13 = processing_element_results[13];
    assign convolution_output_14 = processing_element_results[14]; assign convolution_output_15 = processing_element_results[15];

    reg [7:0] valid_pipeline;
    always @(posedge clk or negedge reset) begin
        if (!reset) valid_pipeline <= 8'b0;
        else valid_pipeline <= {valid_pipeline[6:0], window_valid_bus[0]};
    end
    assign valid_output = valid_pipeline[7];

endmodule
