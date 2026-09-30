`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: Processing_Element
// Optimized: Forced DSP usage for multiplications.
//////////////////////////////////////////////////////////////////////////////////

module Processing_Element(
    input  wire clk,
    input  wire reset,
    
    input  wire signed [7:0] pixel0, pixel1, pixel2, pixel3, pixel4, pixel5, pixel6, pixel7, pixel8,
    input  wire signed [7:0] weight0, weight1, weight2, weight3, weight4, weight5, weight6, weight7, weight8,
    
    output wire signed [19:0] processing_element_output
);
    // Suggest Vivado to use DSP slices for these multiplications
    (* use_dsp = "yes" *) reg signed [15:0] multiplication0, multiplication1, multiplication2, multiplication3, multiplication4, multiplication5, multiplication6, multiplication7, multiplication8;
    
    always @(posedge clk) begin 
        if (!reset) begin 
            multiplication0 <= 0; multiplication1 <= 0; multiplication2 <= 0; multiplication3 <= 0; multiplication4 <= 0; multiplication5 <= 0; multiplication6 <= 0; multiplication7 <= 0; multiplication8 <= 0;
        end
        else begin 
            multiplication0 <= pixel0 * weight0; multiplication1 <= pixel1 * weight1; multiplication2 <= pixel2 * weight2;
            multiplication3 <= pixel3 * weight3; multiplication4 <= pixel4 * weight4; multiplication5 <= pixel5 * weight5;
            multiplication6 <= pixel6 * weight6; multiplication7 <= pixel7 * weight7; multiplication8 <= pixel8 * weight8;
        end
    end
    
    Pipelined_Adder_Tree adder_tree_instance (
        .clk(clk),
        .reset(reset),
        .in0(multiplication0), .in1(multiplication1), .in2(multiplication2),
        .in3(multiplication3), .in4(multiplication4), .in5(multiplication5),
        .in6(multiplication6), .in7(multiplication7), .in8(multiplication8),
        .final_sum(processing_element_output)
    );

endmodule
