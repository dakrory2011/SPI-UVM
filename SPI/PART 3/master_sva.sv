module master_sva(
    input  clk,
    input  rst_n,
    input  start,
    input  Write_Read,      
    input  [7:0] tx_data,             
    input  [7:0] tx_address,
    input  MISO,                 
    input  MOSI,
    input  SS_n
);

 property p_reset_idle;
  @(posedge clk)
  !rst_n |-> (SS_n == 1 && MOSI == 0);
endproperty

assert property (p_reset_idle)
  else $error("Reset failed: SS_n or MOSI incorrect");

  property p_idle_bus;
  @(posedge clk) disable iff (!rst_n)
  (!start && SS_n) |-> (SS_n == 1);
endproperty

assert property (p_idle_bus)
  else $error("SS_n toggled without start");
  
  property p_start_asserts_ss;
  @(posedge clk) disable iff (!rst_n)
  $rose(start) |-> ##[1:2] (SS_n == 0);
endproperty

assert property (p_start_asserts_ss)
  else $error("SS_n not asserted after start");
 
property p_mosi_idle_when_ss_high;
  @(posedge clk) disable iff (!rst_n)
  SS_n |-> $stable(MOSI);
endproperty

assert property (p_mosi_idle_when_ss_high)
  else $error("MOSI toggling while SS_n high");

property p_read_first_mosi_bit;
  @(posedge clk) disable iff (!rst_n)
  ( $fell(SS_n) && (Write_Read==1) && $stable(Write_Read))
    |=> ##1 (MOSI == 1);
endproperty

assert property (p_read_first_mosi_bit)
  else $error("READ command: first MOSI bit is not 1");

property p_write_first_mosi_bit;
  @(posedge clk) disable iff (!rst_n)
  ( $fell(SS_n) && (Write_Read==0) && $stable(Write_Read))
    |=> ##1 (MOSI == 0);
endproperty






endmodule
