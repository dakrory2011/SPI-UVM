vlib work
vlog -f src_files.list  +cover -covercells 
vsim -voptargs=+acc work.top -classdebug -uvmcontrol=all -cover
vlog -cover bcs -f src_files.list
add wave /top/m_if/*
add wave -position insertpoint  \
sim:/top/GOLDEN/cs
run -all
coverage save top.ucdb -onexit