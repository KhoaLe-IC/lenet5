`timescale 1ns / 1ps

module FC3_Top #(
    parameter NUM_INPUTS = 84,
    parameter NUM_NEURONS = 10
)(
    input clk,
    input reset,
    input signed [7:0] fully_connected2_input,
    input fully_connected2_valid,
    output signed [7:0] fully_connected3_output,
    output fully_connected3_valid,
    output [7:0] neuron_count
);

    wire signed [7:0] pixel_data;
    wire [6:0] pixel_address;
    wire buffer_ready;
    wire signed [7:0] weight_data;
    wire [9:0] weight_address;

    FC_Intermediate_Buffer #(
        .NUM_VALS(84), .ADDRESS_WIDTH(7)
    ) input_buffer_instance (
        .clk(clk), .reset(reset), .data_input(fully_connected2_input), .valid_input(fully_connected2_valid),
        .read_address(pixel_address), .data_output(pixel_data), .buffer_ready(buffer_ready)
    );

    Single_Port_ROM #(
        .ADDRESS_WIDTH(10), .DATA_WIDTH(8), .DEPTH(840), .INIT_FILE("fc3_weight.hex") 
    ) weight_read_only_memory_instance (
        .clk(clk), .address(weight_address), .data_out(weight_data)
    );

    FC_General_Layer #(
        .NUM_INPUTS(84), .NUM_NEURONS(10), .ADDRESS_WIDTH_INPUT(7), .ADDRESS_WIDTH_WEIGHT(10), .USE_RELU(0) 
    ) fully_connected3_logic_instance (
        .clk(clk), .reset(reset),
        .pixel_data(pixel_data), .buffer_ready(buffer_ready), .pixel_address(pixel_address),
        .weight_data(weight_data), .weight_address(weight_address),
        .fully_connected_output(fully_connected3_output), .fully_connected_valid(fully_connected3_valid), .neuron_count(neuron_count)
    );

endmodule
