
; Naming
; STP = Script Token Pointer
; SP  = Stack Pointer
;
;
;
;
;
		
		





		
		
init_multithread_script_engine:
	;clean flags
	ld		hl,FLAGS
	ld		[hl],0
	ld		de,FLAGS+1
	ld		bc,FLAGS_END-FLAGS-1
	ldir


	;clean  threads heap
	ld		hl,THREADS_0
	ld		[hl],0
	ld		de,THREADS_0+1
	ld		bc,THREADS_END - THREADS_0 - 1
	ldir

	ld		hl,list_pending_threads
	ld		[hl],#FF
	ld		de,list_pending_threads+1
	ld		bc,MAX_NUMBER_THREADS - 1 + 1 ; last list item must be always #FF
    ldir	
/*
;scripts table init
	ld		hl,SCRIPT_TABLE
	ld		de,SCRIPT_TABLE+1		
	ld		(hl),0
	ld		bc,(MAX_NUMBER_SCRIPTS*2)-1
	ldir	

	ld		hl,scripts_demo_stage
	ld		de,SCRIPT_TABLE
	ld		bc,scripts_demo_stage_end - scripts_demo_stage
	ldir*/
    ret


	; Cleans first 3 script slots. The 4th could survive among rooms
clean_threads_table_on_entering_new_room:
	ld		hl,THREADS_0
	ld		[hl],0
	ld		de,THREADS_0+1
	ld		bc,THREADS_3 - THREADS_0 - 1
	ldir

	ld		hl,list_pending_threads
	ld		[hl],#FF
	ld		de,list_pending_threads+1
	ld		bc,MAX_NUMBER_THREADS - 1 + 1 ; last list item must be always #FF
	ldir

	ret




scripts_demo_stage:
	dw	SCRIPT_3_CHANGE_ROOM
	;dw	SCRIPT_0_ADD_BASIC_ENEMY
	;dw	SCRIPT_1_ADD_BASIC_ENEMY_LOOP
	;dw	SCRIPT_2_NPC_TALKS
scripts_demo_stage_end:



/*
	ei
	
	;ld		b,1
	;call	RUNSCRIPT

	ld		c,0
	call	hook_script_thread
	;ld		c,4
	;call	hook_script_thread
	
	
.loop	
	call	round_robin_threads

	jp		.loop

*/









;B - script number	
RUNSCRIPT:
	ld 		hl, SCRIPT_TABLE
	ld 		a, b
	call 	GET_WORD_TABLE
	ex 		de, hl					;now first script token is pointed by HL

;you may add some extra logic here


RUNSCRIPT_RUN:
	ld 		a, [hl]	 
	cp 		END_SCRIPT
	ret 	z						;end of the script!

	cp 		END_IF
	jr 		z, PROCESS_END_IF
	 
	;;;;;;;;;;;;remove for production code
	cp 		BREAKPOINT
	jr 		nz, RSR_LETSGO
BREAKPOINT_HERE:
	di
	halt							;hangs the computer
	  ;;;;;
	  
RSR_LETSGO:
;;;;;;;;;;;;remove for production code END
	push 	hl					;save Script Token Pointer (STP)
	exx							;save hl,de,bc on prima regs
	ld 		de, RUNSCRIPT_RET
	push 	de


	ld 		hl, COMMAND_TABLE
	call 	GET_WORD_TABLE
	push 	de					;setting the command to be launched by upcoming ret
	exx							;recovers hl,de,bc on prima regs ... actually hl is the only important, hold script token pointer (STP)
	inc 	hl
	ld 		a, [hl]				;first parameter loaden on A (or next token if no parameters)
	inc 	hl					;STP pointing at next token/parameter
	ret



RUNSCRIPT_RET:
	pop 	hl
	ld 		a, (hl)
	exx
	ld 		hl, PARAMETERS
	call 	GET_BYTE_TABLE
	exx
	ld 		d, 0
	ld 		e, a
	add 	hl, de

	jp 		RUNSCRIPT_RUN


PROCESS_END_IF:
	inc		hl
	jr.		RUNSCRIPT_RUN






SKIP_THIS_IF:
		pop 	af						;remove from stack my own CMXX ret call
		pop 	af						;remove from stack the RUNSCRIPT_RET address
		ld 		de, RUNSCRIPT_RUN
		push 	de
		inc 	hl						;after performing this inc, STP is pointing at the next command token (next after IF_XXXX)
SKIP_THIS_IF_:

		ld 		a, [hl]
		cp 		END_IF					;it's looking for its END_IF  to return!
		jr.	 	nc,.ret_inchl						;returns if END_IF or END_SCRIPT found.        TODO: should it be enough if just ret z => just when END_IF is found?

		push 	hl
		ld 		hl, PARAMETERS
		ld 		e, a
		ld 		d, 0
		add 	hl, de
		ld 		e, [hl]
		;so DE has the fight offset
		pop 	hl					;get the STP back
		;ld 		d, 0
		;dec 	de
		add 	hl, de				;hl has got a new STP pointing at the next command token

		cp 		DO_LOOP
		call 	nc, SKIP_THIS_IF_
 
		jr	  	SKIP_THIS_IF_   


