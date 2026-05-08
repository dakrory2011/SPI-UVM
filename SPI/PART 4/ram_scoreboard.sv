package ram_scoreboard_pack;
import uvm_pkg:: * ;
import ram_seq_item_pack ::* ;
`include "uvm_macros.svh"

class ram_scoreboard extends uvm_scoreboard;
`uvm_component_utils(ram_scoreboard)

virtual ram_if vif;
uvm_analysis_export#(ram_seq_item) sb_export;
uvm_tlm_analysis_fifo#(ram_seq_item) sb_fifo;
ram_seq_item seq_item;
integer correct_count =0;
integer error_count=0;
logic rx_valid_d1;
        logic rx_valid_d2;

bit [7:0] ref_mem [255:0];
bit [7:0] wr_addr, rd_addr;


function new(string name = "ram_scoreboard" , uvm_component parent = null);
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

  rx_valid_d2=rx_valid_d1;
      rx_valid_d1=seq_item.rx_valid;

 
 if ( (seq_item.dout ==seq_item.dout_ref )&& (seq_item.tx_valid === seq_item.tx_valid_ref) ) begin
          correct_count++;
        end
        else begin
          if(seq_item.dout != 8'hxx) begin
          error_count++;
          `uvm_info("run-phase" , $sformatf(" Write Transaction Failed! , Data from DUT:%b , while Data from Ref: %b " , seq_item.dout , seq_item.dout_ref) , UVM_NONE)
          `uvm_info("run-phase" , $sformatf(" Write Transaction Failed! , Data from DUT:%b , while Data from Ref: %b " , seq_item.tx_valid , seq_item.tx_valid_ref) , UVM_NONE)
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