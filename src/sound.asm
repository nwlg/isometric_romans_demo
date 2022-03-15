SONGS_FIRST_PAGE        equ             10



CHUNK0_START_PAGE    equ    SONGS_FIRST_PAGE + 0
CHUNK0_START_OFFSET  equ    #8000;#8000 


CHUNK1_START_PAGE    equ    SONGS_FIRST_PAGE + 0
CHUNK1_START_OFFSET  equ    #8136;#8D35 


CHUNK2_START_PAGE    equ    SONGS_FIRST_PAGE + 0
CHUNK2_START_OFFSET  equ    #8B68


CHUNK3_START_PAGE    equ    SONGS_FIRST_PAGE + 0
CHUNK3_START_OFFSET  equ    #9656




music_chunks_offsets_table:
        dw      CHUNK0_START_OFFSET
        dw      CHUNK1_START_OFFSET
        dw      CHUNK2_START_OFFSET
        dw      CHUNK3_START_OFFSET

music_chunks_rompage_table:
        db      CHUNK0_START_PAGE
        db      CHUNK1_START_PAGE
        db      CHUNK2_START_PAGE
        db      CHUNK3_START_PAGE                        

REPEAT_TOKEN                    equ     255
REPEAT_FROM_CHUNK_SLOT_1        equ     128+1
REPEAT_FROM_CHUNK_SLOT_2        equ     128+2
REPEAT_FROM_CHUNK_SLOT_3        equ     128+3


;SONG0:   db      0, 1, 2,REPEAT_FROM_CHUNK_SLOT_1
SONG0:   db      0, 1, 1, 2, 2, 3, 3, 1, 2, 3, 1, 2, 3, REPEAT_FROM_CHUNK_SLOT_1
SONG1:   db      0, 2, REPEAT_TOKEN
SONG2:   db      2, 3, REPEAT_TOKEN

songs_list:     dw      SONG0
                dw      SONG1
                dw      SONG2        




