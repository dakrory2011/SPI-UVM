package master_env_pkg;
import uvm_pkg::*;
import master_agent_pack::* ;
import master_coverage_collector_pack::* ;
import master_scoreboard_pack::* ;
`include "uvm_macros.svh"

class master_env extends uvm_env;
`uvm_component_utils(master_env)

master_coverage_collector cov;
master_agent agent;
master_scoreboard sb;

function new(string name="master_env" , uvm_component parent = null);
super.new(name , parent);
endfunction

function void build_phase(uvm_phase phase);
super.build_phase(phase);
cov=master_coverage_collector::type_id::create("cov" , this);
agent=master_agent::type_id::create("agent" , this);
sb=master_scoreboard::type_id::create("sb" , this);
endfunction

function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
agent.agent_ap.connect(sb.sb_export);
agent.agent_ap.connect(cov.cov_export);

endfunction
endclass
endpackage
//slave