.ret_inchl:
		inc		hl
		ret






round_robin_threads:
		ld		b,4						;number of threads
		ld		ix,THREADS_0			;first thread
.loop:

		ld		a,[ix]
		or		[ix+1]
		jr.		z,.skip

		xor		a
		ld		[thread_finished],a
		
		push	bc
		push	ix
		
		ld		hl,0
		add		hl,sp
		ld		[save_sp_for_later],hl
		
		call	run_thread
.we_are_back:		
		pop		ix
		pop		bc
		
		ld		a,[thread_finished]
		or		a
		jr		z,.skip
		;kill thread
		xor		a
		ld		[ix+0],a
		ld		[ix+1],a		;clean thread
		
.skip:
		ld		de,THREAD_TOTAL_SIZE		
		add		ix,de
		djnz	.loop


		jr.		start_pending_threads






		



;c - script number
hook_script_thread:
		;first look for a empty thread
		ld		ix,THREADS_0	;first thread
		ld		b,4				;number of threads
.loop:
		ld		a,[ix]
		or		[ix+1]
		jr.		nz,.skip		;ready if first two bytes are 00
		
		
		
		ld 		hl, SCRIPT_TABLE
		ld 		a, c
		call 	GET_WORD_TABLE
		;de					;now first script token is pointed by DE		
				
		ld		[ix+THREAD_RECORD.current_STP_address+0],e
		ld		[ix+THREAD_RECORD.current_STP_address+1],d	;current_STP_address set!!!
		push	ix
		pop		hl
		ld		de,THREAD_TOTAL_SIZE-2			;thread space size ; we will push RUNSCRIPT_RUN already
		add		hl,de		;beginnig of THREADS_(X+1) is the initial SP for THREADS_X
		ld		[ix+THREAD_RECORD.local_sp_address+0],l
		ld		[ix+THREAD_RECORD.local_sp_address+1],h
		; we need to put push in the stack RUNSCRIPT_RUN ... so the first pop (it will be with ret) will run this RUNSCRIPT_RUN thingy
		ld		hl,RUNSCRIPT_RUN
		ld		[ix+THREAD_TOTAL_SIZE-2],l
		ld		[ix+THREAD_TOTAL_SIZE-1],h
		
		ret
		
		
.skip:
		ld		de,THREAD_TOTAL_SIZE
		add		ix,de
		djnz	.loop
		;all threads in use
		ret






;ix -thread structure
run_thread:
		
		ld		l,[ix+THREAD_RECORD.local_sp_address+0]
		di
		ld		h,[ix+THREAD_RECORD.local_sp_address+1]
		ld		sp,hl
		
		ld		l,[ix+THREAD_RECORD.current_STP_address+0]
		ld		h,[ix+THREAD_RECORD.current_STP_address+1]
		;STP set on hl
		ei
		;jp		RUNSCRIPT_RUN			;bye bye! ... come soon!
		ret		;will probably jump to RUNSCRIPT_RET





;no params (you can destroy a)
CM08_WAIT_UNTIL_USE_PRESSED:
		ld		a,(control_status)
		bit		5,a						;'use' control pressed?
		ret		nz						;continue with the script if pressed
		;not pressed... peform YIELD on yoursef (must come back to same command later)	
		;hl holds STP, current STP is WAIT_UNTIL_USE_PRESSED + 2
		pop		af						;remove from stack my own  ret 
		pop		af						;remove from stack RUNSCRIPT_RET

		dec		hl
		dec		hl						;STP go back 2 positions
		;carry on using yield code
		ld		de,RUNSCRIPT_RUN
		push	de						;run this again on next yield loop



;beware of:
; hl must hold current STP
; ix thread status
CME0_YIELD:
		;save status for coming back later
		ld		[ix+THREAD_RECORD.current_STP_address+0],l
		ld		[ix+THREAD_RECORD.current_STP_address+1],h
		;pop		af		;remove ret address
		ld		hl,0
		add		hl,sp	;save current sp
		ld		[ix+THREAD_RECORD.local_sp_address+0],l
		ld		[ix+THREAD_RECORD.local_sp_address+1],h
		
		di
		ld		hl,[save_sp_for_later]
		ld		sp,hl
		
		ld		hl,round_robin_threads.we_are_back
		ei
		jp		[hl]			;bye bye! ... come soon!




;TAGS thread to be killed.
CME1_KILLTHREAD:
		ld		a,1
		ld		[thread_finished],a
		jr.		CME0_YIELD					;yield is called in order to finish this thread






;adds a new start thread request in list_pending_threads list
;it will be run in the next round robin loop
CME2_START_THREAD:
		;A holds script number
		ld		c,MAX_NUMBER_THREADS		;max number of threads
		push	af
		ld		hl,list_pending_threads
