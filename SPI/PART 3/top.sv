import uvm_pkg::*;
import master_test_pkg::*;
`include "uvm_macros.svh"
module top();

bit clk;

initial begin
clk=0;
forever
#5 clk=~clk;
end

master_if m_if (clk);
SPI DUT (m_if);
MASTER_GOLDEN GOLDEN (m_if);

  bind SPI master_sva master_assertions
  (
      .clk(m_if.clk), 
      .rst_n(m_if.rst_n), 
      .start(m_if.start),
      .Write_Read(m_if.Write_Read),
      .tx_data(m_if.tx_data),
      .tx_address(m_if.tx_data),
      .MISO(m_if.MISO),
      .MOSI(m_if.MOSI),
      .SS_n(m_if.SS_n)
      );


initial begin
uvm_config_db#(virtual master_if)::set(null, "uvm_test_top" ,"MASTER" , m_if) ;
run_test("master_test");
end
endmodule