

PROTA_ID	                equ     1
MOVING_TARGET_ID            equ     2
WEAPONLASER_ID              equ     3
REGULAREXPLOSION_ID			equ		4
NPC_1_ID					equ		5
ROMAN_QUEUER_ID				equ		6
ROMAN_SOLDIER_ID			equ		7
ITEM_PERMIT_ID				equ		8
ROMAN_PILUM_DEALER			equ		9
PUSHABLE_BLOCK_ID			equ		10
ROMAN_CENTURION_ID			equ		11


actorId2Avatar_table:
	db	0           ;PROTA_ID
	db	0           ;MOVING_TARGET_ID
	db	0           ;WEAPONLASER_ID
	db	0           ;REGULAREXPLOSION_ID
	db	2           ;NPC_1_ID
	db	6           ;ROMAN_QUEUER_ID
	db	3           ;ROMAN_SOLDIER_ID
	db	1           ;ITEM_PERMIT_ID
	db	4           ;ROMAN_PILUM_DEALER
	db	0			;PUSHABLE_BLOCK_ID
	db  5			;ROMAN_CENTURION_ID	



init_enemy_by_id_table:
        dw      #ffff           	 	;empty  0
		dw		init_player_variables	;PROTA_ID
        dw      InitMovingTarget   	 	;MOVING_TARGET_ID
		dw      Init_WeaponLaser     	;WEAPONLASER_ID
		dw		Init_RegularExplosion	;REGULAREXPLOSION_ID
		dw		InitNpc_1				;NPC_1_ID
		dw		InitRomanQueuer			;ROMAN_QUEUER_ID
		dw		InitRomanSoldier		;ROMAN_SOLDIER_ID
		dw		InitItem				;ITEM_PERMIT_ID
		dw		InitNpc_1				;ROMAN_PILUM_DEALER
		dw		InitPushableBlock		;PUSHABLE_BLOCK_ID
		dw		InitItem				;ROMAN_CENTURION_ID


;Moving									byte	; 0 not moving
;Life									byte
;ControlFlags							byte	;b7:	killing this actor, b6 player shoot sensitive
;SpriteId								byte	;from 0 to N
;update_logic_ptr						word
;kill_logic_ptr							word
;shot_collision_ptr						word
;shape_info_ptr							word
;update_scenes_ptr						word
;usable_script_table_index				byte
;backgroundCollisionListPtr				word	1byte=list size, nbytes=passable iso objects ids 

ActorSetupInfoTable:
;PROTA_ID
	db	0, 10, 00001000b, SCENE_PLAYER_RIGHT_0	;player controlled
	dw	update_player_variables
	dw	EnemyRegularKill
	dw	#ffff							;main loop controls that
	dw	#ffff							;main loop controls that
	dw	update_player_scene
	db	#ff								;usable_script_table_index
	dw  BackgroundCollisionList_Regular

;MOVING_TARGET_ID
	db	1, 10, 01100000b, SCENE_TARGET_0
	dw	LogicMovingTarget
	dw	ActorScriptedKill;EnemyRegularKill
	dw	ShotCollisionTarget;ShotCollisionRegular
	dw	IMPACT_SHAPE_COMMON
	dw	MovingTargetUpdateScene
	db	#ff								;usable_script_table_index
	dw  BackgroundCollisionList_Regular

;WEAPONLASER_ID
	db	1, #FF, 00000000b, SCENE_WEAPONLASER_0
	dw	Logic_WeaponLaser
	dw	ActorScriptedKillNoExplosion
	dw	#ffff				;N/A
	dw	#ffff				;N/A
	dw	NoAnim				;N/A
	db	#ff								;usable_script_table_index
	dw  BackgroundCollisionList_Shot

;REGULAREXPLOSION_ID
	db	0, #FF, 00000000b, SCENE_REGULAREXPLOSION_0
	dw	Logic_RegularExplosion
	dw	EmptyKill
	dw	#ffff				;N/A	
	dw	#ffff				;N/A
	dw	NoAnim				;N/A
	db	#ff								;usable_script_table_index
	dw  BackgroundCollisionList_Regular

;NPC_1_ID ;this is actually the scribe!
	db	0, #FF, 00100101b, SCENE_SCRIBE_DOWN_0
	dw	LogicNpc_1
	dw	EnemyRegularKill
	dw	ShotCollisionRegular
	dw	IMPACT_SHAPE_COMMON
	dw	Npc1UpdateScene
	db	SCRIPT_INDEX_2_ACTOR_ACTION_SCRIBE		;usable_script_table_index
	dw  BackgroundCollisionList_Regular


;ROMAN_QUEUER_ID
	db	1, #FF, 00100100b, SCENE_ROMAN_QUEUER_0_UP_0
	dw	LogicRomanQueuer
	dw	EmptyKill
	dw	ShotCollisionRegular
	dw	IMPACT_SHAPE_COMMON
	dw	RomanQueuerUpdateScene
	db	SCRIPT_INDEX_7_ACTOR_ACTION_ROMAN_QUEUER		;usable_script_table_index
	dw  BackgroundCollisionList_Regular



;ROMAN_SOLDIER_ID
	db	0, #FF, 00100101b, SCENE_SOLDIER_DOWN_0
	dw	LogicRomanSoldier
	dw	EnemyRegularKill
	dw	ShotCollisionRegular
	dw	IMPACT_SHAPE_COMMON
	dw	RomanSoldierUpdateScene
	db	SCRIPT_INDEX_8_ACTOR_ACTION_ROMAN_SOLDIER		;usable_script_table_index
	dw  BackgroundCollisionList_Regular




