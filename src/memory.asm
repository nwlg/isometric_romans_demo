	include		"constants.asm"
	include		"structs.asm"


	org				#c000
	
mem_start:				
	
slotvar					db	0
wait_for_vdp_int		db	0

line_number				db	0
trigger_still_on		db	0

InterruptTicks              db	0  ; always updated on int
TickCounter                 db	0  ; always updated on logic iteration. One of these could involve several of InterruptTicks
GameTickFlag                db	0  ; if b0==1 no logic will be run
GameStatus                  db	0
SubStatus                   db	0
waitCounter                 db	0  ; generic wait counter

NumberOfFramesPerLoop		db	0

control_status				db	0
previous_control_status		db	0
conversation_on				db	0	;0 no conversation   1 convesation is on going
can_shoot					db  0	; >0 means number of bullets remaining

writing_on_queue			db	0

;vram_first_pattern_name	dw	0


copy_generic_struct		ds 12 ;	12 bytes G9K_COPY_XY_XY  2 src x    2 src y   2 dst x    2 dst y    2 w    2 h 
							  ; srcX 	+0 
							  ; srcY 	+2
							  ; dstX 	+4 
							  ; dstY 	+6 
							  ; Width 	+8 
avatar_generic_struct	dw 0	;src x
						dw 64	;src y
						dw AVATAR_X_VRAM	;dst x
						dw 8+4+2		;dst y
						dw 32,32	;w&h


no_commands				db 0							  ; Height 	+ 
int_line_number				db 0



cartX:				db	0
cartY:				db	0
pxCartX: 			db	0
pxCartY: 			db	0
isoX:	 			dw	0
isoY:	 			dw	0
scrollViewPortY: 	db	0
scrollViewPortX: 	dw	0


isoX_tile_start		db	0		;(0-31)
isoY_tile_start		db	0		;(0-31)
isoX_tile_end		db	0		;(0-31)
isoY_tile_end		db	0		;(0-31)
iso_char_depth		db	0		;(0-31)



current_copy_queue_item_pointer_read			dw 0
current_copy_queue_item_pointer_write			dw 0
copy_queue_1									ds (QUEUE_ITEM_SIZE)*QUEUE_MAX_NUM_ITEMS + 1;extra byte for #ff(last item)	;2 bytes header (1st byte 00000001b=in use or #ff=end of list , 2nd byte reserved #00) , 12 bytes G9K_COPY_XY_XY    ... QUEUE_MAX_NUM_ITEMS times (or more?)


LISTA_ORDEN_IMPRESION_SPRITES	ds	2*(MAX_ACTORS+1),#00	; y, actor index. Actor index will never be #ff		
								db	#ff		;tope superior de lista
								db	#ff     ;realemente sólo se mira este byte si es #ff... el anterior no marca final de lista


current_page_writting			db	0		;0 , !=0

flippageandsethrdwscroll		db	0
tmpscrollX						ds  3

;scratch_area_x_management		ds MAX_ACTORS



;characters
player				ds ACTOR
laser				ds ACTOR
actors				ds (ACTOR*MAX_ACTORS),#00
					db #ff
;enemy1

;para las balas enemigas
;voy a tener que dejar las balas como actores
;pero deben estar en una lista a parte mencionadas
;para recorrelas en caso de colision con enemigos
;Al recorrer esa lista de balas contra enemigos
;hay que no mirar enemigos balas de la tabla de enemigos

;hace falta mirar como desaparecen actores DONE

parameter_0			db	0
parameter_1			db	0
parameter_2			db	0
parameter_3			db	0

cadence				db	0
playerDying			db	0		;0 false 1 true
player_controller_direction	db	0

new_actor_ptr		dw	0
actors_script_list	ds	2*4		;up to 4 actors. It's a pointer every 2 bytes 


previous_megarom_page2	db	1


;;;;;;;;
room_number			db		0
initial_room_data	ds		6+(3*8)


; RAM Big chunks
;;;;;;;;;;;;;;;;;;;
isoTileArrayOfLists:	ds	8*1024
first_floor_2Dmap:		ds	256
floor_2Dmap:			ds	256


;;;;;;;;;;;;;;;;;;;


;;;; TEXT
STRING_BUFFER			ds BUFFER_SIZE
TOKEN_BUFFER			ds TOKEN_BUFFER_SIZE
TEXT_ATTR				dw #0001 ; #10 means regular color
copy_letter_struct		dw FONT_START_X  ; 0,00000111b	;extra 1792 x charset in VRAM
						dw 0,0,0
						dw 6,8


;;;; MUSIC
replayer_current_index	dw	#0000
ticks					dw	#0000
music_current_page		db	#0
frame_over				db	#0
soundon					db	#0
still_playing_frame		db	#0
music_change_request	ds	2 ;first byte request(!=0), next byte song number
current_music_made_of_chunks_pattern_list_ptr	ds 2
first_current_music_made_of_chunks_pattern_list_ptr	ds 2
current_song_made_of_chunks		db	0


;;;; TRIGGERS STUFF
ACTUAL_ROOM_TRIGGERS_TABLE	ds MAX_TRIGGERS_PER_ROOM*TRIGGER_RECORD_SIZE,#FF; max 4 triggers, 4 bytes each
									;1 byte: trigger in use=#ff, not in use #00 .. useful for temporary disconnections
									;1 byte: script number index at SCRIPT_TABLE
									;    #FF means trigger not in use
									;2 bytes: ptr trigger handler
									;4 byte: parameters
;;;; MULTI THREAD SCRIPT ENGINE
;SCRIPT_TABLE:		ds	2*4,0
;	dw	SC00, SC01, SC02, SC03

FLAGS:	
FLAG0		db	0	;
FLAG1		db	0	;scribe agrees
FLAG2		db	0	;targets killed
FLAG3		db	0	;make centurion angry

FLAGS_END:


current_thread_running		db		0			;from 0 to 3
threads_flags				db		00001111b	;indicates if bit N-> thread N is freezable on conversation
												;bit on means is freezable

THREADS_0:	ds THREAD_RECORD
THREADS_1:	ds THREAD_RECORD
THREADS_2:	ds THREAD_RECORD
THREADS_3:	ds THREAD_RECORD
THREADS_END: 

save_sp_for_later:		dw	0

thread_finished:		db	0

list_pending_threads	ds (MAX_NUMBER_THREADS + 1)		;last item must be #FF


mem_end:			