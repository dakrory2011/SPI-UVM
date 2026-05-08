package ram_test_pkg;
import uvm_pkg::*;
import ram_env_pkg::*;
import ram_reset_seq_pack::* ;
import ram_wr_only_seq_pack::* ;
import ram_rd_only_seq_pack::* ;
import ram_wr_rd_seq_pack::* ;
import ram_config_pkg ::*  ;
`include "uvm_macros.svh"

class ram_test extends uvm_test;

`uvm_component_utils(ram_test)

ram_config_obj cfg ;
ram_env env;
virtual ram_if  vif;
ram_wr_only_seq wr_only_seq;
ram_reset_seq reset_seq;
ram_wr_rd_seq wr_rd_seq;
ram_rd_only_seq rd_only_seq;

function new(string name = "ram_test" ,uvm_component parent = null);
super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
super.build_phase(phase);
env = ram_env::type_id::create("env" , this);
cfg= ram_config_obj::type_id::create("alsu_config_obj_test" , this);
 wr_only_seq= ram_wr_only_seq::type_id::create("rw_only_seq", this);
wr_rd_seq = ram_wr_rd_seq::type_id::create("wr_rd_seq" , this);
rd_only_seq = ram_rd_only_seq::type_id::create("rd_only_seq" , this);
reset_seq = ram_reset_seq::type_id::create("reset_seq" , this);

if(!uvm_config_db #(virtual ram_if)::get(this, "" ,"RAM" , cfg.ram_config_vif ) ) begin
`uvm_fatal("build_phase" , "failed to get virtual interface") end

uvm_config_db #(ram_config_obj)::set(this,"*" ,"CFG" , cfg);
endfunction

task run_phase(uvm_phase phase);
super.run_phase(phase);
phase.raise_objection(this);

reset_seq.start(env.agent.sqr);
wr_only_seq.start(env.agent.sqr);
wr_rd_seq.start(env.agent.sqr);
rd_only_seq.start(env.agent.sqr);

phase.drop_objection(this);
endtask
endclass
endpackage