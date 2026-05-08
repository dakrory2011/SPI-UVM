package slave_main_seq_pack;
import uvm_pkg:: * ;
import slave_seq_item_pack::* ;
`include "uvm_macros.svh"
class slave_main_seq extends uvm_sequence#(slave_seq_item);
`uvm_object_utils(slave_main_seq)

slave_seq_item seq_item;

function new(string name= "slave_main_seq");
super.new(name);
endfunction

task body();
seq_item=slave_seq_item::type_id::create("seq_item");

repeat(10000) begin
// start_item(seq_item);
//  seq_item.constraint_mode(1);

//         seq_item.c_write_cmd.constraint_mode(0);
//         seq_item.c_read_cmd.constraint_mode(0);

        
//         seq_item.c_write_sequence.constraint_mode(1);
//         seq_item.c_post_write_data.constraint_mode(1);
//         seq_item.c_read_sequence.constraint_mode(1);
//         seq_item.c_post_read_data.constraint_mode(1);

// assert(seq_item.randomize());
// finish_item(seq_item);

end
endtask
endclass
endpackage