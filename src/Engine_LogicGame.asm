






;#                               #####                       
;#        ####   ####  #  ####  #     #   ##   #    # ###### 
;#       #    # #    # # #    # #        #  #  ##  ## #      
;#       #    # #      # #      #  #### #    # # ## # #####  
;#       #    # #  ### # #      #     # ###### #    # #      
;#       #    # #    # # #    # #     # #    # #    # #      
;#######  ####   ####  #  ####   #####  #    # #    # ###### 



;banners by figlet
;figlet -w 160 -f banner text

; GAME
;
; Substatus
;   0   GameInit
;   1   GameMain
;	2	GameBoss
;	3	GameNextStage

LogicGame:
		ld	    a,b	; Substatus
		dec	    a
		call	jumpIndex

		dw	    GameInit
		dw	    GameMain
		dw	    GameBoss
		dw	    GameNextStage










; #####                       ###                
;#     #   ##   #    # ######  #  #    # # ##### 
;#        #  #  ##  ## #       #  ##   # #   #   
;#  #### #    # # ## # #####   #  # #  # #   #   
;#     # ###### #    # #       #  #  # # #   #   
;#     # #    # #    # #       #  #   ## #   #   
; #####  #    # #    # ###### ### #    # #   #   

GameInit:
		di

		call	init_game_vars
		
		call	setup_graphic_mode_and_blitter

		ei
		;halt	
		CALL    G9kDisplayEnable

        di

		;load palette
		ld		a,16
		ld		c,0
		ld		hl,palette_file
		call	carga_paleta_g9b
		


		G9kWriteReg G9K_SPR_PAL_CTRL,#00					;base palette offset 0
		G9kWriteReg	G9K_CTRL,#82
		
		G9kWriteReg	G9K_BACK_DROP_COLOR,0
		
		
		ld		a,#c9
		ld		[HINT],a                                ;;;;TODO: remove this



		ld		hl,vram_doublebuffer_clean_512x512_block
		ld		de,#1111			;4 pixels !!
		call	G9kDrawFilledBox


		ld		de,bitmap0
		ld		hl,vram_isotilesvram_512x96_block
		call	load_bitmap								; load tiles on VRAM


		ld		hl,floor_2Dmap							;TODO: floor tiles origin can be in another place
		call	paintFloor

		ld		hl,isoTileArrayOfLists					;Z buffer
		call	paintWholeRoom

		
		call	copyFirstVRAMBufferToSecondVRAMBuffer		

		xor		a
		ld		(current_page_writting),a

		;------------------------------
		;save backgrounds (both pages) which prota is going to be drawn & write prota on both pages
		; and centers scroll
		ld		a,[player+CHARACTER_STR.character_center_2d_px_X]
		ld		[pxCartX],a
		ld		a,[player+CHARACTER_STR.character_center_2d_px_Y]
		ld		[pxCartY],a
		ld		ix,player
		call	getObjectIsoFrom2dPx
		;[isoX][isoY] ready ... beware of the current page!!!
		
		ld		ix,player
		ld		b,0		;first buffer page
		call	save_background_object		
		ld		ix,player
		call	addObjectQueueIsoCoord
		
	
		ld		a,[isoY]
		ld		h,#01
		ld		l,a
		ld		[isoY],hl			;save sprite second page on double buffer
		ld		ix,player
		ld		b,1		;first buffer page
		call	save_background_object
		ld		ix,player
		call	addObjectQueueIsoCoord

		; init
		;isoX & isoY ready
		ld		ix,player
		call	update_player_scroll




		ld		c,ENEMY_1_ID
		ld		h,4*16 -8
		ld		l,14*16 -8			;TODO:optimize
		call	AddEnemy


		ld		c,ENEMY_1_ID
		ld		h,4*16 -8
		ld		l,12*16 -8			;TODO:optimize
		call	AddEnemy


		ld		c,ENEMY_1_ID
		ld		h,4*16 -8
		ld		l,10*16 -8			;TODO:optimize
		call	AddEnemy


		ld		c,ENEMY_1_ID
		ld		h,4*16 -8
		ld		l,8*16 -8			;TODO:optimize
		call	AddEnemy


		ld		c,ENEMY_1_ID
		ld		h,10*16 -8
		ld		l,9*16 -8			;TODO:optimize
		call	AddEnemy



		/*
		;
		;------------------------------
		;save backgrounds (both pages) which enemy is going to be drawn & write enemy on both pages
		ld		a,[enemy1+CHARACTER_STR.character_center_2d_px_X]
		ld		[pxCartX],a
		ld		a,[enemy1+CHARACTER_STR.character_center_2d_px_Y]
		ld		[pxCartY],a
		ld		ix,enemy1
		call	getObjectIsoFrom2dPx
		;[isoX][isoY] ready ... beware of the current page!!!
		
		ld		ix,enemy1
        ld      b,0
		call	save_background_object		
		ld		ix,enemy1
		call	addObjectQueueIsoCoord


		ld		a,[isoY]
		ld		h,#01
		ld		l,a
		ld		[isoY],hl			;save sprite second page on double buffer

		ld		ix,enemy1
        ld      b,1
		call	save_background_object		
		ld		ix,enemy1
		call	addObjectQueueIsoCoord
*/


        ei
        jp	nextSubStatus













