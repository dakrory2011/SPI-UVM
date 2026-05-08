vlib work
vlog -f src_files.list  +cover -covercells 
vsim -voptargs=+acc work.top -classdebug -uvmcontrol=all -cover
vlog -cover bcs -f src_files.list
add wave /top/r_if/*
add wave -position insertpoint sim:/top/DUT/des/*
add wave /top/DUT/r_if_sva/assert__p_tx_valid_same_cycle
add wave /top/DUT/r_if_sva/assert__p_no_tx_valid_during_input
coverage save top.ucdb -onexit
run -all