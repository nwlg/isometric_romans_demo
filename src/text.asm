;A - text index
; return
;   STRING_BUFFER contains unpacked text
extract_text_index:
        ld      b,a
        ld      a,7
        ld      [#7000],a
        ld      a,b
        ld      hl,test_text.txt_INDEX
        call    getPointerHL2A
        ;HL points at indexed packed text
        call    PENTEXT
        ld      a,1
        ld      [#7000],a
        ret


; PRINTSTR: Prints string pointed by HL at BC coords. BC = y,x
; C (Column) coordinate is counted like 6 píxels columns
PRINTSTR:
        ld      a, (hl)
        and     a
        ret     z

        cp      1               ;text is \01
        jr.     z, SET_ATTR

        cp      13              ;text is \13
        jr.     z, CODE_NEWLINE

        push    hl
        push    bc
        call    PRINTCHR
        pop     bc
        pop     hl

        inc     hl
        inc     c
        jr      PRINTSTR


SET_ATTR
        inc     hl
        ld      a, (hl)
        inc     hl     
        ld      (TEXT_ATTR+1), a
        ld      (TEXT_ATTR), a
        jr      PRINTSTR

     
CODE_NEWLINE:
        push    hl
        call    NEWLINE
        pop     hl
        inc     hl
        jr      PRINTSTR


NEWLINE:
        ;      ld hl, LINES_IN_A_ROW
        ;;ld      a, (X_INIT)
        ;;ld      c, a
        ld      c, TEXT_X_INIT
        ld      a, b
        cp      Y_LIMIT
        jr      z, NL_LIMIT
        inc     b
        ret

NL_LIMIT:
	call	#c003           ;DoCopyCurrentDisplayedPage??
NL_HOOK:
        call	#c006	        ;SHOW_PERGAMINO
        ld      bc, #1307 ;;;;$1407        ; Restauramos BC para que empiece a escribir al principio del pergamino
        ret


; PRINTCHR: Prints char from A at BC coordinates
; Input:  A = Input char, BC = y,x
; Output: DE = Dirección donde está el carácter
; C (Column) coordinate is counted like 6 píxels columns
PRINTCHR:
	push	        af
	ld		a,[TEXT_ATTR]
	cp		#07	
	jp		nz,far_call_5				
	;jp		nz,PRINTCHR_COLOR

	pop		af

	push	        bc
	
	;base str is lmmm_font_str
[3]	sla		b			;dest y  x8
	push	        bc			;preserve b
	;dest x x6
	ld		h,6
	ld		e,c			
	call	        Mul8b		;dest x x6

.x8fontsize_entry_point:
	
	;ld		l,c			;x
	ld		[lmmm_font_str+4],hl
	pop		bc			;restore b		;TODO: this could be optimized!!!
	ld		h,1			;y high always first page !!!!!!!!!!!!!!!!!!!!!!!!!!
	ld		l,b			;y
[2]	inc		l			; a little bit of offset on Y (un poco mas abajo) ***************
	ld		[lmmm_font_str+6],hl


;32 characters per row
	sub		' '			;first character is SPACE (ascii 32) after sub is 0
	cp		32			;first row 0-31
	jr		nc,.second_row
	ld		bc,160+768				;first font row (third page, y=160)
	jr		.cont
.second_row:
	cp		64					;third row?
	jr		nc,.third_row
	ld		bc,160+768+8	;second row
	sub		32					;
	jr		.cont
.third_row:
	ld		bc,160+768+8+8	;third row
	sub		64
		
		
.cont:
	push	ix
	ld		ix,lmmm_font_str
	;setting src y
	ld		[ix+2],c
	ld		[ix+3],b
	;src x
[3]	sla		a				;char index x8		
	ld		h,0				;source starts at 768 (page 3) hexa is #03 #xx
	ld		l,a
	ld		[ix+0],l
	ld		[ix+1],h

	ld		hl,lmmm_font_str
	call	#c009;#c000		;DoCopy_plain	;DoCopy		;FARCALL

	pop		ix			;TODO:... check if we should get rid of this
	pop		de			;TODO ... check if we should get rid of this
	ret
