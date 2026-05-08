module SPI(slave_if.DUT s_if);

SLAVE des(
.clk(s_if.clk),
.MOSI(s_if.MOSI),
.rst_n(s_if.rst_n),
.SS_n(s_if.SS_n),
.tx_valid(s_if.tx_valid),
.tx_data(s_if.tx_data),
.rx_data(s_if.rx_data),
.rx_valid(s_if.rx_valid),
.MISO(s_if.MISO)
);

// input            MOSI, clk, rst_n, SS_n, tx_valid;
// input      [7:0] tx_data;
// output reg [9:0] rx_data;
// output reg       rx_valid, MISO;
endmodule