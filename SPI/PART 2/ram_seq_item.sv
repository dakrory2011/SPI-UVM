package ram_seq_item_pack;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  class ram_seq_item extends uvm_sequence_item;
    `uvm_object_utils(ram_seq_item)

    rand logic        rst_n;
    rand logic        rx_valid;
    rand logic [9:0]  din;
         logic        tx_valid;
         logic [7:0]  dout;


    static bit [1:0] prev_cmd = 2'b00; 
    logic [7:0] dout_ref;
    logic tx_valid_ref;

 //RAM_1
    constraint c_rst_high {
      rst_n dist {1 := 95, 0 := 5};
    }
//RAM_2
    constraint c_rx_valid_high {
      rx_valid dist {1 := 90, 0 := 10};
    }
//RAM_3
    constraint c_valid_cmd {
      din[9:8] inside {2'b00, 2'b01, 2'b10, 2'b11};
    }

//RAM_4
    constraint c_write_sequence {
      if (prev_cmd == 2'b00)
        din[9:8] inside {2'b00, 2'b01};
    }
//RAM_5
    constraint c_post_write_data {
      if (prev_cmd == 2'b01)
        din[9:8] dist {2'b10 := 60, 2'b00 := 40};
    }
//RAM_6
    constraint c_read_sequence {
      if (prev_cmd == 2'b10)
        din[9:8] inside {2'b10, 2'b11};
    }
//RAM_7
    constraint c_post_read_data {
      if (prev_cmd == 2'b11)
        din[9:8] dist {2'b00 := 60, 2'b10 := 40};
    }
//RAM_8
    constraint c_write_cmd {
      din[9:8] inside {2'b00, 2'b01};
    }
//RAM_9
  constraint c_read_cmd {
      din[9:8] inside {2'b10 , 2'b11};
    }

    function void post_randomize();
      prev_cmd = din[9:8];
    endfunction

   
    function string convert2string();
      return $sformatf(
        "rst_n=%0b rx_valid=%0b din=%b (prev_cmd=%b)",
        rst_n, rx_valid, din, prev_cmd
      );
    endfunction

  endclass
endpackage
