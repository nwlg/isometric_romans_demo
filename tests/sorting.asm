		output "sorting.bin"




	db	#fe											;cabecera de ficheros que serán cargados con BLOAD desde basic
	dw	START
	dw	END
	dw	START
	
	
	
	
	org		#8100	
START:


INICIA_LISTA_ORDEN_IMPRESION_SPRITES_y_el_resto:
	ld		a,#FF
	;ld		[LISTA_ORDEN_IMPRESION_SPRITES],a
	ld		[LISTA_ORDEN_IMPRESION_SPRITES+1],a	  
	ld 		ix, PRINCIPAL_SPR
	ld		d,0				;indice

.loop:	
	ld		iy, LISTA_ORDEN_IMPRESION_SPRITES
    ld		a,[ix+0]                ;A = actor Y
    
.loop_busqueda_enlistaordenada:
    ld		b,[iy+1]        ;actor index will never be #FF
    inc     b
    jp		z,.findelista_inserta_alfinal
    ;no es fin de lista... vamos buscando
    cp		[iy]					;o sea,... current sprite Y(A)<previa Y de sprite ya procesado antes ([iy]) => si Y current sprites es = o > NC
    ;si C, hay que insertar [b,d] (y mover todos los siguientes hasta el final de lista]
    jp		c,.encontrado_mueve_lista
	;NC=> sigue buscando
[2]	inc		iy				;siguiente iy
	jp		.loop_busqueda_enlistaordenada	

.encontrado_mueve_lista:    
	;push	de		;save d
    ld      l,d
.continua_moviendo:	
	ld		c,[iy+0]		;save coord y
	ld		e,[iy+1]		;save index	
	ld		[iy+0],a;b		;coord y
	ld		[iy+1],d		;index	
	ld		a,c
	ld		d,e
[2]	inc		iy
	ld		b,[iy+1]
	inc		b				;Z if a was #ff. fin de lista
	jp.		nz,.continua_moviendo
	;con un #ff hemos topado. Pon lo ultimo y fin
	ld		[iy+0],a;b		;coord y
	ld		[iy+1],d		;index	
	;ld		[iy+2],#ff		;fin de lista
	ld		[iy+3],#ff		;fin de lista
	;pop		de
    ld      d,l

.nextitem     
    ld 		bc, BYTES_SPR
    add 	ix, bc
    inc		d				;next index
    ld		b,[ix]
    inc		b				;Z is a was #ff
    jr		nz,.loop
    ld		b,[ix+1]
    inc		b
    jp		nz,.loop
	ret						;FIN !!!

	
.findelista_inserta_alfinal:
	ld		[iy+0],a;b		;coord y
	ld		[iy+1],d		;index
	;ld		[iy+2],#ff		;marcamos final de lista
	ld		[iy+3],#ff		;marcamos final de lista	
	jp		.nextitem






PRINCIPAL_SPR:      //lista estructuras actors, size per actor = 3
	;altura, otros datos (2 byts)
;0
    db  10
    dw  #0000   

;1
    db  40
    dw  #0000
;2
    db  05
    dw  #0000
;3
    db  10
    dw  #0000
;4
    db  50
    dw  #0000

    dw  #ffff       ;marca de final de lista


MAXSPRITES      equ         5
BYTES_SPR       equ         3 ;actor structure size

LISTA_ORDEN_IMPRESION_SPRITES	ds	2*(MAXSPRITES+1),#00	; y, actor index. Actor index will never be #ff		
								db	#ff		;tope superior de lista
								db	#ff     ;realemente sólo se mira este byte si es #ff... el anterior no marca final de lista

    
END:
