vlib work
vlog -f src_files.list +define+SIM +cover=btf -covercells -sv
vsim -voptargs=+acc -assertdebug top -cover +assertcover
vlog -cover bcs -f src_files.list
add wave /top/s_if/*
add wave -position insertpoint sim:/top/DUT/des/*
add wave -position insertpoint  \
sim:/top/DUT/des/received_address
run -all
coverage save top.ucdb -onexit