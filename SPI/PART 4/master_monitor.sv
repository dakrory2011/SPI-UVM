package master_monitor_pack;
import uvm_pkg::* ;
import master_seq_item_pack::* ;
`include "uvm_macros.svh"
class master_monitor extends uvm_monitor;
 `uvm_component_utils(master_monitor)

 virtual master_if  master_monitor_vif ;
 master_seq_item seq_item;
 uvm_analysis_port#(master_seq_item) mon_ap;
 function new(string name = "master_monitor" , uvm_component parent = null);
 super.new(name, parent);
 endfunction

function void build_phase(uvm_phase phase);
super.build_phase(phase);
mon_ap=new("mon_ap" , this);
endfunction

task run_phase (uvm_phase phase);
super.run_phase(phase);
forever begin
seq_item=master_seq_item::type_id::create("seq_item" , this);

@(negedge master_monitor_vif.clk);

seq_item.MOSI=master_monitor_vif.MOSI;
seq_item.rst_n=master_monitor_vif.rst_n;
seq_item.SS_n=master_monitor_vif.SS_n;
seq_item.tx_data=master_monitor_vif.tx_data;
seq_item.tx_address=master_monitor_vif.tx_address;
seq_item.MISO=master_monitor_vif.MISO;
seq_item.clk=master_monitor_vif.clk;
seq_item.MOSI_GOLDEN=master_monitor_vif.MOSI_GOLDEN;
seq_item.SS_n_GOLDEN=master_monitor_vif.SS_n_GOLDEN;
seq_item.start=master_monitor_vif.start;

mon_ap.write(seq_item);
`uvm_info("run-phase" , seq_item.convert2string() , UVM_HIGH)
end
endtask
endclass
endpackage