# sec.tcl -- SEC across retiming (-latency 1) and FSM state recoding.
clear -all
set dir [file dirname [info script]]

puts "=== 1. Naive reset retiming (-latency 1): catches reset mismatch ==="
check_sec -setup -latency 1 -clock clk -reset {!rst_n} \
  -spec [file join $dir pipe_spec.sv]      -spec_top pipe_spec \
  -imp  [file join $dir pipe_imp_naive.sv] -imp_top  pipe_imp_naive \
  -time_limit 10s -prove
check_sec -report
check_sec -clear

puts "=== 2. Retimed reset (-latency 1): proven equivalent ==="
check_sec -setup -latency 1 -clock clk -reset {!rst_n} \
  -spec [file join $dir pipe_spec.sv]        -spec_top pipe_spec \
  -imp  [file join $dir pipe_imp_retimed.sv] -imp_top  pipe_imp_retimed \
  -time_limit 10s -prove
check_sec -report
check_sec -clear

puts "=== 3. Binary vs one-hot FSM state recoding (-latency 0) ==="
check_sec -setup -clock clk -reset {!rst_n} \
  -spec [file join $dir fsm_bin.sv]    -spec_top fsm_bin \
  -imp  [file join $dir fsm_onehot.sv] -imp_top  fsm_onehot \
  -time_limit 10s -prove
check_sec -report