.loop:
		ld		a,[hl]
		cp		#ff							; we cannot have a #FF script ever!
		jr		nz,.next_entry
		pop		af
		ld		[hl],a						;done
		ret

.next_entry:
		inc		hl							;next element in the list
		dec		c							;one item less to check
		jr.		nz,.loop
		pop		af
		ret






start_pending_threads:
		ld		hl,list_pending_threads		;list_pending_threads last item must always be #FF ... if the list holds 4 values, the 5th must alwasy be #FF
.loop:
		ld		a,[hl]
		cp		#ff
		ret		z
		
		push	hl
		ld		c,a
		call	hook_script_thread				;injects new thread
		pop		hl
		ld		[hl],#FF						;remove list item 
		inc		hl
		jr.		.loop
		ret







SEARCH_FLAG: ; Pone DE apuntando al flag A, y pone en A el valor de ese flag. (HL apunta al siguiente valor después del nº flag)
	ex 		de, hl
	ld 		b, 0
	ld 		c, a
	ld 		hl, FLAGS
	add 	hl, bc
	ld 		a, [hl]
	ex 		de, hl
	ret



SEARCH_LOCAL_BYTE: ; pone en A el valor de ese flag. (HL apunta al siguiente valor después del nº flag)
	push	ix
	pop		iy
	ld 		b, 0
	ld 		c, a
	add 	iy, bc
	ld 		a, [iy+THREAD_RECORD.local_memory_heap]
	ret




;-----------------------------------------------
; Custom script commands



;;a - ACTOR_ID  , [hl] - x, [hl+1] - y, [hl+2] , parameter - [hl+3] - actors_script_list index
CM01_SPAWN_ACTOR:
		push	af
		SetASCII16Bank2 9
		pop		af
		call	CM01_SPAWN_ACTOR_FARCALL
		SetASCII16Bank2 1
		ret
/*
		ld		c,a;ENEMY_1_ID
		ld		a,[hl]
		inc		hl
		push	hl
		ld		l,[hl]
		ld		h,a
		;ld		h,;4*16 -8
		;ld		l,;14*16 -8
		
		call	AddEnemy
		pop		hl						;get pointer to params
		inc		hl						;hl+2
		ld		a,[hl]
		ld		hl,actors_script_list
		call	ADD_HL_2A
		ld		de,[new_actor_ptr]		
		ld		[hl],e
		inc		hl
		ld		[hl],d
		;set this actor as ScriptControlled
		ld		hl,ACTOR.ControlFlags
		add		hl,de
		set		4,[hl]
		ret
		*/

;5 parameters:1 byte: actors_script_list index,    2words: word SpeedX, word SpeedY 
CM02_SET_ACTOR_SPEED:
		push	af
		SetASCII16Bank2 9
		pop		af
		call	CM02_SET_ACTOR_SPEED_FARCALL
		SetASCII16Bank2 1
		ret
		/*
		push	ix			;save?
		push	hl
		ld		hl,actors_script_list
		;a already assigned
		call	getPointerHL2A
		;get pointer
		push	hl
		pop		ix
		pop		hl

		ld		e,[hl]
		inc		hl
		ld		d,[hl]
		inc		hl
		ld		a,[hl]
		inc		hl
		ld		h,[hl]
		ld		l,a
;	DE = SpeedX
;   HL = SpeedY
		call	SetActorSpeed

		pop		ix			;restore?
		ret
*/


;2 parms:	1 byte:index actors list index (0 player, 1 laser, ...)
;			1 byte:index actors_script_list slot
CM03_ASSIGN_EXISTING_ACTOR_TO_SLOT:
; a 	- index actors list index
; [hl] 	- index actors_script_list slot

		push	af
		SetASCII16Bank2 9
		pop		af
		call	CM03_ASSIGN_EXISTING_ACTOR_TO_SLOT_FARCALL
		SetASCII16Bank2 1
		ret

/*
		ex		de,hl			;save hl on de
		ld		bc,player
		ld		h,0
		ld		l,a
[6]		add		hl,hl		;x64
		add		hl,bc
		push	hl
		
		ex		de,hl
		ld		a,[hl]
		
		ld		hl,actors_script_list
		call	ADD_HL_2A

		pop		bc
		ld		[hl],c
		inc		hl
		ld		[hl],b
		ret
*/

; parms
; A 	- index on actors_script_list
; [HL]	- ACTOR struct field offset
; [HL+1]- value to set
CM04_SET_ACTOR_VALUE:
		push	af
		SetASCII16Bank2 9
		pop		af
		call	CM04_SET_ACTOR_VALUE_FARCALL
		SetASCII16Bank2 1
		ret



; parms
; A 	- actor portrait index
; [HL]	- text index
CM05_ACTOR_SAYS:
		;** nothing to do with A at the moment **	

		push	hl
		;clean dashboard area
		ld		hl,vram_panel_clean_210x49_block
		ld		de,#1111			;4 pixels !!
		call	G9kDrawFilledBox	
		;draw portrait

		pop		hl
		;draw text	
		ld		a,(hl)
		call	extract_text_index
		ld		hl,STRING_BUFFER
		ld		bc,#0107
		jp		PRINTSTR_FORMAT



