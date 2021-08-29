


;banners by figlet
;figlet -w 160 -f banner text


ENEMY_1_ID                  equ     1
WEAPONLASER_ID              equ     2
ENEMY_3_ID                  equ     3









;   #                  #######                            
;  # #   #####  #####  #       #    # ###### #    # #   # 
; #   #  #    # #    # #       ##   # #      ##  ##  # #  
;#     # #    # #    # #####   # #  # #####  # ## #   #   
;####### #    # #    # #       #  # # #      #    #   #   
;#     # #    # #    # #       #   ## #      #    #   #   
;#     # #####  #####  ####### #    # ###### #    #   #   


;C -  Actor ID
;HL - H=X,L=Y 2D location
; return
;   iy - ptr actor str
AddEnemy:
		;search iy on actors for space
		ld		iy,actors
		ld		de,ACTOR
.loop:
		ld		a,(iy)
        inc     a           ;#FF?
		or      a
        ret     z
        dec     a           ;0? free?
		jp		z,.add_enemy1   ;free slot found!
        add		iy,de
        jp      .loop


.add_enemy1:

		ld		[iy + ACTOR.id],c
		;ld		a,3*16 -8		
		ld		[iy + ACTOR.X],h
		;ld		a,8*16 -8
		ld		[iy + ACTOR.Y],l
		
        /*
		;;;calculate		
		call	search_for_scratch_x_buffer
        ld      (hl),1      ;tag it!
		ld		h,0
		ld		l,b
		;hlx32	sprite fixed witdth at the moment...16px x 2 
[5]		add		hl,hl
		ld		[iy + ACTOR.character_scratch_x+0],l
		ld		[iy + ACTOR.character_scratch_x+1],h
*/
		;;;;take from table based on enemy ID
		ld		a,c
		;;;ld		hl,actor_scenes_by_id
		;;;call	getPointerHL2A
		;ld		hl,player_scenes
		;;;ld		[iy + ACTOR.character_scene_str_ptr+0],l
		;;;ld		[iy + ACTOR.character_scene_str_ptr+1],h		
		;;;ld		a,SCENE_CHANGE_MAX_DELAY                                    ;;;;TODO:it could be done by InitEnemy_X
		;;;ld		[iy + ACTOR.character_scene_change_delay],a
		xor		a
		;ld		[iy + ACTOR.character_scene_number],a
		ld		[iy + ACTOR.Moving],a								;default is not moving
		ld		[iy + ACTOR.ControlFlags],a							;clean flags

        ;set logic ptr
        ld      hl,logic_enemy_by_id_table
        ld      a,c
		call	getPointerHL2A   
        ld		[iy + ACTOR.update_logic_ptr+0],l
        ld		[iy + ACTOR.update_logic_ptr+1],h



        ;init actor
        ld      hl,init_enemy_by_id_table
        ld      a,c
		call	getPointerHL2A        
        push    ix      ;(****)
        
        push    iy
        pop     ix

        ld      de,.return_address
        push    de
        jp      (hl)

.return_address:


    	;
		;------------------------------
		;save backgrounds (both pages) which enemy is going to be drawn & write enemy on both pages
		ld		a,[ix+ACTOR.X]
		ld		[pxCartX],a
		ld		a,[ix+ACTOR.Y]
		ld		[pxCartY],a
		;;;ld		ix,enemy1
        push    ix
		call	getObjectIsoFrom2dPx
		;[isoX][isoY] ready ... beware of the current page!!!
		pop     ix
        


		ld		a,(current_page_writting)
		and		#01
		ld		b,a
		ld		[isoY+1],a	;higher byte top or low page

		call	addObjectQueueIsoCoord


/*		ld		a,[isoY]
		ld		h,#01
		ld		l,a
		ld		[isoY],hl			;save sprite second page on double buffer
*/
		ld		a,b
		cpl
		and		#01
		ld		[isoY+1],a	;higher byte top or low page, the other page		

		call	addObjectQueueIsoCoord

        pop     ix      ;(****)
		ret







