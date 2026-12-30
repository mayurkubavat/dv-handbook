# conn.tcl -- prove CSV connectivity map on conn_fabric with check_conn.
clear -all
set dir [file dirname [info script]]
analyze [file join $dir conn_fabric.sv]
elaborate -top conn_fabric
clock clk
reset {!rst_n}
check_conn -load [file join $dir conn.csv] -time_limit 10s -prove
