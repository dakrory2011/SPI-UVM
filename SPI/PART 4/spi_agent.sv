package spi_agent_pack;
import uvm_pkg::* ;
import spi_config_pkg::*;
import spi_seq_item_pack::* ;
import spi_sequencer_pack::* ;
import spi_driver_pack::* ;
import spi_monitor_pack::* ;

`include "uvm_macros.svh"

class spi_agent extends uvm_agent;
`uvm_component_utils(spi_agent)
spi_sequencer sqr;
spi_driver drv;
spi_monitor mon;
spi_config_obj cfg;
 uvm_analysis_port#(spi_seq_item) agent_ap;

function new(string name="spi_agent" , uvm_component parent = null);
 super.new(name , parent);
 endfunction

 function void build_phase(uvm_phase phase);
super.build_phase(phase);
if(!uvm_config_db#(spi_config_obj)::get(this,"","CFG" , cfg)) begin
`uvm_fatal("build-phase", "Failed to get Config Object") 
end

 if(cfg.is_active == UVM_ACTIVE) begin
drv=spi_driver::type_id::create("drv", this);
sqr=spi_sequencer::type_id::create("sqr" , this);
 end

mon=spi_monitor::type_id::create("mon" , this);
agent_ap= new("agent_ap", this);
 endfunction

function void connect_phase(uvm_phase phase);
super.connect_phase(phase);

 if(cfg.is_active == UVM_ACTIVE) begin
drv.spi_driver_vif=cfg.spi_config_vif;
drv.seq_item_port.connect(sqr.seq_item_export);
 end
mon.spi_monitor_vif=cfg.spi_config_vif;
mon.mon_ap.connect(agent_ap);

endfunction

endclass
endpackage