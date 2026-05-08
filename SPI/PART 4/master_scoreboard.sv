package master_scoreboard_pack;
import uvm_pkg:: * ;
import master_seq_item_pack ::* ;
`include "uvm_macros.svh"

class master_scoreboard extends uvm_scoreboard;
`uvm_component_utils(master_scoreboard)

virtual master_if vif;
uvm_analysis_export#(master_seq_item) sb_export;
uvm_tlm_analysis_fifo#(master_seq_item) sb_fifo;
master_seq_item seq_item;
integer correct_count =0;
integer error_count=0;

function new(string name = "master_scoreboard" , uvm_component parent = null);
super.new(name, parent);
endfunction

function void build_phase(uvm_phase phase);
super.build_phase(phase);
sb_fifo= new("sb_fifo" , this);
sb_export= new("sb_export" , this);
endfunction

function void connect_phase (uvm_phase phase);
super.connect_phase(phase);
sb_export.connect(sb_fifo.analysis_export);
endfunction


task run_phase(uvm_phase phase);
super.run_phase(phase);

forever begin

sb_fifo.get(seq_item);

// tx_valid_d2 = tx_valid_d1;
// tx_valid_d1 = seq_item.tx_valid; 
 if( (seq_item.tx_address!=0 && seq_item.tx_data!=0 )   || (seq_item.tx_address!=8'bx && seq_item.tx_data!=8'bx )  ) begin
if(  (seq_item.SS_n == seq_item.SS_n_GOLDEN ) && (seq_item.MOSI_GOLDEN == seq_item.MOSI) ) begin
correct_count++;
end
else begin
    if(seq_item.MOSI != 1'bx) begin
error_count++;
`uvm_info("run-phase" , $sformatf(" Write Transaction Failed! , Data from DUT:%b , %b , while Data from Ref: %b  , %b " , seq_item.SS_n , seq_item.MOSI, seq_item.SS_n_GOLDEN , seq_item.MOSI_GOLDEN ), UVM_NONE) 
end
end
 end
end
endtask

function void report_phase (uvm_phase phase);
super.report_phase(phase);

`uvm_info("report-phase" , $sformatf("Number of Succesful Transaction: %d" , correct_count) , UVM_LOW)
`uvm_info("report-phase" , $sformatf("Number of Failed Transaction: %d" , error_count) , UVM_LOW)
endfunction

endclass
endpackage