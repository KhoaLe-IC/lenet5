    `timescale 1ns / 1ps
    //////////////////////////////////////////////////////////////////////////////////
    // Module Name: Tb_Lenet5_Top
    // Fixed: Corrected port mapping and added latency measurement.
    //////////////////////////////////////////////////////////////////////////////////

    module Tb_Lenet5_Top();

        reg clk;
        reg reset;
        reg signed [7:0] pixel_in;
        reg valid_in;

        wire [3:0] prediction;
        wire done;

        // --- Memories for Data Loading ---
        reg [7:0]  img_mem      [0:783]; 
        
        Lenet5_Top uut (
            .clk(clk), 
            .reset(reset),
            .pixel_input(pixel_in), 
            .valid_input(valid_in),
            .prediction(prediction), 
            .done(done)
        );

        always #5 clk = ~clk;

        localparam DATA_DIR = "./";
        integer i;
        integer start_time, end_time, latency_cycles;

        initial begin
            clk = 0; reset = 0; valid_in = 0; pixel_in = 0;
            start_time = 0; end_time = 0; latency_cycles = 0;

            $display(">>> Loading Input Image...");
            $readmemh({DATA_DIR, "input_image_7.hex"}, img_mem);

            #100; reset = 1; #100;

            $display(">>> Starting Image Feed...");
            @(posedge clk);
            start_time = $time; // Lưu thời điểm bắt đầu đưa ảnh vào
            for (i = 0; i < 784; i = i + 1) begin
                @(posedge clk);
                pixel_in = img_mem[i];
                valid_in = 1;
            end
            @(posedge clk);
            valid_in = 0;

            fork
                begin
                    wait (done == 1);
                    end_time = $time; // Lưu thời điểm hoàn thành
                    latency_cycles = (end_time - start_time) / 10; // Tính số chu kỳ (Period = 10ns)
                    #10;
                    $display("-------------------------------------------");
                    $display(">>> PREDICTION COMPLETED!");
                    $display(">>> Hardware Result: %d", prediction);
                    $display(">>> Latency: %d ns", end_time - start_time);
                    $display(">>> Latency (Clock Cycles): %d", latency_cycles);
                    $display("-------------------------------------------");
                    if (prediction == 4'd7) $display(">>> [SUCCESS] Match!");
                    else $display(">>> [FAILURE] Expected 7, got %d", prediction);
                    $finish;
                end
                begin
                    #2000000;
                    $display(">>> [TIMEOUT]");
                    $finish;
                end
            join
        end
    endmodule