CM06_CHANGE_ROOM:

		call    G9kDisplayDisable			;quite important!

		ld		a,[room_number]
		inc		a
		and		#01
		ld		[room_number],a

		ld		hl,SubStatus
		ld		[hl],1

		push	ix
		ld		ix,player
		ld		a,[ix+ACTOR.Y]
		cp		128
		jr		c,.up_to_down
;down_to_up
		ld		a,1*16
		jr		1f
.up_to_down:
		ld		a,15*16
1:
		ld		[ix+ACTOR.Y],a
		pop		ix


		ret




;;a -actors_script_list index
CM07_KILL_ACTOR:
		push	af
		SetASCII16Bank2 9
		pop		af
		call	CM07_KILL_ACTOR_FARCALL
		SetASCII16Bank2 1
		ret



/*

;a- X, [hl] - y, [hl+1] - text number
CM02_PRINT:
	ld		d,a
	ld		e,[hl]
	inc		hl
	ld		a,[hl]
	or		a
	jr		0f
;not really in use yet
0:
	ld		hl,sentence_0
	jp		locate_print
	
	
	

	
;a - var number
CM03_INC_LOCAL_BYTE:
	push	ix
	pop		iy			
	ld		d,0
	ld		e,a
	add		iy,de	
	inc		[iy+THREAD_RECORD.local_memory_heap]
	ret



CM04_ROTATE:
	jp		rotate_sentence
	



;a- X, [hl] - y, [hl+1] - local byte number
CM05_PRINT_LOCAL_BYTE:
	ld		d,a
	ld		e,[hl]
	inc		hl
	ld		a,[hl]

	call 	SEARCH_LOCAL_BYTE
	
	;a - byte
	ld		hl,ascii_byte
	call	bin2txt_dos_cifras
	
	ld		hl,ascii_byte
	jp		locate_print




CM06_HALT:
	halt
	ret










;A holds next token already
; 0 parameters
CM00:
	nop
	
	halt
		
	ret
	
	
	
	
;A holds next token already
; 1 parameter
CM01:			          
	;a first parm
[2]	halt

	ret

*/







;A holds next token already
; 2 parameters
; A flag number
; [hl] - value number
CM0A_SETFLAG:			          
	;a flag number
	ld		b,[hl]			; b new FLAG value
	
	ld		d,0
	ld		e,a
	ld		hl,FLAGS
	add		hl,de
	ld		[hl],b			;save FLAG value
	
	ret
	 
	 
	 

;A flag number
;[hl] - value number	 
CM0B_SET_LOCAL_BYTE:
	
	push	ix
	pop		iy			
	ld		d,0
	ld		e,a
	add		iy,de	
	ld		a,[hl]
	ld		[iy+THREAD_RECORD.local_memory_heap],a

	ret
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 
	 

CMEA_IF_FLAG_EQ:			          ; IF_FLAG_EQ
	 ;A holds first parameter ... flag number
	 call 	SEARCH_FLAG
	 cp 	[hl]
     jr. 	nz, SKIP_THIS_IF
	 ret




CMEB_IF_FLAG_NOTEQ:                            ; IF_FLAG_NOTEQ
	 ;A holds first parameter ... flag number
	 call 	SEARCH_FLAG
	 cp 	[hl]
	 jr. 	z, SKIP_THIS_IF
     ret



CMEC_IF_LOCAL_BYTE_EQ:			          ; IF_LOCAL_BYTE_EQ
	 ;A holds first parameter ... flag number
	 call 	SEARCH_LOCAL_BYTE
	 cp 	[hl]
     jr. 	nz, SKIP_THIS_IF
	 ret



CMED_IF_LOCAL_BYTE_NOTEQ:                            ; IF_LOCAL_BYTE_NOTEQ
	 ;A holds first parameter ... flag number
	 call 	SEARCH_LOCAL_BYTE
	 cp 	[hl]
	 jr. 	z, SKIP_THIS_IF
     ret












CMF4_DO_LOOP:	
	ld 		b,a						;first (and only once) parameter is loop counter
LOOP_LOOP:
	push 	hl						;STP saved
	push 	bc                      ;save loop counter (B)
	call 	RUNSCRIPT_RUN
	pop 	bc
	pop 	de						;DE has the previous STP
									;HL has the current STP (END_LOOP)
	ex 		de, hl                  ;now DE - endloop STP and HL-previous STP
	djnz 	LOOP_LOOP

	pop 	af						;remove from stack my own CMF4_DO_LOOP ret 
	pop 	af						;remove from stack RUNSCRIPT_RET
	ex 		de, hl                  ;HL - has STP pointing at endloop comand 
	inc		hl						;check for next command
	jp 		RUNSCRIPT_RUN





