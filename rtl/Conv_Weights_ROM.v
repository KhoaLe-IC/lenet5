`timescale 1ns / 1ps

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

    initial begin
        if (INIT_FILE != "") begin
            $readmemh(INIT_FILE, read_only_memory);
            // synthesis translate_off
            for (integer i = 0; i < DEPTH; i = i + 1)
                if (^read_only_memory[i] === 1'bx)
                    $fatal(1, "Invalid weight in %s at index %0d", INIT_FILE, i);
            // synthesis translate_on
        end
    end

    genvar index;
    generate
        for (index = 0; index < DEPTH; index = index + 1) begin : flatten_weights
            assign all_weights[index*DATA_WIDTH +: DATA_WIDTH] = read_only_memory[index];
        end
    endgenerate

endmodule
