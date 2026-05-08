module slave_sva(
input clk,rst_n,
input MOSI,
input SS_n,
input MISO,
input rx_valid,
input rx_data
);

sequence s_fall_then_111;
    ($past(SS_n) == 1 && SS_n == 0)
    ##1 (MOSI == 1)  
    ##1 (MOSI == 1)  
    ##1 (MOSI == 1); 
endsequence
    
  sequence s_fall_then_000;
    ($past(SS_n) == 1 && SS_n == 0)
    ##1 (MOSI == 0)  
    ##1 (MOSI == 0) 
    ##1 (MOSI == 0); 
    endsequence

    property p_fall_000_then_rx;

    @(posedge clk) disable iff (!rst_n)
      s_fall_then_000 |-> ##10 (rx_valid == 1 && SS_n == 1);
  endproperty

  assert property(p_fall_000_then_rx);
  cover property(p_fall_000_then_rx);

  sequence s_fall_then_001;

    ($past(s_if.SS_n) == 1 && SS_n == 0)
    ##1 (MOSI == 0)  
    ##1 (MOSI == 0)  
    ##1 (MOSI == 1); 
    endsequence

    property p_fall_001_then_rx;

    @(posedge clk) disable iff (!rst_n)
      s_fall_then_001 |-> ##10 (rx_valid == 1 && SS_n == 1);
  endproperty

  assert property(p_fall_001_then_rx);
  cover property(p_fall_001_then_rx);
  

  sequence s_fall_then_110;
   
    ($past(SS_n) == 1 && SS_n == 0)
    ##1 (MOSI == 1) 
    ##1 (MOSI == 1)  
    ##1 (MOSI == 0); 
    endsequence

     property p_fall_110_then_rx;

    @(posedge clk) disable iff (!rst_n)
      s_fall_then_001 |-> ##10 (rx_valid == 1 && SS_n == 1);
  endproperty

  assert property(p_fall_110_then_rx);
  cover property(p_fall_110_then_rx);

property reset_prop;
 @(posedge clk) (!rst_n) |->  (MISO == 0) && (rx_valid == 0) && (rx_data == 0); 
 endproperty

 assert property(reset_prop);
 cover property(reset_prop);

 endmodule
