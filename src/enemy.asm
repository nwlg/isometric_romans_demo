









ENEMY_1_ID                  equ     1
ENEMY_2_ID                  equ     2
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
		ld		de,CHARACTER_STR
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

		ld		[iy + CHARACTER_STR.id],c
		;ld		a,3*16 -8		
		ld		[iy + CHARACTER_STR.character_center_2d_px_X],h
		;ld		a,8*16 -8
		ld		[iy + CHARACTER_STR.character_center_2d_px_Y],l
		
        /*
		;;;calculate		
		call	search_for_scratch_x_buffer
        ld      (hl),1      ;tag it!
		ld		h,0
		ld		l,b
		;hlx32	sprite fixed witdth at the moment...16px x 2 
[5]		add		hl,hl
		ld		[iy + CHARACTER_STR.character_scratch_x+0],l
		ld		[iy + CHARACTER_STR.character_scratch_x+1],h
*/
		;;;;take from table based on enemy ID
		ld		a,c
		ld		hl,actor_scenes_by_id
		call	getPointerHL2A
		;ld		hl,player_scenes
		ld		[iy + CHARACTER_STR.character_scene_str_ptr+0],l
		ld		[iy + CHARACTER_STR.character_scene_str_ptr+1],h		
		ld		a,SCENE_CHANGE_MAX_DELAY                                    ;;;;TODO:it could be done by InitEnemy_X
		ld		[iy + CHARACTER_STR.character_scene_change_delay],a
		xor		a
		ld		[iy + CHARACTER_STR.character_scene_number],a


        ;set logic ptr
        ld      hl,logic_enemy_by_id_table
        ld      a,c
		call	getPointerHL2A   
        ld		[iy + CHARACTER_STR.update_logic_ptr+0],l
        ld		[iy + CHARACTER_STR.update_logic_ptr+1],h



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
		ld		a,[ix+CHARACTER_STR.character_center_2d_px_X]
		ld		[pxCartX],a
		ld		a,[ix+CHARACTER_STR.character_center_2d_px_Y]
		ld		[pxCartY],a
		;;;ld		ix,enemy1
        push    ix
		call	getObjectIsoFrom2dPx
		;[isoX][isoY] ready ... beware of the current page!!!
		pop     ix
        
/*
		;ld		ix,enemy1
        push    ix
        ld      b,0
		call	save_background_object		
		;ld		ix,enemy1
        pop     ix
*/        
		call	addObjectQueueIsoCoord


		ld		a,[isoY]
		ld		h,#01
		ld		l,a
		ld		[isoY],hl			;save sprite second page on double buffer

/*
		;ld		ix,enemy1
        push    ix
        ld      b,1
		call	save_background_object		
        pop     ix
		;ld		ix,enemy1
*/        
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
		ld		ix,actors
.loop:
		ld		a,(ix)
		inc		a					;#ff? end of the list?
		ret		z
		dec		a					; if originally was 0, Z flag is set 
		jp		z,.next				; empty slot means , check next
		
		ld		de,.next
		push	de

		ld		l,(ix+CHARACTER_STR.update_logic_ptr+0)
		ld		h,(ix+CHARACTER_STR.update_logic_ptr+1)
		jp		(hl)

.next:
		ld		de,CHARACTER_STR	;so we don't need to keep DE value
		add		ix,de
		jp		.loop













init_enemy_by_id_table:
        dw      #ffff           ;empty  0
        dw      InitEnemy_1     ;ENEMY_1_ID



logic_enemy_by_id_table:
        dw      #ffff           ;empty  0
        dw      LogicEnemy_1    ;ENEMY_1_ID










actor_scenes_by_id:
	dw		player_scenes				;PROTA
	dw		player_scenes				;ENEMY TYPE 1
	dw		player_scenes				;ENEMY TYPE 2
	dw		player_scenes				;ENEMY TYPE 3
	;...			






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

