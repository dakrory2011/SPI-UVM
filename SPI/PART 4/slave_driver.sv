package slave_driver_pack;
import uvm_pkg::*;
import slave_seq_item_pack::* ;
`include "uvm_macros.svh"

class slave_driver extends uvm_driver#(slave_seq_item);
`uvm_component_utils(slave_driver)
virtual slave_if slave_driver_vif;
slave_seq_item seq_item;

function new(string name = "slave_driver" , uvm_component parent = null);
super.new(name,parent);
endfunction

task run_phase(uvm_phase phase);
super.run_phase(phase);
forever begin
seq_item = slave_seq_item::type_id::create("seq_item");
seq_item_port.get_next_item(seq_item);


slave_driver_vif.MOSI=seq_item.MOSI ;
slave_driver_vif.rst_n=seq_item.rst_n ;
slave_driver_vif.SS_n=seq_item.SS_n;
slave_driver_vif.tx_valid=seq_item.tx_valid;
slave_driver_vif.tx_data=seq_item.tx_data;


@(negedge slave_driver_vif.clk);
seq_item_port.item_done();
`uvm_info("run-phase" , seq_item.convert2string() , UVM_HIGH)

 end
endtask
endclass
endpackage