;ITEM_PERMIT_ID
	db	0, #FF, 00100100b, SCENE_PERMIT_0
	dw	LogicItem
	dw	EmptyKill
	dw	ShotCollisionRegular
	dw	IMPACT_SHAPE_COMMON
	dw	ItemUpdateScene
	db	SCRIPT_INDEX_1_ACTOR_ACTION_PERMIT		;usable_script_table_index
	dw  BackgroundCollisionList_Regular



;ROMAN_PILUM_DEALER
	db	0, #FF, 00100101b, SCENE_ROMAN_QUEUER_3_RIGHT_0
	dw	LogicNpc_1	;nothing
	dw	EmptyKill
	dw	ShotCollisionRegular
	dw	IMPACT_SHAPE_COMMON
	dw	RomanPilumDealerUpdateScene
	db	SCRIPT_INDEX_10_ACTOR_ACTION_ROMAN_PILUM_DEALER		;usable_script_table_index
	dw  BackgroundCollisionList_Regular


;PUSHABLE_BLOCK_ID
	db	0, #FF, 00100100b, SCENE_REGULAREXPLOSION_0
	dw	LogicPushableBlock	;nothing
	dw	EmptyKill
	dw	ShotCollisionRegular
	dw	IMPACT_SHAPE_COMMON
	dw	ItemUpdateScene
	db	SCRIPT_INDEX_12_ACTOR_PUSH_ITEM		;usable_script_table_index
	dw  BackgroundCollisionList_Regular


;ROMAN_CENTURION_ID
;NPC_1_ID ;this is actually the scribe!
	db	0, #FF, 00100101b, SCENE_CENTURION_0
	dw	LogicNpc_1
	dw	EnemyRegularKill
	dw	ShotCollisionRegular
	dw	IMPACT_SHAPE_COMMON
	dw	LogicNpc_1
	db	SCRIPT_INDEX_14_ASKING_CENTURION		;usable_script_table_index
	dw  BackgroundCollisionList_Regular


NoAnim:
	ret




IMPACT_SHAPE_COMMON			equ				ImpactAreasInfo+0
IMPACT_SHAPE_LARGE			equ				ImpactAreasInfo+4
IMPACT_SHAPE_NPC_USE		equ				ImpactAreasInfo+8
;----------------------------------------------------------------------------
; Shapes/sizes of actors used to check "touch" events
;
; Offset Y, radius Y, offset X, radius X
;----------------------------------------------------------------------------
ImpactAreasInfo:    
					db 	0,  19,  0,  19			;Común 											;IMPACT_SHAPE_COMMON
					db  8,  7,  16,15			;Large											;IMPACT_SHAPE_LARGE
					db	0,  10, 0, 10
					;db	0,  6, 0, 6				;Npc use										;IMPACT_SHAPE_NPC_USE
					;db  24,16,  24,16			;Boss Cangrejo 									;
					;db	4,  6,  4,  6			;Boss Kraken ojo								;



;
;backgroundCollisionListPtr
;1 byte = number of list elements
;n bytes = elements ... isometric object Id not collidable, so if actor can get through this ids
BackgroundCollisionList_Regular:		
		db		#01, #ff
BackgroundCollisionList_Shot:		
		db		#02, #ff, #17










;=====================================================================================
;=====================================================================================
;=====================================================================================
;=====================================================================================
scenes_table:

SPRITE_ID_BASE      equ     0
;	assign SPRITE_ID_BASE	0
SCENE_PLAYER_RIGHT_0		equ		SPRITE_ID_BASE+0
SCENE_PLAYER_RIGHT_1		equ		SPRITE_ID_BASE+1
SCENE_PLAYER_RIGHT_2		equ		SPRITE_ID_BASE+2
SCENE_PLAYER_RIGHT_3		equ		SPRITE_ID_BASE+3
SCENE_PLAYER_DOWN_0		equ		SPRITE_ID_BASE+4
SCENE_PLAYER_DOWN_1		equ		SPRITE_ID_BASE+5
SCENE_PLAYER_DOWN_2		equ		SPRITE_ID_BASE+6
SCENE_PLAYER_DOWN_3		equ		SPRITE_ID_BASE+7
SCENE_PLAYER_LEFT_0		equ		SPRITE_ID_BASE+8
SCENE_PLAYER_LEFT_1		equ		SPRITE_ID_BASE+9
SCENE_PLAYER_LEFT_2		equ		SPRITE_ID_BASE+10
SCENE_PLAYER_LEFT_3		equ		SPRITE_ID_BASE+11
SCENE_PLAYER_UP_0		equ		SPRITE_ID_BASE+12
SCENE_PLAYER_UP_1		equ		SPRITE_ID_BASE+13
SCENE_PLAYER_UP_2		equ		SPRITE_ID_BASE+14
SCENE_PLAYER_UP_3		equ		SPRITE_ID_BASE+15
		dw	player_scene_right_0
		dw	player_scene_right_1
		dw	player_scene_right_2
		dw	player_scene_right_1
		dw	player_scene_down_0
		dw	player_scene_down_1
		dw	player_scene_down_2
		dw	player_scene_down_1
		dw	player_scene_left_0
		dw	player_scene_left_1
		dw	player_scene_left_2
		dw	player_scene_left_1	
		dw	player_scene_up_0
		dw	player_scene_up_1
		dw	player_scene_up_2	
		dw	player_scene_up_1

