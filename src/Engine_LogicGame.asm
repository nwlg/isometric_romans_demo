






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
		;save backgrouds (both pages) which prota is going to be drawn & write prota on both pages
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
		;save backgrouds (both pages) which enemy is going to be drawn & write prota on both pages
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



GameMain:

		;di
		;call	trigger_copies_queue_chain
		;ei

		;call	vblank_waiting_loop


		;restaura cacho antiguo player
		;[isoX][isoY]
		;bc - X to load
		ld		hl,[player + CHARACTER_STR.character_prev_Isopx_X_queue+2]
		ld		[isoX],hl
		ld		hl,[player + CHARACTER_STR.character_prev_Isopx_Y_queue+2]
		ld		[isoY],hl

		ld		a,[current_page_writting]
		ld		b,a
		ld		ix,player
		call	restore_object_background


		;restaura cacho antiguo enemy1
		;[isoX][isoY]
		;bc - X to load
		ld		hl,[enemy1 + CHARACTER_STR.character_prev_Isopx_X_queue+2]
		ld		[isoX],hl
		ld		hl,[enemy1 + CHARACTER_STR.character_prev_Isopx_Y_queue+2]
		ld		[isoY],hl

		ld		a,[current_page_writting]
		ld		b,a
		ld		ix,enemy1
		call	restore_object_background




		call	update_player_variables					;listen controllers and update player variables

		call	update_player_scroll		;TODO: sure isoX & isoY are the latest?

		call	update_enemy1_variables





		;salvar cacho nuevo player
		ld		a,[player + CHARACTER_STR.character_center_2d_px_X]
		ld		[pxCartX],a
		ld		a,[player + CHARACTER_STR.character_center_2d_px_Y]
		ld		[pxCartY],a
		ld		ix,player
		call	getObjectIsoFrom2dPx					;calculate IsoCoord
		call	updateIsoCoordDependingOnWritingPage	;apply current page to IsoCoord
		;isoX & isoY up to date
		ld		ix,player
		call	addObjectQueueIsoCoord					;save on queue for later restoring use

		;iso coords ready
		ld		a,[current_page_writting]
		and		#01
		ld		b,a
		;b ready
		ld		ix,player
		call	save_background_object

		;save player	isoX isoY 
		ld		hl,[isoX]
		ld		[isoX_player],hl
		ld		hl,[isoY]
		ld		[isoY_player],hl





		;salvar cacho nuevo enemy1
		ld		a,[enemy1 + CHARACTER_STR.character_center_2d_px_X]
		ld		[pxCartX],a
		ld		a,[enemy1 + CHARACTER_STR.character_center_2d_px_Y]
		ld		[pxCartY],a
		ld		ix,enemy1
		call	getObjectIsoFrom2dPx					;calculate IsoCoord
		call	updateIsoCoordDependingOnWritingPage	;apply current page to IsoCoord
		;isoX & isoY up to date
		ld		ix,enemy1
		call	addObjectQueueIsoCoord					;save on queue for later restoring use

		;iso coords ready
		ld		a,[current_page_writting]
		and		#01
		ld		b,a
		;b ready
		ld		ix,enemy1
		call	save_background_object

		;save enemy1	isoX isoY 
		ld		hl,[isoX]
		ld		[isoX_enemy1],hl
		ld		hl,[isoY]
		ld		[isoY_enemy1],hl





		ld		hl,[isoY_player]
		ex		de,hl
		ld		hl,[isoY_enemy1]
		xor		a
		sbc		hl,de
		jr		c,1f
		call	draw_player
		call	draw_enemy
		jr		2f
1:
		call	draw_enemy
		call	draw_player
2:





		;everything painted and ready to be displayed	
		jr.	    flip_page





GameBoss:
		jp	nextSubStatus


GameNextStage:
		jp	nextStatus

