package master_agent_pack;
import uvm_pkg::* ;
import master_config_pkg::*;
import master_seq_item_pack::* ;
import master_sequencer_pack::* ;
import master_driver_pack::* ;
import master_monitor_pack::* ;

`include "uvm_macros.svh"

class master_agent extends uvm_agent;
`uvm_component_utils(master_agent)
master_sequencer sqr;
master_driver drv;
master_monitor mon;
master_config_obj cfg;
 uvm_analysis_port#(master_seq_item) agent_ap;

function new(string name="master_agent" , uvm_component parent = null);
 super.new(name , parent);
 endfunction

 function void build_phase(uvm_phase phase);
super.build_phase(phase);
if(!uvm_config_db#(master_config_obj)::get(this,"","CFG" , cfg)) begin
`uvm_fatal("build-phase", "Failed to get Config Object") 
end
drv=master_driver::type_id::create("drv", this);
mon=master_monitor::type_id::create("mon" , this);
sqr=master_sequencer::type_id::create("sqr" , this);
agent_ap= new("agent_ap", this);
 endfunction

function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
drv.master_driver_vif=cfg.master_config_vif;
mon.master_monitor_vif=cfg.master_config_vif;
mon.mon_ap.connect(agent_ap);
drv.seq_item_port.connect(sqr.seq_item_export);
endfunction
endclass
endpackage