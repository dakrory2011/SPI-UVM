module slave_golden_ref (slave_if.GOLD s_if);
    reg [3:0] bit_count;
    reg [7:0] tx_shift_reg;
    reg shifting;
    reg [1:0] valid_delay;

    always @(posedge s_if.clk or negedge s_if.rst_n) begin
        if (!s_if.rst_n) begin
            s_if.rx_data_ref  <= 10'b0;
            s_if.rx_valid_ref <= 1'b0;
            s_if.MISO_ref     <= 1'b0;
            bit_count    <= 0;
            tx_shift_reg <= 8'b0;
            shifting     <= 1'b0;
            valid_delay  <= 0;
        end 
        else if (s_if.SS_n) begin
            s_if.rx_valid_ref <= 0;
            s_if.MISO_ref     <= 0;
            bit_count    <= 0;
            shifting     <= 0;
            tx_shift_reg <=0;
            valid_delay  <= 0;
        end 
        else begin
            // Shift in only when bit_count < 12
            if (bit_count < 12)
                s_if.rx_data_ref <= {s_if.rx_data_ref[8:0], s_if.MOSI};

            bit_count <= bit_count + 1;

            if (s_if.tx_valid && !shifting) begin
                tx_shift_reg <= s_if.tx_data;
                shifting     <= 1'b1;
                s_if.rx_valid_ref <= 0;
                // First bit of MISO appears 1 cycle after tx_valid
                s_if.MISO_ref <= 1'b0;
            end 
            else if (shifting) begin
                s_if.rx_valid_ref <= 0;
                // Assign MISO_ref BEFORE shifting to get exact 1-cycle delay
                s_if.MISO_ref <= tx_shift_reg[7];
                tx_shift_reg <= {tx_shift_reg[6:0], 1'b0};
            end 
            else begin
                s_if.MISO_ref <= 1'b0;
                s_if.rx_valid_ref <= 0;
            end

            if (bit_count == 9) begin
                valid_delay <= 1; 
            end 
            else if (valid_delay != 0) begin
                valid_delay <= valid_delay - 1;
            end

            if (valid_delay == 1) begin
                s_if.rx_valid_ref <= 0;
            end
            if(bit_count == 13) begin
                s_if.rx_valid_ref <=1;
            end
        end
    end
endmodule
