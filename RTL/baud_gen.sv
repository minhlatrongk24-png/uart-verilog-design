module baud_gen #(
    parameter CLKS_PER_BIT = 434
)(
    input  logic clk,
    input  logic rst,
    output logic tick
);

    logic [$clog2(CLKS_PER_BIT)-1:0] counter;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            counter <= 0;
            tick    <= 0;
        end else begin
            if (counter == CLKS_PER_BIT - 1) begin
                counter <= 0;
                tick    <= 1;
            end else begin
                counter <= counter + 1;
                tick    <= 0;
            end
        end
    end

endmodule