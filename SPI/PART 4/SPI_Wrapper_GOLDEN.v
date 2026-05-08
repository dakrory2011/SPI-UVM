module SPI_Wrapper_GOLDEN (input clk,rst_n,SS_n,MOSI, output MISO);
parameter MEM_DEPTH=256, ADDR_SIZE=8;
wire [ADDR_SIZE+1:0] rx_data_din;
wire [ADDR_SIZE-1:0] tx_data_dout;
wire rx_valid,tx_valid;


slave_if s_if(clk);

  // Connect DUT ports to interface signals

/*module SPI_SLAVE_GOLDEN (MOSI,SS_n,clk,rst_n,rx_data,tx_valid,tx_data,MISO,rx_valid);*/
slave_golden_ref DUT_SPI_GOLDEN(
    .clk(clk),
    .rst_n(rst_n),
    .SS_n(SS_n),
    .MOSI(MOSI),
    .tx_valid(tx_valid),
    .tx_data(tx_data_dout),
    .MISO_ref(MISO),
    .rx_valid_ref(rx_valid),
    .rx_data_ref(rx_data_din)
    );

RAM_GOLDEN DUT_RAM_GOLDEN(.din(rx_data_din),.clk(clk),.rst_n(rst_n),.rx_valid(rx_valid), .dout(tx_data_dout),.tx_valid(tx_valid));

endmodule

// logic      MOSI,  rst_n, SS_n, tx_valid;
// logic      [7:0] tx_data;
// logic      [9:0] rx_data;
// logic           rx_valid, MISO;
// logic      [9:0] rx_data_ref ;
// logic            rx_valid_ref ;
// logic            MISO_ref;