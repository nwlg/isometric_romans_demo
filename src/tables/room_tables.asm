;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;	
rooms_list:
	dw	room0
	dw	room1


room0:
	db	6									;zbuffer, 2d floor and ground level page number
	db	SCRIPT_INDEX_4_ROOM_0				;on enter room script id (#ff no script)
	db	(.actors_end - .actors_begin)/ROOM_ACTOR_STRUCT_SIZE
	db	.actors_end-room0					;number of bytes
	dw	TRIGGER_LIST_ROOM_0
.actors_begin	
	;db	MOVING_TARGET_ID, 4*16 -8, 14*16 -8, 0;		;id, x, y , ACTOR.Parameter
	;db	MOVING_TARGET_ID, 6*16 -8, 12*16 -8
	;db	NPC_1_ID, 5*16, 2*16+8, 0
	db	NPC_1_ID, 5*16+16, 4*16-2, 0
	db	ROMAN_SOLDIER_ID, 9*16, 1*16, 5
	db	ROMAN_QUEUER_ID, 6*16, 4*16, ROMAN_QUEUER_STATUS_EXIT_FROM_TABLE
	db	ROMAN_QUEUER_ID, 12*16-8, 12*16, ROMAN_QUEUER_STATUS_WAIT_QUEUE_0
.actors_end


room1:
	db	16
	db	SCRIPT_INDEX_13_ENTER_ROOM1
	db	(.actors_end - .actors_begin)/ROOM_ACTOR_STRUCT_SIZE
	db	.actors_end-room1					;
	dw	TRIGGER_LIST_ROOM_1
.actors_begin	
	db	ROMAN_SOLDIER_ID, 12*16, 9*16, 0
	db	ROMAN_PILUM_DEALER, 3*16, 12*16+8, 0
	db	MOVING_TARGET_ID, 2*16 -8, 3*16 -8, 0		;start moving right
	db	MOVING_TARGET_ID, 13*16 -8, 6*16 -8, #ff		;start moving left
.actors_end

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; Trigger lists
	;1 byte: #ff in use , #00 not in use
   ;1 byte: script number index at SCRIPT_TABLE to be triggered if condition is fullfilled
    ;    #FF means trigger not in use
    ;2 bytes: ptr trigger handler
    ;4 byte: parameters
TRIGGER_LIST_ROOM_0:
    ;db  #00
    ;dw  TRIGGER_ON_CONTROLLER_PRESSED
    ;db  01000000b,0,0,0       ;'P'
	db	#ff
    db  SCRIPT_INDEX_3_CHANGE_ROOM
    ;dw  TRIGGER_ON_ACTOR_2D_COORDS
	dw	TRIGGER_ON_PLAYER_2D_COORDS_RECTANGLE
    ;dw  player
    db	 10*16,0*16+1, 3*16,8
	;db  11*16 +8, 0*16 +1;+8     
	

	ds	TRIGGER_LIST_ROOM_0+(MAX_TRIGGERS_PER_ROOM*TRIGGER_RECORD_SIZE)-$,#FF


TRIGGER_LIST_ROOM_1:
	db	#ff
    db  SCRIPT_INDEX_3_CHANGE_ROOM
    ;dw  TRIGGER_ON_ACTOR_2D_COORDS
	dw	TRIGGER_ON_PLAYER_2D_COORDS_RECTANGLE
    ;dw  player
	db	 11*16,15*16+4, 3*16,8
    ;db  12*16 +8, 16*16 -1
	ds	TRIGGER_LIST_ROOM_1+(MAX_TRIGGERS_PER_ROOM*TRIGGER_RECORD_SIZE)-$,#FF