; 1 parameter
CMF5_GOTO:
	; A holds script number
	ld 		hl, SCRIPT_TABLE
	call 	GET_WORD_TABLE
	ex 		de, hl					;HL holds the new STP pointing at the beginning of the new script
	pop 	af
	pop 	af
	jp 		RUNSCRIPT_RUN








NO_IMPLEMENTED	equ	#FFFF


PARAMETERS:
	db 	1, 6, 6, 3, 4, 3, 1, 2, 1, 1
	db 	3, 3, 1, 1, 1, 1, 1, 1, 1, 1
	ds	(#E0-20), 1
	db	1, 1, 2, 1, 1, 1, 1, 1, 1, 1
	db	3, 3, 3, 3, 1, 1, 1, 1, 1, 1
	db	2, 2
	


;#00 - #DF	(0-223) general commands
;#E0 - #FF  control structures and reserved commands
COMMAND_TABLE:

	dw	NO_IMPLEMENTED, CM01_SPAWN_ACTOR, CM02_SET_ACTOR_SPEED, CM03_ASSIGN_EXISTING_ACTOR_TO_SLOT, CM04_SET_ACTOR_VALUE
	dw	CM05_ACTOR_SAYS, CM06_CHANGE_ROOM, CM07_KILL_ACTOR, CM08_WAIT_UNTIL_USE_PRESSED, NO_IMPLEMENTED
	dw	CM0A_SETFLAG, CM0B_SET_LOCAL_BYTE, NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED
	ds	(#E0-20)*2, #FF
;from #E0
	dw	CME0_YIELD, CME1_KILLTHREAD, CME2_START_THREAD,  NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED
    dw	CMEA_IF_FLAG_EQ, CMEB_IF_FLAG_NOTEQ,  CMEC_IF_LOCAL_BYTE_EQ,  CMED_IF_LOCAL_BYTE_NOTEQ,  NO_IMPLEMENTED,  NO_IMPLEMENTED,  NO_IMPLEMENTED,  NO_IMPLEMENTED,  NO_IMPLEMENTED,  NO_IMPLEMENTED
    dw	CMF4_DO_LOOP, CMF5_GOTO





SCRIPT_TABLE:	;MAX 255 (0-254)
	;0
	dw	SCRIPT_0_INIT_GAME_GLOBAL_FLAG_VALUES
	dw	SCRIPT_1_ACTOR_ACTION_PERMIT
	dw	SCRIPT_2_ACTOR_ACTION_SCRIB
	dw	SCRIPT_3_CHANGE_ROOM
	dw	SCRIPT_4_ROOM_0
	;5
	dw	SCRIPT_5_ENTER_ROOM_0
	dw	SCRIPT_6_ROMAN_QUEUER_SPAWNER
	dw	SCRIPT_7_ACTOR_ACTION_ROMAN_QUEUER
	dw	SCRIPT_8_ACTOR_ACTION_ROMAN_SOLDIER



;SCRIPT_INDEX_0_ADD_BASIC_ENEMY			equ		0
;SCRIPT_INDEX_1_ADD_BASIC_ENEMY_LOOP		equ		1
;SCRIPT_INDEX_2_NPC_TALKS				equ		2
;SCRIPT_INDEX_3_CHANGE_ROOM				equ		3
;SCRIPT_INDEX_4_SHOW_OR_NOT_NPC			equ		4
;SCRIPT_INDEX_5_INIT_GAME_VALUES			equ		5
;SCRIPT_INDEX_6_ROMAN_QUEUER_SPAWNER		equ		6
;SCRIPT_INDEX_7_ROOM_0					equ		7

SCRIPT_INDEX_0_INIT_GAME_GLOBAL_FLAG_VALUES		equ		0
SCRIPT_INDEX_1_ACTOR_ACTION_PERMIT				equ		1
SCRIPT_INDEX_2_ACTOR_ACTION_SCRIB				equ		2
SCRIPT_INDEX_3_CHANGE_ROOM						equ		3
SCRIPT_INDEX_4_ROOM_0							equ		4
SCRIPT_INDEX_5_ENTER_ROOM_0						equ		5
SCRIPT_INDEX_6_ROMAN_QUEUER_SPAWNER				equ		6
SCRIPT_INDEX_7_ACTOR_ACTION_ROMAN_QUEUER		equ		7
SCRIPT_INDEX_8_ACTOR_ACTION_ROMAN_SOLDIER		equ		8

FLAG0_PERMIT_TAKEN								equ		0
FLAG1_SCRIB_AGREED								equ		1

TEXT_0_SCRIB_ASKS_PERMIT						equ		0
TEXT_1_SCRIB_ALLOWS_NEXT_ROOM					equ		1
TEXT_2_SCRIB_ALREADY_ALLOWS_NEXT_ROOM			equ		2
TEXT_3_SOLDIER_INSTRUCTIONS						equ		3
TEXT_4_SOLDIER_INSTRUCTIONS_2					equ		4
TEXT_5_PERMIT_FOUND								equ		5



SCRIPT_0_INIT_GAME_GLOBAL_FLAG_VALUES:
;flag0 -> 0  ;1 -> you've got the permit 
;flag1 -> 0  ;1 -> scrib allows you to come through to next room
	db	SETFLAG, FLAG0_PERMIT_TAKEN, #00		;flag0 = 0
	db	SETFLAG, FLAG1_SCRIB_AGREED, #00		;flag1 = 0	
	db	KILLTHREAD


SCRIPT_1_ACTOR_ACTION_PERMIT:
;get permit
	db	IF_FLAG_EQ, FLAG0_PERMIT_TAKEN, #00
	db		SETFLAG, FLAG0_PERMIT_TAKEN, #01		;flag0 = 1
	db		ACTOR_SAYS, #00, TEXT_5_PERMIT_FOUND
	db	END_IF
	db	KILL_ACTOR, 0	;make object vanishing ;actors_script_list index 0
	db	KILLTHREAD


SCRIPT_2_ACTOR_ACTION_SCRIB:
;not permit yet
	db	IF_FLAG_EQ, FLAG0_PERMIT_TAKEN, #00
	db		ACTOR_SAYS, #00, TEXT_0_SCRIB_ASKS_PERMIT
	db		KILLTHREAD	
	db	END_IF
;permit taken and scrib agreed
	db	IF_FLAG_EQ, FLAG1_SCRIB_AGREED, #01
	db		ACTOR_SAYS, #00, TEXT_2_SCRIB_ALREADY_ALLOWS_NEXT_ROOM
	db		KILLTHREAD
	db	END_IF
;permit taken so you may pass	
	db	IF_FLAG_EQ, FLAG0_PERMIT_TAKEN, #01
	db		ACTOR_SAYS, #00, TEXT_1_SCRIB_ALLOWS_NEXT_ROOM
	db		SETFLAG, FLAG1_SCRIB_AGREED, #01		;flag1 = 1
	db	END_IF
	db	KILLTHREAD


SCRIPT_3_CHANGE_ROOM:
	db	IF_FLAG_EQ, FLAG1_SCRIB_AGREED, #01
	db		CHANGE_ROOM
	db		KILLTHREAD
	db	END_IF
	db	IF_FLAG_EQ, FLAG1_SCRIB_AGREED, #00
	;db		;move actor away
	db		KILLTHREAD
	db	END_IF



SCRIPT_4_ROOM_0:
	db	START_THREAD, SCRIPT_INDEX_6_ROMAN_QUEUER_SPAWNER
	db	START_THREAD, SCRIPT_INDEX_5_ENTER_ROOM_0
	db	KILLTHREAD


SCRIPT_5_ENTER_ROOM_0:
	;db	WAIT_UNTIL_USE_PRESSED
	;db	ACTOR_SAYS, #00, TEXT_5_PERMIT_FOUND
;show permit if not taken yet
	db	IF_FLAG_EQ, FLAG0_PERMIT_TAKEN, #00
	db		SPAWN_ACTOR, ITEM_PERMIT_ID, 1*16-6, 15*16+10, 0, 0  ;actors_script_list index 0
	db	END_IF
	db	KILLTHREAD


SCRIPT_6_ROMAN_QUEUER_SPAWNER:
	db	SPAWN_ACTOR, ROMAN_QUEUER_ID, 6*16, 16*16-1, 0, 1 
	db	DO_LOOP, 120
	db		YIELD
	db	END_LOOP
	db	GOTO_SCRIPT, SCRIPT_INDEX_6_ROMAN_QUEUER_SPAWNER



SCRIPT_7_ACTOR_ACTION_ROMAN_QUEUER:
	db	IF_FLAG_EQ, FLAG1_SCRIB_AGREED, #00
	db		ACTOR_SAYS, #00, TEXT_4_SOLDIER_INSTRUCTIONS_2
	db	END_IF
	db	KILLTHREAD


SCRIPT_8_ACTOR_ACTION_ROMAN_SOLDIER:
	db	IF_FLAG_EQ, FLAG1_SCRIB_AGREED, #00
	db		ACTOR_SAYS, #00, TEXT_3_SOLDIER_INSTRUCTIONS
	db	END_IF
	db	KILLTHREAD



/*
SCRIPT_0_ADD_BASIC_ENEMY:	 
	db	SET_LOCAL_BYTE,#00, #01
	db	DO_LOOP, 100
	db		IF_LOCAL_BYTE_EQ, #00, #01
	db			SET_LOCAL_BYTE,#01, #02
	db			YIELD
	db		END_IF
	db	END_LOOP
	db	KILLTHREAD

SCRIPT_0_ADD_BASIC_ENEMY:	 
	db	SPAWN_ACTOR, ENEMY_1_ID, 4*16 -8, 14*16 -8, 0, 0
SCRIPT_1_ADD_BASIC_ENEMY_LOOP:	
	db	SET_ACTOR_SPEED, 0
	dw						#0000, -#0180	;x,y
	db	DO_LOOP, 30
	db		YIELD
	db	END_LOOP
	db	SET_ACTOR_SPEED,*/


/*
	db		YIELD
	db	END_LOOP
	db	SET_ACTOR_SPEED, 0
	dw						#0000, #0180	;x,y
	db	DO_LOOP, 30
	db		YIELD
	db	END_LOOP
	db	SET_ACTOR_SPEED, 0
	dw						-#0180, #0000	;x,y
	db	DO_LOOP, 30
	db		YIELD
	db	END_LOOP
	db	GOTO_SCRIPT, #01 ;SCRIPT_1_ADD_BASIC_ENEMY_LOOP


SCRIPT_0_ADD_BASIC_ENEMY:	 
	db	ASSIGN_EXISTING_ACTOR_TO_SLOT, #0, #0
	db	SET_ACTOR_VALUE, #0, ACTOR.ControlFlags	, #10
	db	SET_ACTOR_VALUE, #0, ACTOR.Moving		, #01
SCRIPT_1_ADD_BASIC_ENEMY_LOOP:	
	db	SET_ACTOR_SPEED, 0
	dw						#0000, -#0180	;x,y
	db	DO_LOOP, 30
	db		YIELD
	db	END_LOOP
	db	SET_ACTOR_SPEED, 0
	dw						#0180, #0000	;x,y
	db	DO_LOOP, 30
	db		YIELD
	db	END_LOOP
	db	SET_ACTOR_SPEED, 0
	dw						#0000, #0180	;x,y
	db	DO_LOOP, 30
	db		YIELD
	db	END_LOOP
	db	SET_ACTOR_SPEED, 0
	dw						-#0180, #0000	;x,y
	db	DO_LOOP, 30
	db		YIELD
	db	END_LOOP
	db	GOTO_SCRIPT, #01 ;SCRIPT_1_ADD_BASIC_ENEMY_LOOP



SCRIPT_2_NPC_TALKS:
	db	SETFLAG, #00, #01		;flag0 = 1 => don't spawn me anymore
	db	ACTOR_SAYS, #00, #06
	db	KILLTHREAD



SCRIPT_3_CHANGE_ROOM:
	db	CHANGE_ROOM
	db	KILLTHREAD



SCRIPT_4_SHOW_OR_NOT_NPC:
	;db	IF_FLAG_EQ, #00, #00
	;db		SPAWN_ACTOR, NPC_1_ID, 4*16 -8, 14*16 -8, 0, 0
	;db	END_IF
	;db	KILLTHREAD

SCRIPT_5_INIT_GAME_VALUES:
	db	SETFLAG, #00, #00		;flag0 = 0
	db	KILLTHREAD


SCRIPT_6_ROMAN_QUEUER_SPAWNER:
	db	SPAWN_ACTOR, ROMAN_QUEUER_ID, 6*16, 16*16-1, 0, 1 
	db	DO_LOOP, 120
	db		YIELD
	db	END_LOOP
	db	GOTO_SCRIPT, SCRIPT_INDEX_6_ROMAN_QUEUER_SPAWNER



SCRIPT_7_ROOM_0:
	db	START_THREAD, SCRIPT_INDEX_6_ROMAN_QUEUER_SPAWNER
	db	START_THREAD, SCRIPT_INDEX_4_SHOW_OR_NOT_NPC
	db	KILLTHREAD




SC00:
	db	SET_LOCAL_BYTE,#00, #01
	db	DO_LOOP, 3
	db		IF_LOCAL_BYTE_EQ, #00, #01
	db			SET_LOCAL_BYTE,#01, #02
	db			YIELD
	db		END_IF
	db	END_LOOP
	db	KILLTHREAD


SC01:
	db	SETFLAG, #00, #01
	db	IF_FLAG_EQ, #00, #01
	db		IF_FLAG_EQ, #00, #01
	db			IF_FLAG_EQ, #00, #01
	db				DO_LOOP, 3
	db					SETFLAG, #02, #02
	db				END_LOOP
	db			END_IF	
	db			DO_LOOP, 3
	db				IF_FLAG_EQ, #00, #0FF
	db					SETFLAG, #02, #02
	db				END_IF
	db			END_LOOP
	db			SETFLAG, #02, #69
	db		END_IF
	db	END_IF	
	db	GOTO_SCRIPT, #02
	db	KILLTHREAD



SC02:
	db	SETFLAG, #00, #32
	db	KILLTHREAD


SC03:
	db	SETFLAG, #01, #00
	db	DO_LOOP, 2
	db		SETFLAG, #01, #01
	db		YIELD
	db	END_LOOPGameNewRoom
	db		YIELD
	db	END_LOOP
	db	KILLTHREAD					
	;db	END_SCRIPT							;not needed if previous
	
	
SC04:
	db	SETFLAG, #03, #03
	db	IF_FLAG_EQ, #03, #01
	db		DO_LOOP, 2
	db			SETFLAG, #03, #04
	db			YIELD
	db		END_LOOP
	db	END_IF
	db	KILLTHREAD
	;db	END_SCRIPT	



SCRIPT_TABLE:
	dw SC00, SC01, SC02,OBJECT



SC00:
	db	START_THREAD, #01
	db	START_THREAD, #03
SC02:
	db	SET_LOCAL_BYTE,#00, #00
	db	DO_LOOP, 2
	db		DO_LOOP, 4
	db			PRINT_LOCAL_BYTE, #01, #01, #00
;	db		IF_LOCAL_BYTE_EQ, #00, 10	
;	db			SET_LOCAL_BYTE,#00, #00
;	db			YIELD
;	db		END_IF
;	db		IF_LOCAL_BYTE_NOTEQ, #00, 10		
	db			INC_LOCAL_BYTE, #00
	db			YIELD	
;	db		END_IF
	db		END_LOOP
	db	END_LOOP
	db	GOTO_SCRIPT, #02




SC01:
	db	DO_LOOP, (mysentence_end-mysentence)
	db		PRINT, #05, #05, #00
	db		ROTATE_
	db		YIELD
	db	END_LOOP
	db	GOTO_SCRIPT, #01


SC03:
	db	DO_LOOP, 5
	db		HALT_
	db	END_LOOP
	db	YIELD
	db	GOTO_SCRIPT, #03

*/






/*
PRINT				EQU	#02		;3 parms
INC_LOCAL_BYTE		EQU #03		;1 parm
ROTATE_				EQU	#04		;0 parms
PRINT_LOCAL_BYTE	EQU	#05		;3 parms
HALT_				EQU	#06		;0 parm
*/

SPAWN_ACTOR			EQU	#01			;Spawns new actor
									;5 parameters: 
									;		byte - ACTOR_ID, 
									;		byte - 2d x, 
									;		byte - 2d y,
									;       byte - parameter
									;		byte - actors_script_list index where is going to be kept
									;example 	ENEMY_1_ID, 4*16 -8, 14*16 -8, 0, 0

SET_ACTOR_SPEED		EQU	#02			;Assigns new speed values
									;5 parameters:
									;		1 byte: actors_script_list index
									;		2 words: word SpeedX, word SpeedY 
									;example   #00, #0100, #0000

ASSIGN_EXISTING_ACTOR_TO_SLOT	EQU	#03	;assigns an actor from actors list to actors_script_list slot
									;2 parameters: 
									;		1 byte:index actors list index (0 player, 1 laser, ...)
									;		1 byte:index actors_script_list slot
									;exampl		#00, #00

SET_ACTOR_VALUE		EQU	#04			;Set value to an actor field on actors_script_list index
									;3 parameter:
									;		1 byte:index actors_script_list slot
									;		1 byte:actor field offset
									;		1 byte:value
									;example	#00, ACTOR.ControlFlags, #10

ACTOR_SAYS			EQU	#05			;Clean and Writes a message on dashboard panel displaying character portrait
									;2 parameters:
									;		1 byte: index actor portrait
									;		1 byte: index text

CHANGE_ROOM			EQU	#06			;Updates [room_number] and set SubStatus to GameNewRoom
									; no parms


KILL_ACTOR			EQU	#07			;Kills enemy setting actors_script_list index
									;1 parameter
									;		1 byte- actors_script_list index to find actor to be killed

WAIT_UNTIL_USE_PRESSED	EQU	#08		;Waits until USE control is pressed
									;if not pressed it yields on itself, if pressed continues
									;no parameters

SETFLAG				EQU	#0A				;Sets flag value (global variable) 2 parameteres: flag number, value
SET_LOCAL_BYTE		EQU	#0B


IF_FLAG_EQ		EQU	#EA				;If flag number 	equas to value. 2 parameters: flag number, value
IF_FLAG_NOTEQ	EQU	#EB				;If flag number not equas to value. 2 parameters: flag number, value
IF_LOCAL_BYTE_EQ		EQU	#EC
IF_LOCAL_BYTE_NOTEQ		EQU	#ED




YIELD			EQU	#E0				;Yields execution for next thread
KILLTHREAD		EQU	#E1				;Stop this thread execution
START_THREAD	EQU	#E2				;Starts a new script on a new thread . It will start by the next round robin loop: 1 parameter: script number




DO_LOOP         EQU #F4				;Loops code between DO_LOOP and END_LOOP, as many times as parameter. 1 parameter: number of loops
END_LOOP        EQU #FF				;See DO_LOOP
GOTO_SCRIPT		EQU	#F5				;Simple goto. Jumps to another script. Beware of nesting stuff and then jumping to another script! 1 parameter: script number


BREAKPOINT      EQU #FD				;TODO:!!!!

END_IF          EQU #FE				;limits IF execution code
END_SCRIPT      EQU #FF				;end of script ... TODO: remove?!! KILLTHREAD should work











/*
sentence_0:		#(mysentence_end-mysentence)
ascii_byte:		#3
*/