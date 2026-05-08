import uvm_pkg::*;
import slave_test_pkg::*;
`include "uvm_macros.svh"
module top();

bit clk;

initial begin
clk=0;
forever
#5 clk=~clk;
end

slave_if s_if (clk);
SPI DUT (s_if);
slave_golden_ref GOLDEN (s_if);

initial begin
uvm_config_db#(virtual slave_if)::set(null, "uvm_test_top" ,"SLAVE" , s_if) ;
run_test("slave_test");
end
endmodule