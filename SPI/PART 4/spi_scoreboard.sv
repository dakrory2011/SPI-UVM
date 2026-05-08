package spi_scoreboard_pack;
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    import slave_seq_item_pack::*;
    import spi_seq_item_pack::*;
    import ram_seq_item_pack::*;
  

    class spi_scoreboard extends uvm_scoreboard;
        `uvm_component_utils(spi_scoreboard)

        uvm_analysis_export #(spi_seq_item)         sb_export_SPI;
        uvm_analysis_export #(slave_seq_item)   sb_export_SPI_SLAVE;
        uvm_analysis_export #(ram_seq_item)         sb_export_RAM;
        uvm_tlm_analysis_fifo #(spi_seq_item)       sb_fifo_SPI;
        uvm_tlm_analysis_fifo #(slave_seq_item) sb_fifo_SPI_SLAVE;
        uvm_tlm_analysis_fifo #(ram_seq_item)       sb_fifo_RAM;
        spi_seq_item seq_item_spi;
        slave_seq_item seq_item_slave;
        ram_seq_item seq_item_ram;
        logic tx_valid_d1;
        logic tx_valid_d2;
        logic rx_valid_d1;
        logic rx_valid_d2;

        int correct_count = 0;
        int error_counter_SPI = 0;
        int error_counter_SPI_SLAVE = 0;
        int error_counter_RAM = 0;

        function new(string name = "SPI_scoreboard", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sb_export_SPI = new("sb_export_SPI", this);
        sb_export_SPI_SLAVE = new("sb_export_SPI_SLAVE", this);
        sb_export_RAM = new("sb_export_RAM", this);
        sb_fifo_SPI = new("sb_fifo_SPI", this);
        sb_fifo_SPI_SLAVE = new("sb_fifo_SPI_SLAVE", this);
        sb_fifo_RAM = new("sb_fifo_RAM", this);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            sb_export_SPI.connect(sb_fifo_SPI.analysis_export);
            sb_export_SPI_SLAVE.connect(sb_fifo_SPI_SLAVE.analysis_export);
            sb_export_RAM.connect(sb_fifo_RAM.analysis_export);
        endfunction 

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            forever begin
                sb_fifo_SPI.get(seq_item_spi);
                sb_fifo_SPI_SLAVE.get(seq_item_slave);
                sb_fifo_RAM.get(seq_item_ram);

            if(seq_item_slave.tx_valid && seq_item_slave.rx_data[9:8] ==2'b11 && seq_item_slave.rx_valid==0) begin
                if(seq_item_spi.cycle_count>13 && seq_item_spi.cycle_count<23) begin
                if (seq_item_spi.MISO != seq_item_slave.MISO_ref) begin
                    `uvm_error("ERROR", $sformatf("Error in Wrapper: rst_n=%b, SS_n=%b, MOSI=%b, MISO=%b, MISO_ref=%b", seq_item_spi.rst_n, seq_item_spi.SS_n, seq_item_spi.MOSI, seq_item_spi.MISO, seq_item_spi.MISO_GOLDEN))
                    error_counter_SPI++;
                end
                    else begin
                    correct_count++;
                    end
            end
            end

                    tx_valid_d2 = tx_valid_d1;
                    tx_valid_d1 = seq_item_slave.tx_valid; 

                    rx_valid_d2=rx_valid_d1;
                    rx_valid_d1=seq_item_ram.rx_valid;
                   
                    if(seq_item_slave.SS_n && (seq_item_slave.rx_data[9:8]==2'b00 || seq_item_slave.rx_data[9:8]==2'b01 || seq_item_slave.rx_data[9:8]==2'b10) && !tx_valid_d2 && !tx_valid_d1) begin
                    if(seq_item_slave.rx_data == seq_item_slave.rx_data_ref)
                    correct_count++;
                    else begin
                    error_counter_SPI_SLAVE++;
                    `uvm_info("run-phase" , $sformatf(" Write Transaction Failed! , Data from DUT:%b , while Data from Ref: %b " , seq_item_slave.rx_data , seq_item_slave.rx_data_ref) , UVM_NONE)
                    end
                    end

              if(!seq_item_ram.rst_n && seq_item_ram.rx_valid && rx_valid_d1) begin
                if ((seq_item_ram.dout != seq_item_ram.dout_ref) || (seq_item_ram.tx_valid != seq_item_ram.tx_valid_ref)) begin
                    `uvm_error("ERROR", $sformatf("Error in RAM: rst_n=%b, rx_valid=%b, din=%b, tx_valid=%b, tx_valid_ref=%b, dout=%b, dout_ref=%b",
                    seq_item_ram.rst_n, seq_item_ram.rx_valid, seq_item_ram.din, seq_item_ram.tx_valid, seq_item_ram.tx_valid_ref, seq_item_ram.dout, seq_item_ram.dout_ref))
                    error_counter_RAM++;
                end
                else begin
                correct_count++;
                end
              end

               
            end
        endtask

        function void report_phase(uvm_phase phase);
            super.report_phase(phase);
            `uvm_info("Report Phase", $sformatf("Correct = %d", correct_count), UVM_MEDIUM)
            `uvm_info("Report Phase", $sformatf("SPI Wrapper Errors = %d", error_counter_SPI), UVM_MEDIUM)
            `uvm_info("Report Phase", $sformatf("SPI_SLAVE Errors = %d", error_counter_SPI_SLAVE), UVM_MEDIUM)
            `uvm_info("Report Phase", $sformatf("RAM Errors = %d", error_counter_RAM), UVM_MEDIUM)
        endfunction

    endclass

endpackage