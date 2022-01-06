
;;;;;;;;;;;;;;;;;;;; V9990 stuff

	
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


G9kDetect:
; Input    :    none
; Output   :    Z=detected , NZ=not detected
; Modifies :  A,C,E,H,L,F
; Works but could be saver
                  LD      E,0
                  LD	  H,E
                  LD      L,E
                  CALL    G9kSetVramWrite
                  LD      A,0A2h
                  OUT     (G9K_VRAM),A
                  LD      E,0
                  LD	  H,E
                  LD      L,E
                  CALL    G9kSetVramRead
                  IN      A,(G9K_VRAM)
                  CP      A,0A2h
                  RET


		
G9kReset:
; Function :    Resets v9990, Deletes Palette, Sprites off,stops current blit operation, puts V9990 in correct RAM config and disables display
; Input    :    None
; Output   :    None
; Notes    :    Doesn't change current adjust
; Modifies : 	A,B

                G9kReadReg G9K_DISPLAY_ADJUST + G9K_DIS_INC_READ
                PUSH    AF      ; Save adjust value

                ; Set reset state
                LD      A,G9K_SYS_CTRL_SRS
                OUT     (G9K_SYS_CTRL),A
                ; Clear reset state
                XOR     A,A
                OUT     (G9K_SYS_CTRL),A

                POP     AF
                OUT     (G9K_REG_DATA),A        	; Restore adjust value

                G9kWriteReg G9K_OPCODE,G9K_OPCODE_STOP
                G9kWriteReg G9K_CTRL,G9K_CTRL_DIS_SPD+G9K_CTRL_VRAM512

                ; Clear current palette
                G9kWriteReg G9K_PALETTE_PTR,0       ; A becomes 0
                LD      B,64 * 3
                      OUT     (G9K_PALETTE),A
                      DJNZ    $-2
                OUT (G9K_OUTPUT_CTRL),A    	   ; Set output GFX9000
                RET




G9kSetScreenMode:
; A = Mode
; B = Bit per dot
; C = Image size
; D = Interlace
; E = Palette control register

                LD      L,A
                ADD     A,A
                ADD     A,L     ; A  = A * 3
                LD      HL,G9K_MODE_TABLE
                ADD_HL_A
                LD      A,G9K_SCREEN_MODE0
                OUT     (G9K_REG_SELECT),A
                LD      A,(HL)  ; Get fixed settings for mode reg 6
                INC     HL
                OR      A,B     ; Set bits per dot
                OR      A,C     ; Set image size
                OUT     (G9K_REG_DATA),A
                LD      A,(HL)  ; Get fixed settings for mode reg 7
                INC     HL
                DEC     D
                INC     D       ; Is d 0?
                JR      Z,$+4
                     OR    A,G9K_SCR1_EO+G9K_SCR1_IL
                OUT     (G9K_REG_DATA),A
                LD      A,(HL)
                OUT     (G9K_SYS_CTRL),A
                G9kWriteReg G9K_PALETTE_CTRL,e
                RET


G9kSetCmdWriteMask:
; HL = mask value
		G9kWriteReg G9K_WRITE_MASK,L
		LD      A,H
		OUT     (G9K_REG_DATA),A
		RET



G9kDisplayEnable:
; Modifies A
                  G9kReadReg G9K_CTRL+G9K_DIS_INC_READ
                  OR      A,G9K_CTRL_DISP
                  OUT     (G9K_REG_DATA),A
                  RET

G9kDisplayDisable:
; Modifies A
                  G9kReadReg G9K_CTRL+G9K_DIS_INC_READ
                  AND     A,255-G9K_CTRL_DISP
                  OUT     (G9K_REG_DATA),A
                  RET

G9kSpritesEnable:
; Modifies A
                  G9kReadReg G9K_CTRL+G9K_DIS_INC_READ
                  AND     A,255-G9K_CTRL_DIS_SPD
                  OUT     (G9K_REG_DATA),A
                  RET

G9kSpritesDisable:
; Modifies A
                  G9kReadReg G9K_CTRL+G9K_DIS_INC_READ
                  OR      A,G9K_CTRL_DIS_SPD
                  OUT     (G9K_REG_DATA),A
                  RET        





G9kDrawFilledBox:

.loop:
		ld		a,(no_commands)
		or		a
		jp      nz,.loop

; HL = pointer to parameters (format: left,top,width,height)
; DE = Color
		LD      A,G9K_DS_X
		OUT     (G9K_REG_SELECT),A
		LD      BC,8*256+G9K_REG_DATA
		G9kCmdWait
		OTIR
		LD      A,G9K_FC
		OUT     (G9K_REG_SELECT),A
		OUT     (C),E
		OUT     (C),D   ; Set color
		G9kWriteReg G9K_OPCODE,G9K_OPCODE_LMMV
		RET



G9kCopyRamToXY:
; HL = Pointer to data
; BC = Bytes to copy
		LD      A,B
		LD      B,C
		INC     B
		DEC     B
		JR      Z,$+3
                      INC    A
                LD      C,G9K_CMD_DATA
                      OTIR
                      DEC     A
                      JP   NZ,$-3
                RET







