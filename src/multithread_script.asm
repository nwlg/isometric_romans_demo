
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
		ld		a,[threads_flags]
		ld		c,a						;C will contain freezable bit (check bit0 and rotate)
.loop:
		ld		a,4
		sub		b						;from 0-3
		ld		[current_thread_running],a	;current running thread (0-3)


		ld		a,[ix]
		or		[ix+1]
		jr.		z,.skip

		ld		a,[conversation_on]
		or		a
		jr		z,1f				;if not conversation, skip next stuff
		;there is conversation, so check if freezable
		bit		0,c					;check bit from threads_flags if freezable
		jr.     nz,.skip			;if bit set to 1, it's freezable, so skip it

1:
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
		rrc		c				;get ready next bit (it will be checked on bit 0)
		ld		de,THREAD_TOTAL_SIZE		
		add		ix,de
		djnz	.loop


		jr.		start_pending_threads






		

;c - script number
hook_script_thread:
		;first look for a empty thread
		exx
		ld		c,00000001b		;first bit . It will be rotated per thread
		exx

		ld		ix,THREADS_0	;first thread
		ld		b,4				;number of threads
.loop:
		ld		a,[ix]
		or		[ix+1]
		jr.		nz,.skip		;ready if first two bytes are 00
		
		exx
		ld		a,[threads_flags]
		or		c
		ld		[threads_flags],a		;set bit to freezable thread by default
		exx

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
		exx
		rlc	c	;move bit <<1
		exx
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





;**************** I don't really like this TODO: review it. It's not good modifying controller input
1:
		res		5,a						;clean action button pressed
		ld		(control_status),a
		ret


;no params (you can destroy a)
CM08_WAIT_UNTIL_USE_PRESSED:
		ld		a,(control_status)
		bit		5,a						;'use' control pressed?
		jr		nz,1b						;continue with the script if pressed
		;**************** I don't really like last line!!!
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
;
; WARNING!!!  -- -- -- HL must keep its value on returning!!!!



;;a - ACTOR_ID  , [hl] - x, [hl+1] - y, [hl+2] , parameter - [hl+3] - actors_script_list index
CM01_SPAWN_ACTOR:
		push	af
		SetASCII16Bank2 9
		pop		af
		call	CM01_SPAWN_ACTOR_FARCALL
		SetASCII16Bank2 1
		ret