InitSound:
        ;detect OPL4
        in		a,[#c4]
        inc		a			;#ff?
       ;;;; jr		z,$								;HANG if OPL4 not detected
;------------------------------------------------------------
        ;;;;call	load_OPL4_data

        ;waves are loaded ... now it's time the setup the replayer		
        
/*
        ;set up ints for opl4 Timer1 .. 50Hz
        ld		bc,#0207				;fm port #02 value #07 (timer1 50Hz)
        call	write_fm_regs_opl4
        ld		bc,#0401				;fm port #04 value #01 (activate timer1 )
        call	write_fm_regs_opl4
*/		
        



		;load samples
			;activate reading/writting
			;setup OPL4 (parte FM)
			;enable new2:wave registers						(Manual pag 42)
			ld       a,5
			out      [#c6],a                                ;#c4+2
			ld       a,2
			out      [#c7],a                                ;#c4+2+1

			ld 		bc,#0210				;device ID 0, Wave table header 100b = 5 => from wave 384 to 511 starts at #200000 (Check manual pages 14,15)
			call    write_opl4_port
		  
			ld      b,2
			call    read_opl4_port
			or      1                                        ;bit 0 to 1 => reading/writting wave memory
		   
;           ld      b,2                                      ;b keeps value
			ld      c,a
			call    write_opl4_port
   
		   
		   	;restore regular operation (play music!)
			ld      b,2
			call    read_opl4_port
			and     11111110b                                    ;bit 0 to 0 => reading/writting wave memory disabled
;           ld                            b,2                    ;b keeps value
			ld      c,a
			call    write_opl4_port		;will ret from here


			in	a,[#c4]



.init_sound_vars:

        ld		a,10                            ;;;TODO: REMOVE!!
        ld		[music_current_page],a
        ld		[#77FF],a		
        ld		hl,#8000
        ld		[replayer_current_index],hl
        
        ld		hl,0
        ld		[ticks],hl
        ld              a,1
        ld              (soundon),a
        ret


;A - song number
play_song:
        ld              [current_song_made_of_chunks],a
        ld              de,songs_list
        ld              h,0
        ld              l,a
        add             hl,hl   ;x2
        add             hl,de
        ld              e,[hl]
        inc             hl
        ld              d,[hl]       
        ld              [first_current_music_made_of_chunks_pattern_list_ptr],de
        call            InitSound.init_sound_vars
.restart_from_offset:
        ld              [current_music_made_of_chunks_pattern_list_ptr],de
        ld              a,[de]                          ;chunk number
        jp            setup_new_chunk




;a - chunk number
setup_new_chunk:       
        ld              de,music_chunks_offsets_table
        ld              h,0
        ld              l,a
        add             hl,hl
        add             hl,de
        ld              e,[hl]
        inc             hl
        ld              d,[hl]
        ld		[replayer_current_index],de

        ld              hl,music_chunks_rompage_table
        call            ADD_A_HL
        ld              a,[hl]
        ld		[music_current_page],a
        ret


play_next_chunk:
        ld              hl,[current_music_made_of_chunks_pattern_list_ptr]
        inc             hl
        ld              a,[hl]
        cp              128
        jr              nc,.restart_song
        ld              [current_music_made_of_chunks_pattern_list_ptr],hl
;        dec             a       ;current new chunk
        jp              setup_new_chunk
.restart_song:
        inc             a       ;#ff? -> repeat song from begining
        jr              z,.restart_song_from_begining
        ;dec             a
        sub             129;128         ;chunk position on SONGX chunks list 128=0,129=1,...       
        ld              de,[first_current_music_made_of_chunks_pattern_list_ptr]
        call            ADD_DE_A
        jp              play_song.restart_from_offset


.restart_song_from_begining:
        ld              a,[current_song_made_of_chunks]
        jp              play_song



UpdateSound:                
        ld      a,(soundon)
        or      a
        ret     z
        ld      a,1
        ld      [still_playing_frame],a
        call	play_frame        
        xor     a
        ld      [still_playing_frame],a
        ret










play_frame:
        ld		a,[music_current_page]
        ld		[#77FF],a

        xor		a
        ld		[frame_over],a

.loop:
        ld		a,[frame_over]
        or		a
        jp		nz,.done
        
        ld		de,[replayer_current_index]

        ;return to loop
        ld		hl,.loop
        push	hl
        
        ld		a,[de]
        ld		l,a
        ld		h,0
        add		hl,hl		;x2
        ;getting ready next replayer index
        inc		de
        ld		[replayer_current_index],de		
        
        ld		de,command_actions_table
        add		hl,de
        ld		e,[hl]
        inc		hl
        ld		d,[hl]
        ex		de,hl			;hl pointer to routine to jump
        jp		[hl]			;let's go



.done:
        ld              a, (previous_megarom_page2)
        ;ld		a,1
        ld		[#77FF],a		

        ret



command_actions_table:
;#00
        dw		command_new_block
;#01
        dw		command_wait_frame
;#02
        dw		command_end
;#03
        dw		command_write_port0
;#04
        dw		command_write_port1
;#05
        dw		command_write_port2			





command_write_port0:
		ld		hl,[replayer_current_index]		
		ld		e,[hl]
		inc		hl
		ld		d,[hl]
		inc		hl
		ld		[replayer_current_index],hl
		
;FM1:	
		jp	 	SafeWriteRegister


command_write_port1:
		ld		hl,[replayer_current_index]		
		ld		e,[hl]
		inc		hl
		ld		d,[hl]
		inc		hl
		ld		[replayer_current_index],hl
		
;FM2:	
		jp	 	SafeWriteRegister2


command_write_port2:
		ld		hl,[replayer_current_index]		
		ld		e,[hl]
		inc		hl
		ld		d,[hl]
		inc		hl
		ld		[replayer_current_index],hl
		
;Wave:	
		jp	 	SafeWriteRegisterWave



		


command_wait_frame:
                ld		a,1
                ld		[frame_over],a
                ret


command_end:
command_no_implemented:
                ld		a,1
                ld		[frame_over],a

                ;go for next chunk to play
                jp              play_next_chunk


                ;jp              InitSound.init_sound_vars
                ;jp		$




command_new_block:
                ld		hl,#8000
                ld		[replayer_current_index],hl
                ld		a,[music_current_page]
                inc		a
                ld		[music_current_page],a
                ld		[#77FF],a			
                ret




	; e = register
	; d = value
SafeWriteRegister:
		ld a,e
		cp 20H
		jr c,.MaskControl
	; a = register
	; d = value
.WriteRegister:
		out (#c4),a
		nop     ; wait 56 cycles (5.9 bus cycles)
		ld a,d
		out (#c5),a
		ret
.MaskControl:
		cp 8H
		jr z,.WriteRegister
		ret



	; e = register
	; d = value
SafeWriteRegister2:
		ld a,e
	; a = register
	; d = value
.WriteRegister2:
		out (#c6),a
		nop     ; wait 56 cycles (5.9 bus cycles)
		ld a,d
		out (#c7),a
		ret



	; e = register
	; d = value
SafeWriteRegisterWave:
;java removes this for me
		ld a,e
;;		cp 8H
;;		ret c
	; a = register
	; d = value
.WriteRegisterWave:
		out (#7e),a
		cp (ix)  ; wait 88 cycles (9.3 bus cycles, but 9 works)
		ld a,d
		out (#7f),a
		ret








;TODO: CHAPUZA!!! ... adaptar el codigo viejo al nuevo :-P
;b - port number
;c - data
write_opl4_port:
		push	de
		ld		e,b
		ld		d,c
		call	SafeWriteRegisterWave
		pop		de
		ret
/*

			;port
			ld      a,b
			out     [#7e],a
			call	wait_opl4
			ld      a,c	
			;nop
			;nop			
			;data
			out     [#7f],a
			call	wait_opl4
			ret
*/		   
		   

;b - port number
; returns
; a - value read
read_opl4_port:
                ;port
                ld     a,b
                out    [#7e],a
                nop
                nop
                nop
                ;data
                in     a,[#7f]
                ret
        
        
;set the right page on the megarom before calling this guy
load_16kb_chunk:
                push	af
                ld      hl,#8000
                ld      de,#4000			;16kb
                ld      b,#06                                                     ;read/write OPL4 wave register
loop_data:
                ld      c,[hl]
                
                call    write_opl4_port
                inc     hl
                dec     de
                ld      a,d
                or      e
                jr      nz,loop_data
                pop		af
                ret	

