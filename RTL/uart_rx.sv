module uart_rx #(
    parameter CLKS_PER_BIT = 434
)(
    input  logic clk,
    input  logic rst,

    input  logic rx,
    output logic [7:0] rx_data,
    output logic       rx_valid
);

    typedef enum logic [2:0] {
        IDLE, START, DATA, STOP
    } state_t;

    state_t state;

    logic [7:0] data_reg;
    logic [2:0] bit_idx;
    logic [$clog2(CLKS_PER_BIT)-1:0] clk_cnt;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            rx_valid <= 0;
            clk_cnt <= 0;
            bit_idx <= 0;
            rx_data <= 0;
        end else begin
            case (state)

                IDLE: begin
                    rx_valid <= 0;
                    if (rx == 0) begin
                        state <= START;
                        clk_cnt <= CLKS_PER_BIT/2;
                    end
                end

                START: begin
                    if (clk_cnt == 0) begin
                        state <= DATA;
                        clk_cnt <= CLKS_PER_BIT - 1;
                        bit_idx <= 0;
                    end else
                        clk_cnt <= clk_cnt - 1;
                end

                DATA: begin
                    if (clk_cnt == 0) begin
                        data_reg[bit_idx] <= rx;
                        clk_cnt <= CLKS_PER_BIT - 1;

                        if (bit_idx == 7)
                            state <= STOP;
                        else
                            bit_idx <= bit_idx + 1;
                    end else
                        clk_cnt <= clk_cnt - 1;
                end

                STOP: begin
                    if (clk_cnt == 0) begin
                        rx_data <= data_reg;
                        rx_valid <= 1;
                        state <= IDLE;
                    end else
                        clk_cnt <= clk_cnt - 1;
                end

            endcase
        end
    end

endmodule