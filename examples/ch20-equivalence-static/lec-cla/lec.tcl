# lec.tcl -- combinational LEC (CLA vs +) and X-mode policy comparison.
clear -all
set dir [file dirname [info script]]

puts "=== 1. CLA vs behavioral addition (-lec) ==="
check_sec -setup -lec \
  -spec [file join $dir adder_spec.sv] -spec_top adder_spec \
  -imp  [file join $dir adder_cla.sv]  -imp_top  adder_cla \
  -time_limit 10s -prove
check_sec -report
check_sec -clear

puts "=== 2. Don't-care case arm under -x_mode free ==="
check_sec -setup -lec -x_mode free \
  -spec [file join $dir xcase_spec.sv] -spec_top xcase_spec \
  -imp  [file join $dir xcase_imp.sv]  -imp_top  xcase_imp \
  -time_limit 10s -prove
check_sec -report
check_sec -clear

puts "=== 3. Don't-care case arm under -x_mode gold_zero ==="
check_sec -setup -lec -x_mode gold_zero \
  -spec [file join $dir xcase_spec.sv] -spec_top xcase_spec \
  -imp  [file join $dir xcase_imp.sv]  -imp_top  xcase_imp \
  -time_limit 10s -prove
check_sec -report
