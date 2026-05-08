package master_seq_item_pack;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  class master_seq_item extends uvm_sequence_item;
    `uvm_object_utils(master_seq_item)

    // -------------------------------
    // DUT Interface Signals
    // -------------------------------
    rand logic        rst_n;
    logic             start;
    rand logic        Write_Read;
    logic             SS_n;
    logic             MOSI;
    logic [7:0]       tx_data;
    logic [7:0]       tx_address;
    rand logic             MISO;
    logic             clk;
    logic             SS_n_GOLDEN;
    logic             MOSI_GOLDEN;

    static int unsigned cycle_count = 0;

    // -------------------------------
    // Constraints
    // -------------------------------
    constraint c_rst_n {
      rst_n dist {1 := 99, 0 := 1};
    }

    // constraint write_only {
    //   Write_Read inside {1'b0};
    // }

    // constraint read_only {
    //   Write_Read inside {1'b1};
    // }

    // -------------------------------
    // Post Randomization
    // -------------------------------
    function void post_randomize();
      cycle_count++;

      // start goes low for one cycle every (27 + 39) = 66 cycles
      if ((cycle_count % 66) == 0)
        start = 0;
      else
        start = 1;

      // Re-randomize tx_data and tx_address every 20 cycles
      if ((cycle_count % 20) == 0) begin
        tx_data     = $urandom_range(0, 255);
        tx_address  = $urandom_range(0, 255);
      end
    endfunction

    // -------------------------------
    // Convert to String (debug)
    // -------------------------------
    function string convert2string();
      return $sformatf("rst_n:%b, start:%b, Write_Read:%b, tx_data:%0h, tx_address:%0h, MOSI:%b, SS_n:%b, MISO:%b",
                       rst_n, start, Write_Read, tx_data, tx_address, MOSI, SS_n, MISO);
    endfunction

  endclass
endpackage
