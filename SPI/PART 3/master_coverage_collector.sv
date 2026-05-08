package master_coverage_collector_pack;

  import uvm_pkg::*;
  import master_seq_item_pack::*;
  `include "uvm_macros.svh"

  class master_coverage_collector extends uvm_component;
    `uvm_component_utils(master_coverage_collector)
    
    master_seq_item seq_item;
    uvm_analysis_export #(master_seq_item) cov_export;
    uvm_tlm_analysis_fifo #(master_seq_item) cov_fifo;

    covergroup CovGroup;

      //MASTER_3

      cp_SS_n: coverpoint seq_item.SS_n {
        bins Write_CMD = (1 => 0 [*13] => 1);
        bins Read_CMD  = (1 => 0 [*25] => 1);
      }

      //MASTER_4
      cp_SS_edges: coverpoint seq_item.SS_n {
        bins SS_assert   = (1 => 0);
        bins SS_deassert = (0 => 1);
      }

  
    //MASTER_5
      cp_MOSI: coverpoint seq_item.MOSI {
        bins write_address = (0 => 0 => 0);
        bins write_data    = (0 => 0 => 1);
        bins read_address  = (1 => 1 => 0);
        bins read_data     = (1 => 1 => 1);
      }

    //MASTER_6
      cp_mosi_cmd_bit: coverpoint seq_item.MOSI {
        bins WRITE_CMD = {0};
        bins READ_CMD  = {1};
      }

    //MASTER_7
      cp_start: coverpoint seq_item.start {
        bins start_pulse = (0 => 1);
      }

    //MASTER_8
      cp_mosi_activity: coverpoint seq_item.MOSI {
        bins toggle[] = (0 => 1, 1 => 0);
      }

    //MASTER_9
      cross_SS_n_MOSI: cross cp_SS_n, cp_MOSI {
        bins valid_cross = binsof(cp_SS_n) && binsof(cp_MOSI);
      }

      //MASTER_10
      cross_cmd_mosi: cross cp_SS_edges, cp_mosi_cmd_bit {
        bins write_cmd = binsof(cp_SS_edges.SS_assert) &&
                         binsof(cp_mosi_cmd_bit.WRITE_CMD);
        bins read_cmd  = binsof(cp_SS_edges.SS_assert) &&
                         binsof(cp_mosi_cmd_bit.READ_CMD);
      }



    endgroup : CovGroup

    function new(string name = "master_coverage_collector",
                 uvm_component parent = null);
      super.new(name, parent);
      CovGroup = new();
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      cov_export = new("cov_export", this);
      cov_fifo   = new("cov_fifo", this);
    endfunction

    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      cov_export.connect(cov_fifo.analysis_export);
    endfunction

    task run_phase(uvm_phase phase);
      super.run_phase(phase);
      forever begin
        cov_fifo.get(seq_item);
        sample();
      end
    endtask

    task sample();
      if (seq_item.rst_n == 1)
        CovGroup.sample();
    endtask

  endclass 

endpackage
