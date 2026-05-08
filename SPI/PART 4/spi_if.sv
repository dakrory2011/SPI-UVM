interface wrapper_if (clk);

  parameter MEM_DEPTH=256;
  parameter ADDR_SIZE=8;
  input clk;
  logic rst_n, SS_n, MOSI;

  logic MISO;

  logic MISO_GOLDEN;
endinterface 