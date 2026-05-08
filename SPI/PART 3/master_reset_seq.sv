package master_reset_seq_pack;
import uvm_pkg:: * ;
import master_seq_item_pack::* ;
`include "uvm_macros.svh"
class master_reset_seq extends uvm_sequence#(master_seq_item);
`uvm_object_utils(master_reset_seq)

master_seq_item seq_item;

function new(string name = "master_reset_seq");
super.new(name);
endfunction

task body();

seq_item=master_seq_item::type_id::create("seq_item");
start_item(seq_item);

seq_item.rst_n=0;
seq_item.MOSI=0;
seq_item.SS_n=1;
seq_item.SS_n_GOLDEN=1;
seq_item.MOSI_GOLDEN=0;

finish_item(seq_item);

endtask

endclass
endpackage