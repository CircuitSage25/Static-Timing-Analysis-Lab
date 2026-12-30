read_liberty build/cells.lib
read_verilog build/mapped.v
link_design accumulator
set period $::env(PERIOD)
source constraints/accumulator.sdc
check_setup
foreach kind {max min} {
    puts "REGISTER $kind"
    report_checks -from [all_registers] -to [all_registers] -path_delay $kind -digits 4
    puts "GLOBAL $kind"
    report_checks -path_delay $kind -digits 4
}
exit
