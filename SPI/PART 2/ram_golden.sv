module ram_golden(ram_if.GOLDEN r_if);

parameter MEM_DEPTH = 256 ; 
parameter ADDR_SIZE = 8   ;

reg [7:0] mem [MEM_DEPTH-1:0] ;
reg [ADDR_SIZE-1:0] write_address ;
reg [ADDR_SIZE-1:0] read_address  ;


always @(posedge r_if.clk , negedge r_if.rst_n) begin
    if(~r_if.rst_n) begin 
        r_if.tx_valid_ref      <= 0 ; 
        r_if.dout_ref          <= 0 ;
        write_address <= {ADDR_SIZE{1'b0}} ; 
        read_address  <= {ADDR_SIZE{1'b0}} ;
    end
    
    else begin
        // r_if.tx_valid_ref <= 0 ;
        if(r_if.rx_valid) begin 
            case ( { r_if.din[9], r_if.din[8] } )
            // case 1
                2'b00: begin
                        write_address <= r_if.din[7:0];  
                end
            // case 2 
                2'b01: begin
                        mem[write_address] <= r_if.din[7:0];  
                end
            // case 3
                2'b10: begin
                        read_address <= r_if.din[7:0] ;    
                end
            // case 4 
                2'b11: begin 
                        r_if.dout_ref <= mem[read_address];
                end
      
            endcase
                             r_if.tx_valid_ref <= (r_if.din[9] && r_if.din[8]  && r_if.rx_valid )? 1'b1 : 1'b0 ;

        end
    end
end

endmodule