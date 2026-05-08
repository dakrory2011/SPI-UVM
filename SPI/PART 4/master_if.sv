interface master_if(clk);

input clk;

logic rst_n;
logic start;
logic Write_Read;
logic [7:0] tx_data;
logic [7:0] tx_address;
logic MISO;

logic SS_n;
logic MOSI;
logic SS_n_GOLDEN;
logic MOSI_GOLDEN;

modport DUT  (input clk , rst_n , start , Write_Read , tx_address , tx_data ,MISO ,
            output  SS_n , MOSI);

modport GOLD (input clk , rst_n , start , Write_Read , tx_address , tx_data ,MISO ,
            output  SS_n_GOLDEN , MOSI_GOLDEN);

endinterface