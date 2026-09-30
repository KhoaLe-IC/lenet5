`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Module Name: Single_Port_ROM
// Fixed: Robust file loading for both Behavioral and Post-Synthesis Simulation.
//////////////////////////////////////////////////////////////////////////////////

(* DONT_TOUCH = "yes" *)
module Single_Port_ROM #(
    parameter ADDRESS_WIDTH = 16,
    parameter DATA_WIDTH = 8,
    parameter DEPTH = 48000,
    parameter INIT_FILE = ""
)(
    input clk,
    input [ADDRESS_WIDTH-1:0] address,
    output reg signed [DATA_WIDTH-1:0] data_out
);

    (* rom_style = "block" *)
    reg signed [DATA_WIDTH-1:0] rom [0:DEPTH-1];

    localparam SIM_PATH = "./";

    initial begin
        if (INIT_FILE != "") begin
            $readmemh(INIT_FILE, rom);
            if (rom[0] === {DATA_WIDTH{1'bx}}) begin
                $readmemh({SIM_PATH, INIT_FILE}, rom);
            end
            #1;
            if (rom[0] === {DATA_WIDTH{1'bx}})
                $display(">>> [%m] ERROR: Could not load %s.", INIT_FILE);
            else
                $display(">>> [%m] SUCCESS: Loaded %s. Sample[0]: %h", INIT_FILE, rom[0]);
        end
    end

    always @(posedge clk) begin
        data_out <= rom[address];
    end

endmodule
