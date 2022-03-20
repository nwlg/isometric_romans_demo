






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
		dw	    GameNextStage










; #####                       ###                
;#     #   ##   #    # ######  #  #    # # ##### 
;#        #  #  ##  ## #       #  ##   # #   #   
;#  #### #    # # ## # #####   #  # #  # #   #   
;#     # ###### #    # #       #  #  # # #   #   
;#     # #    # #    # #       #  #   ## #   #   
; #####  #    # #    # ###### ### #    # #   #   

GameInit:
		call    G9kDisplayDisable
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
		ld		(iy+ACTOR.firstSpriteId),SCENE_PLAYER_RIGHT_0

.carryon:
		

		G9kWriteReg	G9K_INT_ENABLE,00000011b
        ;set up first horizontal line int number
		G9kWriteReg	G9K_INT_V_LINE_LO,#79+22;#80
		G9kWriteReg	G9K_INT_V_LINE_HI,0
		G9kWriteReg	G9K_INT_H_LINE,9

		ld		a,#79
		ld		(int_line_number),a


		xor		a
		ld		(no_commands),a
		ld		[room_number],a


		;;;; init VRAM stuff: tileset & sprites, panel and font
	;	ld		de,bitmap_vram_isometric_tiles
	;	ld		hl,bitmap_vram_isometric_tiles_block
	;	call	load_bitmap								; load tiles on VRAM

		ld		de,bitmap_vram_sprites
		ld		hl,bitmap_vram_sprites_block
		call	load_bitmap								; load sprites on VRAM

		ld		de,bitmap_vram_sprites2
		ld		hl,bitmap_vram_sprites_block2
		call	load_bitmap								; load sprites on VRAM


		ld		de,panel0
		ld		hl,vram_panel0_256x60_block
		call	load_bitmap								;

		ld		de,avatars
		ld		hl,vram_avatars_mainlocation_256x32_block
		call	load_bitmap								;


		ld		de,font_info
		ld		hl,vram_font_location_256x96
		call	load_bitmap								;



		ld		c,SCRIPT_INDEX_0_INIT_GAME_GLOBAL_FLAG_VALUES
		call	hook_script_thread
		call	round_robin_threads		;just one round should be enough

		;call	InitSound
		ld		a,0
		call	play_song
		;;;G9kWriteReg	G9K_INT_ENABLE,00000011b
        ei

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
		;CM06_CHANGE_ROOM is disabling screen (previous to this routine)
		;call    G9kDisplayDisable
		xor	a
		ld	[flippageandsethrdwscroll],a
		cpl	;all 1s
		ld	[previous_control_status],a

		G9kWriteReg	G9K_INT_ENABLE,00000001b	;disable line ints
		di
		ld		hl,isr_light
		ei
		ld		[#f0f1],hl


		ld		de,bitmap_vram_isometric_tiles
		ld		hl,bitmap_vram_isometric_tiles_block
		call	load_bitmap	



;;;; clean actors list
		ld		hl,laser
		ld		de,laser+1
		ld		[hl],0
		ld		bc,(ACTOR*(MAX_ACTORS+1))-1
		ldir

;;;; start room script
		call	clean_threads_table_on_entering_new_room

;;;; spawn room actors & load [initial_room_data]
		call	spawn_room_actors



/*
		ld		c,NPC_1_ID
		ld		h,10*16 -8
		ld		l,9*16 -8			;TODO:optimize
		call	AddEnemy
*/

;;;;    load zbuffer and csv floor and ground maps

		ld		a,[initial_room_data]

		di
		SetASCII16Bank2 a

		ld		hl,#8000;rom_isoTileArrayOfLists
		ld		de,isoTileArrayOfLists
		ld		bc,#2000 + 256 + 256;rom_isoTileArrayOfLists_end-rom_isoTileArrayOfLists
		ldir	;populates isoTileArrayOfLists, first_floor_2Dmap & floor_2Dmap

		SetASCII16Bank2 1
		ei

		
		ld		hl,vram_doublebuffer_clean_512x256_block
		ld		de,#1111			;4 pixels !!
		call	G9kDrawFilledBox



		ld		hl,floor_2Dmap							;TODO: floor tiles origin can be in another place
		ld		ix,copy_generic_struct
	;width & height	;this is common to all tiles painted on next routine
		ld		[ix+8],16
		ld		[ix+9],0
		ld		[ix+10],8
		ld		[ix+11],0		
		call	paintFloor

		ld		hl,isoTileArrayOfLists					;Z buffer
		call	paintWholeRoom
		call	copyFirstVRAMBufferToSecondAndThirdVRAMBuffer		


		di

		xor		a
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

;		ei


;		di
		ld		hl,isr
		ei
		ld		[#f0f1],hl


		G9kWriteReg	G9K_INT_ENABLE,00000011b	;enable line ints

;[3]		halt		;helps engine to get ready

		;Run a whole cycle to syncronize double buffer painting 
		call	GameMain

		call    G9kDisplayEnable


        jp	nextSubStatus




;[initial_room_data] is populated and spawn actors for this [room_number]
spawn_room_actors:
		SetASCII16Bank2 17

		ld		hl,rooms_list
		ld		a,[room_number]
		call	getPointerHL2A

		ld		bc,3	;offset into init room structure
						;we want the .end_address
		push	hl
		add		hl,bc
		ld		b,0
		ld		c,[hl]
		pop		hl		
		ld		de,initial_room_data
		ldir

		;initial_room_data contains all the structure
		ld		ix,initial_room_data+6	;+6 because we set ix+0 first actor on the list

		ld		l,[ix-2]
		ld		h,[ix-1]
		call	init_trigger_list


		ld		b,[ix-4]				;number of actor records (3 bytes per record)
		dec		b
		inc		b				;if was 0 originally -> Zflag is set
		jr		z,1f

		ld		a,[ix-6]				;megarom page number
		ld		[#7700],a
.loop:
		push	bc
		
		ld		c,[ix+0]
		ld		b,[ix+3]	;param
		ld		h,[ix+1]
		ld		l,[ix+2]
		call	AddEnemy
		
		ld		bc,ROOM_ACTOR_STRUCT_SIZE
		add		ix,bc

		pop		bc
		djnz	.loop
1:
		SetASCII16Bank2 1

		ld		a,[initial_room_data+1]		;holds "on enter room script id (#ff no script)"
		inc		a
		ret		z							;#ff script means no script , ... out!
		dec		a
		ld		c,a
		jp		hook_script_thread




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

		ld		c,MOVING_TARGET_ID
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
		
		call	process_triggers_list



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
;;;;;;;; WARNING! depends on ACTOR size		
[7]		add		hl,hl			;ACTOR is 128 bytes long
;[6]		add		hl,hl			;ACTOR is 64 bytes long
;;;;;;;; WARNING! depends on ACTOR size END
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
		
		;TO AVOID FLICKERING 1 !!!!!!!!!!!!!!!!!!!!!
		;G9kWaitVsync		
		;!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!

		;TO AVOID FLICKERING 2 !!!!!!!!!!!!!!!!!!!!!
		;di		

		;How fixed flickering: here we just calculate hardw. scroll values and leave them in tmp vars
		;those var aren't ever going to be used until flippageandsethrdwscroll is set to one
		;flip page is inside updatevramstuff .. so ints won't interrupt
		/* La clave es que assignar el scroll hardware y cambiar de página deben hacerse a la vez
			de forma atómica! No deberían quitar la CPU cuando se hace una y aún no la otra
		*/
		;;call	flip_page
		call	update_player_scroll		;TODO: sure isoX & isoY are the latest?
		ld		a,1
		ld		[flippageandsethrdwscroll],a

		;TO AVOID FLICKERING 2 !!!!!!!!!!!!!!!!!!!!!
		;ei

		ret





GameNextStage:
		jp	nextStatus

















