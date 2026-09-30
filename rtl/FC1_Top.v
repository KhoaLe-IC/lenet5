`timescale 1ns / 1ps

module FC1_Top #(
    parameter NUM_INPUTS = 400,
    parameter NUM_NEURONS = 120
)(
    input clk,
    input reset,
    input signed [7:0] input_0,  input signed [7:0] input_1,  input signed [7:0] input_2,  input signed [7:0] input_3,
    input signed [7:0] input_4,  input signed [7:0] input_5,  input signed [7:0] input_6,  input signed [7:0] input_7,
    input signed [7:0] input_8,  input signed [7:0] input_9,  input signed [7:0] input_10, input signed [7:0] input_11,
    input signed [7:0] input_12, input signed [7:0] input_13, input signed [7:0] input_14, input signed [7:0] input_15,
    input valid_input,
    output signed [7:0] fully_connected1_output,
    output fully_connected1_valid,
    output [6:0] neuron_count
);

    wire signed [7:0] pixel_data;
    wire [8:0] pixel_address;
    wire buffer_ready;
    wire signed [7:0] weight_data;
    wire [15:0] weight_address;

    FC_Input_Buffer input_buffer_instance (
        .clk(clk), .reset(reset),
        .input_0(input_0),   .input_1(input_1),   .input_2(input_2),   .input_3(input_3),
        .input_4(input_4),   .input_5(input_5),   .input_6(input_6),   .input_7(input_7),
        .input_8(input_8),   .input_9(input_9),   .input_10(input_10), .input_11(input_11),
        .input_12(input_12), .input_13(input_13), .input_14(input_14), .input_15(input_15),
        .valid_input(valid_input), .read_address(pixel_address), .data_output(pixel_data), .buffer_ready(buffer_ready)
    );

    Single_Port_ROM #(
        .ADDRESS_WIDTH(16), .DATA_WIDTH(8), .DEPTH(48000), .INIT_FILE("fc1_weight.hex") 
    ) weight_read_only_memory_instance (
        .clk(clk), .address(weight_address), .data_out(weight_data)
    );

    FC1_Layer #(
        .NUM_INPUTS(NUM_INPUTS), .NUM_NEURONS(NUM_NEURONS)
    ) fully_connected1_control_instance (
        .clk(clk), .reset(reset),
        .pixel_data(pixel_data), .buffer_ready(buffer_ready), .pixel_address(pixel_address),
        .weight_data(weight_data), .weight_address(weight_address),
        .fully_connected_output(fully_connected1_output), .fully_connected_valid(fully_connected1_valid), .neuron_count(neuron_count)
    );

endmodule
