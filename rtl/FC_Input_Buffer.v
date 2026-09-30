`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: FC_Input_Buffer
// Description: Collects 16 parallel channels from Layer 2 (400 pixels total)
//              and flattens them for sequential access by FC layers.
//////////////////////////////////////////////////////////////////////////////////

module FC_Input_Buffer(
    input clk,
    input reset,
    
    input signed [7:0] input_0,  input signed [7:0] input_1,  input signed [7:0] input_2,  input signed [7:0] input_3,
    input signed [7:0] input_4,  input signed [7:0] input_5,  input signed [7:0] input_6,  input signed [7:0] input_7,
    input signed [7:0] input_8,  input signed [7:0] input_9,  input signed [7:0] input_10, input signed [7:0] input_11,
    input signed [7:0] input_12, input signed [7:0] input_13, input signed [7:0] input_14, input signed [7:0] input_15,
    input valid_input,

    input [8:0] read_address,
    output signed [7:0] data_output,
    output reg buffer_ready
);

    reg signed [7:0] memory [0:399];
    reg [4:0] pixel_count; 
    
    always @(posedge clk or negedge reset) begin
        if (!reset) begin
            pixel_count <= 0;
            buffer_ready <= 0;
        end 
        else if (valid_input && !buffer_ready) begin
            memory[0*25   + pixel_count] <= input_0;
            memory[1*25   + pixel_count] <= input_1;
            memory[2*25   + pixel_count] <= input_2;
            memory[3*25   + pixel_count] <= input_3;
            memory[4*25   + pixel_count] <= input_4;
            memory[5*25   + pixel_count] <= input_5;
            memory[6*25   + pixel_count] <= input_6;
            memory[7*25   + pixel_count] <= input_7;
            memory[8*25   + pixel_count] <= input_8;
            memory[9*25   + pixel_count] <= input_9;
            memory[10*25  + pixel_count] <= input_10;
            memory[11*25  + pixel_count] <= input_11;
            memory[12*25  + pixel_count] <= input_12;
            memory[13*25  + pixel_count] <= input_13;
            memory[14*25  + pixel_count] <= input_14;
            memory[15*25  + pixel_count] <= input_15;

            if (pixel_count == 24) begin
                buffer_ready <= 1;
                pixel_count <= 0;
            end else begin
                pixel_count <= pixel_count + 1;
            end
        end
    end

    assign data_output = memory[read_address];

endmodule