SCENE_ROMAN_QUEUER_0_RIGHT_0		equ		SPRITE_ID_BASE+16
SCENE_ROMAN_QUEUER_0_RIGHT_1		equ		SPRITE_ID_BASE+17
SCENE_ROMAN_QUEUER_0_RIGHT_2		equ		SPRITE_ID_BASE+18
SCENE_ROMAN_QUEUER_0_RIGHT_3		equ		SPRITE_ID_BASE+19
SCENE_ROMAN_QUEUER_0_DOWN_0		equ		SPRITE_ID_BASE+20
SCENE_ROMAN_QUEUER_0_DOWN_1		equ		SPRITE_ID_BASE+21
SCENE_ROMAN_QUEUER_0_DOWN_2		equ		SPRITE_ID_BASE+22
SCENE_ROMAN_QUEUER_0_DOWN_3		equ		SPRITE_ID_BASE+23
SCENE_ROMAN_QUEUER_0_LEFT_0		equ		SPRITE_ID_BASE+24
SCENE_ROMAN_QUEUER_0_LEFT_1		equ		SPRITE_ID_BASE+25
SCENE_ROMAN_QUEUER_0_LEFT_2		equ		SPRITE_ID_BASE+26
SCENE_ROMAN_QUEUER_0_LEFT_3		equ		SPRITE_ID_BASE+27
SCENE_ROMAN_QUEUER_0_UP_0		equ		SPRITE_ID_BASE+28
SCENE_ROMAN_QUEUER_0_UP_1		equ		SPRITE_ID_BASE+29
SCENE_ROMAN_QUEUER_0_UP_2		equ		SPRITE_ID_BASE+30
SCENE_ROMAN_QUEUER_0_UP_3		equ		SPRITE_ID_BASE+31
		dw	roman_queuer_scene_0_right_0
		dw	roman_queuer_scene_0_right_1
		dw	roman_queuer_scene_0_right_2
		dw	roman_queuer_scene_0_right_1
		dw	roman_queuer_scene_0_down_0
		dw	roman_queuer_scene_0_down_1
		dw	roman_queuer_scene_0_down_2
		dw	roman_queuer_scene_0_down_1
		dw	roman_queuer_scene_0_left_0
		dw	roman_queuer_scene_0_left_1
		dw	roman_queuer_scene_0_left_2
		dw	roman_queuer_scene_0_left_1
		dw	roman_queuer_scene_0_up_0
		dw	roman_queuer_scene_0_up_1
		dw	roman_queuer_scene_0_up_2	
		dw	roman_queuer_scene_0_up_1

SCENE_ROMAN_QUEUER_1_RIGHT_0		equ		SPRITE_ID_BASE+32
SCENE_ROMAN_QUEUER_1_RIGHT_1		equ		SPRITE_ID_BASE+33
SCENE_ROMAN_QUEUER_1_RIGHT_2		equ		SPRITE_ID_BASE+34
SCENE_ROMAN_QUEUER_1_RIGHT_3		equ		SPRITE_ID_BASE+35
SCENE_ROMAN_QUEUER_1_DOWN_0		equ		SPRITE_ID_BASE+36
SCENE_ROMAN_QUEUER_1_DOWN_1		equ		SPRITE_ID_BASE+37
SCENE_ROMAN_QUEUER_1_DOWN_2		equ		SPRITE_ID_BASE+38
SCENE_ROMAN_QUEUER_1_DOWN_3		equ		SPRITE_ID_BASE+39
SCENE_ROMAN_QUEUER_1_LEFT_0		equ		SPRITE_ID_BASE+40
SCENE_ROMAN_QUEUER_1_LEFT_1		equ		SPRITE_ID_BASE+41
SCENE_ROMAN_QUEUER_1_LEFT_2		equ		SPRITE_ID_BASE+42
SCENE_ROMAN_QUEUER_1_LEFT_3		equ		SPRITE_ID_BASE+43
SCENE_ROMAN_QUEUER_1_UP_0		equ		SPRITE_ID_BASE+44
SCENE_ROMAN_QUEUER_1_UP_1		equ		SPRITE_ID_BASE+45
SCENE_ROMAN_QUEUER_1_UP_2		equ		SPRITE_ID_BASE+46
SCENE_ROMAN_QUEUER_1_UP_3		equ		SPRITE_ID_BASE+47
		dw	roman_queuer_scene_1_right_0
		dw	roman_queuer_scene_1_right_1
		dw	roman_queuer_scene_1_right_2
		dw	roman_queuer_scene_1_right_1
		dw	roman_queuer_scene_1_down_0
		dw	roman_queuer_scene_1_down_1
		dw	roman_queuer_scene_1_down_2
		dw	roman_queuer_scene_1_down_1
		dw	roman_queuer_scene_1_left_0
		dw	roman_queuer_scene_1_left_1
		dw	roman_queuer_scene_1_left_2
		dw	roman_queuer_scene_1_left_1
		dw	roman_queuer_scene_1_up_0
		dw	roman_queuer_scene_1_up_1
		dw	roman_queuer_scene_1_up_2	
		dw	roman_queuer_scene_1_up_1

