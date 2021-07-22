




GameStatusLogic:

        ld      hl, TickCounter
        inc     (hl)                    ; Incrementa contador de interaciones
                

        call    UpdateControls

        ld      bc,(GameStatus)     ;b SubStatus   c GameStatus

        ld      a, c                ; GameStatus
        inc     b                   ; SubStatus will be analyzed by djnz, so if SubStatus is 0, make it 1 so djnz will jump
        call    jumpIndex

		dw		LogicOpening
        dw      LogicMenu
        dw      LogicStartLevel
        dw      LogicGame
        dw      LogicGameOver





LogicOpening:
        jp      nextStatus
LogicMenu:
        jp      nextStatus
LogicStartLevel:
        jp      nextStatus
;LogicGame:

LogicGameOver:
        jp      nextStatus




;----------------------------------------------------------------------------
;
; HL = HL + (A * 2)
;
;----------------------------------------------------------------------------

ADD_HL_2A:
                        add         a, a
;---------------------------------------------------------------------------
; Suma HL + A
;---------------------------------------------------------------------------

ADD_A_HL:
ADD_HL_A:
                        add     a, l
                        ld      l, a
                        ret     nc
                        inc     h
                        ret

;---------------------------------------------------------------------------
; Suma DE + A
;---------------------------------------------------------------------------
ADD_A_DE:
ADD_DE_A:
                        add     a, e
                        ld      e, a
                        ret     nc
                        inc     d
                        ret



;---------------------------------------------------------------------------
; Jump index
;---------------------------------------------------------------------------
jumpIndex:
                        add     a, a
jumpIndex2:
                        pop     hl
                        call    getIndexHL_A
                        jp      (hl)



;---------------------------------------------------------------------------
; In:   HL = Lista de punteros
;        A = Indice 
; Out:  HL = Puntero indicado por A     
;---------------------------------------------------------------------------
getPointerHL2A:
                        add     a,a
getIndexHL_A:
                        ADD_HL_A        ;call    ADD_A_HL
                        ld      a, (hl)
                        inc     hl
                        ld      h, (hl)
                        ld      l, a
                        ret     
GetIndexDE:
GetPointerDE2A:
                        ld      l, a
                        ld      h, 0
                        add     hl, hl
                        add     hl, de
                        ld      e, (hl)
                        inc     hl
                        ld      d, (hl)
                        ret


;---------------------------------------------------------------------------
; Actualiza substatus
;---------------------------------------------------------------------------
nextSubStatusW:
                        ld      (waitCounter), a
nextSubStatus:
                        ld      hl, SubStatus
                        inc     (hl)
                        ret

setGameStatus:
                        dec     a
                        ld      (GameStatus),a

;---------------------------------------------------------------------------
; Pasa al siguiente estado
;---------------------------------------------------------------------------
nextStatus:
                        xor     a
                        ld      (waitCounter), a
                        ld      hl, GameStatus
                        inc     (hl)                    ; Pasa al siguiente estado
                        inc     hl
                        ld      (hl),a                  ; Subestado inicial
                        ret             
        






UpdateControls:
        call    update_controllers_status
        ld      (control_status),a
        ret



;depends on the next rountine
;	returns 
;	a - 0P2TRLDU
update_controllers_status:
		call	check_8th_keyboard_row
[4]		rrc		a
		ld		b,a		;save for later  xxxTRDUL
		
		and		#01		;save L
		sla		a
		sla		a		;now 00000L00
		ld		c,a		;save for later
		
		ld		a,b		;again we've got xxxTRDUL. I am interested on leaving 000000DU on a
		srl		a
		and		00000011b
						;we've got 000000DU on a
		or		c		;now we've got 00000LDU
		ld		c,a		;save for later
		
		ld		a,b
		and		00011000b ;we've got 000TR000
		or		c
		;finally		000TRLDU    
		
		;and		00000100			;preserve just 				
		ld		b,a		;save for later
		call	check_4th_keyboard_row			;check M & P
		push	af
		and		00000100b						;filter just M
		add		a
		add		a								
		add		a								;shift 3th to 6th bit
		or		b								;merge with previous
		ld		b,a
		
		call	read_joy_0
		and		00111111b	;we want just 002TRLDU  from joystick		(2 is second trigger)
		or		b			;added 000TRLDU from keyboard
		ld		b,a			;save for later
		pop		af			; let's check on P
		
		and		00100000b
		add		a			;P status on 6th bit  ... so 0P2TRLDU
		or		b

		ret


;ret 
;	a -            xxxTRLDU	
read_joy_0:
			di
			ld		a,15
			out		[PSG_A],a
			in		a,[PSG_R]
			and		10111111b				;joy0
			
			out		[PSG_W],a				;set joy0
		
			ld		a,14
			out		[PSG_A],a
			in		a,[PSG_R]
			
			ei
			cpl
			
			ret	


;ret
;	a -			RDULxxxT
check_8th_keyboard_row:
		di
		in		a,(#aa)
		and		#f0
		or		8
		out		(#aa),a
		in		a,(#a9)
		ei
		cpl		
		
		ret	


;ret
;	a -			xxxxxMxx
check_4th_keyboard_row:
		di
		in		a,(#aa)
		and		#f0
		or		4
		out		(#aa),a
		in		a,(#a9)
		ei
		cpl
		
		ret	
