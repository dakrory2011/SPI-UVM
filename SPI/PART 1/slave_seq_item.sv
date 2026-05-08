package slave_seq_item_pack;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  class slave_seq_item extends uvm_sequence_item;
    `uvm_object_utils(slave_seq_item)

    rand logic        MOSI;
    rand logic        rst_n;
    rand logic        SS_n;
    logic             tx_valid;
    logic [7:0]  tx_data;
    rand bit   [10:0] MO_data;   
    bit   [2:0]       cmd_type;
    bit    [9:0]      rx_data;
    bit               rx_valid = 0;
    logic             MISO;
    logic             clk;
    logic      [9:0]  rx_data_ref;
    bit               rx_valid_ref;
    logic             MISO_ref;
    logic      [6:0]  cycle_count;
    rand logic [7:0] tx_data_temp;

  
    static bit [2:0]   prev_cmd = 3'b000;
    bit                allow_110 = 1'b1;
    bit                prev_rx_valid = 0;  

// SLAVE_1
    constraint c_rst_n {
      rst_n dist {1 := 95, 0 := 5};
    }
// SLAVE_2
    constraint c_valid_cmd {
      allow_110 == 1 -> MO_data[10:8] inside {3'b000, 3'b001, 3'b110, 3'b111};
      allow_110 == 0 -> MO_data[10:8] inside {3'b000, 3'b001, 3'b111};
    }
// SLAVE_3
    function void pre_randomize();
      allow_110 = (prev_cmd != 3'b110);
    endfunction
// SLAVE_4
    function void post_randomize();
      static int        cycle_state = 0;
      static bit [10:0] temp_MO_data = 11'b0;
      static bit [2:0]  curr_cmd = 3'b000;
      int frame_len;

      if (!rst_n) begin
        cycle_state = 0;
        SS_n        = 1;
        MOSI        = 0;
        tx_valid    = 0;
        tx_data =0;
        return;
      end

      if (cycle_state == 0) begin
        temp_MO_data = MO_data;
        curr_cmd     = temp_MO_data[10:8];
        cmd_type     = curr_cmd;
        SS_n         = 1;
        MOSI         = 0;
        tx_valid     = 0;
      end
      else begin
        SS_n = 0;

        if (cycle_state >= 3 && cycle_state <= 12)
          MOSI = temp_MO_data[12 - cycle_state];
        else if (cycle_state < 3)
          MOSI = curr_cmd[3 - cycle_state];
        else
          MOSI = 1'b0;

        if (curr_cmd == 3'b111) begin
          if (cycle_state >= 14 && cycle_state <= 22)
            tx_valid = 1;
          else begin
            tx_valid = 0;
          end
           if (cycle_state == 14)
            tx_data = tx_data_temp;
        end
        else begin
          tx_valid = 0;
        end
      end

      frame_len = (curr_cmd == 3'b111) ? 24 : 14;

 
      prev_rx_valid = rx_valid;

      cycle_state = (cycle_state + 1) % frame_len;
      prev_cmd    = curr_cmd;
      cycle_count = cycle_state;

    endfunction

    function string convert2string();
      return $sformatf("MOSI:%b, rst_n:%b, SS_n:%b, tx_valid:%b, tx_data:%b, rx_data:%b, rx_valid:%b, MISO:%b",
                       MOSI, rst_n, SS_n, tx_valid, tx_data, rx_data, rx_valid, MISO);
    endfunction

  endclass
endpackage
