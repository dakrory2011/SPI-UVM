import uvm_pkg::*;
import ram_test_pkg::*;
`include "uvm_macros.svh"
module top();

bit clk;

initial begin
clk=0;
forever
#5 clk=~clk;
end

ram_if r_if (clk);
Ram_wrapper DUT (r_if);
ram_golden GOLDEN (r_if);
bind Ram_wrapper ram_sva r_if_sva (r_if);

initial begin
uvm_config_db#(virtual ram_if)::set(null, "uvm_test_top" ,"RAM" , r_if) ;
run_test("ram_test");
end
endmodule