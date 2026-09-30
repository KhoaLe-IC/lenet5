`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: Max_Pool1
// Description: 2x2 Max Pooling with Stride 2 for LeNet-5
// Input: 26x26, Output: 13x13
//////////////////////////////////////////////////////////////////////////////////

module Max_Pool1 #(
    parameter IN_WIDTH = 26,
    parameter DATA_WIDTH = 20
)(
    input clk,
    input reset,
    input signed [DATA_WIDTH-1:0] data_input,
    input valid_input,

    output reg signed [DATA_WIDTH-1:0] data_output,
    output reg valid_output
);

    reg signed [DATA_WIDTH-1:0] line_buffer [0:(IN_WIDTH/2)-1];
    
    reg [5:0] row_count; 
    reg [5:0] column_count; 
    
    reg signed [DATA_WIDTH-1:0] row_maximum_register; 
    integer index;

    always @(posedge clk or negedge reset) begin
        if (!reset) begin
            row_count <= 0;
            column_count <= 0;
            data_output <= 0;
            valid_output <= 0;
            row_maximum_register <= 0;
            for (index = 0; index < IN_WIDTH/2; index = index + 1) begin
                line_buffer[index] <= 0;
            end
        end 
        else if (valid_input) begin
            if (column_count == IN_WIDTH - 1) begin
                column_count <= 0;
                if (row_count == IN_WIDTH - 1) row_count <= 0;
                else row_count <= row_count + 1;  
            end else begin
                column_count <= column_count + 1;
            end

            if (row_count[0] == 1'b0) begin 
                valid_output <= 1'b0;
                if (column_count[0] == 1'b0) begin 
                    row_maximum_register <= data_input;
                end 
                else begin 
                    if (data_input > row_maximum_register)
                        line_buffer[column_count >> 1] <= data_input;
                    else
                        line_buffer[column_count >> 1] <= row_maximum_register;
                end
            end 
            else begin 
                if (column_count[0] == 1'b0) begin 
                    row_maximum_register <= data_input;
                    valid_output <= 1'b0;
                end 
                else begin 
                    if (data_input > row_maximum_register) begin
                        if (data_input > line_buffer[column_count >> 1])
                            data_output <= data_input;
                        else
                            data_output <= line_buffer[column_count >> 1];
                    end 
                    else begin
                        if (row_maximum_register > line_buffer[column_count >> 1])
                            data_output <= row_maximum_register;
                        else
                            data_output <= line_buffer[column_count >> 1];
                    end
                    valid_output <= 1'b1;
                end
            end
        end 
        else begin
            valid_output <= 1'b0;
        end
    end

endmodule
