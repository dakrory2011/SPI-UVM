module wrapper_sva(
input MISO,
input clk,
input rst_n,
input MOSI,
input SS_n
);

property reset_outputs_inactive;
  @(posedge clk)
    (!rst_n) |-> (!MISO );
endproperty

assert property (reset_outputs_inactive);
cover property (reset_outputs_inactive);

sequence s_fall_then_111;
    ($past(SS_n) == 1 && SS_n == 0)
    ##1 (MOSI == 1)  
    ##1 (MOSI == 1)  
    ##1 (MOSI == 1); 
endsequence

property miso_stable;
  @(posedge clk) disable iff(!rst_n)
 $fell(SS_n) |=> (not s_fall_then_111 ##1 ($stable(MISO) throughout (!SS_n)) );
endproperty

assert property(miso_stable);
cover property(miso_stable);

endmodule