module spi_wrapper (
    input clk,
    input rst_n,
    input  start,
    input  Write_Read,
    input [7:0] tx_data,
    input [7:0] tx_address

);

    wire MOSI, MISO, SS_n;
    wire [9:0] rx_data;
    wire rx_valid;
    wire tx_valid;
    wire [7:0] tx_data_slave;

 
    MASTER u_master (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .Write_Read(Write_Read),
        .tx_data(tx_data),
        .tx_address(tx_address),
        .MISO(MISO),
        .MOSI(MOSI),
        .SS_n(SS_n)
    );

    SLAVE u_slave (
        .MOSI(MOSI),
        .SS_n(SS_n),
        .clk(clk),
        .rst_n(rst_n),
        .rx_data(rx_data),
        .tx_valid(tx_valid),
        .tx_data(tx_data_slave),
        .MISO(MISO),
        .rx_valid(rx_valid)
    );

    RAM u_ram (
        .din(rx_data),
        .clk(clk),
        .rst_n(rst_n),
        .rx_valid(rx_valid),
        .dout(tx_data_slave),
        .tx_valid(tx_valid)
    );

endmodule