/*
		ld		c,a;MOVING_TARGET_ID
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
		push	af
		;clean dashboard area
		call	CM09_CLEAN_PANEL
		
		;draw portrait
		pop		af
		call	paint_avatar

		pop		hl
		;draw text	
		ld		a,(hl)
		call	extract_text_index
		ld		hl,STRING_BUFFER
		ld		bc,#0107
		jp		PRINTSTR_FORMAT


;
;a -  actorID ... it must not be 0
paint_avatar:
		dec		a
		ld		hl,actorId2Avatar_table
		call	ADD_A_HL
		ld		a,(hl)				;this is the avatar index
		or		a
		ret		z
		;full avatar
		dec		a		;so index 1 is portrait 0 (first on VRAM),etc
		;src x
[5]		rlca	;x32
		ld		h,0
		ld		l,a
		ld		de,512*3
		add		hl,de
		ld		(avatar_generic_struct+0),hl

		ld		hl,avatar_generic_struct
		jp		G9kCopyXYToXY		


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



CM09_CLEAN_PANEL:
		;clean dashboard area
		ld		hl,vram_panel_clean_210x49_block
		ld		de,#1111			;4 pixels !!
		jp		G9kDrawFilledBox	




CM14_CONVERSATION_ON:
		ld		a,1
		ld		[conversation_on],a
		ld		d,11111110b		;we will remove one bit
		call	common_thread_flags_alteration
		and		b
		ld		[threads_flags],a
		ret


CM15_CONVERSATION_OFF:
		xor		a
		ld		[conversation_on],a

		ld		a,00000001b		;we will remove one bit
		call	common_thread_flags_alteration
		and		b
		ld		[threads_flags],a
		ret

;a - trigger index number from ACTUAL_ROOM_TRIGGERS_TABLE
CM16_TRIGGER_ON:
		call	common_find_trigger
		ld		(hl),#ff
		ret

;a - trigger index number from ACTUAL_ROOM_TRIGGERS_TABLE
CM17_TRIGGER_OFF:
		call	common_find_trigger
		ld		(hl),#00
		ret

common_find_trigger:
		;TODO: beware of this , depends on TRIGGER_RECORD_SIZE. Make that [2] better
		ld		hl,ACTUAL_ROOM_TRIGGERS_TABLE
[2]		rlca	;using this because ACTUAL_ROOM_TRIGGERS_TABLE is small 
		jp		ADD_HL_2A		;extra a*2 => a*8


;d - mask 11111110b or 00000001b
common_thread_flags_alteration:
		ld		a,[current_thread_running]
		ld		b,a
		or		a
		ld		a,11111110b		;we will remove one bit
		jr		z,1f
.loop:
		rlca	
		djnz	.loop
1:
		ld		b,a
		ld		a,[threads_flags]
		ret


;a - value to assign to 'can_shoot' variable
CM18_SET_NUMER_SHOTS:
		ld		(can_shoot),a
		ret


;a - value
CM19_IF_NUMBER_SHOTS_EQ:			          ; IF_NUMBER_SHOTS_EQ
	 ;A holds first parameter ... value
	 push	hl
	 ld		hl,can_shoot
	 cp 	[hl]
	 pop	hl
     jr. 	nz, SKIP_THIS_IF
	 ret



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
	 

;A flag number
;[hl] - value to add/substract
CM0C_ADD_FLAG_VALUE:
	;A holds first parameter ... flag number
	call 	SEARCH_FLAG
	;DE ptr to flag
	ld		a,(de)	;current value
	add		(hl)	;add parameter
	ld		(de),a	;save new value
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
CMF2_GOTO:
	; A holds script number
	ld 		hl, SCRIPT_TABLE
	call 	GET_WORD_TABLE
	ex 		de, hl					;HL holds the new STP pointing at the beginning of the new script
	pop 	af
	pop 	af
	jp 		RUNSCRIPT_RUN








NO_IMPLEMENTED	equ	#FFFF


PARAMETERS:
	db 	1, 6, 6, 3, 4, 3, 1, 2, 1, 1	;0 -9
	db 	3, 3, 3, 1, 1, 1, 1, 1, 1, 1	;A -13
	db	1, 1, 2, 2, 2, 2, 1, 1, 1, 1	;14-1d
	ds	(#E0-30), 1
	db	1, 1, 2, 1, 1, 1, 1, 1, 1, 1
	db	3, 3, 3, 3, 1, 1, 1, 1, 2, 1
	db	2
	


;#00 - #DF	(0-223) general commands
;#E0 - #FF  control structures and reserved commands
COMMAND_TABLE:

	dw	NO_IMPLEMENTED, CM01_SPAWN_ACTOR, CM02_SET_ACTOR_SPEED, CM03_ASSIGN_EXISTING_ACTOR_TO_SLOT, CM04_SET_ACTOR_VALUE
	dw	CM05_ACTOR_SAYS, CM06_CHANGE_ROOM, CM07_KILL_ACTOR, CM08_WAIT_UNTIL_USE_PRESSED, CM09_CLEAN_PANEL
	dw	CM0A_SETFLAG, CM0B_SET_LOCAL_BYTE, CM0C_ADD_FLAG_VALUE, NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED
	dw	CM14_CONVERSATION_ON, CM15_CONVERSATION_OFF, CM16_TRIGGER_ON, CM17_TRIGGER_OFF, CM18_SET_NUMER_SHOTS, CM19_IF_NUMBER_SHOTS_EQ, NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED	
	ds	(#E0-30)*2, #FF
;from #E0
	dw	CME0_YIELD, CME1_KILLTHREAD, CME2_START_THREAD,  NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED, NO_IMPLEMENTED
    dw	CMEA_IF_FLAG_EQ, CMEB_IF_FLAG_NOTEQ,  CMEC_IF_LOCAL_BYTE_EQ,  CMED_IF_LOCAL_BYTE_NOTEQ,  NO_IMPLEMENTED,  NO_IMPLEMENTED,  NO_IMPLEMENTED,  NO_IMPLEMENTED,  CMF2_GOTO,  NO_IMPLEMENTED
    dw	CMF4_DO_LOOP






SCRIPT_TABLE:	;MAX 255 (0-254)
	;0
	dw	SCRIPT_0_INIT_GAME_GLOBAL_FLAG_VALUES
	dw	SCRIPT_1_ACTOR_ACTION_PERMIT
	dw	SCRIPT_2_ACTOR_ACTION_SCRIBE
	dw	SCRIPT_3_CHANGE_ROOM
	dw	SCRIPT_4_ROOM_0
	;5
	dw	SCRIPT_5_ENTER_ROOM_0
	dw	SCRIPT_6_ROMAN_QUEUER_SPAWNER
	dw	SCRIPT_7_ACTOR_ACTION_ROMAN_QUEUER
	dw	SCRIPT_8_ACTOR_ACTION_ROMAN_SOLDIER
	dw	SCRIPT_9_PARALLEL_MESSAGE_TIMER_VANISH
	;10
	dw	SCRIPT_10_ACTOR_ACTION_ROMAN_PILUM_DEALER
	dw	SCRIPT_11_ACTOR_ACTION_MOVING_TARGET_IS_HIT
	dw	SCRIPT_12_ACTOR_PUSH_ITEM
	dw	SCRIPT_13_ENTER_ROOM1
	dw	SCRIPT_14_ASKING_CENTURION
	;15
	dw	SCRIPT_15_PILUM_REACTION
	dw	SCRIPT_16_ROMAN_CENTURION_RETURN_TO_NORMAL_COUNTDOWN

SCRIPT_INDEX_0_INIT_GAME_GLOBAL_FLAG_VALUES		equ		0
SCRIPT_INDEX_1_ACTOR_ACTION_PERMIT				equ		1
SCRIPT_INDEX_2_ACTOR_ACTION_SCRIBE				equ		2
SCRIPT_INDEX_3_CHANGE_ROOM						equ		3
SCRIPT_INDEX_4_ROOM_0							equ		4
SCRIPT_INDEX_5_ENTER_ROOM_0						equ		5
SCRIPT_INDEX_6_ROMAN_QUEUER_SPAWNER				equ		6
SCRIPT_INDEX_7_ACTOR_ACTION_ROMAN_QUEUER		equ		7
SCRIPT_INDEX_8_ACTOR_ACTION_ROMAN_SOLDIER		equ		8
SCRIPT_INDEX_9_PARALLEL_MESSAGE_TIMER_VANISH	equ		9
SCRIPT_INDEX_10_ACTOR_ACTION_ROMAN_PILUM_DEALER equ		10
SCRIPT_INDEX_11_ACTOR_ACTION_MOVING_TARGET_IS_HIT equ	11
SCRIPT_INDEX_12_ACTOR_PUSH_ITEM					equ		12
SCRIPT_INDEX_13_ENTER_ROOM1						equ		13
SCRIPT_INDEX_14_ASKING_CENTURION				equ		14
SCRIPT_INDEX_15_PILUM_REACTION					equ		15
SCRIPT_INDEX_16_ROMAN_CENTURION_RETURN_TO_NORMAL_COUNTDOWN	equ	16

FLAG0_PERMIT_TAKEN								equ		0
FLAG1_SCRIBE_AGREED								equ		1
FLAG2_TARGETS_KILLED							equ		2
FLAG3_CENTURION_STATE							equ		3


TEXT_0_SCRIBE_ASKS_PERMIT						equ		0
TEXT_1_SCRIBE_ALLOWS_NEXT_ROOM					equ		1
TEXT_2_SCRIBE_ALREADY_ALLOWS_NEXT_ROOM			equ		2
TEXT_3_SOLDIER_INSTRUCTIONS						equ		3
TEXT_4_SOLDIER_INSTRUCTIONS_2					equ		4
TEXT_5_PERMIT_FOUND								equ		5
TEXT_6_YOU_CANNOT_ACCESS_NEXT_ROOM				equ		6
TEXT_7_NO_MORE_PILUMS							equ		7
TEXT_8_TAKE_ANOTHER_PILUM						equ		8
TEXT_9_ONE_MORE_TO_GO							equ		9
TEXT_10_QUEST_ACCOMPLISHED						equ		10
TEXT_11_CENTURION_INSTRUCTIONS					equ		11
TEXT_12_CENTURION_ANGRY							equ		12


SCRIPT_0_INIT_GAME_GLOBAL_FLAG_VALUES:
;flag0 -> 0  ;1 -> you've got the permit 
;flag1 -> 0  ;1 -> scribe allows you to come through to next room
	db	SETFLAG, FLAG0_PERMIT_TAKEN, #00		;flag0 = 0
	db	SETFLAG, FLAG1_SCRIBE_AGREED, #00		;flag1 = 0	
	db	SETFLAG, FLAG2_TARGETS_KILLED, #00		;flag2 = 0	
	db	KILLTHREAD


SCRIPT_1_ACTOR_ACTION_PERMIT:
;get permit
	db	IF_FLAG_EQ, FLAG0_PERMIT_TAKEN, #00		;we don't actually need this
	db		KILL_ACTOR, 1						;make object vanishing ;actors_script_list index 1
	db		SETFLAG, FLAG0_PERMIT_TAKEN, #01	;flag0 = 1
;shows message whilst World is moving on. Message is cleaned after some time.
	db		ACTOR_SAYS, ITEM_PERMIT_ID, TEXT_5_PERMIT_FOUND
	db		GOTO_SCRIPT, SCRIPT_INDEX_9_PARALLEL_MESSAGE_TIMER_VANISH
	db	END_IF

SCRIPT_2_ACTOR_ACTION_SCRIBE:
;not permit yet
	db	IF_FLAG_EQ, FLAG0_PERMIT_TAKEN, #00
	db		CONVERSATION_ON
	db		ACTOR_SAYS, NPC_1_ID, TEXT_0_SCRIBE_ASKS_PERMIT, WAIT_UNTIL_USE_PRESSED, CLEAN_PANEL
	db		CONVERSATION_OFF
	db		KILLTHREAD	
	db	END_IF
;permit taken and scribe agreed
	db	IF_FLAG_EQ, FLAG1_SCRIBE_AGREED, #01
	db		CONVERSATION_ON	
	db		ACTOR_SAYS, NPC_1_ID, TEXT_2_SCRIBE_ALREADY_ALLOWS_NEXT_ROOM, WAIT_UNTIL_USE_PRESSED, CLEAN_PANEL
	db		CONVERSATION_OFF	
	db		KILLTHREAD
	db	END_IF
;permit taken so you may pass	
	db	IF_FLAG_EQ, FLAG0_PERMIT_TAKEN, #01
	db		CONVERSATION_ON	
	db		ACTOR_SAYS, NPC_1_ID, TEXT_1_SCRIBE_ALLOWS_NEXT_ROOM, WAIT_UNTIL_USE_PRESSED, CLEAN_PANEL
	db		CONVERSATION_OFF	
	db		SETFLAG, FLAG1_SCRIBE_AGREED, #01		;flag1 = 1
	db	END_IF
	db	KILLTHREAD


SCRIPT_3_CHANGE_ROOM:
	db	SET_NUMER_SHOTS, 0
	db	IF_FLAG_EQ, FLAG1_SCRIBE_AGREED, #01
	db		CHANGE_ROOM
	db		KILLTHREAD
	db	END_IF
	db	IF_FLAG_EQ, FLAG1_SCRIBE_AGREED, #00
;move actor away
	db		CONVERSATION_ON, TRIGGER_OFF, #00	
	db		ACTOR_SAYS, ROMAN_SOLDIER_ID, TEXT_6_YOU_CANNOT_ACCESS_NEXT_ROOM, WAIT_UNTIL_USE_PRESSED, CLEAN_PANEL
	db		CONVERSATION_OFF	
;do your Moonwalker thingy	
	db		SET_ACTOR_VALUE, #0, ACTOR.ControlFlags	, #10
	db		SET_ACTOR_VALUE, #0, ACTOR.Moving		, #01
	db		SET_ACTOR_SPEED, 0
	dw						#0000, +#0180	;x,y
	db		DO_LOOP, 30
	db			YIELD
	db		END_LOOP
;restore player to don't be controlled by the engine anymore
	db		SET_ACTOR_VALUE, #0, ACTOR.ControlFlags	, 00001000b
	db		SET_ACTOR_VALUE, #0, ACTOR.Moving		, #00	
	db		TRIGGER_ON, #00
	db		KILLTHREAD	
	db	END_IF


;actors_script_list reserved for 0->player, 1->permit, 2->empty, 3->roman_queuers, ...
SCRIPT_4_ROOM_0:
	db	ASSIGN_EXISTING_ACTOR_TO_SLOT, #0, #0				;assigns player to actors_script_list 0
	db	START_THREAD, SCRIPT_INDEX_6_ROMAN_QUEUER_SPAWNER
	db	START_THREAD, SCRIPT_INDEX_5_ENTER_ROOM_0
	db	KILLTHREAD


SCRIPT_5_ENTER_ROOM_0:
;show permit if not taken yet
	db	IF_FLAG_EQ, FLAG0_PERMIT_TAKEN, #00
	db		SPAWN_ACTOR, ITEM_PERMIT_ID, 1*16-6, 15*16+10, 0, 1  ;actors_script_list index 1
	db	END_IF
	db	KILLTHREAD


SCRIPT_6_ROMAN_QUEUER_SPAWNER:
	db	SPAWN_ACTOR, ROMAN_QUEUER_ID, 6*16, 16*16-1, 0, 3 	;actors_script_list index 3
	db	DO_LOOP, 120
	db		YIELD
	db	END_LOOP
	db	GOTO_SCRIPT, SCRIPT_INDEX_6_ROMAN_QUEUER_SPAWNER



SCRIPT_7_ACTOR_ACTION_ROMAN_QUEUER:
;Roman queuer answers without stopping the World
	db	IF_FLAG_EQ, FLAG1_SCRIBE_AGREED, #00
	db		ACTOR_SAYS, ROMAN_QUEUER_ID, TEXT_4_SOLDIER_INSTRUCTIONS_2
	db		GOTO_SCRIPT, SCRIPT_INDEX_9_PARALLEL_MESSAGE_TIMER_VANISH	
	db	END_IF
	db	KILLTHREAD


SCRIPT_8_ACTOR_ACTION_ROMAN_SOLDIER:
	db	IF_FLAG_EQ, FLAG1_SCRIBE_AGREED, #00
	db		CONVERSATION_ON
	db		ACTOR_SAYS, ROMAN_SOLDIER_ID, TEXT_3_SOLDIER_INSTRUCTIONS, WAIT_UNTIL_USE_PRESSED, CLEAN_PANEL
	db		ACTOR_SAYS, ROMAN_SOLDIER_ID, TEXT_6_YOU_CANNOT_ACCESS_NEXT_ROOM, WAIT_UNTIL_USE_PRESSED, CLEAN_PANEL
	db		CONVERSATION_OFF
	db	END_IF
	db	KILLTHREAD



SCRIPT_9_PARALLEL_MESSAGE_TIMER_VANISH:
	db	DO_LOOP, 50
	db		YIELD
	db	END_LOOP
	db	CLEAN_PANEL
	db	KILLTHREAD


SCRIPT_10_ACTOR_ACTION_ROMAN_PILUM_DEALER:
	db	IF_NUMBER_SHOTS_EQ, 0
	db		SET_NUMER_SHOTS, 1
	db		ACTOR_SAYS, ROMAN_PILUM_DEALER, TEXT_8_TAKE_ANOTHER_PILUM
	db		GOTO_SCRIPT, SCRIPT_INDEX_9_PARALLEL_MESSAGE_TIMER_VANISH
	db	END_IF
	db	ACTOR_SAYS, ROMAN_PILUM_DEALER, TEXT_7_NO_MORE_PILUMS
	db	GOTO_SCRIPT, SCRIPT_INDEX_9_PARALLEL_MESSAGE_TIMER_VANISH

		

SCRIPT_11_ACTOR_ACTION_MOVING_TARGET_IS_HIT:
	db	ADD_FLAG_VALUE, FLAG2_TARGETS_KILLED, 1
	db	IF_FLAG_EQ, FLAG2_TARGETS_KILLED, 2
	db		SET_ACTOR_VALUE, #2, ACTOR.SpriteId	, SCENE_CENTURION_1 	; centurion happy
	db		ACTOR_SAYS, MOVING_TARGET_ID, TEXT_10_QUEST_ACCOMPLISHED
	db		GOTO_SCRIPT, SCRIPT_INDEX_9_PARALLEL_MESSAGE_TIMER_VANISH
	db	END_IF
	db	ACTOR_SAYS, MOVING_TARGET_ID, TEXT_9_ONE_MORE_TO_GO
	db	GOTO_SCRIPT, SCRIPT_INDEX_9_PARALLEL_MESSAGE_TIMER_VANISH	
	db	KILLTHREAD


SCRIPT_12_ACTOR_PUSH_ITEM
	db	SET_ACTOR_VALUE, #1, ACTOR.Status, #01	;move!
	db	KILLTHREAD

SCRIPT_13_ENTER_ROOM1
	;db	ASSIGN_EXISTING_ACTOR_TO_SLOT, #2, #2		;centurion assigned to slot 2
	db	SPAWN_ACTOR, PUSHABLE_BLOCK_ID, 5*16-6, 10*16+10, 0, 1  ;actors_script_list index 1
	db	SPAWN_ACTOR, ROMAN_CENTURION_ID, 10*16, 12*16, 0, 2		;actors_script_list index 2
	db	KILLTHREAD


SCRIPT_14_ASKING_CENTURION
	db	IF_FLAG_NOTEQ, FLAG2_TARGETS_KILLED, 2
	db		ACTOR_SAYS, MOVING_TARGET_ID, TEXT_11_CENTURION_INSTRUCTIONS
	db		GOTO_SCRIPT, SCRIPT_INDEX_9_PARALLEL_MESSAGE_TIMER_VANISH
	db	END_IF
	db	KILLTHREAD


SCRIPT_15_PILUM_REACTION:
	db	IF_FLAG_EQ, FLAG3_CENTURION_STATE, 1
	db		SETFLAG, FLAG3_CENTURION_STATE, #00		;restore
	db		SET_ACTOR_VALUE, #2, ACTOR.SpriteId	, SCENE_CENTURION_2	;change centurion sprite id to angry
	db		START_THREAD, SCRIPT_INDEX_16_ROMAN_CENTURION_RETURN_TO_NORMAL_COUNTDOWN	;eventually centurion spriteId will be not angry
	db		ACTOR_SAYS, MOVING_TARGET_ID, TEXT_12_CENTURION_ANGRY
	db		GOTO_SCRIPT, SCRIPT_INDEX_9_PARALLEL_MESSAGE_TIMER_VANISH
	db	END_IF
	db	KILLTHREAD


SCRIPT_16_ROMAN_CENTURION_RETURN_TO_NORMAL_COUNTDOWN:
	db	DO_LOOP, 50
	db		YIELD
	db	END_LOOP
	db	SET_ACTOR_VALUE, #2, ACTOR.SpriteId	, SCENE_CENTURION_0
	db	KILLTHREAD
	


; SCRIPT COMMANDS
SPAWN_ACTOR			EQU	#01			;Spawns new actor
									;5 parameters: 
									;		byte - ACTOR_ID, 
									;		byte - 2d x, 
									;		byte - 2d y,
									;       byte - parameter
									;		byte - actors_script_list index where is going to be kept
									;example 	MOVING_TARGET_ID, 4*16 -8, 14*16 -8, 0, 0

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

CLEAN_PANEL				EQU	#09		;Cleans bottom pannel. No params


SETFLAG				EQU	#0A			;Sets flag value (global variable) 2 parameteres: flag number, value
SET_LOCAL_BYTE		EQU	#0B
ADD_FLAG_VALUE		EQU	#0C			;Adds (substracts if negative) parameter value to parameter flag
									;2 parameters
									;		1 byte:		flag number
									;		1 byte:		value (positive or negative)


CONVERSATION_ON		EQU	#14			;Conversation mode on. No parameters
CONVERSATION_OFF	EQU	#15			;Conversation mode off. No parameters

TRIGGER_ON			EQU	#16			;Enables trigger number N
									;1 paramter
									;		1 byte - trigger number from ACTUAL_ROOM_TRIGGERS_TABLE
TRIGGER_OFF			EQU	#17			;Disables trigger number N
									;1 paramter
									;		1 byte - trigger number from ACTUAL_ROOM_TRIGGERS_TABLE

SET_NUMER_SHOTS		EQU	#18			;Updates can_shoot var
									;1 parameter
									;		1 byte - number to assign to can_shoot

IF_NUMBER_SHOTS_EQ	EQU	#19			;Checks if number of shots is equal to parameter
									;1 parameter
									;		1 byte - value to compare




IF_FLAG_EQ		EQU	#EA				;If flag number 	equas to value. 2 parameters: flag number, value
IF_FLAG_NOTEQ	EQU	#EB				;If flag number not equas to value. 2 parameters: flag number, value
IF_LOCAL_BYTE_EQ		EQU	#EC
IF_LOCAL_BYTE_NOTEQ		EQU	#ED




YIELD			EQU	#E0				;Yields execution for next thread
KILLTHREAD		EQU	#E1				;Stop this thread execution
START_THREAD	EQU	#E2				;Starts a new script on a new thread . It will start by the next round robin loop: 1 parameter: script number



GOTO_SCRIPT		EQU	#F2;#F5				;Simple goto. Jumps to another script. Beware of nesting stuff and then jumping to another script! 1 parameter: script number
BREAKPOINT      EQU #F3;#FD				;TODO:!!!!

;from #F4 we will skip them if inside if and it's false!!!!
DO_LOOP         EQU #F4				;Loops code between DO_LOOP and END_LOOP, as many times as parameter. 1 parameter: number of loops
END_LOOP        EQU #FF				;See DO_LOOP




END_IF          EQU #FE				;limits IF execution code
END_SCRIPT      EQU #FF				;end of script ... TODO: remove?!! KILLTHREAD should work











/*
sentence_0:		#(mysentence_end-mysentence)
ascii_byte:		#3
*/