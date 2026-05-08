package master_test_pkg;
import uvm_pkg::*;
import master_env_pkg::*;
import master_main_seq_pack::* ;
import master_reset_seq_pack::* ;
import master_config_pkg ::*  ;
`include "uvm_macros.svh"

class master_test extends uvm_test;

`uvm_component_utils(master_test)

master_config_obj cfg ;
master_env env;
virtual master_if  vif;
master_main_seq main_seq;
master_reset_seq reset_seq;

function new(string name = "master_test" ,uvm_component parent = null);
super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
super.build_phase(phase);
env = master_env::type_id::create("env" , this);
cfg= master_config_obj::type_id::create("cfg" , this);
main_seq = master_main_seq::type_id::create("main_seq", this);
reset_seq = master_reset_seq::type_id::create("reset_seq" , this);

if(!uvm_config_db #(virtual master_if)::get(this, "" ,"MASTER" , cfg.master_config_vif ) ) begin
`uvm_fatal("build_phase" , "failed to get virtual interface") end

uvm_config_db #(master_config_obj)::set(this,"*" ,"CFG" , cfg);
endfunction

task run_phase(uvm_phase phase);
super.run_phase(phase);
phase.raise_objection(this);

reset_seq.start(env.agent.sqr);
`uvm_info("run-phase" , "Reset Sequence Started" , UVM_LOW)
main_seq.start(env.agent.sqr);
`uvm_info("run-phase" , "Main Sequence Started" , UVM_LOW)

phase.drop_objection(this);
endtask
endclass
endpackage