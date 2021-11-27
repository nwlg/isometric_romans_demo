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








; HL - PTR String to print (usually STRING_BUFFER)
; BC - yx coords (X is 6px chars)
PRINTSTR_FORMAT:

        G9kWriteReg G9K_LOP,G9K_LOP_WCSC               ;no transpararencia

        exx                        ; Vamos a usar los registros alternativos para no cargarnos los datos de entrada

        ld hl, TOKEN_BUFFER
        ld de, TOKEN_BUFFER+1
        ld bc, TOKEN_BUFFER_SIZE - 1
        ld (hl), 0
        ldir                       ; Limpiamos el buffer de tokens

        exx                        ; Recuperamos nuestros datos de entrada

        ld de, TOKEN_BUFFER

        ex af, af'
        xor a                      ; A' va a ser el contador de la longitud de la palabra
        ex af, af'

PSTR_FORMAT_LOOP0:

        ld a, (hl)

        cp 32                      ; El carácter actual es un espacio?
        jr z, PSTR_FORMAT_HOOK0    ; Si es que sí: se acaba la palabra
        and a                      ; Si es un 0, se acaba la frase, pero la última palabra también hay que escribirla
        jr z, PSTR_FORMAT_HOOK0

        ld (de), a                 ; Ponlo en el búffer
        inc de                     ; Y pasamos al siguiente
        inc hl
        cp 32
        jr c, PSTR_FORMAT_LOOP0    ; Por debajo de 32 son códigos de control, y no cuentan para el formateo
        ex af, af'
        inc a                      ; Y sumamos uno a la duración de la palabra
        ex af, af'
        jr PSTR_FORMAT_LOOP0

PSTR_FORMAT_HOOK0:

        push hl

        ex af, af'
        add a, c                   ; Sumamos a A' (Longitud de la palabra) la Columna actual
        cp TEXT_LINE_X_LIMIT                 ; Lo comparamos con el límite
        call nc, NEWLINE           ; Si nos pasamos, nueva línea

        ld hl, TOKEN_BUFFER
        call PRINTSTR
        pop hl

        ld a, (hl)                 ; Si el primer carácter a imprimir es un 0
        and a                      ; es que ya has terminado, y te puedes volver
        jr z,.end

        inc hl                     ; Ahora hay que saltarse el espacio: En la frase original...
        inc c                      ; next X

        jr PRINTSTR_FORMAT
.end:

        G9kWriteReg G9K_LOP,G9K_LOP_WCSC+G9K_LOP_TP     ;transparencia
        ret



NEWLINE:
        ld      c, TEXT_X_INIT
        ld      a, b
        cp      TEXT_Y_LIMIT
        jr      z, NL_LIMIT
        inc     b
        ret

NL_LIMIT:
	;call	#c003           ;WAITFORKEYR
        ;we need to think about this ... it mustn't block the main loop
        jr      $
NL_HOOK:
        call	#c006	        ;SHOW_PERGAMINO
        ld      bc, #0107       ; Restauramos BC para que empiece a escribir al principio del pergamino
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
        ld      (TEXT_ATTR), a
        cp      #10
        jr      nz,1f
        G9kWriteReg G9K_LOP,G9K_LOP_WCSC                ;no transparencia
        jr      PRINTSTR
1:
        G9kWriteReg G9K_LOP,G9K_LOP_WCSC+G9K_LOP_TP     ;transparencia
        jr      PRINTSTR

     
CODE_NEWLINE:
        push    hl
        call    NEWLINE
        pop     hl
        inc     hl
        jr      PRINTSTR




; PRINTCHR: Prints char from A at BC coordinates
; Input:  A = Input char, BC = y,x
; Output: DE = Dirección donde está el carácter
; C (Column) coordinate is counted in 6 píxels columns
PRINTCHR:
	push	        af

        ;first DEST X & DEST Y
[3]	sla		b			;dest y  x8
	push	        bc			;preserve b
	;dest x x6
;since 6*A  = 4*A + 2*A we can do it fast
        ld              h,0
        ld              l,c
        add             hl,hl           ;Xx2
        ld              d,h
        ld              e,l             
        add             hl,hl           ;Xx4
        add             hl,de           ;done 6*X

	;DEST X
        ;hl holds pure X coord, but destX is + #0600
        set             1,h
        set             2,h             ; so now hl=hl+#0600
        ex              de,hl           ; save DEST Y on DE

        ; DEST Y
	pop		bc			;restore b		;TODO: this could be optimized!!!
	ld		h,0			;y is above
	ld		l,b			;y
[2]	inc		l			; a little bit of offset on Y (un poco mas abajo) ***************

        ;So now HL = DEST Y , DE = DEST X
        ld              (copy_letter_struct+4),de       ;dst x
        ld              (copy_letter_struct+6),hl       ;dst y

	ld		a,[TEXT_ATTR]
	cp              #10       ;#10 => regular color	
	call		nz,.DRAW_COLORED_RECTANGLE				

	pop		af

        ;now SRC Y and SRC X
;32 characters per row
	sub		' '			;first character is SPACE (ascii 32) after sub is 0
	cp		32			;first row 0-31
	jr		nc,.second_row
	ld		bc,256				;first font row (y=256)
	jr		.cont
.second_row:
	cp		64				;third row?
	jr		nc,.third_row
	ld		bc,256+8	;second row
	sub		32					;
	jr		.cont
.third_row:
	ld		bc,256+8+8	;third row
	sub		64
		
		
.cont:
	push	ix
	;;;;ld		ix,copy_letter_struct
        ;SRC Y
	;setting src y
        ld              (copy_letter_struct+2),bc
	;;;;ld		[ix+2],c
	;;;;ld		[ix+3],b
	;SRC X
        ;src x
[3]	sla		a				;char index x8		
                                                        ;source starts at 512, so let's add 512
	;ld		h,00000010b                      ;extra 512
	;ld		l,a
	;;;;ld		[ix+0],a;l
        ld              (copy_letter_struct+0),a
	;ld		[ix+1],00000010b 

	ld		hl,copy_letter_struct
	call	        G9kCopyXYToXY;#c009;#c000		;DoCopy_plain	;DoCopy		;FARCALL

	pop		ix			;TODO:... check if we should get rid of this
	ret


;HL = DEST Y , DE = DEST X - never mind ...
;A color palette index
.DRAW_COLORED_RECTANGLE:
        ;reusing last bit of copy_letter_struct

	ld	hl,copy_letter_struct+4 
        ld      d,a
[4]     rlca       
        and     #f0
        or      d
	ld	d,a			        ;2 pixels per byte
        ld      e,d
        ;G9kWriteReg G9K_LOP,G9K_LOP_WCSC+G9K_LOP_TP;?????
	jp	G9kDrawFilledBox