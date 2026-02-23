module tb_uart;

    logic clk = 0;
    always #10 clk = ~clk;

    logic rst;
    logic [7:0] data_in;
    logic valid_in;
    logic ready_in;

    logic [7:0] data_out;
    logic valid_out;

    uart_top dut (
        .clk(clk),
        .rst(rst),
        .data_in(data_in),
        .valid_in(valid_in),
        .ready_in(ready_in),
        .data_out(data_out),
        .valid_out(valid_out)
    );

    byte expected_queue[$];
    int error_count = 0;

    // Monitor
    always @(posedge clk) begin
        if (valid_out) begin
            if (expected_queue.size() == 0) begin
                $display("ERROR: Unexpected %h", data_out);
                error_count++;
            end else begin
                byte expected = expected_queue.pop_front();

                if (data_out !== expected) begin
                    $display("ERROR: Expected %h, got %h", expected, data_out);
                    error_count++;
                end else begin
                    $display("PASS: %h", data_out);
                end
            end
        end
    end

    task send_byte(input [7:0] data);
        begin
            @(posedge clk);
            if (ready_in) begin
                data_in  = data;
                valid_in = 1;
                expected_queue.push_back(data);
            end
            @(posedge clk);
            valid_in = 0;
        end
    endtask

    task random_test;
        for (int i = 0; i < 50; i++) begin
            send_byte($urandom_range(0,255));
        end
    endtask

    initial begin
        rst = 1;
        valid_in = 0;
        #100;
        rst = 0;

        // Basic
        send_byte(8'h55);
        send_byte(8'hA3);

        // Random
        random_test();

        #200000;

        if (error_count == 0)
            $display("ALL TEST PASSED");
        else
            $display("FAILED with %0d errors", error_count);

        $finish;
    end

endmodule