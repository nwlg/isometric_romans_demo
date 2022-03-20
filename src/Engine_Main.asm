



; #####                        #####                                   #                              
;#     #   ##   #    # ###### #     # #####   ##   ##### #    #  ####  #        ####   ####  #  ####  
;#        #  #  ##  ## #      #         #    #  #    #   #    # #      #       #    # #    # # #    # 
;#  #### #    # # ## # #####   #####    #   #    #   #   #    #  ####  #       #    # #      # #      
;#     # ###### #    # #            #   #   ######   #   #    #      # #       #    # #  ### # #      
;#     # #    # #    # #      #     #   #   #    #   #   #    # #    # #       #    # #    # # #    # 
; #####  #    # #    # ######  #####    #   #    #   #    ####   ####  #######  ####   ####  #  ####  

GameStatusLogic:

        ld      hl, TickCounter
        inc     (hl)                    ; Incrementa contador de interaciones
                

        call    UpdateControls

        ld      bc,(GameStatus)     ;b SubStatus   c GameStatus

        ld      a, c                ; GameStatus
        call    jumpIndex

		dw		LogicOpening
        dw      LogicMenu
        dw      LogicStartChapter
        dw      LogicGame
		dw		LogicBeforeGameOver
        dw      LogicGameOver





LogicOpening:
        jp      nextStatus
LogicMenu:
        jp      nextStatus
LogicStartChapter:


		call	setup_graphic_mode_and_blitter

		;ei

		;CALL    G9kDisplayEnable

        ;di

		;load palette
		ld		a,16
		ld		c,0
		ld		hl,palette_file
		call	carga_paleta_g9b
		
		G9kWriteReg G9K_SPR_PAL_CTRL,#00					;base palette offset 0
		G9kWriteReg	G9K_CTRL,#82
		
		G9kWriteReg	G9K_BACK_DROP_COLOR,01					;color 1 is always black
															;don't use color 0 as back drop color
															;because it will be text color
		
		ld		a,#c9
		ld		[HINT],a                                ;;;;TODO: remove this

		ld		hl,#1f1f
		ld		b,#1f
		call	set_border_color_to_any_color


        jp      nextStatus


LogicBeforeGameOver:
		jp		GameMain
		

LogicGameOver:
        jp      nextStatus



		/*include		"Engine_LogicPanel.asm"*/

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

;;;;TODO:
/*
getPointerHL2A & GET_WORD_TABLE are very similar, just 
getPointerHL2A  0<=A<=63
GET_WORD_TABLE	0<=A<=256
*/

;hl - table
; a - word index
; ret 
;  de - word  table(A) 
GET_WORD_TABLE:
	ld 		e, a
	ld 		d, 0
	add 	hl, de
	add 	hl, de
	ld 		e, (hl)
	inc 	hl
	ld 		d, (hl)
	ret

;hl - table
; a - byte index
;
; ret 
; 	a  - value byte table(A)
; uses 
;  	de 
GET_BYTE_TABLE:
	ld 		e, a
	ld 		d, 0
	add 	hl, de
	ld 		a, [hl]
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
        





;----------------------------------------------------------------------------
;
; Increment actor speed Y
;
; In:
;   DE = Speed increment
;
;----------------------------------------------------------------------------
AddActorSpeedY:
                    ld      l, (ix+ACTOR.SpeedYdec)
                    ld      h, (ix+ACTOR.SpeedY)
                    add     hl, de
                    ex      de, hl
;----------------------------------------------------------------------------
;
; Set actor speed Y
;
; In:
;    E = Speed Y dec
;    D = Speed Y
;
;----------------------------------------------------------------------------
SetActorSpeedY:
                    ld      (ix+ACTOR.SpeedYdec), e
                    ld      (ix+ACTOR.SpeedY), d
                    ret

;----------------------------------------------------------------------------
;
; Increment actor speed X
;
; In:
;   DE = Speed increment
;
;----------------------------------------------------------------------------
AddActorSpeedX:
                    ld      l, (ix+ACTOR.SpeedXdec)
                    ld      h, (ix+ACTOR.SpeedX)
                    add     hl, de
                    ex      de, hl
;----------------------------------------------------------------------------
;
; Set actor speed X
;
; In:
;    E = Speed X dec
;    D = Speed X
;
;----------------------------------------------------------------------------

SetActorSpeedX:
                    ld      (ix+ACTOR.SpeedXdec), e
                    ld      (ix+ACTOR.SpeedX), d
                    ret

;----------------------------------------------------------------------------
;
; Set actor speed
;
; In:
;   DE = SpeedX
;   HL = SpeedY
;
;----------------------------------------------------------------------------
SetActorSpeed:                                              ; ...
                    call    SetActorSpeedX                  ; DE = Speed X, HL = Speed Y
                    ex      de, hl
                    jr      SetActorSpeedY





;----------------------------------------------------------------------------
;
; Animate actor
;
; Alternates two frames
;
; In:
;    B = Timer mask  
;
;----------------------------------------------------------------------------
Anim2FramesActor:                                           ; ...
                    ld      a, (ix+ACTOR.ANIM_CNT)
                    and     b
                    ret     nz                              ; Do not animate in this iteration

                    ld      a, 1
                    xor     (ix+ACTOR.SpriteId)
                    ld      (ix+ACTOR.SpriteId), a
                    ret
