package slave_scoreboard_pack;
import uvm_pkg:: * ;
import slave_seq_item_pack ::* ;
`include "uvm_macros.svh"

class slave_scoreboard extends uvm_scoreboard;
`uvm_component_utils(slave_scoreboard)

virtual slave_if vif;
uvm_analysis_export#(slave_seq_item) sb_export;
uvm_tlm_analysis_fifo#(slave_seq_item) sb_fifo;
slave_seq_item seq_item;
integer correct_count =0;
integer error_count=0;
logic tx_valid_d1;
logic tx_valid_d2;

function new(string name = "slave_scoreboard" , uvm_component parent = null);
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

tx_valid_d2 = tx_valid_d1;
tx_valid_d1 = seq_item.tx_valid; // assuming tx_valid is in seq_item
        // ----------------------------------------------------------
// if(seq_item.rx_data[9:8] ==2'b11 && seq_item.rx_valid)
// seq_item.tx_valid=1;
//Write check

// SLAVE_10
if(seq_item.SS_n && (seq_item.rx_data[9:8]==2'b00 || seq_item.rx_data[9:8]==2'b01 || seq_item.rx_data[9:8]==3'b10) && !tx_valid_d2 && !tx_valid_d1) begin
if(seq_item.rx_data == seq_item.rx_data_ref)
correct_count++;
else begin
error_count++;
`uvm_info("run-phase" , $sformatf(" Write Transaction Failed! , Data from DUT:%b , while Data from Ref: %b " , seq_item.rx_data , seq_item.rx_data_ref) , UVM_NONE)
end
end
//Read Check

// SLAVE_11
if(seq_item.tx_valid && seq_item.rx_data[9:8] ==2'b11 && seq_item.rx_valid==0)
begin
if(seq_item.MISO == seq_item.MISO_ref)
correct_count++;
else begin
error_count++;
`uvm_info("run-phase" , $sformatf(" Read Transaction Failed! , Data from DUT:%d , while Data from Ref: %d " , seq_item.MISO , seq_item.MISO_ref) , UVM_NONE)
end
end


end
endtask

// task ref_model();
//     static reg [3:0] bit_count;
//     static reg [7:0] tx_shift_reg;
//     static reg shifting;
//     static reg [1:0] valid_delay;

//     if (!seq_item.rst_n) begin
//         rx_data_ref  = 10'b0;
//         rx_valid_ref = 1'b0;
//         MISO_ref     = 1'b0;
//         bit_count    = 0;
//         tx_shift_reg = 8'b0;
//         shifting     = 1'b0;
//         valid_delay  = 0;
//     end 
//     else if (seq_item.SS_n) begin
//         rx_valid_ref = 0;
//         bit_count    = 0;
//         shifting     = 0;
//         MISO_ref     = 0;
//         valid_delay  = 0;
//     end 
//     else begin
//         rx_data_ref = {rx_data_ref[8:0], seq_item.MOSI};
//         bit_count   = bit_count + 1;
//         if (seq_item.tx_valid && !shifting) begin
//             tx_shift_reg = seq_item.tx_data;
//             MISO_ref     = seq_item.tx_data[7];
//             shifting     = 1'b1;
//         end 
//         else if (shifting) begin
//             rx_valid_ref = 1;
//             MISO_ref     = tx_shift_reg[6];
//             tx_shift_reg = {tx_shift_reg[6:0], 1'b0};
//         end 
//         else begin
//             MISO_ref = 1'b0;
//         end

//         if (bit_count == 9) valid_delay = 1;
//         else if (valid_delay != 0) valid_delay = valid_delay - 1;

//         if (valid_delay == 1)
//             rx_valid_ref = 1;
//     end
// endtask


function void report_phase (uvm_phase phase);
super.report_phase(phase);

`uvm_info("report-phase" , $sformatf("Number of Succesful Transaction: %d" , correct_count) , UVM_LOW)
`uvm_info("report-phase" , $sformatf("Number of Failed Transaction: %d" , error_count) , UVM_LOW)
endfunction

endclass
endpackage