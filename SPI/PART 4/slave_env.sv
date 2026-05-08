package slave_env_pkg;
import uvm_pkg::*;
import slave_agent_pack::* ;
import slave_coverage_collector_pack::* ;
import slave_scoreboard_pack::* ;
`include "uvm_macros.svh"

class slave_env extends uvm_env;
`uvm_component_utils(slave_env)

slave_coverage_collector cov;
slave_agent agent;
slave_scoreboard sb;

function new(string name="slave_env" , uvm_component parent = null);
super.new(name , parent);
endfunction

function void build_phase(uvm_phase phase);
super.build_phase(phase);
cov=slave_coverage_collector::type_id::create("cov" , this);
agent=slave_agent::type_id::create("agent" , this);
sb=slave_scoreboard::type_id::create("sb" , this);
endfunction

function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
agent.agent_ap.connect(sb.sb_export);
agent.agent_ap.connect(cov.cov_export);

endfunction
endclass
endpackage