/*
; Alternate 3 in a row frames
;   HL - H escena min   L escena max
;    B = Timer mask
;
;----------------------------------------------------------------------------
Anim3FramesActor:                                           ; ...
                    ld      a, (ix+ACTOR.ANIM_CNT)
                    and     b
                    ret     nz                              ; Do not animate in this iteration

                    ld      a,(ix+ACTOR.SpriteId)
                    cp		l
                    jr		z,.reset
                    inc		(ix+ACTOR.SpriteId)
                    ret
.reset:
					ld      (ix+ACTOR.SpriteId),h
					ret
*/


; Alternate 4 in a row frames
;   HL - H escena min   L escena max
;    B = Timer mask
;
;----------------------------------------------------------------------------
Anim4FramesActor:                                           ; ...
                    ld      a, (ix+ACTOR.ANIM_CNT)
                    and     b
                    ret     nz                              ; Do not animate in this iteration

                    ld		a,(ix+ACTOR.SpriteId)
					ld		b,a
					inc		a
					and		#03
					ld		c,a
					ld		a,b
					and		11111100b
					or		c
					
                    ld      (ix+ACTOR.SpriteId), a
                    ret




; Alternate N in a row frames
;   HL - H escena min   L escena max
;    B = Timer mask
;
;----------------------------------------------------------------------------
AnimNFramesActor:                                           ; ...
                    ld      a, (ix+ACTOR.ANIM_CNT)
                    and     b
                    ret     nz                              ; Do not animate in this iteration

                    ld      a,(ix+ACTOR.SpriteId)
                    cp		l
                    jr		z,.reset
                    inc		(ix+ACTOR.SpriteId)
                    ret
.reset:
					ld      (ix+ACTOR.SpriteId),h
					ret




; This is for 4 directions, 4 frames per direction actors
SetFirstSpriteByDirection:
					ld		a,(ix+ACTOR.enemy_direction)
[2]					rlca
					add		(ix+ACTOR.firstSpriteId)
					ld		(ix+ACTOR.SpriteId),a
					ret



/*
c current
p previous

pc
00	0	
01	1				not p and c
10	0
11	0

1s2TRLDU
00101010 and 11110000 = 00110000   c
						01010000   p  
						10101111   not p
						00100000   not p and c
*/

UpdateControls:
        call    update_controllers_status
		ld		b,a
		and		11110000b			;we care just on triggers, no directions
		ld		d,a					;save for previous_control_status
        ;A current control status
		ld		hl,previous_control_status	;already CPL applied
		and		(hl)
		ld		c,a					;save to mix/OR with direcctions
		ld		a,b
		and		00001111b			;get just directions
		or		c
		ld      (control_status),a

		ld		a,d					;save previous_control_status CPL applied
		cpl		
		ld		(hl),a
        ret





;controls
; directions - cursors or joystick directions
; X or joystick Fire 1  - shooting  
; Y or joystick Fire 2  - use
; S						- extra
;
;


;depends on the next rountine
;	returns 
;	a - 1s2TRLDU			-T joystick trigger 1 (key z), 2 joystick trigger 2 (key x), s key S, 1 is F1

update_controllers_status:
		call	check_8th_keyboard_row					;directions