G9kCopyXYToXY:
; HL = Pointer to data  (format: SourceX,SourceY,DestX,DestY,Width,height) struct G9K_COPY_XY_XY

		;push	hl

		;	ld		hl,#1f00
		;	ld		b,#00
		;	call    set_border_color_to_any_color

.loop:
		ld		a,(no_commands)
		or		a
		jp      nz,.loop

			;ld		hl,#001f
			;ld		b,#00
			;call    set_border_color_to_any_color

		;pop		hl

	di
		LD      A,G9K_SC_X
		OUT     (G9K_REG_SELECT),A
		LD      BC,12*256+G9K_REG_DATA		
		G9kCmdWait
		OTIR
		G9kWriteReg G9K_OPCODE,G9K_OPCODE_LMMM
	ei		


		;	ld		hl,#0000
		;	ld		b,#00
		;	call    set_border_color_to_any_color


		RET




G9kSetupCopyRamToXY:
; Input   : HL = pointer to parameters (format: left,top,width,height)
; Modifies: A,BC,HL
		LD      A,G9K_DS_X
		OUT     (G9K_REG_SELECT),A
		LD      BC,8*256+G9K_REG_DATA
		G9kCmdWait
		OTIR
		G9kWriteReg G9K_OPCODE,G9K_OPCODE_LMMC
		RET






G9kSetVramWrite:
; Function :    Sets Vram write address
; Input    : 	E:HL VRAM address
; Output   : 	none
; Modifies : 	A,C

                 LD      A,G9K_WRITE_ADDR
                 OUT     (G9K_REG_SELECT),A
                 LD      C,G9K_REG_DATA
                 OUT     (C),L
                 OUT     (C),H
                 OUT     (C),E
                 RET

G9kSetVramRead:
; Function :    Sets Vram read address
; Input    : 	E:HL VRAM address
; Output   : 	none
; Modifies : 	A,C

                 LD      A,G9K_READ_ADDR
                 OUT     (G9K_REG_SELECT),A
                 LD      C,G9K_REG_DATA
                 OUT     (C),L
                 OUT     (C),H
                 OUT     (C),E
                 RET







G9K_MODE_TABLE
                ; Pattern mode 1      (P1)
                DB      G9K_SCR0_P1+G9K_SCR0_DTCLK4
                DB      0
                DB      G9K_SYS_CTRL_XTAL
                ; Pattern mode 2      (P2)
                DB      G9K_SCR0_P2+G9K_SCR0_DTCLK4
                DB      0
                DB      G9K_SYS_CTRL_XTAL
                ; Bitmap 256 * 212    (B1)
                DB      G9K_SCR0_BITMAP+G9K_SCR0_DTCLK4
                DB      0
                DB      G9K_SYS_CTRL_XTAL
                ; Bitmap 384 * 240    (B2)
                DB      G9K_SCR0_BITMAP+G9K_SCR0_DTCLK2
                DB      0
                DB      G9K_SYS_CTRL_MCKIN
                ; Bitmap 512 * 212    (B3)
                DB      G9K_SCR0_BITMAP+G9K_SCR0_DTCLK2
                DB      0
                DB      G9K_SYS_CTRL_XTAL
                ; Bitmap 768 * 212    (B4)
                DB      G9K_SCR0_BITMAP+G9K_SCR0_DTCLK
                DB      0
                DB      G9K_SYS_CTRL_MCKIN
                ; Bitmap 640 * 400    (B5)
                DB      G9K_SCR0_BITMAP+G9K_SCR0_DTCLK
                DB      G9K_SCR1_HSCN
                DB      G9K_SYS_CTRL_XTAL
                ; Bitmap 640 * 480    (B6)
                DB      G9K_SCR0_BITMAP+G9K_SCR0_DTCLK
                DB      G9K_SCR1_HSCN+G9K_SCR1_C25M
                DB      G9K_SYS_CTRL_XTAL
                ; Bitmap 1024 * 212   (B7) (undocumented mode)
                DB      G9K_SCR0_BITMAP+G9K_SCR0_DTCLK
                DB      0
                DB      G9K_SYS_CTRL_XTAL







;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; g9klib bits END


v9990_no_detetected:
		
		ld		bc,error_txt_end-error_txt
		ld		de,123
		ld		hl,error_txt
		call	#5c

		jr			$


v9990_detetected:
		ld		bc,switch_txt_end-switch_txt
		ld		de,120
		ld		hl,switch_txt
		jp	#5c



error_txt:
	db	"V9990 VDP not found!!!!"		
error_txt_end:	

switch_txt:
	db	"Switch to V9990 VDP display"
switch_txt_end:



;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;


