`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: Conv_Weights_ROM
// Fixed: Robust file loading for both Behavioral and Post-Synthesis Simulation.
//////////////////////////////////////////////////////////////////////////////////

(* DONT_TOUCH = "yes" *)
module Conv_Weights_ROM #(
    parameter DATA_WIDTH = 8,
    parameter DEPTH = 9,
    parameter INIT_FILE = ""
)(
    input clk,
    output [DATA_WIDTH*DEPTH-1:0] all_weights
);

    reg [DATA_WIDTH-1:0] read_only_memory [0:DEPTH-1];

    // Path for Simulation fallback
    localparam SIM_PATH = "./";

    initial begin
        if (INIT_FILE != "") begin
            // 1. Try to load from the same directory (Works for Synthesis/Implementation)
            $readmemh(INIT_FILE, read_only_memory);
            
            // 2. Check if loaded. If not (all X), try simulation path
            if (read_only_memory[0] === {DATA_WIDTH{1'bx}}) begin
                $readmemh({SIM_PATH, INIT_FILE}, read_only_memory);
            end
            
            #1;
            if (read_only_memory[0] === {DATA_WIDTH{1'bx}})
                $display(">>> [%m] ERROR: Could not load %s. Results will be ZERO.", INIT_FILE);
            else
                $display(">>> [%m] SUCCESS: Loaded %s. Sample[0]: %h", INIT_FILE, read_only_memory[0]);
        end
    end

    genvar index;
    generate
        for (index = 0; index < DEPTH; index = index + 1) begin : flatten_weights
            assign all_weights[index*DATA_WIDTH +: DATA_WIDTH] = read_only_memory[index];
        end
    endgenerate

endmodule
