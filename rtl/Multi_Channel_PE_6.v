`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: Multi_Channel_PE_6
// Description: Processes 6 input channels (3x3 each) and sums them for Conv2
// Latency: Processing Element Latency (5) + Adder Tree Latency (3) = 8 clocks
//////////////////////////////////////////////////////////////////////////////////

module Multi_Channel_PE_6(
    input clk,
    input reset,
    
    input [71:0] channel0_pixels,
    input [71:0] channel1_pixels,
    input [71:0] channel2_pixels,
    input [71:0] channel3_pixels,
    input [71:0] channel4_pixels,
    input [71:0] channel5_pixels,
    
    input [71:0] channel0_weights,
    input [71:0] channel1_weights,
    input [71:0] channel2_weights,
    input [71:0] channel3_weights,
    input [71:0] channel4_weights,
    input [71:0] channel5_weights,
    
    output reg signed [23:0] multi_channel_output
);

    wire signed [19:0] processing_element_output [0:5];

    generate
        genvar index;
        for (index = 0; index < 6; index = index + 1) begin : processing_element_generation
            wire [71:0] current_pixels  = (index==0) ? channel0_pixels  : (index==1) ? channel1_pixels  : (index==2) ? channel2_pixels  :
                                          (index==3) ? channel3_pixels  : (index==4) ? channel4_pixels  : channel5_pixels;
            wire [71:0] current_weights = (index==0) ? channel0_weights : (index==1) ? channel1_weights : (index==2) ? channel2_weights :
                                          (index==3) ? channel3_weights : (index==4) ? channel4_weights : channel5_weights;
            
            Processing_Element processing_element_instance (
                .clk(clk),
                .reset(reset),
                .pixel0(current_pixels[71:64]), .pixel1(current_pixels[63:56]), .pixel2(current_pixels[55:48]),
                .pixel3(current_pixels[47:40]), .pixel4(current_pixels[39:32]), .pixel5(current_pixels[31:24]),
                .pixel6(current_pixels[23:16]), .pixel7(current_pixels[15:8]),  .pixel8(current_pixels[7:0]),
                
                .weight0(current_weights[71:64]), .weight1(current_weights[63:56]), .weight2(current_weights[55:48]),
                .weight3(current_weights[47:40]), .weight4(current_weights[39:32]), .weight5(current_weights[31:24]),
                .weight6(current_weights[23:16]), .weight7(current_weights[15:8]),  .weight8(current_weights[7:0]),
                
                .processing_element_output(processing_element_output[index])
            );
        end
    endgenerate

    reg signed [20:0] stage1_sum0, stage1_sum1, stage1_sum2;
    reg signed [21:0] stage2_sum0;
    reg signed [20:0] stage2_delay_stage1_sum2;
    
    always @(posedge clk or negedge reset) begin
        if (!reset) begin
            stage1_sum0 <= 0; stage1_sum1 <= 0; stage1_sum2 <= 0;
            stage2_sum0 <= 0; stage2_delay_stage1_sum2 <= 0;
            multi_channel_output <= 0;
        end else begin
            stage1_sum0 <= processing_element_output[0] + processing_element_output[1];
            stage1_sum1 <= processing_element_output[2] + processing_element_output[3];
            stage1_sum2 <= processing_element_output[4] + processing_element_output[5];
            
            stage2_sum0 <= stage1_sum0 + stage1_sum1;
            stage2_delay_stage1_sum2 <= stage1_sum2;
            
            multi_channel_output <= stage2_sum0 + stage2_delay_stage1_sum2;
        end
    end

endmodule
