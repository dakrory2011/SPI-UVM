package slave_coverage_collector_pack;
import uvm_pkg::* ;
import slave_seq_item_pack ::* ;
`include "uvm_macros.svh"

class slave_coverage_collector extends uvm_component;
`uvm_component_utils(slave_coverage_collector)

slave_seq_item seq_item ;
uvm_analysis_export#(slave_seq_item) cov_export;
uvm_tlm_analysis_fifo#(slave_seq_item) cov_fifo;

covergroup CovGroup ;
// SLAVE_12
  cp_rx_data: coverpoint seq_item.rx_data[9:8] {
    bins all_values[] = {[0:3]};                    
  }
// SLAVE_13
  cp_SS_n: coverpoint seq_item.SS_n {
    bins Write_CMD   = (1 => 0 [*13] => 1); 
    bins Read_CMD = (1 => 0 [*23] => 1); 
  }
// SLAVE_14
  cp_MOSI: coverpoint seq_item.MOSI {
    bins write_address = (0 => 0 => 0);
    bins write_data    = (0 => 0 => 1);
    bins read_address  = (1 => 1 => 0);
    bins read_data     = (1 => 1 => 1);
  }
// SLAVE_15
  cross_SS_n_MOSI: cross cp_SS_n, cp_MOSI {
    bins cross_mosi = binsof(cp_MOSI)  && binsof(cp_SS_n); // exclude invalid MOSI bins
  }

endgroup

function new(string name="slave_coverage_collector" , uvm_component parent = null);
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