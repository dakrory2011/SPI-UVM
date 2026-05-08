module SPI(master_if.DUT m_if);

MASTER dut (
    .clk        (m_if.clk),
    .rst_n      (m_if.rst_n),
    .start      (m_if.start),
    .Write_Read (m_if.Write_Read),
    .tx_data    (m_if.tx_data),
    .tx_address (m_if.tx_address),
    .MISO       (m_if.MISO),
    .MOSI       (m_if.MOSI),
    .SS_n       (m_if.SS_n)
);

endmodule
