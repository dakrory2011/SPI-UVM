package ram_env_pkg;
import uvm_pkg::*;
import ram_agent_pack::* ;
import ram_coverage_collector_pack::* ;
import ram_scoreboard_pack::* ;
`include "uvm_macros.svh"

class ram_env extends uvm_env;
`uvm_component_utils(ram_env)

ram_coverage_collector cov;
ram_agent agent;
ram_scoreboard sb;

function new(string name="slave_env" , uvm_component parent = null);
super.new(name , parent);
endfunction

function void build_phase(uvm_phase phase);
super.build_phase(phase);
cov=ram_coverage_collector::type_id::create("cov" , this);
agent=ram_agent::type_id::create("agent" , this);
sb=ram_scoreboard::type_id::create("sb" , this);
endfunction

function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
agent.agent_ap.connect(sb.sb_export);
agent.agent_ap.connect(cov.cov_export);

endfunction
endclass
endpackage