[4]		rrc		a
		ld		b,a		;save for later  xxxTRDUL
		
		and		#01		;save L
		sla		a
		sla		a		;now 00000L00
		ld		c,a		;save for later
		
		ld		a,b		;again we've got xxxxRDUL. I am interested on leaving 000000DU on a
		srl		a
		and		00000011b
						;we've got 000000DU on a
		or		c		;now we've got 00000LDU
		ld		c,a		;save for later
		
		ld		a,b
		and		00001000b ;we've got 0000R000
		or		c
		;finally		0000RLDU    
		

			
		ld		b,a		;save for later
		call	check_5th_keyboard_row			;check Z X and S
				;1s2T -> f1SZXxxxx
												;ZxXxxxxS
		and		10100001b
		rrca									;SZ0X0000		
		ld		c,a
		res		4,c								;SZ000000
		rrc		c								;0SZ00000
		and		00010000b						;000X0000
		or		c								;0SZX0000
		or		b								;0000RLDU || 0SZX0000 = 0SZXRLDU (just keys)
		ld		b,a								;save for later
		
		call	read_joy_0
		and		00111111b	;we want just 002TRLDU  from joystick		(2 is second trigger)
		or		b			;added 0SZXRLDU from keyboard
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
;	a -			ZxXxxxxS
check_5th_keyboard_row:
		di
		in		a,(#aa)
		and		#f0
		or		5
		out		(#aa),a
		in		a,(#a9)
		ei
		cpl
		
		ret	
	















;/////////////////////////////////////////////////
; ix - character str ptr
draw_character:
		;ix param
		ld		l,[ix+ACTOR.character_tmp_isoX+0]
        ld		h,[ix+ACTOR.character_tmp_isoX+1]
		ld		[isoX],hl

		ld		l,[ix+ACTOR.character_tmp_isoY+0]
        ld		h,[ix+ACTOR.character_tmp_isoY+1]
		ld		[isoY],hl		

		;pintar sprite player
		;isoX & isoY up to date
		push	ix
		;ix param
		call	draw_object
		pop		ix
		;ix param
		jp		update_isometric_tiles_used_by_object











;a 	- scene number
;ix	- character str
;	ret
;		hl - ptr
; 	;;;;;;alters
;	;;;;;;	hl,de
getPTRcharacterScene:
		ld		a,[ix+ACTOR.SpriteId]
.common:		
		ld		hl,scenes_table
		jp	 	getPointerHL2A
		/*
		sla		a			;x2   ; 2 byte per entry

		ld		l,[ix+ACTOR.character_scene_str_ptr+0]
		ld		h,[ix+ACTOR.character_scene_str_ptr+1]
		ld		d,0
		ld		e,a
		add		hl,de
		ld		e,[hl]
		inc		hl
		ld		d,[hl]
		ex		de,hl
		ret
		*/








;check for actors up down left rigth before advancing
; ix - ptr character (player most of the times)
; ret
;	NC - there is NO contact, C - there is contact
check_another_actor_up:
		ld		b,[ix+ACTOR.X]
		ld		a,[ix+ACTOR.Y]
		add		-CHARACTER_SPEED
		ld		c,a
; B = X
; C = Y
; ret
;		NC - there is NO contact, C - there is contact
		jp		ChkPlayerCollisionsToDontStepOnOtherActors



; ix - ptr character (player most of the times)
; ret
;	NC - there is NO contact, C - there is contact
check_another_actor_down:
		ld		b,[ix+ACTOR.X]
		ld		a,[ix+ACTOR.Y]
		add		CHARACTER_SPEED
		ld		c,a
; B = X
; C = Y
; ret
;		NC - there is NO contact, C - there is contact
		jp		ChkPlayerCollisionsToDontStepOnOtherActors



; ix - ptr character (player most of the times)
; ret
;	NC - there is NO contact, C - there is contact
check_another_actor_left:
		ld		c,[ix+ACTOR.Y]
		ld		a,[ix+ACTOR.X]
		add		-CHARACTER_SPEED
		ld		b,a
; B = X
; C = Y
; ret
;		NC - there is NO contact, C - there is contact
		jp		ChkPlayerCollisionsToDontStepOnOtherActors



; ix - ptr character (player most of the times)
; ret
;	NC - there is NO contact, C - there is contact
check_another_actor_right:
		ld		c,[ix+ACTOR.Y]
		ld		a,[ix+ACTOR.X]
		add		CHARACTER_SPEED
		ld		b,a
; B = X
; C = Y
; ret
;		NC - there is NO contact, C - there is contact
		jp		ChkPlayerCollisionsToDontStepOnOtherActors



;A - isoObjectId
; return
;	Zflag -> Z found, NZ not found
checkIfIdOnList:
		push	hl
		ld		l,(ix+ACTOR.backgroundCollisionListPtr+0)
		ld		h,(ix+ACTOR.backgroundCollisionListPtr+1)
		ld		c,(hl)
		inc		hl
		ld		b,0
		;a ready
		cpir
		pop		hl
		ret





;CHARACTER.X & CHARACTER.Y must be ready
; ix - ptr character
;ret 
;		a!=1 true, a==0 false
character_can_move_up:
		ld		a,[ix+ACTOR.Y]
		sub		(CHARACTER_2D_WIDTH_HEIGHT/2)+CHARACTER_SPEED
		jp		c,move_false
		ld		l,a
		ld		a,[ix+ACTOR.X]
		sub		CHARACTER_2D_WIDTH_HEIGHT/2
		ld		h,a
		;hl ready
		call	get2DtileIdAtXpxYpx
		;hl is not modified
		;inc		a
		call	checkIfIdOnList ;Z found , NZ not found
		jp		nz,move_false
		
		ld		a,[ix+ACTOR.X]
		;hl ready
		add		CHARACTER_2D_WIDTH_HEIGHT/2
		ld		h,a

		call	get2DtileIdAtXpxYpx
		;hl is not modified
		;inc		a
		call	checkIfIdOnList ;Z found , NZ not found		
		jp		nz,move_false
move_true:
		ld		a,1
		ret
move_false:
		xor		a
		ret




character_can_move_down:
		ld		a,[ix+ACTOR.Y]
		add		(CHARACTER_2D_WIDTH_HEIGHT/2)+CHARACTER_SPEED
		jp		c,move_false
		ld		l,a
		ld		a,[ix+ACTOR.X]
		sub		CHARACTER_2D_WIDTH_HEIGHT/2
		ld		h,a
		
		call	get2DtileIdAtXpxYpx
		;hl is not modified
		;inc		a
		call	checkIfIdOnList ;Z found , NZ not found		
		jp		nz,move_false
		
		ld		a,[ix+ACTOR.X]
		add		CHARACTER_2D_WIDTH_HEIGHT/2
		ld		h,a

		call	get2DtileIdAtXpxYpx
		;hl is not modified
		;inc		a
		call	checkIfIdOnList ;Z found , NZ not found		
		jp		nz,move_false
		jp		move_true





character_can_move_right:
		ld		a,[ix+ACTOR.X]
		add		(CHARACTER_2D_WIDTH_HEIGHT/2)+CHARACTER_SPEED
		jp		c,move_false
		ld		h,a
		ld		a,[ix+ACTOR.Y]
		sub		CHARACTER_2D_WIDTH_HEIGHT/2
		ld		l,a
		
		call	get2DtileIdAtXpxYpx
		;hl is not modified
		;inc		a
		call	checkIfIdOnList ;Z found , NZ not found		
		jp		nz,move_false
		
		ld		a,[ix+ACTOR.Y]
		add		CHARACTER_2D_WIDTH_HEIGHT/2
		ld		l,a

		call	get2DtileIdAtXpxYpx
		;hl is not modified
		;inc		a
		call	checkIfIdOnList ;Z found , NZ not found		
		jp		nz,move_false
		jp		move_true




character_can_move_left:
		ld		a,[ix+ACTOR.X]
		sub		(CHARACTER_2D_WIDTH_HEIGHT/2)+CHARACTER_SPEED
		jp		c,move_false
		ld		h,a
		ld		a,[ix+ACTOR.Y]
		sub		CHARACTER_2D_WIDTH_HEIGHT/2
		ld		l,a
		
		call	get2DtileIdAtXpxYpx
		;hl is not modified
		;inc		a
		call	checkIfIdOnList ;Z found , NZ not found		
		jp		nz,move_false
		
		ld		a,[ix+ACTOR.Y]
		add		CHARACTER_2D_WIDTH_HEIGHT/2
		ld		l,a

		call	get2DtileIdAtXpxYpx
		;hl is not modified
		;inc		a
		call	checkIfIdOnList ;Z found , NZ not found		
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
;		hl,de
addObjectQueueIsoCoord:
		push	ix
		ld		a,[ix+ACTOR.character_scene_queue]			;move current to last
		ld		[ix+ACTOR.character_scene_queue+1],a

		ld		a,[ix+ACTOR.SpriteId]			;set new current
		ld		[ix+ACTOR.character_scene_queue],a


		push	ix
		ld		de,ACTOR.character_prev_Isopx_X_queue
		add		ix,de
		ld		l,[ix+0]
		ld		h,[ix+1]
		ld		[ix+2],l
		ld		[ix+3],h	;shift
		
		ld		hl,[isoX]
		ld		[ix+0],l
		ld		[ix+1],h
				

		pop		ix		
		ld		de,ACTOR.character_prev_Isopx_Y_queue
		add		ix,de
		ld		l,[ix+0]
		ld		h,[ix+1]
		ld		[ix+2],l
		ld		[ix+3],h	;shift
		
		ld		hl,[isoY]
		ld		[ix+0],l
		ld		[ix+1],h
		pop		ix
		ret







init_player_variables:
		;TODO there are many better ways to do this
		;ld		ix,player
		;ld		[ix + ACTOR.id],PROTA_ID
		;ld		[ix + ACTOR.X],3*16 -8
		;ld		[ix + ACTOR.Y],8*16 -8
		;ld		[ix + ACTOR.SpriteId],SCENE_PLAYER_0
		set		3,[ix + ACTOR.ControlFlags]	;set player controlled
		
		ret


update_player_scene:
		ld		a,(ix+ACTOR.advancing)
		or		a
		ret		z
/*		
		ld		a,(player+ACTOR.enemy_direction)
		call	jumpIndex

		dw	    .PlayerSceneRight
		dw		.PlayerSceneDown
		dw	    .PlayerSceneLeft
		dw	    .PlayerSceneUp

.PlayerSceneRight:
		ld		hl,#0407
		jr		1f
.PlayerSceneDown:
		ld		hl,#080B
		jr		1f
.PlayerSceneLeft:
		ld		hl,#0C0F
		jr		1f
.PlayerSceneUp:	
		ld		hl,#0003
1:
		ld		b,3
		jp		AnimNFramesActor
*/

        ld      b,3
        jp      Anim4FramesActor




update_player_variables:
		ld		a,(playerDying)
		or		a
		ret		nz

		;ld		a,(conversation_on)
		;or		a
		;ret		nz

		ld		ix,player

		;inc     (ix+ACTOR.ANIM_CNT)			;RunEnemyLogic does already this
		ld		(ix+ACTOR.advancing),0		;didn't advance yet

/*
		;no this is in update_player_scene

		ld		b,3
		call	Anim2FramesActor
*/



		;ld		ix,player
		;call	update_controllers_status
		ld		a,(control_status)
		;	a - 1s2TRLDU

		;bit		5,a
		;jr.		nz,.use ;we check for use on ChkPlayerCollisions at the moment
		bit		4,a
		jr.		nz,.fire
		bit		0,a
		jp		nz,.up
		bit		1,a
		jp		nz,.down
		bit		2,a
		jp		nz,.left
		bit		3,a
		jp		nz,.right
		ret		z
.use:



.fire:

		ld		a,(laser+ACTOR.id)
		or		a
		ret		nz

		ld		hl,can_shoot
		ld		a,(hl)
		or		a
		ret		z

		dec		(hl)


		ld		a,(ix+ACTOR.enemy_direction)
		ld		(parameter_0),a
		ld		c,WEAPONLASER_ID
		ld		h,(ix+ACTOR.X)
		ld		l,(ix+ACTOR.Y)	
		ld		iy,laser
		jp		AddFixedActor			


.right:
		xor		a
		ld		[player_controller_direction],a
		call	character_can_move_right
		or		a
		jp		z,check_previous_direction_and_set_starting_scene
		;ix
		call	check_another_actor_right
		ret		c

		ld		a,[ix + ACTOR.X]
[CHARACTER_SPEED]		inc		a
		ld		[ix + ACTOR.X],a
.end:		
		inc		[ix+ACTOR.advancing]
		jp		check_previous_direction_and_set_starting_scene

.up:
		ld		a,3
		ld		[player_controller_direction],a
		call	character_can_move_up
		or		a
		jp		z,check_previous_direction_and_set_starting_scene
		;ix
		call	check_another_actor_up
		ret		c

		ld		a,[ix + ACTOR.Y]
[CHARACTER_SPEED]		dec		a
		ld		[ix + ACTOR.Y],a		
		jp		.end
		
.down:
		ld		a,1
		ld		[player_controller_direction],a
		call	character_can_move_down
		or		a
		jp		z,check_previous_direction_and_set_starting_scene
		;ix
		call	check_another_actor_down
		ret		c


		ld		a,[ix + ACTOR.Y]
[CHARACTER_SPEED]		inc		a
		ld		[ix + ACTOR.Y],a
		jp		.end
		
.left:
		ld		a,2
		ld		[player_controller_direction],a
		call	character_can_move_left
		or		a
		jp		z,check_previous_direction_and_set_starting_scene
		;ix
		call	check_another_actor_left
		ret		c

		ld		a,[ix + ACTOR.X]
[CHARACTER_SPEED]		dec		a
		ld		[ix + ACTOR.X],a
		jp		.end
		

; check [player_controller_direction] and [ix+ACTOR.enemy_direction]
;updates ACTOR.enemy_direction and ACTOR.SpriteId
check_previous_direction_and_set_starting_scene:
		ld		a,[player_controller_direction]
		cp		[ix+ACTOR.enemy_direction]
		ret		z

        ld      (ix+ACTOR.enemy_direction),a
        jp     SetFirstSpriteByDirection




;isoX & isoY must be up to date	
;ix - character str ptr
update_player_scroll:
;[pxCartX] - CHARACTER.X
;[pxCartY] - CHARACTER.Y
; ret
;	[isoX][isoY] px
		ld		a,[player+ACTOR.X]
		ld		[pxCartX],a
		ld		a,[player+ACTOR.Y]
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

		;ld		[scrollViewPortX],hl
		ld		[tmpscrollX],hl



		;;;;;;;;;;;;;;;;;;; Y
			
		ld		hl,[isoY]
		ld		a,l	
		cp		105-22						;it doesn't matter if isoY is in the second buffer page !!!
		jp		nc,.greater_than_105
		; X < 105
		xor		a
		jp		.assign_scrollViewPortY
		
.greater_than_105:		
		cp		149+22+16
		jp		nc,.greater_than_149
		; 105 < x < 149
		sub		105-22
		jp		.assign_scrollViewPortY
		
.greater_than_149:		
		; x > 149
		ld		a,104   ;88;44;+22
		
.assign_scrollViewPortY:		
		;ld		[scrollViewPortY],a
		ld		[tmpscrollX+2],a
		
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
		

/***********************************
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

 
		;;;;;;;;;;;;;;ld		a,[ix+ACTOR.character_scene_number]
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
		ld		l,[ix+5];[ix+6]
		ld		h,0;[ix+7]
		ld		[iy+10],l
		ld		[iy+11],h
		;width
		ld		l,[ix+4]
		;ld		h,0;[ix+5] ;already 0
		ld		[iy+8],l
		ld		[iy+9],h

		ld		hl,copy_generic_struct
		jp		G9kCopyXYToXY
		;jp		PerformCopyCheckingOnQueue
************************************************************************/
;[isoX][isoY]
;ix - character str 
draw_object:

		call	getPTRcharacterScene
		push	hl					
		pop		ix					;pointing at sprite scene str


		ld		iy,copy_generic_struct
		;destX
		ld		hl,[isoX]		
		ld		[iy+4],l
		ld		[iy+5],h

		;srcX
		ld		l,[ix+0]		
		ld		h,[ix+1]
		ld		[iy+0],l
		ld		[iy+1],h

		;width
		ld		l,[ix+4]
		ld		h,0
		ld		[iy+8],l
		ld		[iy+9],h


		;destY
		ld		hl,[isoY]		
		;h bit 7 determines clipping
		bit		7,h
		jr.		nz,.clipping
		
		ld		[iy+6],l
		ld		[iy+7],h

		;srcY
		ld		l,[ix+2]
		ld		h,[ix+3]		
		ld		[iy+2],l
		ld		[iy+3],h		
		;height
		ld		l,[ix+5]
		ld		h,0
		ld		[iy+10],l
		ld		[iy+11],h

		ld		hl,copy_generic_struct
		jp		G9kCopyXYToXY
		
		

.clipping:		
		;force destY 0
		ld		[iy+6],0
		ld		[iy+7],0

		ld		a,l				; negative destY
		neg
		
		ld		b,a				; save for later

		;height
		ld		l,[ix+5]
		ld		h,0
		
		ld		d,0
		ld		e,a
		xor		a				;clear carry flag
		sbc		hl,de			;substract height		
		ld		[iy+10],l
		ld		[iy+11],h


		;srcY
		ld		a,b
		ld		l,[ix+2]
		ld		h,[ix+3]	
		call	ADD_HL_A		; a little bit down coord (larger value)	
		ld		[iy+2],l
		ld		[iy+3],h		
	

		ld		hl,copy_generic_struct
		jp		G9kCopyXYToXY		




;[isoX][isoY]
;a - ACTOR.character_scene_queue value (+0 or +1)
;ix - character str  ... ix.character_scene_prev will be used
restore_object_background:
		ld		iy,copy_generic_struct
		;destX
		ld		hl,[isoX]		
		ld		[iy+4],l
		ld		[iy+5],h

;
;			calculations for srcX
; 186       000 10111010 b			511		001 11111111b
; 698       010 10111010 b		   1023		011 11111111b
;1210		100 10111010 b         1535		101 11111111b
;											--k kkkkkkkkb   k=keep --force	
;										00000 001 and
;										00000 100 or

;		ld	hl,16bits value
;		rrc h			;bit0 on Carry
;		ld		a,0000 0010b
;		rl		a
;
;
		;srcX
		ld		[iy+0],l
		rrc		h			;save bit0 on Carry
		ld		h,00000010b
		rl		h
		ld		[iy+1],h


		;A is an input parameter
;a 	- scene number
;ix	- character str
;	ret
;		hl - ptr
; 	alters
;		hl,de
		call	getPTRcharacterScene.common
		push	hl
		pop		ix		;points at player_scene_1 for example


		;width									
		ld		e,[ix+4]
		ld		d,0
		ld		[iy+8],e
		ld		[iy+9],d


		;destY
		ld		hl,[isoY]
		;h bit 7 determines clipping
		bit		7,h
		jr.		nz,.clipping

		ld		[iy+6],l
		ld		[iy+7],h
		;srcY
		ld		h,#00				;pag 4 (static background from Y=768)
		ld		[iy+2],l
		ld		[iy+3],h


		;height
		ld		l,[ix+5]
		ld		h,0
		ld		[iy+10],l
		ld		[iy+11],h


		ld		hl,copy_generic_struct
		jp		G9kCopyXYToXY	
		
.clipping:
		;destY
		;;;;ld		c,a
		ld		a,l				; negative destY
		neg		
		ld		e,a				; save for later
		
		ld		[iy+6],0
		ld		[iy+7],0
		;srcY
		ld		[iy+2],0
		ld		[iy+3],0

		;height
		ld		l,[ix+5]
		ld		h,0
		
		ld		d,0
		; e ready
		xor		a				;clear carry flag
		sbc		hl,de			;substract height		
		ld		[iy+10],l
		ld		[iy+11],h


		ld		hl,copy_generic_struct
		jp		G9kCopyXYToXY			









/*
;[isoX][isoY]
;a - ACTOR.character_scene_queue value (+0 or +1)
;ix - character str  ... ix.character_scene_prev will be used
restore_object_background:
		ld		iy,copy_generic_struct
		;destX
		ld		hl,[isoX]		
		ld		[iy+4],l
		ld		[iy+5],h

;
;			calculations for srcX
; 186       000 10111010 b			511		001 11111111b
; 698       010 10111010 b		   1023		011 11111111b
;1210		100 10111010 b         1535		101 11111111b
;											--k kkkkkkkkb   k=keep --force	
;										00000 001 and
;										00000 100 or

;		ld	hl,16bits value
;		rrc h			;bit0 on Carry
;		ld		a,0000 0010b
;		rl		a
;
;
		;srcX
		ld		[iy+0],l
		rrc		h			;save bit0 on Carry
		ld		h,00000010b
		rl		h
		ld		[iy+1],h

		;destY
		ld		hl,[isoY]		
		ld		[iy+6],l
		ld		[iy+7],h
		;srcY
		;ld		hl,ISO_BACKGROUND_SAVE_SCRATCH_AREA
		ld		h,#00;#03			;pag 4 (static background from Y=768)
		ld		[iy+2],l
		ld		[iy+3],h

		;A is an input parameter

;a 	- scene number
;ix	- character str
;	ret
;		hl - ptr
; 	alters
;		hl,de
		call	getPTRcharacterScene.common
		push	hl
		pop		ix		;points at player_scene_1 for example


		;height
		ld		l,[ix+5];[ix+6]
		ld		h,0;[ix+7]
		ld		[iy+10],l
		ld		[iy+11],h

		;width
		ld		e,[ix+4]
		ld		d,h;[ix+5]
		ld		[iy+8],e
		ld		[iy+9],d

		ld		hl,copy_generic_struct
		jp		G9kCopyXYToXY	
		;jp		PerformCopyCheckingOnQueue
*/





;[isoX] input & output
updateIsoCoordDependingOnWritingPage:
		ld		a,(current_page_writting)
		or		a
		ld		a,[isoX+1]
		jr		z,.resetbit
;.setbit			
		set		1,a
		jr		1f
.resetbit:
		res		1,a
1:
		ld		[isoX+1],a
		ret

/*
;[isoY] input & output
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
*/




/*
//Cartesian to isometric:
isoX = cartX - cartY;
isoY = (cartX + cartY) / 2;


//Isometric to Cartesian:
cartX = (2 * isoY + isoX) / 2;
cartY = (2 * isoY - isoX) / 2;

*/




;[pxCartX] - CHARACTER.X
;[pxCartY] - CHARACTER.Y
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
;[pxCartX] - CHARACTER.X
;[pxCartY] - CHARACTER.Y
;IX - character str
; ret
;	[isoX][isoY] px
;	ix - ptr character current scene
getObjectIsoFrom2dPx:
	
	call	getObjectIsoFrom2dPxNoSceneCorrection

	;save isoY without applying scene correction
	;this is used for Y on screen sorting at INICIA_LISTA_ORDEN_IMPRESION_SPRITES_y_el_resto
	ld		bc,[isoY]
	ld		[ix+ACTOR.character_tmp_isoY_center+0],c
	ld		[ix+ACTOR.character_tmp_isoY_center+1],b

	push	hl ;*

	
	;;;;;;;;ld		a,[ix+ACTOR.character_scene_number]
	;;;;;;;;;a 	- scene number
;ix	- character str
;	ret
;		hl - ptr
; 	alters
;		hl,de	
	call	getPTRcharacterScene
	push	hl
	pop		ix
	

	pop		hl;*
	
	ld		c,[ix+6];[ix+8]
	ld		b,#ff;[ix+9]
	add		hl,bc
	ld		[isoX],hl
	
	ld		hl,[isoY]
	ld		c,[ix+7];[ix+10]
	;ld		b,[ix+11]
	add		hl,bc
	ld		[isoY],hl
	
	ret













copyFirstVRAMBufferToSecondAndThirdVRAMBuffer:
		ld		hl,vram_first_buffer_to_second_buffer
		ld		de,copy_generic_struct
		ld		bc,12
		ldir
		ld		hl,copy_generic_struct
		call	G9kCopyXYToXY			
		;call	PerformCopyCheckingOnQueue

		ld		hl,vram_first_buffer_to_third_buffer
		ld		de,copy_generic_struct
		ld		bc,12
		ldir

		ld		hl,copy_generic_struct
		jp		G9kCopyXYToXY			
		;jp		PerformCopyCheckingOnQueue

		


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
	;di
	;call	PerformCopyCheckingOnQueue
	;ei
	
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






;[player+CHARACTER.X][player+CHARACTER.Y] must be up to date
; ix - character str 
;
;CHECK ON DOCUMENTATION FOLDER (ISOQUETILESACTUALIZAR.ODT)
update_isometric_tiles_used_by_object:

		;calc isoX/isoY from 2d centered location of the character CHARACTER.X CHARACTER.Y
		ld		a,[ix+ACTOR.X]
		ld		[pxCartX],a
		ld		a,[ix+ACTOR.Y]
		ld		[pxCartY],a
		
		;ix poiting at character str
		call	getObjectIsoFrom2dPx
		;ix pointing at character current scene

		ld		a,[isoY+1]
		inc		a			;ff?
		jr		nz,1f
		ld		hl,0
		ld		[isoY],hl
1:
		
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
	ld		b,0;[ix+5]		;scene width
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
	ld		c,[ix+5];[ix+6]
	;ld		b,;already 0 [ix+7]		;scene height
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
	;ld		[ix+5],h

		ld		a,(current_page_writting)
		or		a
		jr		z,.resetbit
;.setbit			
		set		1,h
		jr		1f
.resetbit:
		res		1,h
1:
		ld		[ix+5],h



	;dst y
	ld		a,[isoY]
	ld		[ix+6],a
	/*;;;;;;LETS CHECK CURRENT PAGE
	ld		a,[current_page_writting]
	and		#01	*/
	xor		a
	ld		[ix+7],a
	
	;let's copy !!!! COPY TIME!!!
	ld		hl,copy_generic_struct
	call	G9kCopyXYToXY	
	;call	PerformCopyCheckingOnQueue

	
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
;ix - copy struct (copy_generic_struct for example). Width and height must be set already
; paints tile id from 2dmap[cartX,cartY] to vram[[isoX+256,isoY]
paint_floor_tile:
	push	hl
	
	;hl contains the table base
	ex		de,hl			;??????????????????????????????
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
	add		hl,de			;offset plus table base
	ld		a,[hl]			;a holds tile id!


;it's going to be 4 tiles 2x2 16x8 tiles
	ld		hl,floorIso2VRAMMap
[2]	sla		a					; ax4
	call	ADD_HL_A
	;next 4 bytes are 16x8 tile id on VRAM
	
	ld		a,[hl]
	push	hl
	call	paintFloorIsoTile
	pop		hl
	inc		hl

	ld		a,[hl]
	push	hl
	ld		de,16
	ld		hl,[isoX]
	add		hl,de
	ld		[isoX],hl
	call	paintFloorIsoTile
	pop		hl
	inc		hl

	ld		a,[hl]
	push	hl
	ld		de,8
	ld		hl,[isoY]
	add		hl,de
	ld		[isoY],hl
	ld		de,-16
	ld		hl,[isoX]
	add		hl,de
	ld		[isoX],hl
	call	paintFloorIsoTile
	pop		hl
	inc		hl

	ld		a,[hl]
	ld		de,16
	ld		hl,[isoX]
	add		hl,de
	ld		[isoX],hl
	call	paintFloorIsoTile

	pop		hl
	ret





paintFloorIsoTile:
	ld		b,a				;save for later
	;srcX
	and		00001111b		; mod 16
	ld		h,0
	ld		l,a
[4]	add		hl,hl			;*16 (whole tile width)
	ld		[ix+0],l
	ld		[ix+1],h	
	
	;srcY
[4]	srl		b				;/16	;use b
	ld		h,0
	ld		l,b
[3]	add		hl,hl			;*8 (whole tile height)
	inc		h				;+256 (tiles image starts from 256)
	ld		[ix+2],l
	ld		[ix+3],h	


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
	jp		G9kCopyXYToXY











;a to bc (extend sign)
;inputs:  a  - 8-bit signed number
;outputs: bc - same 16-bit signed number
AtoBCextendendsign:
	ld c,a
	rlca		; or rla
	sbc a,a
	ld b,a
	ret





;ix - character str ptr
restore_character_previous_background:
		ld		l,[ix + ACTOR.character_prev_Isopx_X_queue+2+0]
		ld		h,[ix + ACTOR.character_prev_Isopx_X_queue+2+1]
		ld		[isoX],hl

		ld		l,[ix + ACTOR.character_prev_Isopx_Y_queue+2+0]
		ld		h,[ix + ACTOR.character_prev_Isopx_Y_queue+2+1]
		ld		[isoY],hl

		ld		a,[ix + ACTOR.character_scene_queue+1]			;regular operation
		jp		restore_object_background





;ix - character str ptr
save_character_background_about_to_be_painted_by_software_sprite:
		ld		a,[ix + ACTOR.X]
		ld		[pxCartX],a
		ld		a,[ix + ACTOR.Y]
		ld		[pxCartY],a
		push	ix
		call	getObjectIsoFrom2dPx					;calculate IsoCoord
		call	updateIsoCoordDependingOnWritingPage	;apply current page to IsoCoord
		;isoX & isoY up to date
		pop		ix
		call	addObjectQueueIsoCoord					;save on queue for later restoring use		
/*
		;iso coords ready
		ld		a,[current_page_writting]
		ld		b,a
		;b ready
		push	ix
		call	save_background_object
		pop		ix

*/		
		;save current player	isoX isoY 
		ld		hl,[isoX]
		ld		[ix+ACTOR.character_tmp_isoX+0],l
        ld		[ix+ACTOR.character_tmp_isoX+1],h
		ld		hl,[isoY]
		ld		[ix+ACTOR.character_tmp_isoY+0],l
        ld		[ix+ACTOR.character_tmp_isoY+1],h
		ret












;it's sorting by ACTOR.character_tmp_isoY_center
; be aware that's the real centre (it doesn't depend on scene (height!))
; so no sorting by character_tmp_isoY
INICIA_LISTA_ORDEN_IMPRESION_SPRITES_y_el_resto:
	ld		a,#FF
	;ld		[LISTA_ORDEN_IMPRESION_SPRITES],a
	ld		[LISTA_ORDEN_IMPRESION_SPRITES+1],a	  

	ld 		ix, player
	ld		d,0				;indice


.loop:	
	;first we check if end of actors list and if first one (prota) is not present
	ld		b,[ix+ACTOR.id]
	inc		b				;Z if id was #ff (no actor id #ff is possible)
	ret		z				;exit if end of actors list found
	dec		b				;is it 0?
	jr.		z,.nextitem


	ld		iy, LISTA_ORDEN_IMPRESION_SPRITES
    ;ld		a,[ix+ACTOR.character_tmp_isoY]       ;A = actor Y ;NO!!!! this is wrong
												  ; because it's top left and depends on actor scene!
	ld		a,[ix+ACTOR.character_tmp_isoY_center]	;better from its center or base
													;this is updated on getObjectIsoFrom2dPx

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
    ld 		bc, ACTOR
    add 	ix, bc
    inc		d				;next index

	jr.		.loop
							;FIN !!!

	
.findelista_inserta_alfinal:
	ld		[iy+0],a;b		;coord y
	ld		[iy+1],d		;index
	;ld		[iy+2],#ff		;marcamos final de lista
	ld		[iy+3],#ff		;marcamos final de lista	
	jp		.nextitem






















vram_first_buffer_to_second_buffer:
		dw		0,0
		dw		512,0
		dw		512,256

vram_first_buffer_to_third_buffer:
		dw		0,0
		dw		1024,0
		dw		512,256



bitmap_vram_isometric_tiles_block:
		dw		0,256		;y below vram double buffer 0
		dw		256,128		;width & height
bitmap_vram_sprites_block:
		dw		256,256		;y below vram double buffer 1
		dw		256,256		;width & height
bitmap_vram_sprites_block2:
		dw		512,256		;y below vram double buffer 1
		dw		112,46		;width & height



vram_doublebuffer_clean_512x256_block:
		dw		0,0		
		dw		512,256		;width & height

vram_panel_clean_210x49_block:
		dw		AVATAR_X_VRAM, 5		
		dw		210+6+18+6,49		;width & height


vram_panel0_256x60_block:
		;dw		0,1280		
		;dw		256,82		;width & height
		dw		1536,0
		dw		256,60		;width & height

vram_font_location_256x96:
		dw		FONT_START_X,256		;x,y
		dw		256,96		;width & height

vram_avatars_mainlocation_256x32_block:
		dw		1536,64
		dw		256,32		;width & height






bitmap_vram_isometric_tiles:
		;	byte first page, byte last page
		;   word bytes last page
		;db	2, 9
		;dw	#4000

		db	2,2
		dw	#4000

bitmap_vram_sprites:
		db	18,19
		dw	#4000
bitmap_vram_sprites2:
		db	20,20
		dw	sprite_1_0_end - #8000



panel0:
		db	4, 4
		dw	panel0_end - #8000

font_info:
		db	8,8
		dw	font_end - #8000

avatars:
		db	5,5
		dw	avatars_end-avatars_start






init_mem:
		SetASCII16Bank2 5
        ld      hl,memory_initial_values
        ld      de,mem_start
        ld      bc,mem_end - mem_start
        ldir    
		SetASCII16Bank2 1
        ret


