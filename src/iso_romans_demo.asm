	output "iso_romans_demo.rom"



	;include		"constants.asm"
	;include		"structs.asm"
	include		"macros.asm"
	include     "memory.sym"





	macro debug_line value
		ld		a,value
		out		(#2e),a
	endmacro






	org	#4000
	
	
romheader:
		byte "AB"
		word BEGIN
		word 0,0,0,0,0,0
		
		




;save current rom slot on ROMSLOT
figure_where_rom_is:
;[#f001 will contain the rom ExxxxSSPP		
	call #0138 ;RSLREG
	rrca
	rrca
	and 3
	ld c,a
	ld b,0
	ld hl,0FCC1h
	add hl,bc
	ld a,(hl)
	and 080h
	or c
	ld c,a
	inc hl
	inc hl
	inc hl
	inc hl
	ld a,(hl)
	and 0Ch
	or c
	;ld h,080h
	ld (ROMSLOT),a
	ret		
		


;leaves where RAM is available for memory page0 on #f000
;where rom is already set at #f001
figure_where_ram_is:
        ld      a,#FF
        ld      (THISSLT),a
        ld      (RAMSLOT),a
.loop:
        push    af
        call    SIGSLOT
        pop bc			;restore previous THISSLT on b
        ld  a,(THISSLT)
        cp  b
        jr. z,.noMore
        cp  #ff
        jr. z,.noMore
        call    checkIfRAMAvailable
        or  a
        ld  a,(THISSLT)
        jr. z,.loop
;.found:
        ld  a,(THISSLT)
        ld  (RAMSLOT),a
        ret

.noMore:
        jp  $


/*

         ****************************************
         * SIGSLOT                              *
         * RETURNS IN A THE NEXT SLOT           *
         * INIT THISSLT HAS TO BE #FF.          *
         * IF NO MORE SLOTS, IT RETURNS A=#FF.  *
         * AVOID ROM SLOT. $GEN GENERIC         *
         ****************************************
*/
SIGSLOT  CALL   .GEN                              
         LD     HL,#f001
         CP     (HL)
         RET    NZ
.GEN     LD     A,(THISSLT) 
         CP     #FF
         JR     NZ,.SIGSLT
         LD     A,(EXPTBL)
         AND    %10000000
         LD     (THISSLT),A
         RET
.SIGSLT  LD     A,(THISSLT)
         CP     010001111B
         JR     Z,.NOMASLT
         CP     %00000011
         JR     Z,.NOMASLT
         BIT    7,A
         JR     NZ,.SLTEXP
.SLTSIMP AND    %00000011
         INC    A
         LD     C,A
         LD     B,0
         LD     HL,EXPTBL
         ADD    HL,BC
         LD     A,(HL)
         AND    %10000000
         OR     C
         LD     (THISSLT),A
         RET
.SLTEXP
         LD     C,A
         AND    %00001100
         CP     %00001100
         LD     A,C
         JR     Z,.SLTSIMP
         ADD    A,%00000100
         LD     (THISSLT),A
         RET
.NOMASLT LD     A,#FF
         RET



;BEWARE OF THIS ROUTINE!!! IT MUST BE CONFIGURED!!!!! ****************** !!!!!
;return
;		a - 0 not available, 1 available
checkIfRAMAvailable:
		ld		a,[THISSLT]
        ;********************************* WARNING !!!!!!!!!!! TO BE CONFIGURED!!!! ************************************
		ld		hl,#8000			;search for RAM at page 2
        ;********************************* WARNING !!!!!!!!!!! TO BE CONFIGURED!!!! END ************************************        
		call	 0x24;myEnaslt
        ;********************************* WARNING !!!!!!!!!!! TO BE CONFIGURED!!!! ************************************	
		ld		hl,#8000            ;it's going to try to writen on RAM page 2
        ;********************************* WARNING !!!!!!!!!!! TO BE CONFIGURED!!!! END ************************************
		ld		a,[hl]
		cpl
		ld		[hl],a
		cp		[hl]
		jr		nz,.noRAM
		cpl
		ld		[hl],a		;restore original
		ld		a,1
		ret
.noRAM:
		xor		a
		ret


PSL_STAT        equ     $A8
SSL_REGS:       equ     $FFFF
SLTTBL:         equ     $FCC5



myEnaslt_before_phase:
    phase      MEM_END - (myEnaslt_after_phase - myEnaslt_before_phase)

myEnaslt:
;-------------------------------------
; similar to $0024 ENASLT
; you control EI/DI ... here those are not touched
; Selects a slot in the page specified by an address.
; Input:   A  = slot ID: ExxxSSPP
;               E  = expanded flag
;               SS = secondary slot number (only if expanded)
;               PP = primary slot number
;          HL = H bit 7, bit 6 sets cpu page 0,1,2,3

;enaslt_mio2:
		ld		b,a			;save for later
		ld		a,h
		and		11000000b
[2]		rlca
		ld		h,a
		
		ld		a,b

		bit		7,a
		jr		z,.nosubslot
		;subslot
		ld		a,b
		ld		c,a				;save on c too
		and		00000011b
		ld		b,a
		ld		a,c
		and		00001100b
		ld		c,a				;b primary, c secondary

		ld		a,h			;page number?
		or		a
		jr		z,.is0
		dec		a
		jr		z,.is1
		dec		a
		jr		z,.is2
		;is3
		ld		a,[#ffff]
		cpl
		and		00111111b
[4]		rlc		c
		jp		.common_sublsot
			
.is2:
		ld		a,[#ffff]
		cpl
		and		11001111b
[2]		rlc		c
		jp		.common_sublsot
		
.is1:
		ld		a,[#ffff]
		cpl
		and		11110011b
		jp		.common_sublsot

.is0:
		ld		a,[#ffff]
		cpl
		and		11111100b
[2]		rrc		c


.common_sublsot:
		or		c
		ld		[#ffff],a
		jp		.coming_from_subslot

		

.nosubslot:		
		ld		a,b
		and		00000011b
		ld		b,a
.coming_from_subslot:
		ld		a,h			;page number?
		or		a
		jr		z,.nosubslotis0
		dec		a
		jr		z,.nosubslotis1
		dec		a
		jr		z,.nosubslotis2
		;nosubslotis3
[2]		rrc		b
		in		a,[#a8]
		and		00111111b
		jp		.end
.nosubslotis2:		
[4]		rlc		b
		in		a,[#a8]
		and		11001111b
		jp		.end
		
.nosubslotis1:		
[2]		rlc		b
		in		a,[#a8]
		and		11110011b
		jp		.end		
.nosubslotis0:		
;[4]		rrc		b
		in		a,[#a8]
		and		11111100b;11001111b	
.end:	
		or		b
		out		[#a8],a

		ret

    dephase
myEnaslt_after_phase:














;######  #######  #####  ### #     # 
;#     # #       #     #  #  ##    # 
;#     # #       #        #  # #   # 
;######  #####   #  ####  #  #  #  # 
;#     # #       #     #  #  #   # # 
;#     # #       #     #  #  #    ## 
;######  #######  #####  ### #     # 
	
BEGIN:
		di
		im 		1
		ld 		sp,0xF380


        ld      a,#c9
        ld      (#fd9f),a			;Sony HB-G900P BIOS is ...simply shit 

;clean memory

        xor     a
        ld      (#6000),a
        inc     a
        ld      (#77FF),a			;openMSX to autodetect ASCII16 needs to see many accesses to #6000 and #77FF

        xor     a
        ld      (CLIKSW),a          ;keyboard click sound off

		;screen 0
        xor     a
        call    #5f

		;cls
        xor     a
        ld      bc,40*24
        ld      hl,0
        call    #56


        ld	a,6
        call	SNSMAT		;is F1 pressed?
        bit	5,a
        jr.	z,no_r800

;;;;;;;;;;;;Turbo R
CHGCPU	equ	0180h
 
ENATURBO:
        ld	A,(CHGCPU)
        cp	0C3h
        ld	a,82h              ; can be ld a,81h for R800 ROM if you wish
        call	z,CHGCPU
		;
;;;;;;;;;;;;End TurboR

no_r800:
       ;BIOS is not needed from here!!!!!
        ; bye bye BIOS!!!
        ; all RAM is ours ... but don't touch #FFFF

        di

        call    figure_where_rom_is             ;populates ROMSLOT
        call    figure_where_ram_is             ;populates RAMSLOT

        ;ROM 32KB
        ld      hl,#8000
        ld      a,(ROMSLOT)
        call    0x24;myEnaslt           ;we still have BIOS

        ;NEW STACK POINTER
        ld      sp,STACK_POINTER

		CALL    G9kDetect
		call    nz,v9990_no_detetected
		call	v9990_detetected

		CALL    G9kReset


        di
		call	start_v9990_ints_stop_vdp_ints
		in		a,[#99]					;clean classic msx vdp int

        call    G9kDisplayDisable
        call    init_mem   


        ;sets myEnaslt routine at the end of top MEM
        ld      hl,myEnaslt_before_phase
        ld      de,myEnaslt
        ld      bc,myEnaslt_after_phase - myEnaslt_before_phase
        ldir

        ;set pag0 to RAM
        ld      hl,#0000
        ld      a,(RAMSLOT)
        call    myEnaslt

        ;set default cpu page0 contents
        ld      hl,#8000
        ld      de,#0000
        ld      bc,#4000
        ldir


        ld      a,2
        ld      (#77FF),a			;openMSX to autodetect ASCII16 needs to see many accesses to #6000 and #77FF

        ;;;;call	init_copies_queues

		call	setIM2tableAndHook

        ei




MainLoop:
        jr      MainLoop






















/*

//Cartesian to isometric:
isoX = cartX - cartY;
isoY = (cartX + cartY) / 2;

//Isometric to Cartesian:
cartX = (2 * isoY + isoX) / 2;
cartY = (2 * isoY - isoX) / 2;


*/





;;;;;;;;;;;;;;;;;;;;;;;;;
;;;; GENERAL CODE


/*
vblank_waiting_loop:
		ld		a,[wait_for_vdp_int]
		or		a
		jr		nz,vblank_waiting_loop

		ld		a,1
		ld		[wait_for_vdp_int],a
		ret

*/


isr:

		push	hl
        push	de
        push	bc
        push	af
        exx
        ex		af,af'
        push	hl
        push	de
        push	bc
        push	af
        push	iy
        push	ix

		

		in		a,[#66]
		and		7
		out		[#66],a
		
		

		push	af
		bit		1,a
		call	nz,horizontal_retrace
		pop		af


		;push	af
		bit		0,a
		call	nz,vertical_retrace
		;pop		af

		;bit		2,a
		;call	nz,command_completion

        pop ix
        pop iy
        pop af
        pop bc
        pop de
        pop	hl
        ex	af,af'
        exx
        pop af
        pop bc
        pop de
        pop	hl        

        ei
        ret


isr_light:
		push	af
		push	hl
		push	de
		push	bc

		in		a,[#66]
		and		7
		out		[#66],a

		call	UpdateSound

		pop		bc
		pop		de
		pop		hl
		pop		af
		ret





vertical_retrace:

		;call	Engine_LogicPanel_vertical_retrace
		call  	UpdateVRAMVDPStuff

		G9kWriteReg	G9K_INT_V_LINE_LO,#79+22;#79;#02;		;121
		G9kWriteReg	G9K_INT_V_LINE_HI,0
		ld		a,#79
		ld		(int_line_number),a
		xor		a
		ld		(no_commands),a
		;G9kWriteReg	G9K_INT_ENABLE,00000111b			;allow all ints

		;;;;debug_line	10

        call	    UpdateSound



        ld	    hl,InterruptTicks
        inc	    (hl)

		ld		hl,NumberOfFramesPerLoop
		inc		(hl)

        ld      hl, GameTickFlag        ; Si el bit0 esta a 1 no se ejecuta la  l�gica del juego
		bit		0,(hl)
        jr      nz, .skip              ; No ha terminado la iteraci�n anterior y se ha producido otra interrupci�n

			ld		a,(NumberOfFramesPerLoop)
			cp		VBLANKS_PER_LOOP
			jr		c,.skip

		xor		a
		ld		(NumberOfFramesPerLoop),a

        inc     (hl)
        ei

        ;call   	UpdateVRAMVDPStuff
        call    GameStatusLogic

		xor		a
        ld      (GameTickFlag), a       ; Ha terminado de ejecutarse la l�gica del juego

.skip:
		ret


		ld		a,(still_playing_frame)
		or		a
		ret		nz
        jp	    UpdateSound
;.skip
;		ret


scroll_half_screen:
		db		#00,#00,#00,#c0





horizontal_retrace:
		ld		hl,int_line_number
		ld		a,(hl)
		cp		#79
		jr		z,._79
		;cp		#7A
		;jr		z,._80
/*
;._7B -> 210		
		ld		a,1
		ld		(no_commands),a	
		;vblank will restore 
		; - line int
		; - scroll 
		ret
*/

._80:
		;inc		(hl)			;set 81
.loop:
		;in		a,(#65)
		;bit		5,a
		;jr		z,.loop


		;set panel
		ld	hl,scroll_half_screen
		LD	A,G9K_SCROLL_LOW_Y
		ld	c,G9K_REG_DATA
		OUT	(G9K_REG_SELECT),A
[4]		outi
		
		xor		a
		ld		(no_commands),a
		;G9kWriteReg	G9K_INT_V_LINE_LO,200;210		
		;G9kWriteReg	G9K_INT_V_LINE_HI,0

;			ld		hl,#0000
;			ld		b,#00
;			call    set_border_color_to_any_color


		ret

._79	
		ld		a,1
		ld		(no_commands),a	
		G9kWriteReg	G9K_INT_V_LINE_LO,#80+22		
		G9kWriteReg	G9K_INT_V_LINE_HI,0
		inc		(hl)								;set 80

;			ld		hl,#0000
;			ld		b,#1f
;			call    set_border_color_to_any_color

		ret






UpdateVRAMVDPStuff:
;TODO: 	optimize ... unroll macros
;		precalculate X bit to don't do it here
;Y		
		ld		a,[scrollViewPortY]
		ld		b,a
		G9kWriteReg G9K_SCROLL_HIGH_Y,0
		G9kWriteReg G9K_SCROLL_LOW_Y,b


		ld		hl,[scrollViewPortX]
				
		ld		a,[current_page_writting]
		cpl		;check if Z flag is updated! I don't think so
		or		a
		jr		z,.resbit6
;setbit6
		set		6,h
		jr		1f		
;h=0V0  00000    l=000
.resbit6:
		res		6,h
1:
		G9kWriteReg G9K_SCROLL_HIGH_X,h
		G9kWriteReg G9K_SCROLL_LOW_X,l	

		ret









setIM2tableAndHook:

; disable interrupts while we're install ours
	di
; from #f000 to #f100 we set #f0 (so jumping address to #f0f0
	
	ld hl,#f000
	ld a,h			;a=#f0
	ld (hl),a
	ld de,#f001	
	ld bc,256				;OJO... la tabla son 257 bytes!!! Tocatelaspelotas!!!
	ldir	
	
	
	ld		a,#c3
	ld		[#f0f0],a
	ld		hl,isr
	ld		[#f0f1],hl
	
; set $99 into I
	ld a,$f0
	ld I,a
; set interrupt mode 2
	im 2
	
	;ei
	ret







;### #     #  #####  #       #     # ######  #######  #####  
; #  ##    # #     # #       #     # #     # #       #     # 
; #  # #   # #       #       #     # #     # #       #       
; #  #  #  # #       #       #     # #     # #####    #####  
; #  #   # # #       #       #     # #     # #             # 
; #  #    ## #     # #       #     # #     # #       #     # 
;### #     #  #####  #######  #####  ######  #######  #####  

	include		"Engine_Main.asm"
	include		"Engine_LogicGame.asm"
	include		"v9990_routines.asm"
	include		"enemy.asm"
	include		"enemyLogicIncludes.asm"
	;include		"copy_queue.asm"
	include		"sound.asm"
	include		"multithread_script.asm"
	include  	"triggers_logic.asm"
	include		"text.asm"
floorIso2VRAMMap:
	incbin		"../resources/floorIsoObject2VRAMMap.dat"
palette_file:
	incbin		"../resources/palette.pal"


	ds	#8000-$
;;;PAGE0 END



;;PAGE1
		org	#8000
		ds	#c000-$
;;PAGE1 END


;;;PAGE2
		org	#8000
		incbin	"../resources/Input_ISOTILES_256X256_VRAM_0.raw"	;isometric tiles on VRAM
		ds	#c000-$
;;;PAGE2 END
;;;PAGE3
		org	#8000
		incbin	"../resources/Input_SPRITES_256X128_0.raw"			;sprites on VRAM
		ds	#c000-$
;;;PAGE3 END
;;;PAGE4
		org	#8000
		incbin	"../resources/panel/panel_256x60_0.raw"
panel0_end:		
		ds	#c000-$
;;;PAGE4 END
;;;PAGE5
		org	#8000
memory_initial_values:
		incbin		"memory.out"
memory_initial_values_end:
		ds	#c000-$
;;;PAGE5 END




;;;PAGE6
	org	#8000
rom_isoTileArrayOfLists:		;8KB
	incbin		"../resources/demo_romans_map_extended_Ground_isometric_cube.dat"
rom_isoTileArrayOfLists_end:
rom_first_floor_2Dmap:			;256Bytes
	incbin		"../resources/demo_romans_map_extended_Ground.bin"		
rom_first_floor_2Dmap_end:
rom_floor_2Dmap:				;256Bytes
	incbin		"../resources/demo_romans_map_extended_Floor.bin"			;just floor representation
rom_floor_2Dmap_end:
	ds	#c000-$
;;;PAGE6 END






;;;PAGE7
	org	#8000
	include "text/test_text.txt.asm"

; ============================================================================================================================
; PENTEXT: Descomprime el texto indicado en HL
; ============================================================================================================================

PENTEXT:                exx                             ;Mantener HL en el set alternativo
                        ld      de, STRING_BUFFER-1     ;Buffer para escribir, empieza con -1 para contrarestar el primer incremento
                        ld      b, 128                  ;Bitstream: solo el bit marcador. De B pasará a A
PT_loop:                ld      hl, COMPRESS_TABLE      ;HL apunta a la tabla principal
                        inc     de                      ;Apuntar a la siguiente posición
PT_next5bits:           ld      a, b                    ;El bitstream en A
                        ld      bc, 8                   ;El bit marcador empieza estando en el bit 3 del registro C. Tras 5 rotaciones,
                                                        ;  saldrá y activará el flag carry. B lo ponemos a 0 para sumar posteriormente a HL
PT_getnewbit:           add     a, a                    ;Extraer un bit a la izquierda
                        jr      nz, PT_nogetnewbyte     ;Si sigue habiendo bits en el bitstream, no hace falta leer nada de la memoria
                        exx                             ;Restaurar HL para que apunte a los datos comprimidos que estamos leyendo
                        ld      a, (hl)                 ;Leer siguiente byte en el bitstream
                        inc     hl                      ;Apuntar al siguiente
                        exx                             ;HL vuelve al registro alternativo
                        adc     a, a                    ;Extraer un bit a la izquierda, y al mismo tiempo meter el bit marcador en el bit 0
PT_nogetnewbyte:        rl      c                       ;Introducir el bit extraido (y mover el bit marcador) hacia la izquierda. Cuando
                                                        ;  salga el bit marcador, activará el carry.
                        jr      nc, PT_getnewbit        ;Si no hay carry, sigue leyendo bits

                        add     hl, bc                  ;Añadir a HL el valor de 5 bits leido. Ahora HL apunta al siguiente caracter
                        ld      b, a                    ;Guardar bitstream actual en el registro B
                        ld      a, (hl)                 ;Leer byte en A
                        ld      (de),a                  ;Escribirlo. Si es un número negativo, ya lo sobreescribiremos
                                                        ;   en la siguiente pasada con el valor correcto
                        and     a                       ;Comprobar valor
                        ret     z                       ;Si era 0, salir de la rutina
                        jp      p, PT_loop              ;Si es positivo, repetir para el siguiente valor
                       
                        rra                             ;Comprobar bit 0 (rotando a la derecha, el valor sale en carry)
                        ld      hl, COMPRESS_TABLE+32   ;En principio la segunda
                        jr      c, PT_next5bits         ;Si salió el bit 1, es que teníamos $FF -> ir a leer el valor de la segunda tabla
                        ld      hl, COMPRESS_TABLE+64   ;Si salió el 0, pues usamos la tercera
                        jr      PT_next5bits            ;Ir a leer el valor de la tercera tabla

; ============================================================================================================================

; Y si el byte bajo de la COMPRESS_TABLE no está posicionado entre 192 y 223, se puede ahorrar otro byte en la penúltima línea,
;     haciendo ld l, (COMPRESS_TABLE+64)%256... De hecho, se podría ahorrar otro más si dicho byte bajo está entre 0 y 160, ya
;     que el valor de H no variaría.

	ds	#c000-$
;;;PAGE7 END

;;;PAGE8
		org	#8000
font:
		incbin		"../resources/fonts/charset_reverse_0.raw"
font_end:
		ds	#c000-$
;;;PAGE8 END

;;;PAGE9
		org	#8000

;a - ACTOR_ID  , [hl] - x, [hl+1] - y, [hl+2] , parameter - [hl+3] - actors_script_list index
CM01_SPAWN_ACTOR_FARCALL:		
		ld		c,a;ENEMY_1_ID
		ld		d,[hl]
		inc		hl			;hl+1
		ld		e,[hl]
		inc		hl			;hl+2
		ld		b,[hl]
		push	hl
		ex		de,hl
		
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
		;TODO: beware of this... it could become really usefull!!!
		;set this actor as ScriptControlled
		;ld		hl,ACTOR.ControlFlags
		;add		hl,de
		;set		4,[hl]
		ret



CM02_SET_ACTOR_SPEED_FARCALL:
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




CM03_ASSIGN_EXISTING_ACTOR_TO_SLOT_FARCALL:
; a 	- index actors list index
; [hl] 	- index actors_script_list slot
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



CM04_SET_ACTOR_VALUE_FARCALL:
		push	hl
		ld		hl,actors_script_list
		call	ADD_HL_2A
		ex		de,hl
		pop		hl
		ld		a,[hl]
		inc		hl
		ld		b,[hl]
		ex		de,hl		
		ld		e,[hl]
		inc		hl
		ld		d,[hl]
		ex		de,hl		
		;hl - base address str actor
		ADD_HL_A			;apply field offset
		ld		[hl],b		;set value
		ret




		ds	#c000-$
;;;PAGE9 END




;;;PAGE10
		org	#8000
			incbin		"sound/basename_0"
		ds	#c000-$
;;;PAGE10 END
;;;PAGE11
		org	#8000
			incbin		"sound/basename_1"
		ds	#c000-$
;;;PAGE11 END
;;;PAGE12
		org	#8000
			incbin		"sound/basename_2"
		ds	#c000-$
;;;PAGE12 END



;;;PAGE13
		org	#8000
		ds	#c000-$
;;;PAGE13 END
;;;PAGE14
		org	#8000
		ds	#c000-$
;;;PAGE14 END
;;;PAGE15
		org	#8000
		ds	#c000-$
;;;PAGE15 END





;;;PAGE16
	org	#8000
rom_isoTileArrayOfLists_2:		;8KB
	incbin		"../resources/demo_romans_map_extended_2_Ground_isometric_cube.dat"
rom_isoTileArrayOfLists_end_2:
rom_first_floor_2Dmap_2:			;256Bytes
	incbin		"../resources/demo_romans_map_extended_2_Ground.bin"		
rom_first_floor_2Dmap_end_2:
rom_floor_2Dmap_2:				;256Bytes
	incbin		"../resources/demo_romans_map_extended_2_Floor.bin"			;just floor representation
rom_floor_2Dmap_end_2:
	ds	#c000-$
;;;PAGE16 END





;;;PAGE17
	org	#8000
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;	
rooms_list:
	dw	room0
	dw	room1


room0:
	db	6									;zbuffer, 2d floor and ground level page number
	db	SCRIPT_INDEX_7_ROOM_0				;on enter room script id (#ff no script)
	db	(.actors_end - .actors_begin)/ROOM_ACTOR_STRUCT_SIZE
	db	.actors_end-room0					;number of bytes
	dw	TRIGGER_LIST_ROOM_0
.actors_begin	
	db	ENEMY_1_ID, 4*16 -8, 14*16 -8, 0;		;id, x, y , ACTOR.Parameter
	;db	ENEMY_1_ID, 6*16 -8, 12*16 -8
	db	ROMAN_QUEUER_ID, 6*16, 4*16, ROMAN_QUEUER_STATUS_EXIT_FROM_TABLE
	db	ROMAN_QUEUER_ID, 12*16-8, 12*16, ROMAN_QUEUER_STATUS_WAIT_QUEUE_0
	;5,4
.actors_end


room1:
	db	16
	db	#ff
	db	(.actors_end - .actors_begin)/ROOM_ACTOR_STRUCT_SIZE
	db	.actors_end-room1					;
	dw	TRIGGER_LIST_ROOM_1
.actors_begin	
	db	ENEMY_1_ID, 6*16 -8, 12*16 -8, 0		;extra parameters?
.actors_end

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Trigger lists

   ;1 byte: script number index at SCRIPT_TABLE to be triggered if condition is fullfilled
    ;    #FF means trigger not in use
    ;2 bytes: ptr trigger handler
    ;4 byte: parameters
TRIGGER_LIST_ROOM_0:
    ;db  #00
    ;dw  TRIGGER_ON_CONTROLLER_PRESSED
    ;db  01000000b,0,0,0       ;'P'

    db  SCRIPT_INDEX_3_CHANGE_ROOM
    ;dw  TRIGGER_ON_ACTOR_2D_COORDS
	dw	TRIGGER_ON_PLAYER_2D_COORDS_RECTANGLE
    ;dw  player
    db	 10*16,0*16+1, 3*16,8
	;db  11*16 +8, 0*16 +1;+8     
	

	ds	TRIGGER_LIST_ROOM_0+(MAX_TRIGGERS_PER_ROOM*TRIGGER_RECORD_SIZE)-$,#FF


TRIGGER_LIST_ROOM_1:
    db  SCRIPT_INDEX_3_CHANGE_ROOM
    ;dw  TRIGGER_ON_ACTOR_2D_COORDS
	dw	TRIGGER_ON_PLAYER_2D_COORDS_RECTANGLE
    ;dw  player
	db	 11*16,15*16+4, 3*16,8
    ;db  12*16 +8, 16*16 -1
	ds	TRIGGER_LIST_ROOM_1+(MAX_TRIGGERS_PER_ROOM*TRIGGER_RECORD_SIZE)-$,#FF










	ds	#c000-$
;;;PAGE17 END