/*

;search for a free slot at scratch_area_x_management
; return 
;    b - index  (multiply by double with (32?))
search_for_scratch_x_buffer:
		ld		hl,scratch_area_x_management+1
		ld		b,1								;first position is reserved for the prota
.loop:		
		xor		a
		cp		(hl)
		ret		z		; found
		inc		hl
		inc		b
		ld		a,b
		cp		MAX_ACTORS
		ret		z		; not found
		jr.		.loop

*/




update_enemy_logic:
		ld		ix,laser;actors
.loop:
		ld		a,(ix)
		inc		a					;#ff? end of the list?
		ret		z
		bit		7,(ix+ACTOR.ControlFlags)	;it's being killed?
		jr		nz,1f
		dec		a					; if originally was 0, Z flag is set 
		jp		z,.next				; empty slot means , check next
		
		;common tasks
		inc     (ix+ACTOR.ANIM_CNT)



		ld		de,.after_update_enemy_particular_logic
		push	de

		ld		l,(ix+ACTOR.update_logic_ptr+0)
		ld		h,(ix+ACTOR.update_logic_ptr+1)		
		jp		(hl)

.after_update_enemy_particular_logic:
		call	MoveActor


.next:

		ld		de,ACTOR	;so we don't need to keep DE value
		add		ix,de
		jp		.loop

1:
		call	KillEnemyByEngine
		jr		.next





;#     #                            #
;##   ##   ####   #    #  ######   # #     ####    #####   ####   #####
;# # # #  #    #  #    #  #       #   #   #    #     #    #    #  #    #
;#  #  #  #    #  #    #  #####  #     #  #          #    #    #  #    #
;#     #  #    #  #    #  #      #######  #          #    #    #  #####
;#     #  #    #   #  #   #      #     #  #    #     #    #    #  #   #
;#     #   ####     ##    ###### #     #   ####      #     ####   #    #

;---------------------------------------------------------------------------
;
; Update the actor position adding its current speed values
;
; In:
;    IX = Pointer to actor
;---------------------------------------------------------------------------
MoveActor:
                    ;bit     7, (ix+ACTOR.id)                   ; Bit 7 = Killed
					ld		a,(ix+ACTOR.id)
					or		a
                    ret     z                              ; Is dying

                    ld      a, (ix+ACTOR.Moving)            ; 0=Does not move
                    and     a
                    ret     z                               ; Can't move
.common:
                    ld      b, 2                            ; 2 iterations: Y and X
                    push    ix                              ; Save pointer to actor

MoveActor2:
                    ld      e, (ix+ACTOR.SpeedYdec)
                    ld      d, (ix+ACTOR.SpeedY)            ; DE = Speed X or Y
                    ld      l, (ix+ACTOR.Ydec)
                    ld      h, (ix+ACTOR.Y)                 ; HL = X or Y
                    add     hl, de
                    ld      (ix+ACTOR.Ydec), l
                    ld      (ix+ACTOR.Y), h                 ; Update X or Y

                    inc     ix
                    inc     ix                              ; Offset to X related variables
                    djnz    MoveActor2

                    pop     ix                              ; Restore pointer to actor
                    ret	









;#    #                 #######                            
;#   #  # #      #      #       #    # ###### #    # #   # 
;#  #   # #      #      #       ##   # #      ##  ##  # #  
;###    # #      #      #####   # #  # #####  # ## #   #   
;#  #   # #      #      #       #  # # #      #    #   #   
;#   #  # #      #      #       #   ## #      #    #   #   
;#    # # ###### ###### ####### #    # ###### #    #   # 


;ix - enemy structure
;We need to do this in two main loops. 
; This is called in the logic bit, so current writing page is cleaned of this actor
; We leave a flag on ControlFlags (Bit 7) to set this actor is being killed
; And we write down current writing page on WrittingPageWhenStartedKillingActor
; the be sure it's going to be killed when 
; ControlFlags bit7 is on and WrittingPageWhenStartedKillingActor is != the the current writing one
KillEnemy:
		set		7,(ix+ACTOR.ControlFlags)		;marked as being killed
		ld		(ix+ACTOR.id), 0			;don't take into account at many loops
		ret

