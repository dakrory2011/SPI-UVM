vlib work
vlog -f src_files.list +cover -covercells
vsim -voptargs=+acc work.top -classdebug -uvmcontrol=all -cover
vlog -cover bcs -f src_files.list
add wave /top/r_if/*
add wave /top/s_if/*
add wave /top/m_if/*
add wave -position insertpoint  \
sim:/top/DUT_RAM/clk \
sim:/top/DUT_RAM/din \
sim:/top/DUT_RAM/dout \
sim:/top/DUT_RAM/MEM \
sim:/top/DUT_RAM/Rd_Addr \
sim:/top/DUT_RAM/rst_n \
sim:/top/DUT_RAM/rx_valid \
sim:/top/DUT_RAM/tx_valid \
sim:/top/DUT_RAM/Wr_Addr
coverage save top.ucdb -onexit
coverage report -details -output code_coverage.txt
run -all