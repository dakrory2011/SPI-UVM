package spi_test_pkg;

import uvm_pkg::*;
import spi_env_pkg::*;
import ram_wr_rd_seq_pack::* ;
import spi_config_pkg ::*  ;
import slave_env_pkg::* ;
import slave_config_pkg::* ;
import ram_config_pkg::* ;
import ram_env_pkg::* ;
import master_main_seq_pack::* ;
import slave_main_seq_pack::*;
import master_config_pkg::* ;
import spi_main_virtual_seq_pack::*;
`include "uvm_macros.svh"

class spi_test extends uvm_test;

`uvm_component_utils(spi_test)

spi_config_obj spi_cfg ;
spi_env spi_ev;
spi_main_virtual_seq main_seq;
function new(string name = "spi_test" ,uvm_component parent = null);
super.new(name,parent);
endfunction

function void build_phase(uvm_phase phase);
super.build_phase(phase);
spi_ev = spi_env::type_id::create("spi_ev" , this);

spi_cfg= spi_config_obj::type_id::create("spi_cfg" , this);

main_seq = spi_main_virtual_seq::type_id::create("main_seq" , this);

if(!uvm_config_db #(virtual slave_if)::get(this, "" ,"SLAVE" ,spi_cfg.slave_config.slave_config_vif ) ) begin
`uvm_fatal("build_phase" , "failed to get slave virtual interface") end

if(!uvm_config_db #(virtual ram_if)::get(this, "" , "RAM" , spi_cfg.ram_config.ram_config_vif)) begin
  `uvm_fatal ("build_phase" , "Test - unable to get virtual interface ");
  end
  if(!uvm_config_db #(virtual master_if)::get(this, "" , "MASTER" , spi_cfg.master_config.master_config_vif)) begin
  `uvm_fatal ("build_phase" , "Test - unable to get virtual interface ");
  end

  spi_cfg.master_config.is_active  = UVM_ACTIVE;
  spi_cfg.ram_config.is_active = UVM_ACTIVE;
  spi_cfg.master_config.is_active = UVM_ACTIVE;

uvm_config_db #(slave_config_obj)::set(this,"*" ,"CFG" ,spi_cfg.slave_config );
uvm_config_db#(ram_config_obj)::set(this, "*", "CFG", spi_cfg.ram_config );
uvm_config_db#(master_config_obj)::set(this, "*", "CFG", spi_cfg.master_config);

endfunction

task run_phase(uvm_phase phase);
super.run_phase(phase);
phase.raise_objection(this);

main_seq.start(spi_ev.m_virtual_seqr);
`uvm_info("run-phase" , "Main Sequence Started" , UVM_LOW)

phase.drop_objection(this);
endtask
endclass
endpackage