SCENE_ROMAN_QUEUER_2_RIGHT_0		equ		SPRITE_ID_BASE+48
SCENE_ROMAN_QUEUER_2_RIGHT_1		equ		SPRITE_ID_BASE+49
SCENE_ROMAN_QUEUER_2_RIGHT_2		equ		SPRITE_ID_BASE+50
SCENE_ROMAN_QUEUER_2_RIGHT_3		equ		SPRITE_ID_BASE+51
SCENE_ROMAN_QUEUER_2_DOWN_0		equ		SPRITE_ID_BASE+52
SCENE_ROMAN_QUEUER_2_DOWN_1		equ		SPRITE_ID_BASE+53
SCENE_ROMAN_QUEUER_2_DOWN_2		equ		SPRITE_ID_BASE+54
SCENE_ROMAN_QUEUER_2_DOWN_3		equ		SPRITE_ID_BASE+55
SCENE_ROMAN_QUEUER_2_LEFT_0		equ		SPRITE_ID_BASE+56
SCENE_ROMAN_QUEUER_2_LEFT_1		equ		SPRITE_ID_BASE+57
SCENE_ROMAN_QUEUER_2_LEFT_2		equ		SPRITE_ID_BASE+58
SCENE_ROMAN_QUEUER_2_LEFT_3		equ		SPRITE_ID_BASE+59
SCENE_ROMAN_QUEUER_2_UP_0		equ		SPRITE_ID_BASE+60
SCENE_ROMAN_QUEUER_2_UP_1		equ		SPRITE_ID_BASE+61
SCENE_ROMAN_QUEUER_2_UP_2		equ		SPRITE_ID_BASE+62
SCENE_ROMAN_QUEUER_2_UP_3		equ		SPRITE_ID_BASE+63
		dw	roman_queuer_scene_2_right_0
		dw	roman_queuer_scene_2_right_1
		dw	roman_queuer_scene_2_right_2
		dw	roman_queuer_scene_2_right_1
		dw	roman_queuer_scene_2_down_0
		dw	roman_queuer_scene_2_down_1
		dw	roman_queuer_scene_2_down_2
		dw	roman_queuer_scene_2_down_1
		dw	roman_queuer_scene_2_left_0
		dw	roman_queuer_scene_2_left_1
		dw	roman_queuer_scene_2_left_2
		dw	roman_queuer_scene_2_left_1
		dw	roman_queuer_scene_2_up_0
		dw	roman_queuer_scene_2_up_1
		dw	roman_queuer_scene_2_up_2	
		dw	roman_queuer_scene_2_up_1

SCENE_ROMAN_QUEUER_3_RIGHT_0		equ		SPRITE_ID_BASE+64
SCENE_ROMAN_QUEUER_3_RIGHT_1		equ		SPRITE_ID_BASE+65
SCENE_ROMAN_QUEUER_3_RIGHT_2		equ		SPRITE_ID_BASE+66
SCENE_ROMAN_QUEUER_3_RIGHT_3		equ		SPRITE_ID_BASE+67
SCENE_ROMAN_QUEUER_3_DOWN_0		equ		SPRITE_ID_BASE+68
SCENE_ROMAN_QUEUER_3_DOWN_1		equ		SPRITE_ID_BASE+69
SCENE_ROMAN_QUEUER_3_DOWN_2		equ		SPRITE_ID_BASE+70
SCENE_ROMAN_QUEUER_3_DOWN_3		equ		SPRITE_ID_BASE+71
SCENE_ROMAN_QUEUER_3_LEFT_0		equ		SPRITE_ID_BASE+72
SCENE_ROMAN_QUEUER_3_LEFT_1		equ		SPRITE_ID_BASE+73
SCENE_ROMAN_QUEUER_3_LEFT_2		equ		SPRITE_ID_BASE+74
SCENE_ROMAN_QUEUER_3_LEFT_3		equ		SPRITE_ID_BASE+75
SCENE_ROMAN_QUEUER_3_UP_0		equ		SPRITE_ID_BASE+76
SCENE_ROMAN_QUEUER_3_UP_1		equ		SPRITE_ID_BASE+77
SCENE_ROMAN_QUEUER_3_UP_2		equ		SPRITE_ID_BASE+78
SCENE_ROMAN_QUEUER_3_UP_3		equ		SPRITE_ID_BASE+79
		dw	roman_queuer_scene_3_right_0
		dw	roman_queuer_scene_3_right_1
		dw	roman_queuer_scene_3_right_2
		dw	roman_queuer_scene_3_right_1
		dw	roman_queuer_scene_3_down_0
		dw	roman_queuer_scene_3_down_1
		dw	roman_queuer_scene_3_down_2
		dw	roman_queuer_scene_3_down_1
		dw	roman_queuer_scene_3_left_0
		dw	roman_queuer_scene_3_left_1
		dw	roman_queuer_scene_3_left_2
		dw	roman_queuer_scene_3_left_1
		dw	roman_queuer_scene_3_up_0
		dw	roman_queuer_scene_3_up_1
		dw	roman_queuer_scene_3_up_2	
		dw	roman_queuer_scene_3_up_1

