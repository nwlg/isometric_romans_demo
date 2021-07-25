	output "iso_bitmap_v9990_engine_MII.rom"



	;include		"constants.asm"
	;include		"structs.asm"
	include		"macros.asm"
	include     "memory.sym"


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
        call    clean_mem   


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

        

		call	setIM2tableAndHook

        ei




MainLoop:
        jr      MainLoop








draw_player:
		ld		hl,[isoX_player]
		ld		[isoX],hl
		ld		hl,[isoY_player]
		ld		[isoY],hl		

		;pintar sprite player
		;isoX & isoY up to date
		ld		ix,player
		call	draw_object
		
		ld		ix,player
		jp		update_isometric_tiles_used_by_object


draw_enemy:
		ld		hl,[isoX_enemy1]
		ld		[isoX],hl
		ld		hl,[isoY_enemy1]
		ld		[isoY],hl

		;pintar sprite enemy1
		;isoX & isoY up to date
		ld		ix,enemy1
		call	draw_object
		
		ld		ix,enemy1
		jp		update_isometric_tiles_used_by_object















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




vertical_retrace:

/*
		xor		a
		ld		[wait_for_vdp_int],a		
*/


        ld	    hl,InterruptTicks
        inc	    (hl)

        ld      hl, GameTickFlag        ; Si el bit0 esta a 1 no se ejecuta la  l�gica del juego
        bit     0, (hl)
        jr      nz, .skip              ; No ha terminado la iteraci�n anterior y se ha producido otra interrupci�n
        inc     (hl)
        ei

        call   UpdateVRAMVDPStuff
        ;call	change_copies_queue
        call    GameStatusLogic

        xor     a
        ld      (GameTickFlag), a       ; Ha terminado de ejecutarse la l�gica del juego

.skip:
        jp	    UpdateSound




UpdateVRAMVDPStuff:
		ld		a,[current_page_writting]
		and		#01
		ld		b,a
		G9kWriteReg G9K_SCROLL_HIGH_Y,b
		ld		a,[scrollViewPortY]
		ld		b,a
		G9kWriteReg G9K_SCROLL_LOW_Y,b	
		ld		hl,[scrollViewPortX]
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







;a 	- scene number
;ix	- character str
;	ret
;		hl - ptr
; 	alters
;		hl,de
getPTRcharacterScene:
		sla		a			;x2   ; 2 byte per entry

		ld		l,[ix+CHARACTER_STR.character_scene_str_ptr+0]
		ld		h,[ix+CHARACTER_STR.character_scene_str_ptr+1]
		ld		d,0
		ld		e,a
		add		hl,de
		ld		e,[hl]
		inc		hl
		ld		d,[hl]
		ex		de,hl
		ret













;character_center_2d_px_X & character_center_2d_px_Y must be ready
; ix - ptr character
;ret 
;		a!=1 true, a==0 false
character_can_move_up:
		ld		a,[ix+CHARACTER_STR.character_center_2d_px_Y]
		sub		(CHARACTER_2D_WIDTH_HEIGHT/2)+CHARACTER_SPEED
		jp		c,move_false
		ld		l,a
		ld		a,[ix+CHARACTER_STR.character_center_2d_px_X]
		sub		CHARACTER_2D_WIDTH_HEIGHT/2
		ld		h,a
		;hl ready
		call	get2DtileIdAtXpxYpx
		;hl is not modified
		inc		a
		jp		nz,move_false
		
		ld		a,[ix+CHARACTER_STR.character_center_2d_px_X]
		;hl ready
		add		CHARACTER_2D_WIDTH_HEIGHT/2
		ld		h,a

		call	get2DtileIdAtXpxYpx
		;hl is not modified
		inc		a
		jp		nz,move_false
move_true:
		ld		a,1
		ret
move_false:
		xor		a
		ret




character_can_move_down:
		ld		a,[ix+CHARACTER_STR.character_center_2d_px_Y]
		add		(CHARACTER_2D_WIDTH_HEIGHT/2)+CHARACTER_SPEED
		jp		c,move_false
		ld		l,a
		ld		a,[ix+CHARACTER_STR.character_center_2d_px_X]
		sub		CHARACTER_2D_WIDTH_HEIGHT/2
		ld		h,a
		
		call	get2DtileIdAtXpxYpx
		;hl is not modified
		inc		a
		jp		nz,move_false
		
		ld		a,[ix+CHARACTER_STR.character_center_2d_px_X]
		add		CHARACTER_2D_WIDTH_HEIGHT/2
		ld		h,a

		call	get2DtileIdAtXpxYpx
		;hl is not modified
		inc		a
		jp		nz,move_false
		jp		move_true





character_can_move_right:
		ld		a,[ix+CHARACTER_STR.character_center_2d_px_X]
		add		(CHARACTER_2D_WIDTH_HEIGHT/2)+CHARACTER_SPEED
		jp		c,move_false
		ld		h,a
		ld		a,[ix+CHARACTER_STR.character_center_2d_px_Y]
		sub		CHARACTER_2D_WIDTH_HEIGHT/2
		ld		l,a
		
		call	get2DtileIdAtXpxYpx
		;hl is not modified
		inc		a
		jp		nz,move_false
		
		ld		a,[ix+CHARACTER_STR.character_center_2d_px_Y]
		add		CHARACTER_2D_WIDTH_HEIGHT/2
		ld		l,a

		call	get2DtileIdAtXpxYpx
		;hl is not modified
		inc		a
		jp		nz,move_false
		jp		move_true




