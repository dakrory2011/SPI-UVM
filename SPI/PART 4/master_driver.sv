package master_driver_pack;
import uvm_pkg::*;
import master_seq_item_pack::* ;
`include "uvm_macros.svh"

class master_driver extends uvm_driver#(master_seq_item);
`uvm_component_utils(master_driver)
virtual master_if master_driver_vif;
master_seq_item seq_item;
function new(string name = "master_driver" , uvm_component parent = null);
super.new(name,parent);
endfunction

task run_phase(uvm_phase phase);
super.run_phase(phase);
forever begin
    
seq_item = master_seq_item::type_id::create("seq_item");
seq_item_port.get_next_item(seq_item);


master_driver_vif.MISO=seq_item.MISO ;
master_driver_vif.rst_n=seq_item.rst_n ;
master_driver_vif.tx_data=seq_item.tx_data;
master_driver_vif.tx_address=seq_item.tx_address;
master_driver_vif.start=seq_item.start;
master_driver_vif.Write_Read=seq_item.Write_Read;

@(negedge master_driver_vif.clk);
seq_item_port.item_done();
`uvm_info("run-phase" , seq_item.convert2string() , UVM_HIGH)

 end
endtask
endclass
endpackage

//slave