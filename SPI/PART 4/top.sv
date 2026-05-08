import uvm_pkg::*;
`include "uvm_macros.svh"
import spi_test_pkg::*;

module top();
  logic clk;
  initial begin
    clk = 0;
    forever #5 clk = ~clk;
  end

  slave_if s_if (clk);
  master_if m_if(clk);
  ram_if r_if (clk);
  
  spi_wrapper  DUT(
.clk(m_if.clk),
.rst_n(m_if.rst_n),
.start(m_if.start),
.Write_Read(m_if.Write_Read),
.tx_data(m_if.tx_data),
.tx_address(m_if.tx_address)
    );

    MASTER DUT_MASTER(
      .clk(m_if.clk),
      .rst_n(m_if.rst_n),
      .start(m_if.start),
      .tx_data(m_if.tx_data),
      .tx_address(m_if.tx_address),
      .MISO(m_if.MISO),
      .MOSI(m_if.MOSI),
      .SS_n(m_if.SS_n),
      .Write_Read(m_if.Write_Read)
    );
assign m_if.MISO = s_if.MISO;


MASTER_GOLDEN master_ref
(
  .clk(m_if.clk),
  .rst_n(m_if.rst_n),
  .start(m_if.start),
  .Write_Read(m_if.Write_Read),
  .tx_data(m_if.tx_data),
  .tx_address(m_if.tx_address),
  .MISO(m_if.MISO),
  .MOSI_GOLDEN(m_if.MOSI_GOLDEN),
  .SS_n_GOLDEN(m_if.SS_n_GOLDEN)

);

  SLAVE DUT_SPI_SLAVE(s_if.MOSI, s_if.SS_n, s_if.clk, s_if.rst_n, s_if.rx_data,
                          s_if.tx_valid, s_if.tx_data, s_if.MISO, s_if.rx_valid);

  slave_golden_ref DUT_SPI_SLAVE_GOLDEN(
    .MOSI(s_if.MOSI),
    .SS_n(s_if.SS_n),
    .clk(s_if.clk),
    .rst_n(s_if.rst_n),
    .rx_data_ref(s_if.rx_data_ref),
    .tx_valid(s_if.tx_valid), 
    .tx_data(s_if.tx_data), 
    .MISO_ref(s_if.MISO_ref),
    .rx_valid_ref(s_if.rx_valid_ref)
         );

  assign s_if.rst_n    = DUT.rst_n;
  assign s_if.MOSI     = DUT.MOSI;
  assign s_if.SS_n     = DUT.SS_n;
  assign s_if.tx_valid = DUT.tx_valid;
  assign s_if.tx_data  = DUT.tx_data_slave;

RAM DUT_RAM(
    .din(r_if.din), 
    .clk(r_if.clk), 
    .rst_n(r_if.rst_n), 
    .rx_valid(r_if.rx_valid),
    .dout(r_if.dout), 
    .tx_valid(r_if.tx_valid)
);

    assign r_if.din       = DUT.rx_data;
    assign r_if.rx_valid  = DUT.rx_valid;
    assign r_if.rst_n     = DUT.rst_n;
    


  RAM_GOLDEN DUT_RAM_GOLDEN(r_if.clk, r_if.rst_n, r_if.din,
               r_if.rx_valid, r_if.dout_ref, r_if.tx_valid_ref);

  bind RAM ram_sva ram_assertions
  (
      .clk(r_if.clk), 
      .rst_n(r_if.rst_n), 
      .din(r_if.din),
      .rx_valid(r_if.rx_valid), 
      .dout(r_if.dout),
      .tx_valid(r_if.tx_valid)
      );

    bind SLAVE slave_sva slave_assertions
    (
      .clk(s_if.clk),
      .rst_n(s_if.rst_n),
      .MOSI(s_if.MOSI),
      .SS_n(s_if.SS_n),
      .MISO(s_if.MISO),
      .rx_data(s_if.rx_data),
      .rx_valid(s_if.rx_valid)
    );

      bind MASTER master_sva master_assertions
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
    uvm_config_db #(virtual master_if)::set(null, "uvm_test_top", "MASTER", m_if);
    uvm_config_db #(virtual slave_if)::set(null, "uvm_test_top", "SLAVE", s_if);
    uvm_config_db #(virtual ram_if)::set(null, "uvm_test_top", "RAM", r_if);
    run_test("spi_test");
  end
endmodule