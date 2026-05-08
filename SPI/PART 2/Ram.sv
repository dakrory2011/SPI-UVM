module Ram_wrapper(ram_if.DUT r_if);
// input      [9:0] din;
// input            clk, rst_n, rx_valid;

// output reg [7:0] dout;
// output      tx_valid;
RAM des
(
.din(r_if.din),
.clk(r_if.clk),
.rst_n(r_if.rst_n),
.rx_valid(r_if.rx_valid),
.dout(r_if.dout),
.tx_valid(r_if.tx_valid)
);


endmodule