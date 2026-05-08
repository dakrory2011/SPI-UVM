package ram_agent_pack;
import uvm_pkg::* ;
import ram_config_pkg::*;
import ram_seq_item_pack::* ;
import ram_sequencer_pack::* ;
import ram_driver_pack::* ;
import ram_monitor_pack::* ;
import spi_config_pkg::*;

`include "uvm_macros.svh"

class ram_agent extends uvm_agent;
`uvm_component_utils(ram_agent)
    
    ram_sequencer sqr;
    ram_driver drv;
    ram_monitor mon;
    ram_config_obj cfg;
    spi_config_obj spi_cfg;

 uvm_analysis_port#(ram_seq_item) agent_ap;

function new(string name="ram_agent" , uvm_component parent = null);
 super.new(name , parent);
 endfunction

 function void build_phase(uvm_phase phase);
super.build_phase(phase);
if(!uvm_config_db#(ram_config_obj)::get(this,"","CFG" , cfg)) begin
`uvm_fatal("build-phase", "Failed to get Config Object") 
end
 if(cfg.is_active == UVM_ACTIVE) begin
drv=ram_driver::type_id::create("drv", this);
sqr=ram_sequencer::type_id::create("sqr" , this);
 end
mon=ram_monitor::type_id::create("mon" , this);
// sqr=ram_sequencer::type_id::create("sqr" , this);
agent_ap= new("agent_ap", this);


 endfunction

function void connect_phase(uvm_phase phase);

super.connect_phase(phase);

 if(cfg.is_active == UVM_ACTIVE) begin
drv.ram_driver_vif=cfg.ram_config_vif;
drv.seq_item_port.connect(sqr.seq_item_export);
 end
mon.ram_monitor_vif=cfg.ram_config_vif;
mon.mon_ap.connect(agent_ap);

endfunction

endclass
endpackage