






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
		call	jumpIndex

		dw	    GameInit
		dw		GameNewRoom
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

		call	init_multithread_script_engine

; C -  Actor ID
; HL - H=X,L=Y 2D location
; IY - ptr struct
; return
;   [new_actor_ptr] - ptr actor str
		ld		iy,player
		ld		c, PROTA_ID
		ld		h, 3*16 -8
		ld		l, 8*16 -8
		call	AddFixedActor

.carryon:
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
		
		G9kWriteReg	G9K_BACK_DROP_COLOR,01					;color 1 is always black
															;don't use color 0 as back drop color
															;because it will be text color
		
		ld		a,#c9
		ld		[HINT],a                                ;;;;TODO: remove this


		;call	set_border_color_to_pitch_black
		ld		hl,#1f1f
		ld		b,#1f
		call	set_border_color_to_any_color

		ld		hl,vram_doublebuffer_clean_512x256_block
		ld		de,#1111			;4 pixels !!
		call	G9kDrawFilledBox


		ld		de,bitmap_vram_isometric_tiles
		ld		hl,bitmap_vram_isometric_tiles_block
		call	load_bitmap								; load tiles on VRAM

		ld		de,bitmap_vram_sprites
		ld		hl,bitmap_vram_sprites_block
		call	load_bitmap								; load tiles on VRAM

		ld		de,panel0
		ld		hl,vram_panel0_256x82_block
		call	load_bitmap

		ld		de,font_info
		ld		hl,vram_font_location_256x96
		call	load_bitmap
				
		ld		hl,floor_2Dmap							;TODO: floor tiles origin can be in another place
		ld		ix,copy_generic_struct
	;width & height	;this is common to all tiles painted on next routine
	ld		[ix+8],16
	ld		[ix+9],0
	ld		[ix+10],8
	ld		[ix+11],0		
		call	paintFloor

		;di
		;jr		$


		G9kWriteReg	G9K_INT_ENABLE,00000011b
        ;set up first horizontal line int number
		G9kWriteReg	G9K_INT_V_LINE_LO,#79+22;#80
		G9kWriteReg	G9K_INT_V_LINE_HI,0
		G9kWriteReg	G9K_INT_H_LINE,9

		ld		a,#79
		ld		(int_line_number),a


		ld		hl,isoTileArrayOfLists					;Z buffer
		call	paintWholeRoom

		
		call	copyFirstVRAMBufferToSecondAndThirdVRAMBuffer		

		di

		xor		a
		;ld		(scrollViewPortY+1),a
		ld		(current_page_writting),a
		ld		(cadence),a
		ld		(playerDying),a

		;------------------------------
		;save backgrounds (both pages) which prota is going to be drawn & write prota on both pages
		; and centers scroll
		ld		a,[player+ACTOR.X]
		ld		[pxCartX],a
		ld		a,[player+ACTOR.Y]
		ld		[pxCartY],a
		ld		ix,player
		call	getObjectIsoFrom2dPx
		;[isoX][isoY] ready ... beware of the current page!!!

		ld		ix,player
		call	addObjectQueueIsoCoord
		
		ld		hl,isoX+1
		set		1,[hl]						;get ready next page


		ld		ix,player
		call	addObjectQueueIsoCoord

		; init
		;isoX & isoY ready
		ld		ix,player
		call	update_player_scroll







/*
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



;----------------------------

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

*/
		ld		c,NPC_1_ID
		ld		h,10*16 -8
		ld		l,9*16 -8			;TODO:optimize
		call	AddEnemy


		call	init_trigger_list


		xor		a
		ld		(no_commands),a


		call	InitSound

        ei

		;wait until queue is empty and there are not more commands		
;.loopwait:
;		di
;		call	loop_wait_commands
;		ei
;		or		a
;		jr		z,.loopwait


		;;;;call	init_copies_queues

        jp	nextSubStatus



; A = 0 not yet, 1 = don't wait, this is over
loop_wait_commands:		
		ld		hl,(current_copy_queue_item_pointer_read)
		ld		a,(hl)
		inc		a
		jr		nz,.notyet
		IN      A,(G9K_STATUS)				;check on bit0
		RRA
		jr		c,.notyet		
		ld		a,1
		ret

.notyet:
		xor		a
		ret





GameNewRoom:
        jp	nextSubStatus







/**********
TEMPORARY
*/

checkIfCreateNewActor:
		ld		hl,cadence
		ld		a,[hl]
		dec		a
		and		#0f
		ld		(hl),a
		;or		a
		;jr		z,1f
		ret		nz
1:
		;call	update_controllers_status
		ld		a,(control_status)
;a - 0P2TRLDU
		bit		6,a
		jr.		nz,create_new_actor
		;bit		6,a
		;jr.		nz,add_script;startPanel			;delete_actor

       	xor		a
        ld      (trigger_still_on),a
		ret

/*
startPanel:
        ld      a,(trigger_still_on)
		or		a
		ret		nz

		ld		hl,STATUS_LOGIC_PANEL		;SUBSTATUS=#00 STATUS= STATUS_LOGIC_PANEL
		ld		(GameStatus), hl
		ret
*/

