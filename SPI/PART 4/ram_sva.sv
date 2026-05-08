module ram_sva (
    input clk,rst_n,rx_valid,
    input [9:0] din,
    input [7:0] dout, 
    input tx_valid
    );

 
  localparam WRITE_ADDR = 2'b00;
  localparam WRITE_DATA = 2'b01;
  localparam READ_ADDR  = 2'b10;
  localparam READ_DATA  = 2'b11;

  property p_reset_clear;
    @(posedge clk)
     ( !rst_n )|-> (tx_valid == 0 && dout == 0);
  endproperty

 assert property (p_reset_clear);

  property p_no_tx_valid_during_input;
    @(posedge clk) disable iff(!rst_n)
      (rx_valid && ( din[9:8] == WRITE_ADDR || din[9:8] ==  WRITE_DATA || din[9:8] == READ_ADDR) ) |=> (tx_valid == 0);
  endproperty
  assert property (p_no_tx_valid_during_input);


 property p_tx_valid_same_cycle;
  @(posedge clk) disable iff(!rst_n)
    (rx_valid && din[9:8] == READ_DATA)
      |=> (tx_valid ##[1:$] $fell(tx_valid) );
endproperty
assert property (p_tx_valid_same_cycle);

  property p_write_addr_followed_by_write_data;
    @(posedge clk)
      (rx_valid && din[9:8] == WRITE_ADDR) |-> ##[1:$] (rx_valid && din[9:8] == WRITE_DATA);
  endproperty

  assert property (p_write_addr_followed_by_write_data);

  property p_read_addr_followed_by_read_data;
    @(posedge clk)
      (rx_valid && din[9:8] == READ_ADDR) |-> ##[1:$] (rx_valid && din[9:8] == READ_DATA);
  endproperty

assert property (p_read_addr_followed_by_read_data);

endmodule