SCENE_SOLDIER_RIGHT_0		equ		SPRITE_ID_BASE+80
SCENE_SOLDIER_RIGHT_1		equ		SPRITE_ID_BASE+81
SCENE_SOLDIER_RIGHT_2		equ		SPRITE_ID_BASE+82
SCENE_SOLDIER_RIGHT_3		equ		SPRITE_ID_BASE+83
SCENE_SOLDIER_DOWN_0		equ		SPRITE_ID_BASE+84
SCENE_SOLDIER_DOWN_1		equ		SPRITE_ID_BASE+85
SCENE_SOLDIER_DOWN_2		equ		SPRITE_ID_BASE+86
SCENE_SOLDIER_DOWN_3		equ		SPRITE_ID_BASE+87
SCENE_SOLDIER_LEFT_0		equ		SPRITE_ID_BASE+88
SCENE_SOLDIER_LEFT_1		equ		SPRITE_ID_BASE+89
SCENE_SOLDIER_LEFT_2		equ		SPRITE_ID_BASE+90
SCENE_SOLDIER_LEFT_3		equ		SPRITE_ID_BASE+91
SCENE_SOLDIER_UP_0		equ		SPRITE_ID_BASE+92
SCENE_SOLDIER_UP_1		equ		SPRITE_ID_BASE+93
SCENE_SOLDIER_UP_2		equ		SPRITE_ID_BASE+94
SCENE_SOLDIER_UP_3		equ		SPRITE_ID_BASE+95
		dw	soldier_scene_right_0
		dw	soldier_scene_right_1
		dw	soldier_scene_right_2
		dw	soldier_scene_right_1
		dw	soldier_scene_down_0
		dw	soldier_scene_down_1
		dw	soldier_scene_down_2
		dw	soldier_scene_down_1
		dw	soldier_scene_left_0
		dw	soldier_scene_left_1
		dw	soldier_scene_left_2
		dw	soldier_scene_left_1
		dw	soldier_scene_up_0
		dw	soldier_scene_up_1
		dw	soldier_scene_up_2
		dw	soldier_scene_up_1


SCENE_SCRIBE_DOWN_0		equ		SPRITE_ID_BASE+96
SCENE_SCRIBE_DOWN_1		equ		SPRITE_ID_BASE+97
SCENE_SCRIBE_DOWN_2		equ		SPRITE_ID_BASE+98
SCENE_SCRIBE_DOWN_3		equ		SPRITE_ID_BASE+99
		dw	scribe_scene_down_0
		dw	scribe_scene_down_1
		dw	scribe_scene_down_2
		dw	scribe_scene_down_1

SCENE_WEAPONLASER_0		equ		SPRITE_ID_BASE+100
SCENE_WEAPONLASER_1		equ		SPRITE_ID_BASE+101
		dw	weaponlaser_down_0
		dw	weaponlaser_right_0

SCENE_TARGETHIT_0		equ		SPRITE_ID_BASE+102
SCENE_TARGETHIT_1		equ		SPRITE_ID_BASE+103
SCENE_TARGETHIT_2		equ		SPRITE_ID_BASE+104
SCENE_TARGETHIT_3		equ		SPRITE_ID_BASE+105
		dw	targethit_down_0
		dw	targethit_down_1
		dw	targethit_down_2
		dw	targethit_down_3		


SCENE_TARGET_0		equ		SPRITE_ID_BASE+106
SCENE_TARGET_1		equ		SPRITE_ID_BASE+107
SCENE_TARGET_2		equ		SPRITE_ID_BASE+108
SCENE_TARGET_3		equ		SPRITE_ID_BASE+109
		dw	target_down_1
		dw	target_down_2
		dw	target_down_1
		dw	target_down_0


SCENE_TARGETDONE_0		equ		SPRITE_ID_BASE+110
		dw	targetdone_down_3

SCENE_REGULAREXPLOSION_0		equ		SPRITE_ID_BASE+111
SCENE_REGULAREXPLOSION_1		equ		SPRITE_ID_BASE+112
SCENE_REGULAREXPLOSION_2		equ		SPRITE_ID_BASE+113
		dw	regularExplosion_down_0
		dw	regularExplosion_down_1
		dw	regularExplosion_down_2

SCENE_CENTURION_0		equ		SPRITE_ID_BASE+114
SCENE_CENTURION_1		equ		SPRITE_ID_BASE+115
SCENE_CENTURION_2		equ		SPRITE_ID_BASE+116
		dw	centurion_scene_right_0
		dw	centurion_scene_right_1
		dw	centurion_scene_right_2

SCENE_PERMIT_0		equ		SPRITE_ID_BASE+117
		dw	permit_scene_down_0











player_scene_up_0:
	dw ISO_SPRITES_X_BASE_0 + 124,ISO_SPRITES_Y_BASE_0 + 68
	db 18,33
	db -8,-30

player_scene_up_1:
	dw ISO_SPRITES_X_BASE_0 + 62,ISO_SPRITES_Y_BASE_0 + 34
	db 14,34
	db -6,-31

player_scene_up_2:
	dw ISO_SPRITES_X_BASE_0 + 17,ISO_SPRITES_Y_BASE_0 + 101
	db 17,32
	db -8,-30

player_scene_down_0:
	dw ISO_SPRITES_X_BASE_0 + 0,ISO_SPRITES_Y_BASE_0 + 68
	db 21,33
	db -10,-30

player_scene_down_1:
	dw ISO_SPRITES_X_BASE_0 + 21,ISO_SPRITES_Y_BASE_0 + 68
	db 15,33
	db -7,-30

player_scene_down_2:
	dw ISO_SPRITES_X_BASE_0 + 36,ISO_SPRITES_Y_BASE_0 + 68
	db 17,33
	db -9,-30

player_scene_right_0:
	dw ISO_SPRITES_X_BASE_0 + 71,ISO_SPRITES_Y_BASE_0 + 68
	db 21,33
	db -11,-30

player_scene_right_1:
	dw ISO_SPRITES_X_BASE_0 + 92,ISO_SPRITES_Y_BASE_0 + 68
	db 15,33
	db -8,-30

