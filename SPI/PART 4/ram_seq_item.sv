package ram_seq_item_pack;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  class ram_seq_item extends uvm_sequence_item;
    `uvm_object_utils(ram_seq_item)

     logic        rst_n;
     logic        rx_valid;
     logic [9:0]  din;
     logic        tx_valid;
    logic [7:0]  dout;
    logic [7:0] dout_ref;
    logic tx_valid_ref;
  endclass
endpackage
