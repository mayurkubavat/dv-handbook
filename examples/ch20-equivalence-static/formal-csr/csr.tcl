# csr.tcl -- auto-generate and prove 13 CSR properties on buggy vs fixed.
set dir [file dirname [info script]]

puts "=== 1. Buggy CSR bank (plain write on RW1C STATUS) ==="
clear -all
analyze [file join $dir csr_buggy.sv]
elaborate -top csr_buggy
clock clk
reset {!rst_n}
check_csr -load [file join $dir regs.hjson] -time_limit 10s -prove

puts "=== 2. Fixed CSR bank (RW0C + regwen + RW1C) ==="
clear -all
analyze [file join $dir csr_fixed.sv]
elaborate -top csr_fixed
clock clk
reset {!rst_n}
check_csr -load [file join $dir regs.hjson] -time_limit 10s -prove
