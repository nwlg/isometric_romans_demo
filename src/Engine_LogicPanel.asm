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
		G9kWriteReg	G9K_INT_V_LINE_LO,128        
		G9kWriteReg	G9K_INT_V_LINE_HI,0

        ;activate line ints        
        G9kReadReg	G9K_INT_ENABLE
        set     1,a                  ;enable horizontal line int
        ld      b,a
        G9kWriteReg	G9K_INT_ENABLE,b
        
        ei

        jp      nextSubStatus   



.regularOperation:
        ;restore original isr
        di
        	ld		hl,isr
	        ld		[#f0f1],hl
        ei
        ;jp      nextSubStatus

        ret


.returnToGame:  
        ;xor     a
        ;ld      (GameTickFlag),a
        ;ld      a,3
        ;ld      (NumberOfFramesPerLoop),a
        ;disable horizontal line ints


        ;activate line ints        
        G9kReadReg	G9K_INT_ENABLE
        res     1,a                  ;disable horizontal line int
        ld      b,a
        G9kWriteReg	G9K_INT_ENABLE,b


        ;jp      $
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

		ld		hl,(line_scrollyx)
		;G9kWriteReg	G9K_SCROLL_LOW_Y,l
		;G9kWriteReg	G9K_SCROLL_HIGH_Y,h
		G9kWriteReg	G9K_SCROLL_LOW_X,l
		G9kWriteReg	G9K_SCROLL_HIGH_X,h

		ld		hl,(line_scrolly2);30
		G9kWriteReg	G9K_SCROLL_LOW_Y,l
		G9kWriteReg	G9K_SCROLL_HIGH_Y,h

        ret

Engine_LogicPanel_horizontal_retrace:

		ld		hl,(line_scroll);                          ;#0501;
		;G9kWriteReg	G9K_SCROLL_LOW_Y,l
		;G9kWriteReg	G9K_SCROLL_HIGH_Y,h
		G9kWriteReg	G9K_SCROLL_LOW_X,l
		G9kWriteReg	G9K_SCROLL_HIGH_X,h


		ld		hl,(line_scrolly)
		G9kWriteReg	G9K_SCROLL_LOW_Y,l
		G9kWriteReg	G9K_SCROLL_HIGH_Y,h


		ret
/*
#600
0000011000000 000b
#c0
*/