package slave_monitor_pack;
import uvm_pkg::* ;
import slave_seq_item_pack::* ;
`include "uvm_macros.svh"
class slave_monitor extends uvm_monitor;
 `uvm_component_utils(slave_monitor)

 virtual slave_if  slave_monitor_vif ;
 slave_seq_item seq_item;
 uvm_analysis_port#(slave_seq_item) mon_ap;
 function new(string name = "slave_monitor" , uvm_component parent = null);
 super.new(name, parent);
 endfunction

function void build_phase(uvm_phase phase);
super.build_phase(phase);
mon_ap=new("mon_ap" , this);
endfunction

task run_phase (uvm_phase phase);
super.run_phase(phase);
forever begin
seq_item=slave_seq_item::type_id::create("seq_item" , this);

@(negedge slave_monitor_vif.clk);

seq_item.MOSI=slave_monitor_vif.MOSI;
seq_item.rst_n=slave_monitor_vif.rst_n;
seq_item.SS_n=slave_monitor_vif.SS_n;
seq_item.tx_valid=slave_monitor_vif.tx_valid;
seq_item.tx_data=slave_monitor_vif.tx_data;
seq_item.rx_data=slave_monitor_vif.rx_data;
seq_item.rx_valid=slave_monitor_vif.rx_valid;
seq_item.MISO=slave_monitor_vif.MISO;
seq_item.clk=slave_monitor_vif.clk;
seq_item.rx_data_ref=slave_monitor_vif.rx_data_ref;
seq_item.MISO_ref=slave_monitor_vif.MISO_ref;
seq_item.rx_valid_ref=slave_monitor_vif.rx_valid_ref;


//   rand logic        MOSI;      ........
//     rand logic        rst_n;   ........
//     rand logic        SS_n;    .......
//     rand logic        tx_valid; ........
//     rand logic [7:0]  tx_data; ..........
//     rand bit   [10:0] MO_data;   // MOSI frame data (11 bits)
//     bit   [2:0]       cmd_type;  // Command type (first 3 bits of MO_data)
//     logic      [9:0] rx_data;
    // logic             rx_valid, MISO;

mon_ap.write(seq_item);
`uvm_info("run-phase" , seq_item.convert2string() , UVM_HIGH)
end
endtask
endclass
endpackage