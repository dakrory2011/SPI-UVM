package slave_agent_pack;
import uvm_pkg::* ;
import slave_config_pkg::*;
import slave_seq_item_pack::* ;
import slave_sequencer_pack::* ;
import slave_driver_pack::* ;
import slave_monitor_pack::* ;

`include "uvm_macros.svh"

class slave_agent extends uvm_agent;
`uvm_component_utils(slave_agent)
slave_sequencer sqr;
slave_driver drv;
slave_monitor mon;
slave_config_obj cfg;
 uvm_analysis_port#(slave_seq_item) agent_ap;

function new(string name="slave_agent" , uvm_component parent = null);
 super.new(name , parent);
 endfunction

 function void build_phase(uvm_phase phase);
super.build_phase(phase);
if(!uvm_config_db#(slave_config_obj)::get(this,"","CFG" , cfg)) begin
`uvm_fatal("build-phase", "Failed to get Config Object") 
end
drv=slave_driver::type_id::create("drv", this);
mon=slave_monitor::type_id::create("mon" , this);
sqr=slave_sequencer::type_id::create("sqr" , this);
agent_ap= new("agent_ap", this);
 endfunction

function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
drv.slave_driver_vif=cfg.slave_config_vif;
mon.slave_monitor_vif=cfg.slave_config_vif;
mon.mon_ap.connect(agent_ap);
drv.seq_item_port.connect(sqr.seq_item_export);
endfunction

endclass
endpackage