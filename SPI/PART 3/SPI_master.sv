module MASTER (
    input  clk, rst_n, start, Write_Read ,      
    input  [7:0] tx_data,             
    input  [7:0] tx_address,
    input        MISO,                 
    output reg   MOSI ,  SS_n   

        
);

localparam IDLE           = 3'b000;
localparam WRITE_ADDR     = 3'b001;
localparam WRITE_DATA     = 3'b010;
localparam CHK_CMD        = 3'b011;
localparam READ_ADD       = 3'b100;
localparam READ_DATA      = 3'b101;
    reg [7:0] rx_data;
    reg [2:0] cs, ns;
    reg [5:0] counter;
    reg [9:0] tx_shift;
    reg [9:0] rx_shift;
    reg sent_address;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cs <= IDLE;
            counter <=0;
        end
        else
            cs <= ns;
    end


    always @(*) begin
        ns = cs;
        case (cs)
            IDLE: begin
                if (start)
                    ns = CHK_CMD;
            end

            CHK_CMD: begin
               
                if (!Write_Read && !sent_address )
                    ns = WRITE_ADDR;
                    else if(!Write_Read && sent_address) begin
                    ns = WRITE_DATA;
           
                    end
                else if (!sent_address && Write_Read )
                    ns = READ_ADD;
                    
                else begin
 
                    ns = READ_DATA;
                end
            end

            WRITE_ADDR: begin

                if (counter == 0) begin
                    ns = IDLE;
         
                end
            end

            WRITE_DATA: begin
           
                if(counter ==0)
                ns = IDLE;
            end

            READ_ADD: begin
                if (counter == 0)
                    ns =  IDLE;
            end

            READ_DATA: begin
                SS_n=0;
                if (counter == 0)
                    ns = IDLE;
            end
            default: ;
        endcase
    end



    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            SS_n <= 1;
            MOSI <= 0;
            counter <= 0;
            rx_shift <= 0;
            sent_address<=0;
        end
        else begin
            case (cs)
                IDLE: begin
                    SS_n <= 1;

                end

                CHK_CMD: begin
        
                    if(ns==WRITE_ADDR || ns == WRITE_DATA) begin
                        MOSI <=0;
                        if(ns==WRITE_DATA)  begin
                        counter<=11;
                        SS_n<=0;
                        end
                        else 
                        SS_n<=0;
                        counter<=11;
                        if(!sent_address)
                    tx_shift <= {2'b00,tx_address};
                    end

                    else begin
                         MOSI <=1;
                        if(ns==READ_DATA) begin
                        counter<=23;
                        tx_shift <={2'b11,tx_address};
                        SS_n<=0;
                        end
                        else begin
                            SS_n<=0;
                        counter <=11;
                        if(!sent_address)

                         tx_shift <={2'b10,tx_address};
                        end
                    end
                   
                    end

                WRITE_ADDR: begin
                    SS_n<=0;
                    if(counter ==11)
                    counter <= counter -1 ;
                 else if (counter ==10) begin
                  MOSI <= 0;
                  counter <= counter -1 ;
                  end
                  else if(counter > 0)
                  begin
                  MOSI <= tx_shift[counter-1];
                  counter <= counter -1 ;
                  end
                  else if(counter ==0) begin
                  sent_address <=1;
                  counter <=10;
      
                  tx_shift <= {2'b01,tx_data};
                   MOSI <= 0;
                
                  end
                  else begin
                  end
                end
                WRITE_DATA: begin
                    sent_address<=0;
                    SS_n <= 0; 
                    if(!SS_n) begin
                if (counter ==11 || counter==10) begin
                counter <= counter -1 ;
                end

                else if(counter>0 && counter<10)
                    begin
                    MOSI <= tx_shift[counter-1];
                    counter <= counter -1 ;
                    end
                else  begin

                end

                end
                end
                READ_ADD: begin
                if(counter==11) begin
                MOSI<=1;
                counter <= counter -1 ;
                end
                else if(counter ==10) begin
                MOSI <= tx_shift[counter-1];
                counter <= counter -1 ;
                end
                else if(counter > 0)
                    begin
                    MOSI <= tx_shift[counter-1];
                    counter <= counter -1 ;
                    end
                    else if (counter ==0)
                    begin
                    sent_address <=1;
                     counter <=23;
                     tx_shift <= {2'b11,tx_data};
                     MOSI <=1;
       
                    end
                    else begin
                     end
                end
                READ_DATA: begin
                SS_n <= 0; 
                    if(!SS_n) begin
                if (counter ==23) begin
                MOSI <= 1;
                counter <= counter -1 ;
                end
                else if(counter==22)
                begin
                MOSI <= 1;
                counter <= counter -1 ;
                end
                 else if(counter==21)
                begin
                MOSI <= 1;
                counter <= counter -1 ;
                end
                else if(counter <21 && counter >8 ) begin
                MOSI<=0;
                 counter <= counter -1 ;
                end

                else if(counter<8 || counter ==8)
                    begin
                    counter <= counter -1 ;
                    rx_shift[counter-1] <= MISO ;
                    end
                else
                sent_address <=0;
   
                end
                end
                default: ;
            endcase
        end
    end

endmodule