character_can_move_left:
		ld		a,[ix+CHARACTER_STR.character_center_2d_px_X]
		sub		(CHARACTER_2D_WIDTH_HEIGHT/2)+CHARACTER_SPEED
		jp		c,move_false
		ld		h,a
		ld		a,[ix+CHARACTER_STR.character_center_2d_px_Y]
		sub		CHARACTER_2D_WIDTH_HEIGHT/2
		ld		l,a
		
		call	get2DtileIdAtXpxYpx
		;hl is not modified
		inc		a
		jp		nz,move_false
		
		ld		a,[ix+CHARACTER_STR.character_center_2d_px_Y]
		add		CHARACTER_2D_WIDTH_HEIGHT/2
		ld		l,a

		call	get2DtileIdAtXpxYpx
		;hl is not modified
		inc		a
		jp		nz,move_false
		jp		move_true




;h - x px     l - y px
; ret
;		a = tile Id
; PRESERVES HL !!!!
get2DtileIdAtXpxYpx:
		push	hl
[4]		srl		h		
		;l*MAP2D_TILES_WIDTH + h
[4]		srl		l		
[4]		sla		l					;TODO ... fijo que hay truco aqui

		ld		b,0
		ld		c,h
		ld		h,0
		;ld		l,l
		add		hl,bc				;l*MAP2D_TILES_WIDTH + h
		ld		bc,first_floor_2Dmap
		add		hl,bc		
		ld		a,[hl]	

		pop		hl
		ret







flip_page:
		ld		a,[current_page_writting]
		cpl	
		ld		[current_page_writting],a
		ret

;isoX & isoY must be up to date
;ix - character ptr
;	modif
;		ix,hl,de
addObjectQueueIsoCoord:

		ld		a,[ix+CHARACTER_STR.character_scene_queue]			;move current to last
		ld		[ix+CHARACTER_STR.character_scene_queue+1],a

		ld		a,[ix+CHARACTER_STR.character_scene_number]			;set new current
		ld		[ix+CHARACTER_STR.character_scene_queue],a


		push	ix
		ld		de,CHARACTER_STR.character_prev_Isopx_X_queue
		add		ix,de
		ld		l,[ix+0]
		ld		h,[ix+1]
		ld		[ix+2],l
		ld		[ix+3],h	;shift
		
		ld		hl,[isoX]
		ld		[ix+0],l
		ld		[ix+1],h
				

		pop		ix		
		ld		de,CHARACTER_STR.character_prev_Isopx_Y_queue
		add		ix,de
		ld		l,[ix+0]
		ld		h,[ix+1]
		ld		[ix+2],l
		ld		[ix+3],h	;shift
		
		ld		hl,[isoY]
		ld		[ix+0],l
		ld		[ix+1],h
		ret





update_enemy1_variables:
		//This is just a quick test... of course this is absolutely crap ... use a jump table or so
		ld		ix,enemy1
		ld		a,[enemy_direction]
		or		a
		jr.		z,.right
		dec		a
		jr.		z,.down
		dec		a
		jr.		z,.left
		jr.		.up
.end:		
		ret
.up:
		call	character_can_move_up
		or		a
		jp		z,.change_dir	
		call	might_change_scene	
		ld		a,[ix + CHARACTER_STR.character_center_2d_px_Y]
[CHARACTER_SPEED]		dec		a
		ld		[ix + CHARACTER_STR.character_center_2d_px_Y],a		
		jp		.end
		
.down:
		call	character_can_move_down
		or		a
		jp		z,.change_dir
		call	might_change_scene
		ld		a,[ix + CHARACTER_STR.character_center_2d_px_Y]
[CHARACTER_SPEED]		inc		a
		ld		[ix + CHARACTER_STR.character_center_2d_px_Y],a
		jp		.end
		
.left:
		call	character_can_move_left
		or		a
		jp		z,.change_dir
		call	might_change_scene
		ld		a,[ix + CHARACTER_STR.character_center_2d_px_X]
[CHARACTER_SPEED]		dec		a
		ld		[ix + CHARACTER_STR.character_center_2d_px_X],a
		jp		.end
		
.right:
		call	character_can_move_right
		or		a
		jp		z,.change_dir
		call	might_change_scene
		ld		a,[ix + CHARACTER_STR.character_center_2d_px_X]
[CHARACTER_SPEED]		inc		a
		ld		[ix + CHARACTER_STR.character_center_2d_px_X],a
		jp		.end

.change_dir:
		;owesome algorithm X-)
		ld		a,r
		ld		b,a
		ld		a,[enemy_direction]
		add		b
		inc		a
		and		#03
		ld		[enemy_direction],a
		jp		.end		;or ret


		









update_player_variables:
		ld		ix,player
		call	update_controllers_status
		;	a - 0P2TRLDU
		bit		0,a
		jp		nz,.up
		bit		1,a
		jp		nz,.down
		bit		2,a
		jp		nz,.left
		bit		3,a
		jp		nz,.right
.end:		
		ret
.up:
		call	character_can_move_up
		or		a
		jp		z,.end	
		call	might_change_scene	
		ld		a,[player + CHARACTER_STR.character_center_2d_px_Y]
