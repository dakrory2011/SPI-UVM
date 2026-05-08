module MASTER_GOLDEN (
 input  clk, rst_n, start, Write_Read ,       // system clk, active-low reset, and start pulse
    input  [7:0] tx_data,              // data to send (10 bits)
    input  [7:0] tx_address,
    input        MISO,                 // data from slave
    output reg   MOSI_GOLDEN ,  SS_n_GOLDEN   // SPI signals
    // output reg [9:0] rx_data         // received data




);

    // FSM states (same as MASTER)
    localparam IDLE       = 3'b000;
    localparam WRITE_ADDR = 3'b001;
    localparam WRITE_DATA = 3'b010;
    localparam CHK_CMD    = 3'b011;
    localparam READ_ADD   = 3'b100;
    localparam READ_DATA  = 3'b101;

    // Internal registers (same as MASTER)
    reg [7:0] rx_data;
    reg [2:0] cs, ns;
    reg [5:0] counter;
    reg [9:0] tx_shift;
    reg [9:0] rx_shift;
    reg       sent_address;

    //----------------------------------
    // State register (exact copy from MASTER)
    //----------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cs <= IDLE;
            counter <=0;
        end
        else
            cs <= ns;
    end
    //----------------------------------
    // Next state logic
    //----------------------------------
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
                    // SS_n=1;
                    end
                else if (!sent_address && Write_Read )
                    ns = READ_ADD;
                    
                else begin
                //  SS_n=1;
                    ns = READ_DATA;
                end
            end

            WRITE_ADDR: begin
                // tx_shift = {2'b00,tx_address};
                if (counter == 0) begin
                    ns = IDLE;
                    // SS_n=1;
                end
            end

            WRITE_DATA: begin
                //  SS_n=0;
                //  tx_shift = {2'b01,tx_data};
                if(counter ==0)
                ns = IDLE;
            end

            READ_ADD: begin
                if (counter == 0)
                    ns =  IDLE;
            end

            READ_DATA: begin
                SS_n_GOLDEN=0;
                if (counter == 0)
                    ns = IDLE;
            end
        endcase
    end


    //----------------------------------
    // FSM output logic
    //----------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            SS_n_GOLDEN <= 1;
            MOSI_GOLDEN <= 0;
            counter <= 0;
            rx_shift <= 0;
            sent_address<=0;
        end
        else begin
            case (cs)
                IDLE: begin
                    SS_n_GOLDEN <= 1;
                //  sent_address <=0;
                end

                CHK_CMD: begin
        
                    if(ns==WRITE_ADDR || ns == WRITE_DATA) begin
                        MOSI_GOLDEN <=0;
                        if(ns==WRITE_DATA)  begin
                        counter<=11;
                        SS_n_GOLDEN<=0;
                        end
                        else 
                        SS_n_GOLDEN<=0;
                        counter<=11;
                        if(!sent_address)
                    tx_shift <= {2'b00,tx_address};
                    end

                    else begin
                         MOSI_GOLDEN <=1;
                        if(ns==READ_DATA) begin
                        counter<=23;
                        tx_shift <={2'b11,tx_address};
                        SS_n_GOLDEN<=0;
                        end
                        else begin
                            SS_n_GOLDEN<=0;
                        counter <=11;
                        if(!sent_address)

                         tx_shift <={2'b10,tx_address};
                        end
                    end
                   
                    end

                WRITE_ADDR: begin
                    SS_n_GOLDEN<=0;
                    if(counter ==11)
                    counter <= counter -1 ;
                 else if (counter ==10) begin
                  MOSI_GOLDEN <= 0;
                  counter <= counter -1 ;
                  end
                  else if(counter > 0)
                  begin
                  MOSI_GOLDEN <= tx_shift[counter-1];
                  counter <= counter -1 ;
                  end
                  else if(counter ==0) begin
                  sent_address <=1;
                  counter <=10;
                //   SS_n <=1;
                  tx_shift <= {2'b01,tx_data};
                  MOSI_GOLDEN <= 0;
                
                  end
                end
                WRITE_DATA: begin
                    sent_address<=0;
                    SS_n_GOLDEN <= 0; 
                    if(!SS_n_GOLDEN) begin
                if (counter ==11 || counter==10) begin
                counter <= counter -1 ;
                end

                else if(counter>0 && counter<10)
                    begin
                    MOSI_GOLDEN <= tx_shift[counter-1];
                    counter <= counter -1 ;
                    end
                else  begin
                // sent_address <=0;
                // SS_n<=1;
                end
            //    tx_shift <= {2'b01,tx_data};
                end
                end
                READ_ADD: begin
                if(counter==11) begin
                MOSI_GOLDEN<=1;
                counter <= counter -1 ;
                end
                else if(counter ==10) begin
                MOSI_GOLDEN <= tx_shift[counter-1];
                counter <= counter -1 ;
                end
                else if(counter > 0)
                    begin
                    MOSI_GOLDEN <= tx_shift[counter-1];
                    counter <= counter -1 ;
                    end
                    else if (counter ==0)
                    begin
                    sent_address <=1;
                     counter <=23;
                     tx_shift <= {2'b11,tx_data};
                     MOSI_GOLDEN <=1;
                    //  SS_n <=1 ;
                    end
                end
                READ_DATA: begin
                SS_n_GOLDEN <= 0; 
                    if(!SS_n_GOLDEN) begin
                if (counter ==23) begin
                MOSI_GOLDEN <= 1;
                counter <= counter -1 ;
                end
                else if(counter==22)
                begin
                MOSI_GOLDEN <= 1;
                counter <= counter -1 ;
                end
                 else if(counter==21)
                begin
                MOSI_GOLDEN <= 1;
                counter <= counter -1 ;
                end
                else if(counter <21 && counter >8 ) begin
                MOSI_GOLDEN<=0;
                 counter <= counter -1 ;
                end
                // else if(counter==8)
                //  counter <= counter -1 ;
                else if(counter<8 || counter ==8)
                    begin
                    // MOSI <= tx_shift[counter-3];
                    counter <= counter -1 ;
                    rx_shift[counter-1] <= MISO ;
                    end
                else
                sent_address <=0;
            //    tx_shift <= {2'b01,tx_data};
                end
                end
            endcase
        end
    end

endmodule
