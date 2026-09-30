`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: FC_Intermediate_Buffer
// Description: Stores sequential outputs from one FC layer (e.g., FC1) 
//              to serve as inputs for the next FC layer (e.g., FC2).
//////////////////////////////////////////////////////////////////////////////////

module FC_Intermediate_Buffer #(
    parameter NUM_VALS = 120,
    parameter ADDRESS_WIDTH = 7,
    parameter DATA_WIDTH = 8
)(
    input clk,
    input reset,
    
    input signed [DATA_WIDTH-1:0] data_input,
    input valid_input,
    
    input [ADDRESS_WIDTH-1:0] read_address,
    output signed [DATA_WIDTH-1:0] data_output,
    output reg buffer_ready
);

    reg signed [DATA_WIDTH-1:0] memory [0:NUM_VALS-1];
    reg [ADDRESS_WIDTH:0] write_pointer; 

    always @(posedge clk or negedge reset) begin
        if (!reset) begin
            write_pointer <= 0;
            buffer_ready <= 0;
        end 
        else if (valid_input && !buffer_ready) begin
            memory[write_pointer[ADDRESS_WIDTH-1:0]] <= data_input;
            
            if (write_pointer == NUM_VALS - 1) begin
                buffer_ready <= 1'b1;
                write_pointer <= 0;
            end 
            else begin
                write_pointer <= write_pointer + 1;
            end
        end
    end

    assign data_output = memory[read_address];

endmodule
