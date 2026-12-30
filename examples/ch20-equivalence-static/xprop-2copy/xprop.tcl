# xprop.tcl -- setup audit + exact 2-copy self-composition X-prop checks.
clear -all
set dir [file dirname [info script]]
analyze [file join $dir xprop_dut.sv]
elaborate -top xprop_dut
clock clk
reset {!rst_n}

puts "=== check_fv_setup ==="
check_fv_setup

puts "=== 1. unqualified data_q ==="
check_xprop -init -to data_q -time_limit 10s -prove
check_xprop -report
check_xprop -clear

puts "=== 2. qualified data_q (-cond valid_q) ==="
check_xprop -init -to data_q -cond valid_q -time_limit 10s -prove
check_xprop -report
check_xprop -clear

puts "=== 3. reconvergent mux_safe ==="
check_xprop -init -to mux_safe -time_limit 10s -prove
check_xprop -report
