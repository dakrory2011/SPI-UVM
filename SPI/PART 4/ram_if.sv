interface ram_if(clk);

input clk;

logic [9:0] din;
logic rst_n ,rx_valid ,tx_valid ;
logic [7:0] dout;
logic [7:0] dout_ref;
logic tx_valid_ref;

modport DUT(input clk , din , rst_n , rx_valid ,
            output dout  , tx_valid);

modport GOLDEN( input clk , din , rst_n , rx_valid ,
                output dout_ref , tx_valid_ref);



endinterface