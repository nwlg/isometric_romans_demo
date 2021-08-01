

proc write_msg_on_stderr {value} {
	set mtime [machine_info time]
	if {$value == 0} {
		puts stderr "------------------------ 0000000000000 RESTAURO BACKGROUND PLAYER $mtime"
	} 
	if {$value == 1} {
		puts stderr "------------------------ 111111111111  RESTAURO BACKGROUND ENEMIGO $mtime"
	} 
	if {$value == 2} {
		puts stderr "------------------------ 2222222222222 SALVO BACKGROUND PLAYER $mtime" 
	} 
	if {$value == 3} {
		puts stderr "------------------------ 333333333333 SALVO BACKGROUND ACTOR $mtime"
	} 
	if {$value == 4} {
		puts stderr "------------------------ 4444444444444 PINTO PLAYER $mtime"
	} 
	if {$value == 5} {
		puts stderr "------------------------ 5555555555555 PINTO ENEMIGO $mtime"
	} 


	if {$value == 10} {
		puts stderr "FRAME FRAME FRAME FRAME ------------------------ $mtime"
	} 


	
}

debug set_watchpoint write_io 0x2E {} { write_msg_on_stderr $::wp_last_value }

