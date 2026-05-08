package spi_monitor_pack;
import uvm_pkg::* ;
import spi_seq_item_pack::* ;
`include "uvm_macros.svh"
class spi_monitor extends uvm_monitor;
 `uvm_component_utils(spi_monitor)

 virtual wrapper_if  spi_monitor_vif ;
 spi_seq_item seq_item;
 uvm_analysis_port#(spi_seq_item) mon_ap;

 function new(string name = "spi_monitor" , uvm_component parent = null);
 super.new(name, parent);
 endfunction

function void build_phase(uvm_phase phase);
super.build_phase(phase);
mon_ap=new("mon_ap" , this);
endfunction

task run_phase (uvm_phase phase);
super.run_phase(phase);
forever begin
seq_item=spi_seq_item::type_id::create("seq_item" , this);

@(negedge spi_monitor_vif.clk);

seq_item.MOSI=spi_monitor_vif.MOSI;
seq_item.rst_n=spi_monitor_vif.rst_n;
seq_item.SS_n=spi_monitor_vif.SS_n;
seq_item.MISO=spi_monitor_vif.MISO;
// seq_item.MISO_GOLDEN = spi_monitor_vif.MISO_GOLDEN;

mon_ap.write(seq_item);
`uvm_info("run-phase" , seq_item.convert2string() , UVM_HIGH)
end
endtask
endclass
endpackage