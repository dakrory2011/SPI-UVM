interface slave_if(clk);

input clk;

logic      MOSI,  rst_n, SS_n, tx_valid;
logic      [7:0] tx_data;
logic      [9:0] rx_data;
logic           rx_valid, MISO;
logic      [9:0] rx_data_ref ;
logic            rx_valid_ref ;
logic            MISO_ref;

// input            MOSI, clk, rst_n, SS_n, tx_valid;
// input      [7:0] tx_data;
// output reg [9:0] rx_data;
// output reg       rx_valid, MISO;

// reg  [3:0]    counter;
// reg           received_address;

// reg [2:0] cs, ns;
modport DUT(input clk , MOSI , rst_n ,SS_n , tx_valid , tx_data ,
            output rx_data , rx_valid , MISO);

modport GOLD (input clk , MOSI , rst_n ,SS_n , tx_valid , tx_data ,
             output rx_data_ref , rx_valid_ref , MISO_ref);


endinterface