package master_main_seq_pack;
import uvm_pkg:: * ;
import master_seq_item_pack::* ;
`include "uvm_macros.svh"
class master_main_seq extends uvm_sequence#(master_seq_item);
`uvm_object_utils(master_main_seq)

master_seq_item seq_item;

function new(string name= "master_main_seq");
super.new(name);
endfunction

task body();
seq_item=master_seq_item::type_id::create("seq_item");

repeat(100000) begin
start_item(seq_item);
assert(seq_item.randomize());
finish_item(seq_item);

end
endtask
endclass
endpackage