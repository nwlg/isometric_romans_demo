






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

		;
		;------------------------------
		;save backgrounds (both pages) which enemy is going to be drawn & write prota on both pages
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

		;restaura cacho antiguo enemy1
		ld		ix,enemy1
		call	restore_character_previous_background




		call	update_player_variables					;listen controllers and update player variables

		call	update_player_scroll		;TODO: sure isoX & isoY are the latest?

		call	update_enemy1_variables





		;salvar cacho nuevo player
		ld      ix,player
		call	save_character_background_about_to_be_painted_by_software_sprite

		;salvar cacho nuevo enemy1
		ld      ix,enemy1
		call	save_character_background_about_to_be_painted_by_software_sprite
		


        ld      ix,player
		ld		l,[ix+CHARACTER_STR.character_tmp_isoY+0]
        ld		h,[ix+CHARACTER_STR.character_tmp_isoY+1]
		ex		de,hl
        ld      ix,enemy1        
		ld		l,[ix+CHARACTER_STR.character_tmp_isoY+0]
        ld		h,[ix+CHARACTER_STR.character_tmp_isoY+1]        
		xor		a
		sbc		hl,de
		jr		c,1f
		ld      ix,player
        call	draw_character
        ld      ix,enemy1
		call	draw_character
		jr		2f
1:
        ld      ix,enemy1
		call	draw_character
        ld      ix,player
		call	draw_character
2:


		;everything painted and ready to be displayed	
		jr.	    flip_page





GameBoss:
		jp	nextSubStatus


GameNextStage:
		jp	nextStatus