[CHARACTER_SPEED]		dec		a
		ld		[player + CHARACTER_STR.character_center_2d_px_Y],a		
		jp		.end
		
.down:
		call	character_can_move_down
		or		a
		jp		z,.end
		call	might_change_scene
		ld		a,[player + CHARACTER_STR.character_center_2d_px_Y]
[CHARACTER_SPEED]		inc		a
		ld		[player + CHARACTER_STR.character_center_2d_px_Y],a
		jp		.end
		
.left:
		call	character_can_move_left
		or		a
		jp		z,.end
		call	might_change_scene
		ld		a,[player + CHARACTER_STR.character_center_2d_px_X]
[CHARACTER_SPEED]		dec		a
		ld		[player + CHARACTER_STR.character_center_2d_px_X],a
		jp		.end
		
.right:
		call	character_can_move_right
		or		a
		jp		z,.end
		call	might_change_scene
		ld		a,[player + CHARACTER_STR.character_center_2d_px_X]
[CHARACTER_SPEED]		inc		a
		ld		[player + CHARACTER_STR.character_center_2d_px_X],a
		jp		.end




;;;;;;;;;;;;TODO: esto es una kk ... se puede mejorar mucho

; ix - character structure ptr
might_change_scene:
		ld		a,[ix + CHARACTER_STR.character_scene_change_delay]
		dec		a
		jr.		nz,1f
		
		ld		a,[ix + CHARACTER_STR.character_scene_number]
		inc		a
		ld		[ix + CHARACTER_STR.character_scene_number],a
;a 	- scene number
;ix	- character str
;	ret
;		hl - ptr
; 	alters
;		hl,de
		call	getPTRcharacterScene
		ld		a,h
		or		l
		jr.		nz,2f
		xor		a
		ld		[ix + CHARACTER_STR.character_scene_number],a
2:			
		ld		a,SCENE_CHANGE_MAX_DELAY
1:
		ld		[ix + CHARACTER_STR.character_scene_change_delay],a
		ret









