`timescale 1ns / 1ps

module Tb_Lenet5_Top;
    localparam PIXELS = 28 * 28;
    localparam MAX_CYCLES = 200000;

    reg clk = 0;
    reg reset_n = 0;
    reg valid_in = 0;
    reg signed [7:0] pixel_in = 0;
    reg [7:0] image [0:PIXELS-1];
    wire [3:0] prediction;
    wire done;
    integer i;
    integer cycles = 0;

    Lenet5_Top dut (
        .clk(clk),
        .reset(reset_n),
        .pixel_input(pixel_in),
        .valid_input(valid_in),
        .prediction(prediction),
        .done(done)
    );

    always #5 clk = ~clk;

    initial begin
        $readmemh("input_image_7.hex", image);
        repeat (10) @(negedge clk);
        reset_n = 1;

        // Set up each pixel half a cycle before the DUT samples it.
        for (i = 0; i < PIXELS; i = i + 1) begin
            @(negedge clk);
            if (^image[i] === 1'bx)
                $fatal(1, "Missing or invalid pixel at index %0d", i);
            valid_in = 1;
            pixel_in = image[i];
        end
        @(negedge clk);
        valid_in = 0;
    end

    // Count rising edges from the first accepted pixel through done, inclusive.
    initial begin
        wait (valid_in);
        while (cycles < MAX_CYCLES) begin
            @(negedge clk);
            cycles = cycles + 1;
            if (done) begin
                if (cycles < PIXELS)
                    $fatal(1, "Early done after %0d pixels", cycles);
                if (prediction !== 4'd7)
                    $fatal(1, "Expected 7, got %0d", prediction);
                $display("Prediction: %0d", prediction);
                $display("Latency (Clock Cycles): %0d", cycles);
                $display("[SUCCESS] Match!");
                $finish;
            end
        end
        $fatal(1, "No prediction after %0d cycles", MAX_CYCLES);
    end
endmodule
