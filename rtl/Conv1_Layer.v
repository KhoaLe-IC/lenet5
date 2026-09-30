`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: Conv1_Layer
// Fixed: Using clk for ports and window generator instance.
//////////////////////////////////////////////////////////////////////////////////

module Conv1_Layer #(
    parameter IMAGE_WIDTH = 28
)(
    input clk,
    input reset,

    input signed [7:0] pixel_input,
    input valid_input,

    input signed [71:0] filter_0_weights,
    input signed [71:0] filter_1_weights,
    input signed [71:0] filter_2_weights,
    input signed [71:0] filter_3_weights,
    input signed [71:0] filter_4_weights,
    input signed [71:0] filter_5_weights,

    output signed [19:0] convolution_output_0,
    output signed [19:0] convolution_output_1,
    output signed [19:0] convolution_output_2,
    output signed [19:0] convolution_output_3,
    output signed [19:0] convolution_output_4,
    output signed [19:0] convolution_output_5,

    output valid_output
);

    wire signed [7:0] window_00, window_01, window_02;
    wire signed [7:0] window_10, window_11, window_12;
    wire signed [7:0] window_20, window_21, window_22;
    wire window_valid;

    Window_Generator_3x3 #(
        .IMG_WIDTH(IMAGE_WIDTH)
    ) window_generator_instance (
        .clk(clk),
        .reset(reset),
        .pixel_input(pixel_input),
        .valid_input(valid_input), 
        .w00(window_00), .w01(window_01), .w02(window_02),
        .w10(window_10), .w11(window_11), .w12(window_12),
        .w20(window_20), .w21(window_21), .w22(window_22),
        .window_valid_output(window_valid)
    );

    Processing_Element processing_element_instance_0 (
        .clk(clk), .reset(reset),
        .pixel0(window_00), .pixel1(window_01), .pixel2(window_02),
        .pixel3(window_10), .pixel4(window_11), .pixel5(window_12),
        .pixel6(window_20), .pixel7(window_21), .pixel8(window_22),
        .weight0(filter_0_weights[71:64]), .weight1(filter_0_weights[63:56]), .weight2(filter_0_weights[55:48]),
        .weight3(filter_0_weights[47:40]), .weight4(filter_0_weights[39:32]), .weight5(filter_0_weights[31:24]),
        .weight6(filter_0_weights[23:16]), .weight7(filter_0_weights[15:8]), .weight8(filter_0_weights[7:0]),
        .processing_element_output(convolution_output_0)
    );

    Processing_Element processing_element_instance_1 (
        .clk(clk), .reset(reset),
        .pixel0(window_00), .pixel1(window_01), .pixel2(window_02),
        .pixel3(window_10), .pixel4(window_11), .pixel5(window_12),
        .pixel6(window_20), .pixel7(window_21), .pixel8(window_22),
        .weight0(filter_1_weights[71:64]), .weight1(filter_1_weights[63:56]), .weight2(filter_1_weights[55:48]),
        .weight3(filter_1_weights[47:40]), .weight4(filter_1_weights[39:32]), .weight5(filter_1_weights[31:24]),
        .weight6(filter_1_weights[23:16]), .weight7(filter_1_weights[15:8]), .weight8(filter_1_weights[7:0]),
        .processing_element_output(convolution_output_1)
    );

    Processing_Element processing_element_instance_2 (
        .clk(clk), .reset(reset),
        .pixel0(window_00), .pixel1(window_01), .pixel2(window_02),
        .pixel3(window_10), .pixel4(window_11), .pixel5(window_12),
        .pixel6(window_20), .pixel7(window_21), .pixel8(window_22),
        .weight0(filter_2_weights[71:64]), .weight1(filter_2_weights[63:56]), .weight2(filter_2_weights[55:48]),
        .weight3(filter_2_weights[47:40]), .weight4(filter_2_weights[39:32]), .weight5(filter_2_weights[31:24]),
        .weight6(filter_2_weights[23:16]), .weight7(filter_2_weights[15:8]), .weight8(filter_2_weights[7:0]),
        .processing_element_output(convolution_output_2)
    );

    Processing_Element processing_element_instance_3 (
        .clk(clk), .reset(reset),
        .pixel0(window_00), .pixel1(window_01), .pixel2(window_02),
        .pixel3(window_10), .pixel4(window_11), .pixel5(window_12),
        .pixel6(window_20), .pixel7(window_21), .pixel8(window_22),
        .weight0(filter_3_weights[71:64]), .weight1(filter_3_weights[63:56]), .weight2(filter_3_weights[55:48]),
        .weight3(filter_3_weights[47:40]), .weight4(filter_3_weights[39:32]), .weight5(filter_3_weights[31:24]),
        .weight6(filter_3_weights[23:16]), .weight7(filter_3_weights[15:8]), .weight8(filter_3_weights[7:0]),
        .processing_element_output(convolution_output_3)
    );

    Processing_Element processing_element_instance_4 (
        .clk(clk), .reset(reset),
        .pixel0(window_00), .pixel1(window_01), .pixel2(window_02),
        .pixel3(window_10), .pixel4(window_11), .pixel5(window_12),
        .pixel6(window_20), .pixel7(window_21), .pixel8(window_22),
        .weight0(filter_4_weights[71:64]), .weight1(filter_4_weights[63:56]), .weight2(filter_4_weights[55:48]),
        .weight3(filter_4_weights[47:40]), .weight4(filter_4_weights[39:32]), .weight5(filter_4_weights[31:24]),
        .weight6(filter_4_weights[23:16]), .weight7(filter_4_weights[15:8]), .weight8(filter_4_weights[7:0]),
        .processing_element_output(convolution_output_4)
    );

    Processing_Element processing_element_instance_5 (
        .clk(clk), .reset(reset),
        .pixel0(window_00), .pixel1(window_01), .pixel2(window_02),
        .pixel3(window_10), .pixel4(window_11), .pixel5(window_12),
        .pixel6(window_20), .pixel7(window_21), .pixel8(window_22),
        .weight0(filter_5_weights[71:64]), .weight1(filter_5_weights[63:56]), .weight2(filter_5_weights[55:48]),
        .weight3(filter_5_weights[47:40]), .weight4(filter_5_weights[39:32]), .weight5(filter_5_weights[31:24]),
        .weight6(filter_5_weights[23:16]), .weight7(filter_5_weights[15:8]), .weight8(filter_5_weights[7:0]),
        .processing_element_output(convolution_output_5)
    );

    reg [4:0] valid_delay_pipeline;
    always @(posedge clk or negedge reset) begin 
        if (!reset) valid_delay_pipeline <= 0;
        else valid_delay_pipeline <= {valid_delay_pipeline[3:0], window_valid};
    end

    assign valid_output = valid_delay_pipeline[4];

endmodule
