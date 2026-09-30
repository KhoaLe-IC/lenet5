`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: FC1_Layer
// Fixed: Naming consistency for relu_value and rounded_value.
//////////////////////////////////////////////////////////////////////////////////

module FC1_Layer #(
    parameter NUM_INPUTS = 400,
    parameter NUM_NEURONS = 120
)(
    input clk,
    input reset,
    input signed [7:0] pixel_data,
    input buffer_ready,
    output reg [8:0] pixel_address,
    input signed [7:0] weight_data,
    output reg [15:0] weight_address,
    output reg signed [7:0] fully_connected_output,
    output reg fully_connected_valid,
    output reg [6:0] neuron_count 
);

    localparam IDLE    = 2'b00;
    localparam COMPUTE = 2'b01;
    localparam SAVE    = 2'b10;
    
    reg [1:0] state;
    reg [8:0] pixel_index;
    
    (* use_dsp = "yes" *)
    reg signed [31:0] accumulator;
    reg signed [7:0] pixel_delayed1;
    reg [3:0] pipeline_valid; 

    // Intermediate calculation registers
    reg signed [31:0] relu_value;
    reg signed [31:0] rounded_value;

    always @(posedge clk or negedge reset) begin
        if (!reset) begin
            state <= IDLE; pixel_index <= 0; neuron_count <= 0; accumulator <= 0;
            pixel_address <= 0; weight_address <= 0; fully_connected_valid <= 0; fully_connected_output <= 0;
            pipeline_valid <= 0; pixel_delayed1 <= 0; relu_value <= 0; rounded_value <= 0;
        end 
        else begin
            case (state)
                IDLE: begin
                    fully_connected_valid <= 1'b0;
                    if (buffer_ready) begin
                        state <= COMPUTE;
                        pixel_index <= 0;
                        accumulator <= 32'sd0;
                        pipeline_valid <= 4'b0;
                        pixel_address <= 0;
                        weight_address <= neuron_count * NUM_INPUTS;
                    end
                end

                COMPUTE: begin
                    if (pixel_index < NUM_INPUTS) begin
                        pixel_address <= pixel_index;
                        weight_address <= (neuron_count * NUM_INPUTS) + pixel_index;
                        pixel_index <= pixel_index + 1;
                        pipeline_valid <= {pipeline_valid[2:0], 1'b1};
                    end 
                    else begin
                        pipeline_valid <= {pipeline_valid[2:0], 1'b0};
                        if (pipeline_valid == 4'b0000) state <= SAVE;
                    end
                    
                    pixel_delayed1 <= pixel_data;
                    if (pipeline_valid[1]) begin
                        accumulator <= accumulator + (pixel_delayed1 * weight_data);
                    end
                end

                SAVE: begin
                    relu_value = (accumulator > 0) ? accumulator : 32'sd0;
                    rounded_value = (relu_value + 32) >>> 6;
                    
                    if (rounded_value > 127) fully_connected_output <= 127;
                    else if (rounded_value < -128) fully_connected_output <= -128;
                    else fully_connected_output <= rounded_value[7:0];
                    
                    fully_connected_valid <= 1'b1;
                    state <= IDLE;
                end
                default: state <= IDLE;
            endcase
            
            if (state == IDLE && fully_connected_valid == 1) begin
                if (neuron_count == NUM_NEURONS - 1) neuron_count <= 0;
                else neuron_count <= neuron_count + 1;
            end
        end
    end

endmodule