;isoX & isoY must be up to date	
;ix - character str ptr
update_player_scroll:
;[pxCartX] - character_center_2d_px_X
;[pxCartY] - character_center_2d_px_Y
; ret
;	[isoX][isoY] px
		ld		a,[player+CHARACTER_STR.character_center_2d_px_X]
		ld		[pxCartX],a
		ld		a,[player+CHARACTER_STR.character_center_2d_px_Y]
		ld		[pxCartY],a
		;ld		ix,player
		call	getObjectIsoFrom2dPxNoSceneCorrection
		
		;;;;;;setup hard scroll		
		ld		hl,[isoX]
		
		;ld		[ix+0],l
		;ld		[ix+1],h
		
		; [isoX] in [0,128] -> 0
		; if l is <= 128 then [isoX] is <= 128   (
		;ld		a,h
		ld		bc,128
		xor		a
		sbc		hl,bc				; hl - bc -> hl > bc == nc   hl < bc == c   
		jp		nc,.comparison_greater_than_128
		; < 128		
		ld		hl,00
		jp		.apply_to_hardware_scroll
		
		
.comparison_greater_than_128:
		add		hl,bc				; hl original value
		ld		bc,256+128
		sbc		hl,bc				; hl - bc -> hl > bc == nc  hl < bc == c
		jp		nc,.comparison_greater_than_384
		;  128  < x < 384
		add		hl,bc
		ld		bc,128
		xor		a
		sbc		hl,bc			; TODO : pensar como optimizar
		jp		.apply_to_hardware_scroll
		
		
.comparison_greater_than_384:		
		; > 384
		ld		hl,256

		
.apply_to_hardware_scroll:
		ld		a,l
	[3]	srl		a	
		ld		b,a
		ld		a,h
		and		00000001b
	[3]	rrca
		or		b
		ld		h,a
		
		ld		a,l
		and		00000111b
		ld		l,a

		ld		[scrollViewPortX],hl



		;;;;;;;;;;;;;;;;;;; Y
			
		ld		hl,[isoY]
		ld		a,l	
		cp		105						;it doesn't matter if isoY is in the second buffer page !!!
		jp		nc,.greater_than_105
		; X < 105
		xor		a
		jp		.assign_scrollViewPortY
		
.greater_than_105:		
		cp		149
		jp		nc,.greater_than_149
		; 105 < x < 149
		sub		105
		jp		.assign_scrollViewPortY
		
.greater_than_149:		
		; x > 149
		ld		a,44
		
.assign_scrollViewPortY:		
		ld		[scrollViewPortY],a
		
/*
0-105 -> 0
106  -> 1
107   -> 2
....
149   -> 44
150   -> 44
...
*/		
				
		ret
		


;[isoX][isoY]
;ix - character str 
draw_object:
		ld		iy,copy_generic_struct
		;destX
		ld		hl,[isoX]		
		ld		[iy+4],l
		ld		[iy+5],h
		;destY
		ld		hl,[isoY]		
		ld		[iy+6],l
		ld		[iy+7],h


		ld		a,[ix+CHARACTER_STR.character_scene_number]
;a 	- scene number
;ix	- character str
;	ret
;		hl - ptr
; 	alters
;		hl,de
		call	getPTRcharacterScene
		push	hl					
		pop		ix					;pointing at sprite scene str

		;srcX
		ld		l,[ix+0]
		ld		h,[ix+1]
		ld		[iy+0],l
		ld		[iy+1],h
		;srcY
		ld		l,[ix+2]
		ld		h,[ix+3]		
		ld		[iy+2],l
		ld		[iy+3],h		
		;height
		ld		l,[ix+6]
		ld		h,[ix+7]
		ld		[iy+10],l
		ld		[iy+11],h
		;width
		ld		l,[ix+4]
		ld		h,[ix+5]
		ld		[iy+8],l
		ld		[iy+9],h

		ld		hl,copy_generic_struct
		jp		G9kCopyXYToXY
		





;[isoX][isoY]
;b - 0 - first page, !=0 second page
;ix - character str  ... ix.character_scene_prev will be used
restore_object_background:
		ld		iy,copy_generic_struct
		;destX
		ld		hl,[isoX]		
		ld		[iy+4],l
		ld		[iy+5],h
		;destY
		ld		hl,[isoY]		
		ld		[iy+6],l
		ld		[iy+7],h
		;srcY
		ld		hl,ISO_BACKGROUND_SAVE_SCRATCH_AREA
		ld		[iy+2],l
		ld		[iy+3],h


		ld		l,[ix+CHARACTER_STR.character_scratch_x+0]
		ld		h,[ix+CHARACTER_STR.character_scratch_x+1]
		push	hl ;(*)		;start x scratch area


		ld		a,[ix + CHARACTER_STR.character_scene_queue+1]	
;a 	- scene number
;ix	- character str
;	ret
;		hl - ptr
; 	alters
;		hl,de
		call	getPTRcharacterScene
		push	hl
		pop		ix		;points at player_scene_1 for example


		;height
		ld		l,[ix+6]
		ld		h,[ix+7]
		ld		[iy+10],l
		ld		[iy+11],h

		;width
		ld		e,[ix+4]
		ld		d,[ix+5]
		ld		[iy+8],e
		ld		[iy+9],d

		;srcX
		pop		hl;(*)			;start x scratch area
		ld		a,b
		or		a
		jr.		z,1f			;page 0, nothing to add
		;de holds width!!
		add		hl,de
1:							
		ld		[iy+0],l
		ld		[iy+1],h
		

		ld		hl,copy_generic_struct
		jp		G9kCopyXYToXY	




;save on background scratch area
;[isoX][isoY]
;ix - character str
;b - 0 - first page, !=0 second page
;	modif
;		all regs? but not prima
save_background_object:
		ld		iy,copy_generic_struct
		
		;srcX
		ld		hl,[isoX]		
		ld		[iy+0],l
		ld		[iy+1],h
		;srcY
		ld		hl,[isoY]	
		ld		[iy+2],l
		ld		[iy+3],h
		;destY
		ld		hl,ISO_BACKGROUND_SAVE_SCRATCH_AREA
		ld		[iy+6],l
		ld		[iy+7],h
		
		ld		l,[ix+CHARACTER_STR.character_scratch_x+0]
		ld		h,[ix+CHARACTER_STR.character_scratch_x+1]
		push	hl ;(*)		;start x scratch area


		ld		a,[ix + CHARACTER_STR.character_scene_number]
;a 	- scene number
;ix	- character str
;	ret
;		hl - ptr
; 	alters
;		hl,de
		call	getPTRcharacterScene
		push	hl					
		pop		ix					;pointing at sprite scene str

		;height
		ld		l,[ix+6]
		ld		h,[ix+7]
		ld		[iy+10],l
		ld		[iy+11],h

		;width
		ld		e,[ix+4]
		ld		d,[ix+5]
		ld		[iy+8],e
		ld		[iy+9],d
				
		;de holds width!!
		
		;destX
		pop		hl;(*)			;start x scratch area
		ld		a,b
		or		a
		jr.		z,1f			;page 0, nothing to add
		;bc holds width!!
		add		hl,de			
1:			
		ld		[iy+4],l
		ld		[iy+5],h



		ld		hl,copy_generic_struct
		jp		G9kCopyXYToXY	








;[isoX][isoY] input & output
updateIsoCoordDependingOnWritingPage:
		ld		hl,[isoY]
		ld		a,[current_page_writting]
		or		a
		jr.		z,1f
		ld		h,1
		jr		2f
1:		
		ld		h,0
2:
		ld		[isoY],hl
		ret





/*
//Cartesian to isometric:
isoX = cartX - cartY;
isoY = (cartX + cartY) / 2;


//Isometric to Cartesian:
cartX = (2 * isoY + isoX) / 2;
cartY = (2 * isoY - isoX) / 2;

*/




;[pxCartX] - character_center_2d_px_X
;[pxCartY] - character_center_2d_px_Y
; ret
;	[isoX][isoY] px
getObjectIsoFrom2dPxNoSceneCorrection:
	ld		b,0
	ld		a,[pxCartY]	
	ld		c,a			;bc = pxCartY
	ld		h,0
	ld		a,[pxCartX]
	ld		l,a			;hl = pxCartX
	xor		a
	sbc		hl,bc	
	ld		[isoX],hl
	

	;isoY
	ld		a,[pxCartY]
	ld		b,a
	srl		b		;/2
	ld		a,[pxCartX]		
	srl		a		;/2
	add		b
	ld		[isoY],a
	xor		a
	ld		[isoY+1],a		;beware of this... isoY is always relative to first page!!! 
							;(so if you need to paint in another page you must change this second byte (high byte)

	;;fix those values in order to provide the top left pixel of the object
	ld		hl,[isoX]				;TODO: remove this ... hl has same value already!
	ld		bc,256;240 ;move half screen
	add		hl,bc	
	ld		[isoX],hl
	ret



;; Provides the top left pixel of the object ready to be printed on the isometric world (2d -> iso)
;[pxCartX] - character_center_2d_px_X
;[pxCartY] - character_center_2d_px_Y
;IX - character str
; ret
;	[isoX][isoY] px
;	ix - ptr character current scene
getObjectIsoFrom2dPx:
	
	call	getObjectIsoFrom2dPxNoSceneCorrection
	push	hl ;*

	
	ld		a,[ix+CHARACTER_STR.character_scene_number]
	;a 	- scene number
;ix	- character str
;	ret
;		hl - ptr
; 	alters
;		hl,de	
	call	getPTRcharacterScene
	
	push	hl
	pop		ix
	

	pop		hl;*
	
	ld		c,[ix+8]
	ld		b,[ix+9]
	add		hl,bc
	ld		[isoX],hl
	
	ld		hl,[isoY]
	ld		c,[ix+10]
	ld		b,[ix+11]
	add		hl,bc
	ld		[isoY],hl
	
	ret




init_game_vars:

		;ld		hl,mem_start
		;ld		de,mem_start+1
		;ld		[hl],0
		;ld		bc,mem_end - mem_start - 1
		;ldir
		
		;TODO there are many better ways to do this
		ld		a,3*16 -8
		ld		[player + CHARACTER_STR.character_center_2d_px_X],a
		ld		a,8*16 -8
		ld		[player + CHARACTER_STR.character_center_2d_px_Y],a
		ld		hl,0
		ld		[player + CHARACTER_STR.character_scratch_x],hl
		ld		hl,player_scenes
		ld		[player + CHARACTER_STR.character_scene_str_ptr],hl
		ld		a,SCENE_CHANGE_MAX_DELAY
		ld		[player + CHARACTER_STR.character_scene_change_delay],a
		xor		a
		ld		[player + CHARACTER_STR.character_scene_number],a



		ld		a,10*16 -8
		ld		[enemy1 + CHARACTER_STR.character_center_2d_px_X],a
		ld		a,9*16 -8
		ld		[enemy1 + CHARACTER_STR.character_center_2d_px_Y],a
		ld		hl,64
		ld		[enemy1 + CHARACTER_STR.character_scratch_x],hl
		ld		hl,player_scenes		;enemy should be different
		ld		[enemy1 + CHARACTER_STR.character_scene_str_ptr],hl
		ld		a,SCENE_CHANGE_MAX_DELAY
		ld		[enemy1 + CHARACTER_STR.character_scene_change_delay],a
		xor		a
		ld		[enemy1 + CHARACTER_STR.character_scene_number],a

		

		ret



copyFirstVRAMBufferToSecondVRAMBuffer:
		ld		hl,vram_first_buffer_to_second_buffer
		ld		de,copy_generic_struct
		ld		bc,12
		ldir
		ld		hl,copy_generic_struct
		jp		G9kCopyXYToXY			
		


;hl - isoTileArrayOfLists
paintWholeRoom:

	G9kWriteReg G9K_LOP,G9K_LOP_WCSC+G9K_LOP_TP
	ld		ix,copy_generic_struct
	ld		[ix+8],16
	ld		[ix+9],0
	ld		[ix+10],8
	ld		[ix+11],0

	xor		a
.loopY:	
	ld		[cartY],a
	xor		a
.loopX:	
	ld		[cartX],a

	ex		de,hl			;protect hl

;////////////////////////// TODO: move inside paint_full_list_iso_tile. It must be run when it's needed (no empty list!)
	ld		h,0
	ld		l,a
[4]	add		hl,hl
					;pxCartX		;TILE ISO WIDTH
	ld		[isoX],hl
	ld		a,[cartY]
[3]	rlca			;pxCartY		;TILE ISO HEIGHT
	ld		[isoY],a
;////////////////////////// TODO
	
	ex		de,hl

	push	hl			;just preserve the begining of the array of the lists
	

	call	paint_full_list_iso_tile


	pop		hl


	ld		a,[cartX]
	inc		a
	cp		MAPISO_TILES_WIDTH
	jp		nz,.loopX
	

	ld		a,[cartY]
	inc		a
	cp		MAPISO_TILES_HEIGHT
	jp		nz,.loopY



	ret





;[isoX,isoY], [cartX,cartY]
;hl - isoTileArrayOfLists ptr (head)
; paints tile id from 2dmap[cartX,cartY] to vram[[isoX+256,isoY]
paint_full_list_iso_tile:
	ld		ix,copy_generic_struct
			
	ex		de,hl						;;;;;TODO: common code . Check on paint_list_from_depth_iso_tile
	ld		a,[cartY]				;cartY
	ld		b,a		
	ld		c,0						;cartY x 256!!!
	;32*8 = 256 bytes per line * cartY
	ld		a,[cartX]
	ld		h,0
	ld		l,a
[3]	add		hl,hl		;cartX*8
	add		hl,bc		;cartX*8 + cartY*256
	add		hl,de		;adding base isoTileArrayOfLists
	;hl holds first ptr pair on the list
										;;;;;TODO: common code . Check on paint_list_from_depth_iso_tile END
	ld		b,4
.loop:	
	push	bc
	ld		a,[hl]
	cp		#ff
	jp		z,.end			;nomoretilesonthelist
	inc		hl			;skip depth
	ld		a,[hl]		;a holds object tile id
	push	hl
	ld		c,a			;save for later
	;src x
	and		#0f
[4]	rlca				;x pixels 16
	ld		[ix+0],a
	ld		[ix+1],0
	;src y
	ld		a,c			;restore
	and		#f0
	rrca				;/2
	ld		h,0
	ld		l,a
	ld		de,ISO_TILES_Y_BASE
	add		hl,de
	ld		[ix+2],l
	ld		[ix+3],h
	;dst x
	ld		hl,[isoX]
	ld		[ix+4],l
	ld		[ix+5],h
	;dst y
	ld		a,[isoY]
	ld		[ix+6],a
	ld		[ix+7],0
	
	;let's copy !!!! COPY TIME!!!
	ld		hl,copy_generic_struct
	call	G9kCopyXYToXY	
	
	pop		hl
	inc		hl
	pop		bc
	djnz	.loop
.nomoretilesonthelist:	
/*	
	tid=18   x mod tid    		   y=int(tid/16)
				2						1
			( tid & 0x0F) << 4 			(tid >> 4)<<3  !=  tid >> 1 
										 ( tid & 11110000b ) >> 1
										 (tid/16)*8     =  tid/2
										 
										 tid=19
										  (tid/16)*8
*/					
	
	ret
.end:
	pop		bc
	ret






;[player+CHARACTER_STR.character_center_2d_px_X][player+CHARACTER_STR.character_center_2d_px_Y] must be up to date
; ix - character str 
;
;CHECK ON DOCUMENTATION FOLDER (ISOQUETILESACTUALIZAR.ODT)
update_isometric_tiles_used_by_object:

		;calc isoX/isoY from 2d centered location of the character character_center_2d_px_X character_center_2d_px_Y
		ld		a,[ix+CHARACTER_STR.character_center_2d_px_X]
		ld		[pxCartX],a
		ld		a,[ix+CHARACTER_STR.character_center_2d_px_Y]
		ld		[pxCartY],a
		
		;ix poiting at character str
		call	getObjectIsoFrom2dPx
		;ix pointing at character current scene




		
		;isoX & isoY ready! (isoY hasn't applied double buffer page)
		;;;;;;;;;;;;;;;;;;;:OJOJOJOJOJO!!!! isoY+1 puede tener algo !=0 WARNING CHAPUZAAA!!!!
		;;;;;;;;;;;;;;;;;;;:OJOJOJOJOJO!!!! isoY+1 puede tener algo !=0 WARNING CHAPUZAAA!!!! TODO:
;isoX_tile_start	= ([isoX]/isoTileWidth)	
		ld		hl,[isoX]
  ;/16
  LD A, L
  SRL H
  RRA
  SRL H
  RRA
  SRL H
  RRA
  SRL H
  RRA
  ;LD L, A
		ld		[isoX_tile_start],a
;isoY_tile_start
		xor		a
		ld		[isoY+1],a		;;;;;;;;;;;;;;;;;;;:OJOJOJOJOJO!!!! isoY+1 puede tener algo !=0 WARNING CHAPUZAAA!!!! TODO:
		ld		hl,[isoY]
  ;/8
  LD A, L
  SRL H
  RRA
  SRL H
  RRA
  SRL H
  RRA
  ;LD L, A  
		ld		[isoY_tile_start],a
;isoX_tile_end
		ld		hl,[isoX]
	ld		c,[ix+4]
	ld		b,[ix+5]		;scene width
		add		hl,bc
  ;/16
  LD A, L
  SRL H
  RRA
  SRL H
  RRA
  SRL H
  RRA
  SRL H
  RRA
  ;LD L, A
		ld		[isoX_tile_end],a
;isoY_tile_end
		ld		hl,[isoY]
	ld		c,[ix+6]
	ld		b,[ix+7]		;scene height
		add		hl,bc
  ;/8
  LD A, L
  SRL H
  RRA
  SRL H
  RRA
  SRL H
  RRA
  ;LD L, A  
		ld		[isoY_tile_end],a

;iso_char_depth		
		inc		a
		ld		[iso_char_depth],a




		ld		ix,copy_generic_struct
		;width
		ld		hl,16
		ld		[ix+8],l
		ld		[ix+9],h
		;height
		ld		hl,8
		ld		[ix+10],l
		ld		[ix+11],h


/*

 for x=(isoX_tile_start) to (isoX_tile_end)
	for y=(isoY_tile_start) to (isoY_tile_end)
		depth=(([isoY]+characterHeight)/isoTileHeight)
		repaint(x,y,depth)


*/


	ld		a,[isoX_tile_end]
	inc		a
	ld		c,a
	ld		a,[isoX_tile_start]
	ld		b,a
	;b min , c max+1
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;	
.loopX:
	push	bc
	

	ld		a,[isoY_tile_end]
	inc		a
	ld		e,a
	ld		a,[isoY_tile_start]
	ld		d,a
	;d min , e max+1
;;;;;;;;;;;;;;
.loopY:
	push	de
	push	bc

	;b is current X!!!
	;d is current Y!!!
	ld		a,b
	ld		[cartX],a
	ld		a,d
	ld		[cartY],a
	
	ld		de,isoTileArrayOfLists					
	call	paint_list_from_depth_iso_tile
	
	
	pop		bc
	pop		de
	inc		d
	ld		a,e
	cp		d
	jp		nz,.loopY
;;;;;;;;;;;;;;;	
	
	

	pop		bc
	inc		b
	ld		a,c
	cp		b
	jp		nz,.loopX
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

	ret





;[cartX] - isoTileCoordX, [cartY] - isoTileCoordY
;[iso_char_depth] must be up to date
;de - isoTileArrayOfLists
;ix - copy_generic_struct
paint_list_from_depth_iso_tile:
	
	;we will need 
	;[cartX] - isoTileCoordX, [cartY] - isoTileCoordY	(we got it!)
	;[isoX], [isoY]	will hold isoTile top left corner  (copy dst)
	;hl - ptr list array item (based on [cartX] & [cartY])

	;[isoX], [isoY]	will hold isoTile top left corner  (copy dst)
	ld		a,[cartX]
	ld		l,a
	ld		h,0			;hl = [cartX] = X
[4]	add		hl,hl		;x16
	ld		[isoX],hl

	ld		a,[cartY]
	ld		l,a
	ld		h,0			;hl = [cartY] = Y
[3]	add		hl,hl		;x8
	ld		[isoY],hl

	;ptr list array item (based on B & D)
										;;;;;TODO: common code . Check on paint_list_from_depth_iso_tile
	ld		a,[cartY]				;cartY
	ld		b,a		
	ld		c,0						;cartY x 256!!!	
	;32*8 = 256 bytes per line * cartY
	ld		a,[cartX]
	ld		h,0
	ld		l,a
[3]	add		hl,hl		;cartX*8
	add		hl,bc		;cartX*8 + cartY*256
	add		hl,de		;adding base isoTileArrayOfLists
	;hl holds first ptr pair on the list
										;;;;;TODO: common code . Check on paint_list_from_depth_iso_tile END

	;now we only need to go through the list looking for depth == [iso_char_depth]+1
	;every list item is (depth,object iso tile id)
	;max 4 items


	ld		b,4	
	ld		a,[iso_char_depth]
	ld		c,a
.loop:
	ld		a,[hl]
	inc		hl
	cp		#ff
	jp		z,.end
	cp		c
	jp		c,.keep_searching
	ld		a,[hl]		;a holds objectTileId
	;;;;;;;;;;;;;;;;
	push	hl
	push	bc
	
	push	af				;save objectTileId for later (*)
	;src x
	and		#0f
[4]	rlca				;x pixels 16
	ld		[ix+0],a
	ld		[ix+1],0
	;src y
	pop		af			;restore objectTileId (*)
	and		#f0
	rrca				;/2
	ld		h,0
	ld		l,a
	ld		de,ISO_TILES_Y_BASE
	add		hl,de
	ld		[ix+2],l
	ld		[ix+3],h
	;dst x
	ld		hl,[isoX]
	ld		[ix+4],l
	ld		[ix+5],h
	;dst y
	ld		a,[isoY]
	ld		[ix+6],a
	;;;;;;LETS CHECK CURRENT PAGE
	ld		a,[current_page_writting]
	and		#01	
	ld		[ix+7],a
	
	;let's copy !!!! COPY TIME!!!
	ld		hl,copy_generic_struct
	call	G9kCopyXYToXY	
	
	
	pop		bc
	pop		hl
	;;;;;;;;;;;;;;;;
.keep_searching:
	inc		hl
	dec		b
	jp		nz,.loop
		
.end:	
	ret

/*
depth				hl ptr lista item
	
b=4	

bucle:
		
ld		a,[hl]
inc		hl				;hl esta mirando al tile id ya!
cp		#ff
jp		z,.aburyogur
cp		depth		;A-depth , si A es muy grande tenemos que pintar ... sino no... sigue buscando
jp		c,siguebuscando		
ld		a,[hl]				;tenemos el objetoTileId





siguebuscando:
inc		hl			;estabamos mirando tile id ... ahora estamos ya en un nuevo par
dec		b
jp		nz,bucle

aburyogur:



depth 3
(0,)(3,)(9,)(ff,)

*/
	ret














;hl - 2dmap (byte per tile)
paintFloor:
/*
	for (y=0;y<MAP2D_TILES_HEIGHT;y++)
		for (x=0;x<MAP2D_TILES_WIDTH;x++) {
			pxCartX = x<<4;*16
			pxCartY = y<<4;*16
			isoX = pxCartX - pxCartY
			isoY = (pxCartX + pxCartY) >> 1;			
			paint(tileDrawing, isoX, isoY)
		}
*/

	G9kWriteReg G9K_LOP,G9K_LOP_WCSC+G9K_LOP_TP


	xor		a
.loopY:	
	ld		[cartY],a
	xor		a
.loopX:	
	ld		[cartX],a

	;;haz lo que tengas que hacer
[4]	rlca			;pxCartX
	ld		[pxCartX],a
	ld		a,[cartY]
[4]	rlca			;pxCartY	
	ld		[pxCartY],a

	;isoX
	;ld		a,[pxCartY]
	;ld		b,a
	;ld		a,[pxCartX]	
	;sub		b
	;ld		[isoX],a
	push	hl
	ld		b,0
	ld		a,[pxCartY]	
	ld		c,a
	ld		h,0
	ld		a,[pxCartX]
	ld		l,a
	xor		a
	sbc		hl,bc
	ld		[isoX],hl
	pop		hl

	;isoY
	ld		a,[pxCartY]
	ld		b,a
	srl		b		;/2
	ld		a,[pxCartX]		
	srl		a		;/2
	add		b
	ld		[isoY],a
	
	
	
	call	paint_floor_tile
	
;[60] halt	
	
	
	ld		a,[cartX]
	inc		a
	cp		MAP2D_TILES_WIDTH
	jp		nz,.loopX
	

	ld		a,[cartY]
	inc		a
	cp		MAP2D_TILES_HEIGHT
	jp		nz,.loopY





	ret


;[isoX,isoY] [cartX,cartY] must be up to date
;hl - 2dmap ptr
; paints tile id from 2dmap[cartX,cartY] to vram[[isoX+256,isoY]
paint_floor_tile:
	push	hl
	ld		ix,copy_generic_struct
	
	;hl contains the table base
	ex		de,hl
;	2dmap[cartY,cartX]
;	2dmap+(cartY*MAP2D_TILES_WIDTH+cartX)	
	ld		h,0
	ld		a,[cartY]
	ld		l,a
[4]	add		hl,hl			;*16(MAP2D_TILES_WIDTH)
	ld		b,0
	ld		a,[cartX]
	ld		c,a
	add		hl,bc			;offset ready!!
	add		hl,de			;plus offset
	ld		a,[hl]			;a holds tile id!

	;srcX
	ld		h,0
	ld		l,a
[5]	add		hl,hl			;*32 (whole tile width)
	ld		[ix+0],l
	ld		[ix+1],h	
	
	;srcY
	;width & height	;this is common to all tiles, so it must be moved to the caller TODO:
	ld		[ix+2],#00
	ld		[ix+3],#02
	;width & height	;this is common to all tiles, so it must be moved to the caller TODO:
	ld		[ix+8],32
	ld		[ix+9],0
	ld		[ix+10],16
	ld		[ix+11],0

	;dst X
	ld		hl,[isoX]	
	;call	AtoBCextendendsign	
	ld		bc,240
	add		hl,bc
	ld		[ix+4],l
	ld		[ix+5],h
	;dst y
	ld		a,[isoY]
	ld		[ix+6],a
	ld		[ix+7],0

	;let's copy !!!! COPY TIME!!!
	ld		hl,copy_generic_struct
	call	G9kCopyXYToXY

	pop		hl
	ret





;a to bc (extend sign)
;inputs:  a  - 8-bit signed number
;outputs: bc - same 16-bit signed number
AtoBCextendendsign:
	ld c,a
	rlca		; or rla
	sbc a,a
	ld b,a
	ret







	




player_scenes:
	dw	player_scene_0
	dw	player_scene_1
	dw	#0000			;end
	
	
player_scene_0:
;		x		y		
;		w		h		isoOffsetX, isoOffsetY (desde el centro de la baldosa)

	dw	ISO_SPRITES_X_BASE,	ISO_SPRITES_Y_BASE
	dw	 16,	19,		-8, -16
player_scene_1:
	dw	ISO_SPRITES_X_BASE + 16, ISO_SPRITES_Y_BASE
	dw	 16,	21,		-8, -18 










vram_first_buffer_to_second_buffer:
		dw		0,0
		dw		0,256
		dw		512,256

vram_isotilesvram_512x96_block:
;isotilesvram_512x96
		dw		0,512		;y below double page buffer
		dw		512,128		;width & height

vram_doublebuffer_clean_512x512_block:
		dw		0,0		
		dw		512,512		;width & height



bitmap0:
		;	byte first page, byte last page
		;   word bytes last page
		;db	2, 9
		;dw	#4000
		
		;isotilesvram_512x96
		db	2,	3
		dw	#4000




isoTileArrayOfLists:
	incbin		"../resources/resultado.dat"

first_floor_2Dmap:
	incbin		"../resources/scenario_1stfloor.dat"		;used as background colision 2d map

floor_2Dmap:
	incbin		"../resources/scenario_floor.dat"			;just 2d background representation

palette_file:
	;incbin		"../resources/testimg.pal"
	incbin		"../resources/isotilesvram_512x96.pal"

memory_initial_values:
	incbin		"memory.out"









clean_mem:
        ld      hl,MEM_START
        ld      (hl),0
        ld      de,MEM_START+1
        ld      bc,MEM_END-MEM_START-1
        ldir    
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
	include		"sound.asm"




	ds	#8000-$
;;;PAGE0 END



;;PAGE1
		org	#8000
		ds	#c000-$
;;PAGE1 END


;;;PAGE2
	incbin	"../resources/isotilesvram_512x96_0.raw"
;;;PAGE2 END
;;;PAGE3
	incbin	"../resources/isotilesvram_512x96_1.raw"
;;;PAGE3 END



