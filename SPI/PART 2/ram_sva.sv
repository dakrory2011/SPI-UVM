module ram_sva (ram_if.DUT r_if);

 
  localparam WRITE_ADDR = 2'b00;
  localparam WRITE_DATA = 2'b01;
  localparam READ_ADDR  = 2'b10;
  localparam READ_DATA  = 2'b11;

//RAM_10

  property p_reset_clear;
    @(posedge r_if.clk)
     ( !r_if.rst_n )|-> (r_if.tx_valid == 0 && r_if.dout == 0);
  endproperty

 assert property (p_reset_clear);

//RAM_11
  property p_no_tx_valid_during_input;
    @(posedge r_if.clk) disable iff(!r_if.rst_n)
      (r_if.rx_valid && ( r_if.din[9:8] == WRITE_ADDR || r_if.din[9:8] ==  WRITE_DATA || r_if.din[9:8] == READ_ADDR) ) |=> (r_if.tx_valid == 0);
  endproperty
  assert property (p_no_tx_valid_during_input);

//RAM_12
 property p_tx_valid_same_cycle;
  @(posedge r_if.clk) disable iff(!r_if.rst_n)
    (r_if.rx_valid && r_if.din[9:8] == READ_DATA)
      |=> (r_if.tx_valid ##[1:$] $fell(r_if.tx_valid) );
endproperty
assert property (p_tx_valid_same_cycle);

//RAM_13
  property p_write_addr_followed_by_write_data;
    @(posedge r_if.clk)
      (r_if.rx_valid && r_if.din[9:8] == WRITE_ADDR) |-> ##[1:$] (r_if.rx_valid && r_if.din[9:8] == WRITE_DATA);
  endproperty

  assert property (p_write_addr_followed_by_write_data);

//RAM_14
  property p_read_addr_followed_by_read_data;
    @(posedge r_if.clk)
      (r_if.rx_valid && r_if.din[9:8] == READ_ADDR) |-> ##[1:$] (r_if.rx_valid && r_if.din[9:8] == READ_DATA);
  endproperty

assert property (p_read_addr_followed_by_read_data);

endmodule