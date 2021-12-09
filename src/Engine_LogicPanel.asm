LogicPanel:

        ld      a, b                ; SubGameStatus
        call    jumpIndex
        dw      .start
        dw      .regularOperation
        dw      .returnToGame

.start:
        ;change isr to isrPanel
        di
        	ld		hl,isrPanel
	        ld		[#f0f1],hl

        ;set up first horizontal line int number
		G9kWriteReg	G9K_INT_V_LINE_LO,#80
		G9kWriteReg	G9K_INT_V_LINE_HI,0

		G9kWriteReg	G9K_INT_H_LINE,8;00001111b


        ;activate line ints        
        G9kReadReg	G9K_INT_ENABLE
        set     1,a                  ;enable horizontal line int
        ld      b,a
        G9kWriteReg	G9K_INT_ENABLE,b
        
        ei
        ld      a,1
        ld      (trigger_still_on),a

        jp      nextSubStatus   



.regularOperation:       
        call    UpdateControls
        ld      a,(control_status)      ;1s2TRLDU
        ld      hl,trigger_still_on
        bit     6,a
        jp      z,.trigger_off
        ld      a,(trigger_still_on)
        or      a
        ret     nz
        ld      a,1
        ld      (trigger_still_on),a
        jp      nextSubStatus
.trigger_off:
        xor     a
        ld      (trigger_still_on),a        
        ret





.returnToGame:  

        ;restore original isr
        di
        	ld		hl,isr
	        ld		[#f0f1],hl
        
        xor     a
        ld      (GameTickFlag),a
        ld      a,3
        ld      (NumberOfFramesPerLoop),a

		ld		hl,#0103		;SUBSTATUS=#00 STATUS= STATUS_LOGIC_PANEL
		ld		(GameStatus), hl

        ;disable horizontal line ints
        G9kReadReg	G9K_INT_ENABLE
        res     1,a                  ;disable horizontal line int
        ld      b,a
        G9kWriteReg	G9K_INT_ENABLE,b
        ei

        ret




isrPanel:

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
		bit		0,a
		call	nz,Engine_LogicPanel_vertical_retrace
		pop		af

;		push	af
		bit		1,a
		call	nz,Engine_LogicPanel_horizontal_retrace
;		pop		af

;		bit		2,a
;		call	nz,command_completion 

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




			ld		hl,#0000
			ld		b,#1f
			call    set_border_color_to_any_color


			ld		hl,#001f
			ld		b,#0
			call    set_border_color_to_any_color


Engine_LogicPanel_vertical_retrace:

		ld		hl,(scrollViewPortX)
		G9kWriteReg	G9K_SCROLL_LOW_X,l
		G9kWriteReg	G9K_SCROLL_HIGH_X,h

		ld		a,(scrollViewPortY);30
        ld      l,a
        ld      h,0
		G9kWriteReg	G9K_SCROLL_LOW_Y,l
		G9kWriteReg	G9K_SCROLL_HIGH_Y,h

/*
        ld      bc,(GameStatus)
        call    LogicPanel
*/
        ret

Engine_LogicPanel_horizontal_retrace:



;.wait:
 ;       in      a,(#65)
  ;      bit     5,a
   ;     jr      z,.wait             ;wait for Horizontal non-display period HR
	
		G9kWriteReg	G9K_SCROLL_LOW_X,#00
		G9kWriteReg	G9K_SCROLL_HIGH_X,#c0


		ld		hl,#0000
		G9kWriteReg	G9K_SCROLL_LOW_Y,l
		G9kWriteReg	G9K_SCROLL_HIGH_Y,h

		ret
