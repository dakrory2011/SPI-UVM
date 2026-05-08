package master_sequencer_pack;
import uvm_pkg::*;
import master_seq_item_pack:: * ;
`include "uvm_macros.svh"

class master_sequencer extends uvm_sequencer #(master_seq_item);
`uvm_component_utils(master_sequencer)

function new(string name="master_sequencer" , uvm_component parent = null);
super.new(name,parent);
endfunction

endclass
//slave

endpackage