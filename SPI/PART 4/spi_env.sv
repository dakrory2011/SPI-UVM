package spi_env_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import master_env_pkg::*;
  import slave_env_pkg::*;
  import ram_env_pkg::*;
  import spi_virtual_sequencer_pack::*;
  import spi_main_virtual_seq_pack::*;

  class spi_env extends uvm_env;
    `uvm_component_utils(spi_env)


    master_env m_master_env;
    slave_env  m_slave_env;
    ram_env    m_ram_env;


    spi_virtual_sequencer m_virtual_seqr;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);

      m_master_env = master_env::type_id::create("m_master_env", this);
      m_slave_env  = slave_env::type_id::create("m_slave_env", this);
      m_ram_env    = ram_env::type_id::create("m_ram_env", this);

 
      m_virtual_seqr = spi_virtual_sequencer::type_id::create("m_virtual_seqr", this);
    endfunction

    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
  
      m_virtual_seqr.master_seqr = m_master_env.agent.sqr;
      m_virtual_seqr.slave_seqr  = m_slave_env.agent.sqr;
      m_virtual_seqr.ram_seqr    = m_ram_env.agent.sqr;

    endfunction
  endclass
endpackage