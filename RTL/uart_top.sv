module uart_top (
    input  logic clk, rst,

    input  logic [7:0] data_in,
    input  logic       valid_in,
    output logic       ready_in,

    output logic [7:0] data_out,
    output logic       valid_out
);

    logic tx, rx;
    assign rx = tx;

    // TX FIFO
    logic [7:0] tx_fifo_dout;
    logic tx_fifo_empty, tx_fifo_full;

    logic tx_ready;
    logic tx_fifo_rd;

    assign tx_fifo_rd = tx_ready && !tx_fifo_empty;

    fifo tx_fifo (
        .clk(clk),
        .rst(rst),
        .wr_en(valid_in && !tx_fifo_full),
        .rd_en(tx_fifo_rd),
        .din(data_in),
        .dout(tx_fifo_dout),
        .full(tx_fifo_full),
        .empty(tx_fifo_empty)
    );

    // UART TX
    uart_tx tx_inst (
        .clk(clk),
        .rst(rst),
        .tx_data(tx_fifo_dout),
        .tx_valid(!tx_fifo_empty),
        .tx_ready(tx_ready),
        .tx(tx)
    );

    // UART RX
    logic [7:0] rx_data;
    logic rx_valid;

    uart_rx rx_inst (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .rx_data(rx_data),
        .rx_valid(rx_valid)
    );

    // RX FIFO
    fifo rx_fifo (
        .clk(clk),
        .rst(rst),
        .wr_en(rx_valid),
        .rd_en(1'b1),
        .din(rx_data),
        .dout(data_out),
        .full(),
        .empty()
    );

    assign valid_out = rx_valid;
    assign ready_in  = !tx_fifo_full;

endmodule