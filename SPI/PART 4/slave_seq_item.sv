package slave_seq_item_pack;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  class slave_seq_item extends uvm_sequence_item;
    `uvm_object_utils(slave_seq_item)

    
    logic        MOSI;
    logic        rst_n;
    logic        SS_n;
    logic             tx_valid;
    logic [7:0]  tx_data;
    bit   [10:0] MO_data;   
    bit   [2:0]       cmd_type;
    bit    [9:0]      rx_data;
    bit               rx_valid = 0;
    logic             MISO;
    logic             clk;
    logic      [9:0]  rx_data_ref;
    bit               rx_valid_ref;
    logic             MISO_ref;
    logic      [6:0]  cycle_count;
    logic [7:0] tx_data_temp;

 
    static bit [2:0]   prev_cmd = 3'b000;
    bit                allow_110 = 1'b1;
    bit                prev_rx_valid = 0; 

 

  endclass
endpackage
