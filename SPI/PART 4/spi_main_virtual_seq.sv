package spi_main_virtual_seq_pack;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  import master_main_seq_pack::*;
  import slave_main_seq_pack::*;
  import ram_wr_rd_seq_pack::*;
  import spi_virtual_sequencer_pack::*;
  import master_seq_item_pack::*;
  import slave_seq_item_pack::*;
  import ram_seq_item_pack::*;

  class spi_main_virtual_seq extends uvm_sequence #(uvm_sequence_item);
    `uvm_object_utils(spi_main_virtual_seq)
    `uvm_declare_p_sequencer(spi_virtual_sequencer)

    master_main_seq master_seq;
    slave_main_seq  slave_seq;
    ram_wr_rd_seq   ram_seq;

    function new(string name = "spi_main_virtual_seq");
      super.new(name);
    endfunction

    task body();

      fork
        
      master_seq = master_main_seq::type_id::create("master_seq");
      master_seq.start(p_sequencer.master_seqr);

      slave_seq  = slave_main_seq::type_id::create("slave_seq");
      slave_seq.start(p_sequencer.slave_seqr);

      ram_seq    = ram_wr_rd_seq::type_id::create("ram_seq");
      ram_seq.start(p_sequencer.ram_seqr);

      join
    endtask

  endclass
endpackage