; #####                       #     #                 
;#     #   ##   #    # ###### ##   ##   ##   # #    # 
;#        #  #  ##  ## #      # # # #  #  #  # ##   # 
;#  #### #    # # ## # #####  #  #  # #    # # # #  # 
;#     # ###### #    # #      #     # ###### # #  # # 
;#     # #    # #    # #      #     # #    # # #   ## 
; #####  #    # #    # ###### #     # #    # # #    # 

GameMain:

		;restore all previous saved backgrounds
		;restaura cacho antiguo player
		ld		ix,player
		call	restore_character_previous_background

		debug_line 0

		;restaura cacho antiguo enemies
		ld		ix,actors
		;;call	restore_character_previous_background
.loop1:
		ld		a,(ix)
		inc		a					;#ff? end of the list?
		jp		z,1f
		dec		a					; if originally was 0, Z flag is set 
		jp		z,.next1				; empty slot means , check next
		
		push	ix
		call	restore_character_previous_background
		pop		ix

.next1:
		ld		de,CHARACTER_STR	;so we don't need to keep DE value
		add		ix,de
		jp		.loop1



1:
		debug_line 1

		call	update_player_variables					;listen controllers and update player variables

		call	update_player_scroll		;TODO: sure isoX & isoY are the latest?

		call	update_enemy_logic




		;salvar cacho nuevo player
		ld      ix,player
		call	save_character_background_about_to_be_painted_by_software_sprite

		debug_line 2

		;salvar cacho nuevo enemies
		ld		ix,actors
		;;;call	save_character_background_about_to_be_painted_by_software_sprite		
.loop2:
		ld		a,(ix)
		inc		a					;#ff? end of the list?
		jp		z,1f
		dec		a					; if originally was 0, Z flag is set 
		jp		z,.next2				; empty slot means , check next
		
		;push	ix
		call	save_character_background_about_to_be_painted_by_software_sprite
		;pop		ix
.next2:
		ld		de,CHARACTER_STR	;so we don't need to keep DE value
		add		ix,de
		jp		.loop2		




1:
		debug_line 3

/*
        ld      ix,player
		ld		l,[ix+CHARACTER_STR.character_tmp_isoY+0]
        ld		h,[ix+CHARACTER_STR.character_tmp_isoY+1]
		ex		de,hl
        ld      ix,actors;;enemy1        
		ld		l,[ix+CHARACTER_STR.character_tmp_isoY+0]
        ld		h,[ix+CHARACTER_STR.character_tmp_isoY+1]        
		xor		a
		sbc		hl,de
		jr		c,1f
		ld      ix,player
        call	draw_character
        ld      ix,actors;enemy1
		call	draw_character
		jr		2f
1:
        ld      ix,actors;enemy1
		call	draw_character
        ld      ix,player
		call	draw_character
2:
*/
        ld      ix,player
		call	draw_character

		debug_line 4

		ld		ix,actors
		;;;call	save_character_background_about_to_be_painted_by_software_sprite		

.loop3:
		ld		a,(ix)
		inc		a
		jr		z,1f
		dec		a
		jp		z,.next3				; empty slot means , check next
		
		push	ix
		call	draw_character
		pop		ix
.next3:
		ld		de,CHARACTER_STR	;so we don't need to keep DE value
		add		ix,de
		jp		.loop3	

1:
		debug_line 5

		;;;;;G9kCmdWait


		;everything painted and ready to be displayed	
		jr.	    flip_page





GameBoss:
		jp	nextSubStatus


GameNextStage:
		jp	nextStatus

