`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: Argmax
// Description: Finds the index (0-9) of the maximum value from Fully Connected Layer 3 output.
//////////////////////////////////////////////////////////////////////////////////

module Argmax(
    input clk,
    input reset,
    
    input signed [7:0] data_input,
    input valid_input,
    input [7:0] neuron_count, 
    
    output reg [3:0] prediction,
    output reg done
);

    reg signed [7:0] maximum_value;
    reg [3:0] maximum_index;
    reg last_neuron_seen;

    always @(posedge clk) begin
        if (!reset) begin
            prediction <= 4'd0;
            done <= 1'b0;
            maximum_value <= 8'sh80; // -128
            maximum_index <= 4'd0;
            last_neuron_seen <= 1'b0;
        end else begin
            done <= 1'b0; 

            if (valid_input) begin
                if (neuron_count == 8'd0) begin
                    maximum_value <= data_input;
                    maximum_index <= 4'd0;
                end 
                else if (data_input > maximum_value) begin
                    maximum_value <= data_input;
                    maximum_index <= neuron_count[3:0];
                end
                
                if (neuron_count == 8'd9) begin
                    last_neuron_seen <= 1'b1;
                end
            end 
            else if (last_neuron_seen) begin
                prediction <= maximum_index;
                done <= 1'b1;
                last_neuron_seen <= 1'b0;
                maximum_value <= 8'sh80; 
            end
        end
    end

endmodule
