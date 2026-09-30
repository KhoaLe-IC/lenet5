`timescale 1ns / 1ps

module Window_Generator_3x3 #(
    parameter IMG_WIDTH = 28
)(
    input clk,
    input reset,
    input signed [7:0] pixel_input,
    input valid_input,

    output reg signed [7:0] w00, w01, w02,
    output reg signed [7:0] w10, w11, w12,
    output reg signed [7:0] w20, w21, w22,

    output reg window_valid_output
);
    reg signed [7:0] line_buffer1 [0:IMG_WIDTH-1];
    reg signed [7:0] line_buffer2 [0:IMG_WIDTH-1];
    integer index;

    reg [4:0] row_count; 
    reg [4:0] column_count; 

    always @(posedge clk or negedge reset) begin 
        if (!reset) begin 
            w00 <= 0; w01 <= 0; w02 <= 0;
            w10 <= 0; w11 <= 0; w12 <= 0;
            w20 <= 0; w21 <= 0; w22 <= 0;

            for (index = 0; index < IMG_WIDTH; index = index + 1) begin 
                line_buffer1[index] <= 0;
                line_buffer2[index] <= 0;
            end

            window_valid_output <= 0;
            row_count <= 0;
            column_count <= 0;
        end
        else if (valid_input) begin 
            if (column_count == IMG_WIDTH - 1) begin
                column_count <= 0;
                row_count <= row_count + 1;
            end else begin
                column_count <= column_count + 1;
            end

            for (index = IMG_WIDTH - 1; index > 0; index = index - 1) begin 
                line_buffer1[index] <= line_buffer1[index - 1];
                line_buffer2[index] <= line_buffer2[index - 1];
            end
            line_buffer1[0] <= pixel_input;
            line_buffer2[0] <= line_buffer1[IMG_WIDTH - 1];

            w00 <= w01; w01 <= w02; w02 <= line_buffer2[IMG_WIDTH - 1];
            w10 <= w11; w11 <= w12; w12 <= line_buffer1[IMG_WIDTH - 1];
            w20 <= w21; w21 <= w22; w22 <= pixel_input;

            if (row_count >= 2 && column_count >= 2) begin
                window_valid_output <= 1;
            end else begin
                window_valid_output <= 0;
            end
        end
        else begin
            window_valid_output <= 0;
        end
    end

endmodule
