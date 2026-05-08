module slave_golden_ref (
    input clk,
    input MOSI, rst_n, SS_n, tx_valid,
    input [7:0] tx_data,
    output reg [9:0] rx_data_ref,
    output reg rx_valid_ref,
    output reg MISO_ref
);

    reg [3:0] bit_count;
    reg [7:0] tx_shift_reg;
    reg shifting;
    reg [1:0] valid_delay;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_data_ref  <= 10'b0;
            rx_valid_ref <= 1'b0;
            MISO_ref     <= 1'b0;
            bit_count    <= 0;
            tx_shift_reg <= 8'b0;
            shifting     <= 1'b0;
            valid_delay  <= 0;
        end 
        else if (SS_n) begin
            rx_valid_ref <= 0;
            MISO_ref     <= 0;
            bit_count    <= 0;
            shifting     <= 0;
            tx_shift_reg <= 0;
            valid_delay  <= 0;
        end 
        else begin
            // Receive path
            if (bit_count < 12)
                rx_data_ref <= {rx_data_ref[8:0], MOSI};
            bit_count <= bit_count + 1;

            // Transmit path (MISO) - make it one cycle earlier
            if (tx_valid && !shifting) begin
                tx_shift_reg <= tx_data;
                shifting     <= 1'b1;
                // Output first bit immediately (1 cycle earlier)
                MISO_ref <= tx_data[7];
                rx_valid_ref <= 0;
            end 
            else if (shifting) begin
                rx_valid_ref <= 0;
                // Shift for next bits
                tx_shift_reg <= {tx_shift_reg[6:0], 1'b0};
                MISO_ref <= tx_shift_reg[6]; // next bit ready early
            end 
            else begin
                MISO_ref <= 1'b0;
                rx_valid_ref <= 0;
            end

            // RX valid logic
            if (bit_count == 9)
                valid_delay <= 1;
            else if (valid_delay != 0)
                valid_delay <= valid_delay - 1;

            if (valid_delay == 1)
                rx_valid_ref <= 0;

            if (bit_count == 13)
                rx_valid_ref <= 1;
        end
    end
endmodule
