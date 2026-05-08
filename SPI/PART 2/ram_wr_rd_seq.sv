package ram_wr_rd_seq_pack;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import ram_seq_item_pack::*;

  class ram_wr_rd_seq extends uvm_sequence #(ram_seq_item);
    `uvm_object_utils(ram_wr_rd_seq)
      ram_seq_item seq_item;
    function new(string name = "ram_wr_rd_seq");
      super.new(name);
    endfunction

    task body;
      repeat (1000) begin
         seq_item= ram_seq_item::type_id::create("seq_item");
        start_item(seq_item);
     seq_item.constraint_mode(1);

        seq_item.c_write_cmd.constraint_mode(0);
        seq_item.c_read_cmd.constraint_mode(0);
        seq_item.c_write_sequence.constraint_mode(1);
        seq_item.c_post_write_data.constraint_mode(1);
        seq_item.c_read_sequence.constraint_mode(1);
        seq_item.c_post_read_data.constraint_mode(1);
        assert(seq_item.randomize()) else `uvm_fatal("RANDOMIZE_FAIL","randomization failed");
        finish_item(seq_item);
      end
    endtask
  endclass 
endpackage 