setup_graphic_mode_and_blitter:

	LD      A,G9K_MODE_B1
    LD      BC,G9K_SCR0_4BIT*256 + G9K_SCR0_XIM2048;G9K_SCR0_XIM512;G9K_SCR0_XIM1024
	LD      D,0										; no interlazed (P1 mode doesn't make sense)
	ld		e,0;000001100b                           ; Set pallete for layer b on second pallete
													;bits 3-2 select B plane paleta (out of 4), bits 1-0 selects A plane paleta (out of 4)
	CALL    G9kSetScreenMode	
	
	
	; Set default blitter settings
	G9kWriteReg G9K_ARG,0
	G9kWriteReg G9K_LOP,G9K_LOP_WCSC ;copy as it is
	LD      HL,#FFFF
	jp    G9kSetCmdWriteMask

	
	
	
	
	
	
	
	











carga_paleta_g9b:
; A = Number of colors
; HL = Pointer to palette
;  C = Palette pointer  (0-3)  ... >3 => ret (you may do this just with 16 colors palettes)

	push af
	ld a,c
	cp 4
	jr.	nc,.exit
.paletavram:
	pop af	
	rrc c
	rrc c ;c*64 (16 colores*4 bytes)
	ld	b,a
	add	a,a
	add	a,b	; number of colors * 3 = size
	ld	b,a    ;bytes a escribir


	ld	a,14;g9k_palette_ptr
	out	[0x64],a
	ld	a,c
	out	[0x63],a
	ld	c,0x61; g9k_palette
	otir
	ret

.exit:
	pop	af
	ld		de,#30			;WARNING, if you skip palette ... it should be for 16 colors always
	add		hl,de
	ret




;ahl - location on VRAM
;de  - data
;bc	 - length
load_image:
		
		push	de
		push	bc
		ld		e,a
		;set VRAM pointer
		call	G9kSetVramWrite
		pop		de
		pop		hl
		

		ld		C,G9K_VRAM
		;hl ready
.loop:
		outi
		dec		de
		ld		a,d
		or		e
		jp		nz,.loop
		
		ret





clean_names_table_plane_A:
		ld		e,#7
		ld		hl,#C000
		call	G9kSetVramWrite
.common:
		ld		de,#2000
		ld		C,G9K_VRAM
		ld		b,0;#FF
.loop:
		out		[c],b
		dec		de
		ld		a,d
		or		e
		jp		nz,.loop
		ret

clean_names_table_plane_B:
		ld		e,#7
		ld		hl,#E000
		call	G9kSetVramWrite
		jr.		clean_names_table_plane_A.common






;disable & enable ints out of this routine
start_v9990_ints_stop_vdp_ints:
	G9kWriteReg	G9K_INT_ENABLE,00000001b			;activate v9990 command and vertical retrace interrupts!
	;y aqui desactivamos las interrupciones del vdp del MSX (ya no nos importa que fuese a 50Hz o 60Hz)
	ld	a,[RG1SAV]
	and	11011111b					;disables interrupt
	ld	[RG1SAV],a
	out	(#99),a
	ld	A,1+128
	out	(#99),a	
	ret





set_border_color_to_pitch_black:
	ld	a,14;g9k_palette_ptr
	out	[0x64],a
	xor		a
	out	[0x63],a
	ld	c,0x61; g9k_palette
	out	[c],a
	out	[c],a
	out	[c],a

	ret


;h - r
;l - g
;b - b
set_border_color_to_any_color:
	ld	a,14;g9k_palette_ptr
	out	[0x64],a
	xor		a
	out	[0x63],a
	ld	c,0x61; g9k_palette
	out	[c],h
	out	[c],l
	out	[c],b

	ret







;hl - rectangle (vram_isotilesvram_512x96_block for example)
;de - data source structure (bitmap0 for example)
load_bitmap:
		ld		a,(previous_megarom_page2)
		push	af

		push	de				;save data source structure for later

		;hl ready
		ld		de,copy_generic_struct
		ld		bc,8
		ldir
		
		ld		hl,copy_generic_struct
		di
		call	G9kSetupCopyRamToXY
		ei

		pop		ix				;recover data source structure 
		ld		a,[ix]			;first page
		dec		a
.loop:
		inc		a

		di
		push	af		
		ld		(previous_megarom_page2),a
		ei
		ld		[#7000],a
		ld		hl,#8000
		ld		bc,#4000
		;di
		;call	G9kCopyRamToXY
;----
		LD      A,B
		LD      B,C
		INC     B
		DEC     B
		JR      Z,$+3
                      INC    A
					  di
		        LD      C,G9K_CMD_DATA
                      OTIR
					  ei
                      DEC     A
					  di
                      JP   NZ,$-5
;----
		;ei

		pop		af
		cp		[ix+1]
		jr.		nz,.loop

		ld		[#7000],a
		ld		hl,#8000
		ld		c,[ix+2]
		ld		b,[ix+3]
		;di
		;call	G9kCopyRamToXY
		;ei
;----
		LD      A,B
		LD      B,C
		INC     B
		DEC     B
		JR      Z,$+3
                      INC    A
					  di
		        LD      C,G9K_CMD_DATA
                      OTIR
					  ei
                      DEC     A
					  di
                      JP   NZ,$-5
;----		


		pop		af
		ld		(previous_megarom_page2),a
		ret






;;;;;;;;;;;;;;;;;;;;;;;; V9990 stuff END
