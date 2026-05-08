package spi_seq_item_pack;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  class spi_seq_item extends uvm_sequence_item;
    `uvm_object_utils(spi_seq_item)

    rand logic        MOSI;
    rand logic        rst_n;
    rand logic        SS_n;
    rand bit   [10:0] MO_data;   
    bit   [2:0]       cmd_type;
    bit    [9:0]      rx_data;
    logic             MISO;
    logic             clk;
    logic             MISO_GOLDEN;
    logic      [6:0]  cycle_count;
    

    static bit [2:0]   prev_cmd = 3'b000;
    bit                allow_110 = 1'b1;
    bit                prev_rx_valid = 0; 

    constraint c_rst_n {
      rst_n dist {1 := 99, 0 := 1};
    }

    constraint c_valid_cmd {
      allow_110 == 1 -> MO_data[10:8] inside {3'b000, 3'b001, 3'b110, 3'b111};
      allow_110 == 0 -> MO_data[10:8] inside {3'b000, 3'b001, 3'b111};
    }

constraint c_write_sequence {
      if (prev_cmd == 3'b000)
        MO_data[10:8] inside {3'b000, 3'b001};
    }

    constraint c_post_write_data {
      if (prev_cmd == 3'b001)
        MO_data[10:8] dist {3'b110 := 60, 3'b000 := 40};
    }

    constraint c_read_sequence {
      if (prev_cmd == 3'b110)
        MO_data[10:8] inside {3'b110, 3'b111};
    }

    constraint c_post_read_data {
      if (prev_cmd == 3'b111)
        MO_data[10:8] dist {3'b000 := 60, 3'b110 := 40};
    }
    // constraint cons_after_read_data
    // {
    //     if (prev_cmd == 2'b11)
    //     din[9:8] inside {2'b10};
    // }

    constraint c_write_cmd {
      MO_data[10:8] inside {3'b000, 3'b001};
    }
  constraint c_read_cmd {
      MO_data[10:8] inside {3'b110 , 3'b111};
    }

    function void pre_randomize();
      allow_110 = (prev_cmd != 3'b110);
    endfunction

    function void post_randomize();
      static int        cycle_state = 0;
      static bit [10:0] temp_MO_data = 11'b0;
      static bit [2:0]  curr_cmd = 3'b000;
      int frame_len;

      if (!rst_n) begin
        cycle_state = 0;
        SS_n        = 1;
        MOSI        = 0;
        return;
      end

      if (cycle_state == 0) begin
        temp_MO_data = MO_data;
        curr_cmd     = temp_MO_data[10:8];
        cmd_type     = curr_cmd;
        SS_n         = 1;
        MOSI         = 0;
    
      end
      else begin
        SS_n = 0;

        if (cycle_state >= 3 && cycle_state <= 12)
          MOSI = temp_MO_data[12 - cycle_state];
        else if (cycle_state < 3)
          MOSI = curr_cmd[3 - cycle_state];
        else
          MOSI = 1'b0;
     
      end

      frame_len = (curr_cmd == 3'b111) ? 24 : 14;
    

      cycle_state = (cycle_state + 1) % frame_len;
      prev_cmd    = curr_cmd;
      cycle_count = cycle_state;

    endfunction

    function string convert2string();
      return $sformatf("MOSI:%b, rst_n:%b, SS_n:%b, , MISO:%b",
                       MOSI, rst_n, SS_n , MISO);
    endfunction

  endclass
endpackage
