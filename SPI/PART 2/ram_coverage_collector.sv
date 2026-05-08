package ram_coverage_collector_pack;
import uvm_pkg::* ;
import ram_seq_item_pack ::* ;
`include "uvm_macros.svh"

class ram_coverage_collector extends uvm_component;
`uvm_component_utils(ram_coverage_collector)

ram_seq_item seq_item ;
uvm_analysis_export#(ram_seq_item) cov_export;
uvm_tlm_analysis_fifo#(ram_seq_item) cov_fifo;

covergroup CovGroup ;
 
 //RAM_15
      cmd_type: coverpoint seq_item.din[9:8] {
          bins write_addr = {2'b00};
          bins write_data = {2'b01};
          bins read_addr  = {2'b10};
          bins read_data  = {2'b11};
      }

//RAM_15
       write_order: coverpoint seq_item.din[9:8] {
        bins wr_addr_wr_data = (2'b00 => 2'b01);
        bins rd_addr_rd_data = (2'b10 => 2'b11);
        bins full_seq = (2'b00 => 2'b01 => 2'b10 => 2'b11);
      }

//RAM_16
      rx: coverpoint seq_item.rx_valid
      {
        bins rx_valid_high = {1};
        bins rx_valid_low  = {0};

      }
//RAM_17
 tx: coverpoint seq_item.tx_valid
      {
        bins tx_valid_high = {1};
        bins tx_valid_low  = {0};

      }

//RAM_18
      cross_rx_valid: cross cmd_type, rx {
        bins cmd_all_rx_valid = binsof(cmd_type) &&  binsof(rx.rx_valid_high);
        bins read_data_rx_valid = binsof (cmd_type.read_data) && binsof (rx.rx_valid_high) ;
      }

//RAM_19
      cross_tx_valid: cross cmd_type, tx {
        bins rd_tx = binsof(cmd_type.read_data) &&
                     binsof(tx.tx_valid_high) ;
      }
endgroup

function new(string name="ram_coverage_collector" , uvm_component parent = null);
super.new(name, parent);
CovGroup = new();
endfunction

function void build_phase(uvm_phase phase);
super.build_phase(phase);
cov_export = new("cov_export" , this);
cov_fifo = new("cov_fifo" , this);
endfunction

function void connect_phase(uvm_phase phase);
super.connect_phase(phase);
cov_export.connect(cov_fifo.analysis_export);
endfunction

task run_phase(uvm_phase phase);

super.run_phase(phase);
forever begin
cov_fifo.get(seq_item);

Sample();

end
endtask

task Sample();
    if(seq_item.rst_n==1)
    CovGroup.sample();
  endtask


endclass
endpackage