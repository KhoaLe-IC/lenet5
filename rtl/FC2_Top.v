`timescale 1ns/1ps

module FC2_Top #(
    parameter NUM_INPUTS = 120,
    parameter NUM_NEURONS = 84
)(
    input clk,
    input reset,
    input signed [7:0] fully_connected1_input,
    input fully_connected1_valid,
    output signed [7:0] fully_connected2_output,
    output fully_connected2_valid,
    output [7:0] neuron_count
);

    wire signed [7:0] pixel_data;
    wire [6:0] pixel_address;
    wire buffer_ready;
    wire signed [7:0] weight_data;
    wire [13:0] weight_address;

    FC_Intermediate_Buffer #(
        .NUM_VALS(NUM_INPUTS), .ADDRESS_WIDTH(7)
    ) input_buffer_instance (
        .clk(clk), .reset(reset), .data_input(fully_connected1_input), .valid_input(fully_connected1_valid),
        .read_address(pixel_address), .data_output(pixel_data), .buffer_ready(buffer_ready)
    );

    Single_Port_ROM #(
        .ADDRESS_WIDTH(14), .DATA_WIDTH(8), .DEPTH(10080), .INIT_FILE("fc2_weight.hex")
    ) weight_read_only_memory_instance (
        .clk(clk), .address(weight_address), .data_out(weight_data)
    );

    FC_General_Layer #(
        .NUM_INPUTS(NUM_INPUTS), .NUM_NEURONS(NUM_NEURONS), .ADDRESS_WIDTH_INPUT(7), .ADDRESS_WIDTH_WEIGHT(14), .USE_RELU(1)
    ) fully_connected2_logic_instance (
        .clk(clk), .reset(reset),
        .pixel_data(pixel_data), .buffer_ready(buffer_ready), .pixel_address(pixel_address),
        .weight_data(weight_data), .weight_address(weight_address),
        .fully_connected_output(fully_connected2_output), .fully_connected_valid(fully_connected2_valid), .neuron_count(neuron_count) 
    );

endmodule