player_scene_right_2:
	dw ISO_SPRITES_X_BASE_0 + 107,ISO_SPRITES_Y_BASE_0 + 68
	db 17,33
	db -8,-30

player_scene_left_0:
	dw ISO_SPRITES_X_BASE_0 + 53,ISO_SPRITES_Y_BASE_0 + 68
	db 18,33
	db -9,-30

player_scene_left_1:
	dw ISO_SPRITES_X_BASE_0 + 48,ISO_SPRITES_Y_BASE_0 + 34
	db 14,34
	db -7,-31

player_scene_left_2:
	dw ISO_SPRITES_X_BASE_0 + 0,ISO_SPRITES_Y_BASE_0 + 101
	db 17,32
	db -8,-30

roman_queuer_scene_0_up_0:
	dw ISO_SPRITES_X_BASE_0 + 80,ISO_SPRITES_Y_BASE_0 + 101
	db 18,32
	db -8,-29

roman_queuer_scene_0_up_1:
	dw ISO_SPRITES_X_BASE_0 + 156,ISO_SPRITES_Y_BASE_0 + 68
	db 14,33
	db -6,-30

roman_queuer_scene_0_up_2:
	dw ISO_SPRITES_X_BASE_0 + 91,ISO_SPRITES_Y_BASE_0 + 133
	db 17,31
	db -8,-29

roman_queuer_scene_0_down_0:
	dw ISO_SPRITES_X_BASE_0 + 0,ISO_SPRITES_Y_BASE_0 + 133
	db 21,31
	db -10,-28

roman_queuer_scene_0_down_1:
	dw ISO_SPRITES_X_BASE_0 + 34,ISO_SPRITES_Y_BASE_0 + 101
	db 14,32
	db -7,-29

roman_queuer_scene_0_down_2:
	dw ISO_SPRITES_X_BASE_0 + 21,ISO_SPRITES_Y_BASE_0 + 133
	db 16,31
	db -9,-28

roman_queuer_scene_0_right_0:
	dw ISO_SPRITES_X_BASE_0 + 54,ISO_SPRITES_Y_BASE_0 + 133
	db 21,31
	db -10,-28

roman_queuer_scene_0_right_1:
	dw ISO_SPRITES_X_BASE_0 + 66,ISO_SPRITES_Y_BASE_0 + 101
	db 14,32
	db -6,-29

roman_queuer_scene_0_right_2:
	dw ISO_SPRITES_X_BASE_0 + 75,ISO_SPRITES_Y_BASE_0 + 133
	db 16,31
	db -6,-28

roman_queuer_scene_0_left_0:
	dw ISO_SPRITES_X_BASE_0 + 48,ISO_SPRITES_Y_BASE_0 + 101
	db 18,32
	db -9,-29

roman_queuer_scene_0_left_1:
	dw ISO_SPRITES_X_BASE_0 + 142,ISO_SPRITES_Y_BASE_0 + 68
	db 14,33
	db -7,-30

roman_queuer_scene_0_left_2:
	dw ISO_SPRITES_X_BASE_0 + 37,ISO_SPRITES_Y_BASE_0 + 133
	db 17,31
	db -8,-29

roman_queuer_scene_1_up_0:
	dw ISO_SPRITES_X_BASE_0 + 154,ISO_SPRITES_Y_BASE_0 + 133
	db 18,31
	db -8,-28

roman_queuer_scene_1_up_1:
	dw ISO_SPRITES_X_BASE_0 + 112,ISO_SPRITES_Y_BASE_0 + 101
	db 14,32
	db -6,-29

roman_queuer_scene_1_up_2:
	dw ISO_SPRITES_X_BASE_0 + 235,ISO_SPRITES_Y_BASE_0 + 34
	db 17,30
	db -8,-28

roman_queuer_scene_1_down_0:
	dw ISO_SPRITES_X_BASE_0 + 0,ISO_SPRITES_Y_BASE_0 + 164
	db 21,30
	db -10,-27

roman_queuer_scene_1_down_1:
	dw ISO_SPRITES_X_BASE_0 + 108,ISO_SPRITES_Y_BASE_0 + 133
	db 14,31
	db -7,-28

roman_queuer_scene_1_down_2:
	dw ISO_SPRITES_X_BASE_0 + 21,ISO_SPRITES_Y_BASE_0 + 164
	db 16,30
	db -9,-27

roman_queuer_scene_1_right_0:
	dw ISO_SPRITES_X_BASE_0 + 54,ISO_SPRITES_Y_BASE_0 + 164
	db 21,30
	db -11,-27

roman_queuer_scene_1_right_1:
	dw ISO_SPRITES_X_BASE_0 + 140,ISO_SPRITES_Y_BASE_0 + 133
	db 14,31
	db -7,-28

roman_queuer_scene_1_right_2:
	dw ISO_SPRITES_X_BASE_0 + 75,ISO_SPRITES_Y_BASE_0 + 164
	db 16,30
	db -7,-27

roman_queuer_scene_1_left_0:
	dw ISO_SPRITES_X_BASE_0 + 122,ISO_SPRITES_Y_BASE_0 + 133
	db 18,31
	db -9,-28

roman_queuer_scene_1_left_1:
	dw ISO_SPRITES_X_BASE_0 + 98,ISO_SPRITES_Y_BASE_0 + 101
	db 14,32
	db -7,-29

