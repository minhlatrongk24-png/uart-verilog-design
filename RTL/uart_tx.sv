module uart_tx #(
    parameter CLKS_PER_BIT = 434
)(
    input  logic clk,
    input  logic rst,

    input  logic [7:0] tx_data,
    input  logic       tx_valid,
    output logic       tx_ready,

    output logic tx
);

    typedef enum logic [2:0] {
        IDLE, START, DATA, STOP
    } state_t;

    state_t state;

    logic [7:0] data_reg;
    logic [2:0] bit_idx;
    logic tick;

    baud_gen #(.CLKS_PER_BIT(CLKS_PER_BIT)) bg (
        .clk(clk),
        .rst(rst),
        .tick(tick)
    );

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            state    <= IDLE;
            tx       <= 1;
            tx_ready <= 1;
            bit_idx  <= 0;
        end else begin
            case (state)

                IDLE: begin
                    tx <= 1;
                    tx_ready <= 1;

                    if (tx_valid && tx_ready) begin
                        data_reg <= tx_data;
                        state <= START;
                        tx_ready <= 0;
                    end
                end

                START: begin
                    if (tick) begin
                        tx <= 0;
                        state <= DATA;
                        bit_idx <= 0;
                    end
                end

                DATA: begin
                    if (tick) begin
                        tx <= data_reg[bit_idx];

                        if (bit_idx == 7)
                            state <= STOP;
                        else
                            bit_idx <= bit_idx + 1;
                    end
                end

                STOP: begin
                    if (tick) begin
                        tx <= 1;
                        state <= IDLE;
                    end
                end

            endcase
        end
    end

    // Assertion: stop bit must be 1
    property stop_bit_check;
        @(posedge clk)
        (state == STOP) |=> (tx == 1);
    endproperty

    assert property (stop_bit_check);

endmodule