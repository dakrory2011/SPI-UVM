package spi_virtual_sequencer_pack;
  import uvm_pkg::*;
  import master_sequencer_pack::*;
  import slave_sequencer_pack::*;
  import ram_sequencer_pack::*;
  `include "uvm_macros.svh"

  class spi_virtual_sequencer extends uvm_sequencer #(uvm_sequence_item);
    `uvm_component_utils(spi_virtual_sequencer)
    
    master_sequencer master_seqr;
    slave_sequencer  slave_seqr;
    ram_sequencer    ram_seqr;

    function new(string name = "spi_virtual_sequencer", uvm_component parent = null);
      super.new(name, parent);
    endfunction
  endclass
endpackage