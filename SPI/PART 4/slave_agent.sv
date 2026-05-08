package slave_agent_pack;
  import uvm_pkg::*;
  import slave_config_pkg::*;
  import slave_seq_item_pack::*;
  import slave_sequencer_pack::*;
  import slave_driver_pack::*;
  import slave_monitor_pack::*;
  import spi_config_pkg::*;
  
  `include "uvm_macros.svh"

  // ------------------------------------------------------------
  // Slave agent
  // ------------------------------------------------------------
  class slave_agent extends uvm_agent;
    `uvm_component_utils(slave_agent)

    // Internal objects
    slave_seq_item      seq_item;
    slave_sequencer     sqr;       // ✅ Sequencer must be named 'seqr' for virtual sequencer
    slave_driver        drv;
    slave_monitor       mon;
    slave_config_obj    cfg;
    spi_config_obj      spi_cfg;

    // Analysis port
    uvm_analysis_port#(slave_seq_item) agent_ap;

    // ------------------------------------------------------------
    // Constructor
    // ------------------------------------------------------------
    function new(string name="slave_agent", uvm_component parent=null);
      super.new(name, parent);
    endfunction

    // ------------------------------------------------------------
    // Build phase
    // ------------------------------------------------------------
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);

      // Get SPI configuration object
      if(!uvm_config_db#(slave_config_obj)::get(this, "", "CFG", cfg)) begin
        `uvm_fatal("BUILD_PHASE", "Failed to get Config Object")
      end


      // Only build driver and sequencer if agent is active
      if(cfg.is_active == UVM_ACTIVE) begin
        drv  = slave_driver::type_id::create("drv", this);
        sqr = slave_sequencer::type_id::create("seqr", this); // ✅ field name matches virtual sequencer
      end

      // Build monitor (always built)
      mon = slave_monitor::type_id::create("mon", this);

      // Create analysis port
      agent_ap = new("agent_ap", this);
    endfunction

    // ------------------------------------------------------------
    // Connect phase
    // ------------------------------------------------------------
    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);

      if(cfg.is_active == UVM_ACTIVE) begin
        drv.slave_driver_vif = cfg.slave_config_vif;
        drv.seq_item_port.connect(sqr.seq_item_export);
      end

      mon.slave_monitor_vif = cfg.slave_config_vif;
      mon.mon_ap.connect(agent_ap);
    endfunction

  endclass
endpackage
