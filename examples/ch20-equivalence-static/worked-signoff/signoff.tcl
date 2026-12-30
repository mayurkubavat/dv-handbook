# signoff.tcl -- unified static + formal app sign-off on subsys_spec
# and its optimized twin subsys_opt.
set dir [file dirname [info script]]

clear -all
analyze [file join $dir subsys_spec.sv]
elaborate -top subsys_spec
clock clk
reset {!rst_n}

puts "=== 1. Formal setup audit ==="
check_fv_setup

puts "=== 2. Exact 2-copy X-propagation (-to out_data -cond out_valid) ==="
check_xprop -init -to out_data -cond out_valid -time_limit 10s -prove
check_xprop -report

puts "=== 3. CSR verification (subsys_regs.hjson) ==="
check_csr -load [file join $dir subsys_regs.hjson] -time_limit 10s -prove
check_csr -clear

puts "=== 4. Connectivity verification (subsys_conn.csv) ==="
check_conn -load [file join $dir subsys_conn.csv] -time_limit 10s -prove

puts "=== 5. Sequential equivalence (subsys_spec vs subsys_opt) ==="
check_sec -setup -clock clk -reset {!rst_n} \
  -spec [file join $dir subsys_spec.sv] -spec_top subsys_spec \
  -imp  [file join $dir subsys_opt.sv]  -imp_top  subsys_opt \
  -time_limit 10s -prove
check_sec -report
