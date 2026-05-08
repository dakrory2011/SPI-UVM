package slave_test_pkg;
import uvm_pkg::*;
import slave_env_pkg::*;
import slave_main_seq_pack::* ;
import slave_reset_seq_pack::* ;
import slave_config_pkg ::*  ;
`include "uvm_macros.svh"

class slave_test extends uvm_test;

`uvm_component_utils(slave_test)

slave_config_obj cfg ;
slave_env env;
virtual slave_if  vif;
slave_main_seq main_seq;
slave_reset_seq reset_seq;

function new(string name = "slave_test" ,uvm_component parent = null);
super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
super.build_phase(phase);
env = slave_env::type_id::create("env" , this);
cfg= slave_config_obj::type_id::create("alsu_config_obj_test" , this);
main_seq = slave_main_seq::type_id::create("main_seq", this);
reset_seq = slave_reset_seq::type_id::create("reset_seq" , this);

if(!uvm_config_db #(virtual slave_if)::get(this, "" ,"SLAVE" , cfg.slave_config_vif ) ) begin
`uvm_fatal("build_phase" , "failed to get virtual interface") end

uvm_config_db #(slave_config_obj)::set(this,"*" ,"CFG" , cfg);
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