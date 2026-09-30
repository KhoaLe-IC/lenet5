`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/25/2026 01:46:46 PM
// Design Name: 
// Module Name: Pipelined_Adder_Tree
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module Pipelined_Adder_Tree(
    input clk,
    input reset, 
    input signed [15:0]in0,in1,in2,in3,in4,in5,in6,in7,in8, 
    output reg signed [19:0]final_sum
);

    reg signed [16:0]stage1_0, stage1_1, stage1_2, stage1_3;
    reg signed [15:0]stage1_delay_in8;

    always @(posedge clk or negedge reset) begin 
        if(!reset) begin 
            stage1_0 <= 0; stage1_1 <= 0; stage1_2 <= 0; stage1_3 <= 0;
            stage1_delay_in8 <= 0;
        end
        else begin 
            stage1_0 <= in0 + in1; 
            stage1_1 <= in2 + in3; 
            stage1_2 <= in4 + in5; 
            stage1_3 <= in6 + in7; 
            stage1_delay_in8 <= in8;
        end
    end

    reg signed [17:0]stage2_0, stage2_1;
    reg signed [15:0]stage2_delay_in8;

    always @(posedge clk or negedge reset) begin 
        if(!reset) begin 
            stage2_0 <= 0; stage2_1 <= 0; stage2_delay_in8 <= 0;
        end
        else begin 
            stage2_0 <= stage1_0 + stage1_1;
            stage2_1 <= stage1_2 + stage1_3;
            stage2_delay_in8 <= stage1_delay_in8;
        end
    
    end

    reg signed [18:0]stage3_0;
    reg signed [15:0]stage3_delay_in8;

    always @(posedge clk or negedge reset) begin 
        if(!reset) begin 
            stage3_0 <= 0;
            stage3_delay_in8 <= 0;
        end
        else begin 
            stage3_0 <= stage2_0 + stage2_1;
            stage3_delay_in8 <= stage2_delay_in8;
        end
    end

    always @(posedge clk or negedge reset) begin 
        if(!reset) begin
            final_sum <= 0;
        end
        else final_sum <= stage3_delay_in8 + stage3_0;
    end
endmodule
