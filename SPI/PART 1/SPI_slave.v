module SLAVE (MOSI,MISO,SS_n,clk,rst_n,rx_data,rx_valid,tx_data,tx_valid);

localparam IDLE      = 3'b000;
localparam WRITE     = 3'b001;
localparam CHK_CMD   = 3'b010;
localparam READ_ADD  = 3'b011;
localparam READ_DATA = 3'b100;

input            MOSI, clk, rst_n, SS_n, tx_valid;
input      [7:0] tx_data;
output reg [9:0] rx_data;
output reg       rx_valid, MISO;

reg  [3:0]    counter;
reg           received_address;

reg [2:0] cs, ns;

always @(posedge clk , negedge rst_n) begin
    if (~rst_n) begin
        cs <= IDLE;
        counter <= 0;
    end
    else begin
        cs <= ns;
    end
end

always @(*) begin
    case (cs)
        IDLE : begin
            if (SS_n)
                ns = IDLE;
            else
                ns = CHK_CMD;
        end
        CHK_CMD : begin
            if (SS_n)
                ns = IDLE;
            else begin
                if (~MOSI)
                    ns = WRITE;
                else begin
                    if (!received_address) 
                        ns = READ_ADD; 
                    else
                        ns = READ_DATA;
                end
            end
        end
        WRITE : begin
            if (SS_n)
                ns = IDLE;
            else
                ns = WRITE;
        end
        READ_ADD : begin
            if (SS_n)
                ns = IDLE;
            else
                ns = READ_ADD;
        end
        READ_DATA : begin
            if (SS_n)
                ns = IDLE;
            else
                ns = READ_DATA;
        end
        default :  ;
            
    endcase
end

always @(posedge clk , negedge rst_n) begin
    if (~rst_n) begin 
        rx_data <= 0;
        rx_valid <= 0;
        received_address <= 0;
        MISO <= 0;
    end
    else begin
        case (cs)
            IDLE : begin
                rx_valid <= 0;
                // rx_data <=0;
            end
            CHK_CMD : begin
                counter <= 10; 
                // rx_data <= 0;
                if(ns==READ_DATA) 
                begin
                counter<=10;   
                 rx_valid <= 0;
                end  
            end
            WRITE : begin
                //   counter <= 10;    
                received_address <= 0;
                if (counter > 0) begin
                    rx_valid <=0;
                    rx_data[counter-1] <= MOSI;
                    counter <= counter - 1;
                end
                else begin
                    rx_valid <= 1;
                end
            end
            READ_ADD : begin
                if (counter > 0) begin
                    rx_data[counter-1] <= MOSI;
                    counter <= counter - 1;
                    rx_valid<=0;
                end
                else begin
                    rx_valid <= 1;
                    received_address <= 1;
                end
            end
            
                READ_DATA : begin
                if(rx_valid) begin
                    counter <=8;
                end
                rx_valid <= 0;  // Default low in READ_DATA (overridden only in specific condition below)
                if (tx_valid) begin
                    // Transmit mode: rx_valid stays 0
                    if (counter > 0) begin
                        MISO <= tx_data[counter-1];
                        counter <= counter - 1;
                    end
                    else begin
                        // MISO <= tx_data[0];
                        received_address <= 0;
                        rx_valid <=1;
                    end
                end
                else begin  // Fallback receive mode
                    if (counter > 0) begin
                        rx_data[counter-1] <= MOSI;
                        counter <= counter - 1;
                        rx_valid <=0;
                    end
                    else begin  // counter == 0 and tx_data == 0 (low)
                        rx_valid <= 1; 
                         // High only here (your request)
                    end
                end
            end
            default :  ;
        endcase
    end
end

`ifdef SIM

// SLAVE_5
sequence s_fall_then_111;
    ($past(SS_n) == 1 && SS_n == 0)
    ##1 (MOSI == 1)  
    ##1 (MOSI == 1)  
    ##1 (MOSI == 1); 
endsequence
   
  property p_fall_3ones_then_rx;
    @(posedge clk) disable iff (!rst_n)
      s_fall_then_111 |-> ##20 (rx_valid == 1 && SS_n == 1);
  endproperty
  assert property(p_fall_3ones_then_rx);
  cover property(p_fall_3ones_then_rx);
// SLAVE_6
  sequence s_fall_then_000;
    ($past(SS_n) == 1 && SS_n == 0)
    ##1 (MOSI == 0)  
    ##1 (MOSI == 0)  
    ##1 (MOSI == 0); 
    endsequence

    property p_fall_000_then_rx;
    @(posedge clk) disable iff (!rst_n)
      s_fall_then_000 |-> ##10 (rx_valid == 1 && SS_n == 1);
  endproperty

  assert property(p_fall_000_then_rx);
  cover property(p_fall_000_then_rx);
// SLAVE_7
  sequence s_fall_then_001;
    
    ($past(SS_n) == 1 && SS_n == 0)
    ##1 (MOSI == 0)  
    ##1 (MOSI == 0)  
    ##1 (MOSI == 1); 
    endsequence
    property p_fall_001_then_rx;
    @(posedge clk) disable iff (!rst_n)
      s_fall_then_001 |-> ##10 (rx_valid == 1 && SS_n == 1);
  endproperty
  assert property(p_fall_001_then_rx);
  cover property(p_fall_001_then_rx); 
// SLAVE_8

  sequence s_fall_then_110;    
    ($past(SS_n) == 1 && SS_n == 0)
    ##1 (MOSI == 1)  
    ##1 (MOSI == 1)  
    ##1 (MOSI == 0); 
    endsequence

     property p_fall_110_then_rx;

    @(posedge clk) disable iff (!rst_n)
      s_fall_then_110 |-> ##10 (rx_valid == 1 && SS_n == 1);
  endproperty

  assert property(p_fall_110_then_rx);
  cover property(p_fall_110_then_rx);

// SLAVE_9
property reset_prop;
 @(posedge clk) (!rst_n) |->  (MISO == 0) && (rx_valid == 0) && (rx_data == 0); 
 endproperty

 assert property(reset_prop);
 cover property(reset_prop);


`endif

endmodule