create_new_actor:




		ld		(hl), SHOOTING_CADENCE

		ld		c,ENEMY_1_ID
		ld		h,4*16 -8
		ld		l,14*16 -8			;TODO:optimize
		call	AddEnemy

		ret

/*
delete_actor:
		ld		(hl), SHOOTING_CADENCE
//first find actor to killadd_script
		inc		a					;#ff? end of the list?
		ret		z
		dec		a					; if originally was 0, Z flag is set 
		jp		z,.next				; empty slot means , check next
		;enemy actor found!

		;let's kill it
		jp		KillEnemy


.next:

		ld		de,ACTOR	;so we don't need to keep DE value
		add		ix,de
		jp		.loop
*/
add_script:
/*
		ld		a,2
		call	extract_text_index
		ld		HL,STRING_BUFFER
		ld		BC, #0107
		call	PRINTSTR

		ld		a,3
		call	extract_text_index
		ld		HL,STRING_BUFFER
		ld		BC, #0207
		call	PRINTSTR

		ld		a,4
		call	extract_text_index
		ld		HL,STRING_BUFFER
		ld		BC, #0307
		call	PRINTSTR

		ld		a,1
		call	extract_text_index
		; PRINTSTR: Prints string pointed by HL at BC coords. BC = y,x
		; C (Column) coordinate is counted like 6 píxels columns
		ld		HL,STRING_BUFFER
		ld		BC, #0407
		call	PRINTSTR

		ld		a,5
		call	extract_text_index
		; PRINTSTR: Prints string pointed by HL at BC coords. BC = y,x
		; C (Column) coordinate is counted like 6 píxels columns
		ld		HL,STRING_BUFFER
		ld		BC, #0507
		call	PRINTSTR
*/


; HL - PTR String to print (usually STRING_BUFFER)
; BC - yx coords (X is 6px chars)
		ld		a,6
		call	extract_text_index
		ld		hl,STRING_BUFFER
		ld		bc,#0107
		call	PRINTSTR_FORMAT


		ret

/*
		ld		c,0
		jp		hook_script_thread
*/
		;ret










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
		;ld		ix,player
		;call	restore_character_previous_background

		;;;;;debug_line 0

		;restaura cacho antiguo enemies
		ld		ix,player;laser;actors
		;;call	restore_character_previous_background
.loop1:
		ld		a,(ix)
		inc		a					;#ff? end of the list?
		jp		z,1f

		bit		7,(ix+ACTOR.ControlFlags)		;it's being killed
		jr		nz,2f

		dec		a					; if originally was 0, Z flag is set 
		jp		z,.next1				; empty slot means , check next

2:		
		push	ix
		call	restore_character_previous_background
		pop		ix

.next1:
		ld		de,ACTOR	;so we don't need to keep DE value
		add		ix,de
		jp		.loop1



1:
		;;;;;debug_line 1

		;call	update_player_variables					;listen controllers and update player variables

		;call	update_player_scroll		;TODO: sure isoX & isoY are the latest?
		
		call	round_robin_threads

		call	RunAllEnemiesLogic

		call	ChkPlayerShots

		call	ChkPlayerCollisions

		call	checkIfCreateNewActor		;//TEMPORARY!!
		;call	process_triggers_list



		;salvar cacho nuevo player
		;ld      ix,player
		;call	save_character_background_about_to_be_painted_by_software_sprite

		;;;;;debug_line 2

		;salvar cacho nuevo enemies
		ld		ix,player;laser;actors
		;;;call	save_character_background_about_to_be_painted_by_software_sprite		
.loop2:
		ld		a,(ix)
		inc		a					;#ff? end of the list?
		jp		z,1f		
		bit		7,(ix+ACTOR.ControlFlags)		;it's being killed
		jr		nz,2f				
		dec		a					; if originally was 0, Z flag is set 
		jp		z,.next2				; empty slot means , check next
2:		
		;push	ix
		call	save_character_background_about_to_be_painted_by_software_sprite
		;pop		ix
.next2:
		ld		de,ACTOR	;so we don't need to keep DE value
		add		ix,de
		jp		.loop2		




1:
		;;;;;debug_line 3



		call	INICIA_LISTA_ORDEN_IMPRESION_SPRITES_y_el_resto

		ld		iy,LISTA_ORDEN_IMPRESION_SPRITES
.loop_sort_painting:
		ld		a,[iy+1]		;actor index position on actors list
		cp		#ff
		jp		z,.do_flip_page		;EXIT from main loop!

		ld		h,0
		ld		l,a
[6]		add		hl,hl			;ACTOR is 64 bytes long
		ex		de,hl
		ld		ix,player
		add		ix,de

;        ld      ix,player
		push	iy
		call	draw_character
		pop		iy
[2]		inc		iy
		
		
		jr		.loop_sort_painting

.do_flip_page:

;		call	loop_wait_commands
;		or		a
;		jr		z,.do_flip_page

		;;;;;call	init_copies_queues
		;di poner de nuevo
		call	flip_page
		call	update_player_scroll		;TODO: sure isoX & isoY are the latest?
		;ei	poner de nuevo
		ret



GameBoss:
		jp	nextSubStatus


GameNextStage:
		jp	nextStatus