;second killing stage
;if id==0 and ControlFlags bit7 set 
;		check if WrittingPageWhenStartedKillingActor!=current_page_writting
;				 true => set ControlFlags bit7
KillEnemyByEngine:
		ld		a,(ix+ACTOR.id)
		or		a
		ret		nz
		bit		7,(ix+ACTOR.ControlFlags)
		ret		z
		ld		a,(current_page_writting)
		cp		(ix+ACTOR.WrittingPageWhenStartedKillingActor)
		ret		z		;not yet if they are equal
		res		7,(ix+ACTOR.ControlFlags)		;now it's totally dead!
		ret

		;push	ix
		;ld		(ix+ACTOR.id), 0			;structure killed
		;fix painting
		;ld		l,[ix + ACTOR.character_prev_Isopx_X_queue+0+0]
		;ld		h,[ix + ACTOR.character_prev_Isopx_X_queue+0+1]
		;ld		[isoX],hl

		;ld		l,[ix + ACTOR.character_prev_Isopx_Y_queue+0+0]
		;ld		h,[ix + ACTOR.character_prev_Isopx_Y_queue+0+1]
		;ld		[isoY],hl

		;ld		a,[ix + ACTOR.character_scene_queue+0]
		;call	restore_object_background
		;pop		ix
		;ret

















init_enemy_by_id_table:
        dw      #ffff           	 ;empty  0
        dw      InitEnemy_1     	 ;ENEMY_1_ID
		dw      Init_WeaponLaser     ;ENEMY_1_ID



logic_enemy_by_id_table:
        dw      #ffff           	;empty  0
        dw      LogicEnemy_1    	;ENEMY_1_ID
		dw      Logic_WeaponLaser   ;ENEMY_1_ID







scenes_table:
SCENE_PLAYER_0		equ			0
	dw	player_scene_0
SCENE_PLAYER_1		equ			1
	dw	player_scene_1
SCENE_ENEMY_0		equ			2
	dw	enemy_scene_0
SCENE_ENEMY_1		equ			3
	dw	enemy_scene_1
SCENE_ENEMY_2		equ			4
	dw	enemy_scene_2
	;dw	enemy_scene_3
SCENE_ENEMY_3		equ			5
	dw	enemy_scene_3

SCENE_WEAPONLASER_0	equ			6		;up down  3 , 1
	dw	weaponlaser_0
SCENE_WEAPONLASER_1	equ			7		;left right 2, 0
	dw	weaponlaser_1









	
player_scene_0:
;		x		y		
;		w		h		isoOffsetX, isoOffsetY (desde el centro de la baldosa)
	dw	ISO_SPRITES_X_BASE + 16*0,	ISO_SPRITES_Y_BASE
	dw	 16,	19,		-8, -16
player_scene_1:
	dw	ISO_SPRITES_X_BASE + 16*1, ISO_SPRITES_Y_BASE
	dw	 16,	21,		-8, -18 


enemy_scene_0:
	dw	ISO_SPRITES_X_BASE + 16*2, ISO_SPRITES_Y_BASE
	dw	 16,	20,		-8, -16 
enemy_scene_1:
	dw	ISO_SPRITES_X_BASE + 16*3, ISO_SPRITES_Y_BASE
	dw	 16,	24,		-8, -21 
enemy_scene_2:
	dw	ISO_SPRITES_X_BASE + 16*4, ISO_SPRITES_Y_BASE
	dw	 16,	29,		-8, -26 
enemy_scene_3:
	dw	ISO_SPRITES_X_BASE + 16*5, ISO_SPRITES_Y_BASE
	dw	 16,	24,		-8, -21 


weaponlaser_0:
	dw	ISO_SPRITES_X_BASE + 16*6, ISO_SPRITES_Y_BASE
	dw	 16,	18,		-8, -14 

weaponlaser_1:
	dw	ISO_SPRITES_X_BASE + 16*7, ISO_SPRITES_Y_BASE
	dw	 16,	18,		-8, -14 	