roman_queuer_scene_1_left_2:
	dw ISO_SPRITES_X_BASE_0 + 37,ISO_SPRITES_Y_BASE_0 + 164
	db 17,30
	db -8,-28

soldier_scene_up_0:
	dw ISO_SPRITES_X_BASE_0 + 217,ISO_SPRITES_Y_BASE_0 + 0
	db 25,34
	db -12,-31

soldier_scene_up_1:
	dw ISO_SPRITES_X_BASE_0 + 0,ISO_SPRITES_Y_BASE_0 + 34
	db 24,34
	db -12,-31

soldier_scene_up_2:
	dw ISO_SPRITES_X_BASE_0 + 24,ISO_SPRITES_Y_BASE_0 + 34
	db 24,34
	db -12,-31

soldier_scene_down_0:
	dw ISO_SPRITES_X_BASE_0 + 0,ISO_SPRITES_Y_BASE_0 + 0
	db 26,34
	db -12,-31

soldier_scene_down_1:
	dw ISO_SPRITES_X_BASE_0 + 26,ISO_SPRITES_Y_BASE_0 + 0
	db 24,34
	db -12,-31

soldier_scene_down_2:
	dw ISO_SPRITES_X_BASE_0 + 50,ISO_SPRITES_Y_BASE_0 + 0
	db 24,34
	db -12,-31

soldier_scene_right_0:
	dw ISO_SPRITES_X_BASE_0 + 147,ISO_SPRITES_Y_BASE_0 + 0
	db 24,34
	db -11,-31

soldier_scene_right_1:
	dw ISO_SPRITES_X_BASE_0 + 171,ISO_SPRITES_Y_BASE_0 + 0
	db 23,34
	db -11,-31

soldier_scene_right_2:
	dw ISO_SPRITES_X_BASE_0 + 194,ISO_SPRITES_Y_BASE_0 + 0
	db 23,34
	db -11,-31

soldier_scene_left_0:
	dw ISO_SPRITES_X_BASE_0 + 74,ISO_SPRITES_Y_BASE_0 + 0
	db 25,34
	db -12,-31

soldier_scene_left_1:
	dw ISO_SPRITES_X_BASE_0 + 123,ISO_SPRITES_Y_BASE_0 + 0
	db 24,34
	db -11,-31

soldier_scene_left_2:
	dw ISO_SPRITES_X_BASE_0 + 99,ISO_SPRITES_Y_BASE_0 + 0
	db 24,34
	db -11,-32

centurion_scene_right_0:
	dw ISO_SPRITES_X_BASE_0 + 76,ISO_SPRITES_Y_BASE_0 + 34
	db 23,34
	db -11,-31

centurion_scene_right_1:
	dw ISO_SPRITES_X_BASE_0 + 170,ISO_SPRITES_Y_BASE_0 + 66
	db 29,35
	db -11,-32

centurion_scene_right_2:
	dw ISO_SPRITES_X_BASE_0 + 199,ISO_SPRITES_Y_BASE_0 + 67
	db 21,34
	db -11,-31

roman_queuer_scene_2_up_0:
	dw ISO_SPRITES_X_BASE_0 + 218,ISO_SPRITES_Y_BASE_0 + 133
	db 18,31
	db -8,-28

roman_queuer_scene_2_up_1:
	dw ISO_SPRITES_X_BASE_0 + 140,ISO_SPRITES_Y_BASE_0 + 101
	db 14,32
	db -6,-29

roman_queuer_scene_2_up_2:
	dw ISO_SPRITES_X_BASE_0 + 218,ISO_SPRITES_Y_BASE_0 + 34
	db 17,30
	db -8,-28

roman_queuer_scene_2_down_0:
	dw ISO_SPRITES_X_BASE_0 + 143,ISO_SPRITES_Y_BASE_0 + 34
	db 21,30
	db -10,-27

roman_queuer_scene_2_down_1:
	dw ISO_SPRITES_X_BASE_0 + 172,ISO_SPRITES_Y_BASE_0 + 133
	db 14,31
	db -7,-28

roman_queuer_scene_2_down_2:
	dw ISO_SPRITES_X_BASE_0 + 127,ISO_SPRITES_Y_BASE_0 + 34
	db 16,30
	db -9,-27

roman_queuer_scene_2_right_0:
	dw ISO_SPRITES_X_BASE_0 + 181,ISO_SPRITES_Y_BASE_0 + 34
	db 21,30
	db -11,-27

roman_queuer_scene_2_right_1:
	dw ISO_SPRITES_X_BASE_0 + 204,ISO_SPRITES_Y_BASE_0 + 133
	db 14,31
	db -7,-28

roman_queuer_scene_2_right_2:
	dw ISO_SPRITES_X_BASE_0 + 202,ISO_SPRITES_Y_BASE_0 + 34
	db 16,30
	db -7,-27

roman_queuer_scene_2_left_0:
	dw ISO_SPRITES_X_BASE_0 + 186,ISO_SPRITES_Y_BASE_0 + 133
	db 18,31
	db -9,-28

roman_queuer_scene_2_left_1:
	dw ISO_SPRITES_X_BASE_0 + 126,ISO_SPRITES_Y_BASE_0 + 101
	db 14,32
	db -7,-29

roman_queuer_scene_2_left_2:
	dw ISO_SPRITES_X_BASE_0 + 164,ISO_SPRITES_Y_BASE_0 + 34
	db 17,30
	db -8,-28

