`timescale 1ns / 1ps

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

    initial begin
        if (INIT_FILE != "") begin
            $readmemh(INIT_FILE, rom);
            // synthesis translate_off
            for (integer i = 0; i < DEPTH; i = i + 1)
                if (^rom[i] === 1'bx)
                    $fatal(1, "Invalid weight in %s at index %0d", INIT_FILE, i);
            // synthesis translate_on
        end
    end

    always @(posedge clk) begin
        data_out <= rom[address];
    end

endmodule