roman_queuer_scene_3_up_0:
	dw ISO_SPRITES_X_BASE_0 + 200,ISO_SPRITES_Y_BASE_0 + 101
	db 18,32
	db -8,-29

roman_queuer_scene_3_up_1:
	dw ISO_SPRITES_X_BASE_0 + 113,ISO_SPRITES_Y_BASE_0 + 34
	db 14,33
	db -6,-30

roman_queuer_scene_3_up_2:
	dw ISO_SPRITES_X_BASE_0 + 74,ISO_SPRITES_Y_BASE_0 + 194
	db 17,31
	db -8,-29

roman_queuer_scene_3_down_0:
	dw ISO_SPRITES_X_BASE_0 + 0,ISO_SPRITES_Y_BASE_0 + 194
	db 21,31
	db -10,-28

roman_queuer_scene_3_down_1:
	dw ISO_SPRITES_X_BASE_0 + 154,ISO_SPRITES_Y_BASE_0 + 101
	db 14,32
	db -7,-29

roman_queuer_scene_3_down_2:
	dw ISO_SPRITES_X_BASE_0 + 21,ISO_SPRITES_Y_BASE_0 + 194
	db 16,31
	db -9,-28

roman_queuer_scene_3_right_0:
	dw ISO_SPRITES_X_BASE_0 + 37,ISO_SPRITES_Y_BASE_0 + 194
	db 21,31
	db -10,-28

roman_queuer_scene_3_right_1:
	dw ISO_SPRITES_X_BASE_0 + 186,ISO_SPRITES_Y_BASE_0 + 101
	db 14,32
	db -6,-29

roman_queuer_scene_3_right_2:
	dw ISO_SPRITES_X_BASE_0 + 58,ISO_SPRITES_Y_BASE_0 + 194
	db 16,31
	db -6,-28

roman_queuer_scene_3_left_0:
	dw ISO_SPRITES_X_BASE_0 + 168,ISO_SPRITES_Y_BASE_0 + 101
	db 18,32
	db -9,-29

roman_queuer_scene_3_left_1:
	dw ISO_SPRITES_X_BASE_0 + 99,ISO_SPRITES_Y_BASE_0 + 34
	db 14,33
	db -7,-30

roman_queuer_scene_3_left_2:
	dw ISO_SPRITES_X_BASE_0 + 236,ISO_SPRITES_Y_BASE_0 + 133
	db 17,31
	db -8,-29

permit_scene_down_0:
	dw ISO_SPRITES_X_BASE_0 + 0,ISO_SPRITES_Y_BASE_0 + 225
	db 16,16
	db -8,-13

regularExplosion_down_0:
	dw ISO_SPRITES_X_BASE_0 + 48,ISO_SPRITES_Y_BASE_0 + 225
	db 16,20
	db -8,-17

regularExplosion_down_1:
	dw ISO_SPRITES_X_BASE_0 + 0,ISO_SPRITES_Y_BASE_0 + 241
	db 12,15
	db -6,-12

regularExplosion_down_2:
	dw ISO_SPRITES_X_BASE_0 + 12,ISO_SPRITES_Y_BASE_0 + 241
	db 8,10
	db -4,-7

weaponlaser_down_0:
	dw ISO_SPRITES_X_BASE_0 + 16,ISO_SPRITES_Y_BASE_0 + 225
	db 16,16
	db -8,-15

weaponlaser_right_0:
	dw ISO_SPRITES_X_BASE_0 + 32,ISO_SPRITES_Y_BASE_0 + 225
	db 16,16
	db -8,-15

target_down_0:
	dw ISO_SPRITES_X_BASE_0 + 91,ISO_SPRITES_Y_BASE_0 + 164
	db 40,36
	db -20,-33

target_down_1:
	dw ISO_SPRITES_X_BASE_0 + 131,ISO_SPRITES_Y_BASE_0 + 164
	db 38,36
	db -19,-32

target_down_2:
	dw ISO_SPRITES_X_BASE_0 + 169,ISO_SPRITES_Y_BASE_0 + 164
	db 40,36
	db -19,-32

targethit_down_0:
	dw ISO_SPRITES_X_BASE_0 + 209,ISO_SPRITES_Y_BASE_0 + 164
	db 41,36
	db -22,-32

targethit_down_1:
	dw ISO_SPRITES_X_BASE_0 + 91,ISO_SPRITES_Y_BASE_0 + 200
	db 44,40
	db -22,-35

targethit_down_2:
	dw ISO_SPRITES_X_BASE_0 + 135,ISO_SPRITES_Y_BASE_0 + 200
	db 47,40
	db -22,-34

targethit_down_3:
	dw ISO_SPRITES_X_BASE_0 + 182,ISO_SPRITES_Y_BASE_0 + 200
	db 39,38
	db -22,-31

targetdone_down_3:
	dw ISO_SPRITES_X_BASE_0 + 221,ISO_SPRITES_Y_BASE_0 + 200
	db 35,36
	db -22,-29






scribe_scene_down_0:
	dw ISO_SPRITES_X_BASE_1 + 74,ISO_SPRITES_Y_BASE_1 + 0
	db 37,46
	db -16,-45

scribe_scene_down_1:
	dw ISO_SPRITES_X_BASE_1 + 0,ISO_SPRITES_Y_BASE_1 + 0
	db 37,46
	db -16,-45

scribe_scene_down_2:
	dw ISO_SPRITES_X_BASE_1 + 37,ISO_SPRITES_Y_BASE_1 + 0
	db 37,46
	db -16,-45

