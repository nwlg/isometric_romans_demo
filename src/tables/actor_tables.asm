

PROTA_ID	                equ     1
ENEMY_1_ID                  equ     2
WEAPONLASER_ID              equ     3
REGULAREXPLOSION_ID			equ		4
NPC_1_ID					equ		5
ROMAN_QUEUER_ID				equ		6
ROMAN_SOLDIER_ID			equ		7
ITEM_PERMIT_ID				equ		8






init_enemy_by_id_table:
        dw      #ffff           	 	;empty  0
		dw		init_player_variables	;PROTA_ID
        dw      InitEnemy_1     	 	;ENEMY_1_ID
		dw      Init_WeaponLaser     	;WEAPONLASER_ID
		dw		Init_RegularExplosion	;REGULAREXPLOSION_ID
		dw		InitNpc_1				;NPC_1_ID
		dw		InitRomanQueuer			;ROMAN_QUEUER_ID
		dw		InitRomanSoldier		;ROMAN_SOLDIER_ID
		dw		InitItem				;ITEM_PERMIT_ID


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
;NOTINUSEYET							byte

ActorSetupInfoTable:
;PROTA_ID
	db	0, 10, 00001000b, SCENE_PLAYER_RIGHT_0	;player controlled
	dw	update_player_variables
	dw	EnemyRegularKill
	dw	#ffff							;main loop controls that
	dw	#ffff							;main loop controls that
	dw	update_player_scene
	db	#ff								;usable_script_table_index
	db	#ff								;not in use

;ENEMY_1_ID
	db	1, 10, 01100000b, SCENE_ROMAN_QUEUER_0_RIGHT_0;SCENE_ENEMY_0
	dw	LogicEnemy_1
	dw	EnemyRegularKill
	dw	ShotCollisionRegular
	dw	IMPACT_SHAPE_COMMON
	dw	Enemy1UpdateScene
	db	#ff								;usable_script_table_index
	db	#ff								;not in use


;WEAPONLASER_ID
	db	1, #FF, 00000000b, SCENE_WEAPONLASER_0
	dw	Logic_WeaponLaser
	dw	EmptyKill
	dw	#ffff				;N/A
	dw	#ffff				;N/A
	dw	NoAnim				;N/A
	db	#ff								;usable_script_table_index
	db	#ff								;not in use

;REGULAREXPLOSION_ID
	db	0, #FF, 00000000b, SCENE_REGULAREXPLOSION_0
	dw	Logic_RegularExplosion
	dw	EmptyKill
	dw	#ffff				;N/A	
	dw	#ffff				;N/A
	dw	NoAnim				;N/A
	db	#ff								;usable_script_table_index
	db	#ff								;not in use

;NPC_1_ID ;this is actually the scrib!
	db	0, #FF, 00100101b, SCENE_SCRIB_DOWN_0
	dw	LogicNpc_1
	dw	EnemyRegularKill
	dw	ShotCollisionRegular
	dw	IMPACT_SHAPE_COMMON
	dw	Npc1UpdateScene
	db	SCRIPT_INDEX_2_ACTOR_ACTION_SCRIB		;usable_script_table_index
	db	#ff										;not in use


;ROMAN_QUEUER_ID
	db	1, #FF, 00100100b, SCENE_ROMAN_QUEUER_0_UP_0
	dw	LogicRomanQueuer
	dw	EmptyKill
	dw	ShotCollisionRegular
	dw	IMPACT_SHAPE_COMMON
	dw	RomanQueuerUpdateScene
	db	SCRIPT_INDEX_7_ACTOR_ACTION_ROMAN_QUEUER		;usable_script_table_index
	db	#ff								;not in use



;ROMAN_SOLDIER_ID
	db	0, #FF, 00100101b, SCENE_SOLDIER_DOWN_0
	dw	LogicRomanSoldier
	dw	EnemyRegularKill
	dw	ShotCollisionRegular
	dw	IMPACT_SHAPE_COMMON
	dw	RomanSoldierUpdateScene
	db	SCRIPT_INDEX_8_ACTOR_ACTION_ROMAN_SOLDIER		;usable_script_table_index
	db	#ff								;not in use




;ITEM_PERMIT_ID
	db	0, #FF, 00100100b, SCENE_PERMIT_0
	dw	LogicItem
	dw	EmptyKill
	dw	ShotCollisionRegular
	dw	IMPACT_SHAPE_COMMON
	dw	ItemUpdateScene
	db	SCRIPT_INDEX_1_ACTOR_ACTION_PERMIT		;usable_script_table_index
	db	#ff								;not in use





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
					db 	0,  9,  0,  9			;Común 											;IMPACT_SHAPE_COMMON
					db  8,  7,  16,15			;Large											;IMPACT_SHAPE_LARGE
					db	0,  6, 0, 6				;Npc use										;IMPACT_SHAPE_NPC_USE
					;db  24,16,  24,16			;Boss Cangrejo 									;
					;db	4,  6,  4,  6			;Boss Kraken ojo								;








scenes_table:
SCENE_PLAYER_UP_0					equ			0
SCENE_PLAYER_UP_1					equ			1
SCENE_PLAYER_UP_2					equ			2
SCENE_PLAYER_UP_3					equ			3
SCENE_PLAYER_RIGHT_0				equ			4
SCENE_PLAYER_RIGHT_1				equ			5
SCENE_PLAYER_RIGHT_2				equ			6
SCENE_PLAYER_RIGHT_3				equ			7
SCENE_PLAYER_DOWN_0					equ			8
SCENE_PLAYER_DOWN_1					equ			9
SCENE_PLAYER_DOWN_2					equ			10
SCENE_PLAYER_DOWN_3					equ			11
SCENE_PLAYER_LEFT_0					equ			12
SCENE_PLAYER_LEFT_1					equ			13
SCENE_PLAYER_LEFT_2					equ			14
SCENE_PLAYER_LEFT_3					equ			15
		dw	player_scene_up_0
		dw	player_scene_up_1
		dw	player_scene_up_2	
		dw	player_scene_up_1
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


SCENE_WEAPONLASER_0					equ			16		;up down  3 , 1
SCENE_WEAPONLASER_1					equ			17		;left right 2, 0
		dw	weaponlaser_down_0
		dw	weaponlaser_right_0


SCENE_REGULAREXPLOSION_0			equ			18
SCENE_REGULAREXPLOSION_1			equ			19
SCENE_REGULAREXPLOSION_2			equ			20
		dw	regularExplosion_down_0
		dw	regularExplosion_down_1
		dw	regularExplosion_down_2


SCENE_PERMIT_0						equ			21
		dw	permit_scene_down_0


SCENE_ROMAN_QUEUER_0_UP_0				equ			22
SCENE_ROMAN_QUEUER_0_UP_1				equ			23
SCENE_ROMAN_QUEUER_0_UP_2				equ			24
SCENE_ROMAN_QUEUER_0_UP_3				equ			25
SCENE_ROMAN_QUEUER_0_RIGHT_0			equ			26
SCENE_ROMAN_QUEUER_0_RIGHT_1			equ			27
SCENE_ROMAN_QUEUER_0_RIGHT_2			equ			28
SCENE_ROMAN_QUEUER_0_RIGHT_3			equ			29
SCENE_ROMAN_QUEUER_0_DOWN_0			equ			30
SCENE_ROMAN_QUEUER_0_DOWN_1			equ			31
SCENE_ROMAN_QUEUER_0_DOWN_2			equ			32
SCENE_ROMAN_QUEUER_0_DOWN_3			equ			33
SCENE_ROMAN_QUEUER_0_LEFT_0			equ			34
SCENE_ROMAN_QUEUER_0_LEFT_1			equ			35
SCENE_ROMAN_QUEUER_0_LEFT_2			equ			36
SCENE_ROMAN_QUEUER_0_LEFT_3			equ			37
		dw	roman_queuer_scene_0_up_0
		dw	roman_queuer_scene_0_up_1
		dw	roman_queuer_scene_0_up_2	
		dw	roman_queuer_scene_0_up_1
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




SCENE_ROMAN_QUEUER_1_UP_0				equ			38
SCENE_ROMAN_QUEUER_1_UP_1				equ			39
SCENE_ROMAN_QUEUER_1_UP_2				equ			40
SCENE_ROMAN_QUEUER_1_UP_3				equ			41
SCENE_ROMAN_QUEUER_1_RIGHT_0			equ			42
SCENE_ROMAN_QUEUER_1_RIGHT_1			equ			43
SCENE_ROMAN_QUEUER_1_RIGHT_2			equ			44
SCENE_ROMAN_QUEUER_1_RIGHT_3			equ			45
SCENE_ROMAN_QUEUER_1_DOWN_0			equ			46
SCENE_ROMAN_QUEUER_1_DOWN_1			equ			47
SCENE_ROMAN_QUEUER_1_DOWN_2			equ			48
SCENE_ROMAN_QUEUER_1_DOWN_3			equ			49
SCENE_ROMAN_QUEUER_1_LEFT_0			equ			50
SCENE_ROMAN_QUEUER_1_LEFT_1			equ			51
SCENE_ROMAN_QUEUER_1_LEFT_2			equ			52
SCENE_ROMAN_QUEUER_1_LEFT_3			equ			53
		dw	roman_queuer_scene_1_up_0
		dw	roman_queuer_scene_1_up_1
		dw	roman_queuer_scene_1_up_2	
		dw	roman_queuer_scene_1_up_1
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



SCENE_ROMAN_QUEUER_2_UP_0				equ			54
SCENE_ROMAN_QUEUER_2_UP_1				equ			55
SCENE_ROMAN_QUEUER_2_UP_2				equ			56
SCENE_ROMAN_QUEUER_2_UP_3				equ			57
SCENE_ROMAN_QUEUER_2_RIGHT_0			equ			58
SCENE_ROMAN_QUEUER_2_RIGHT_1			equ			59
SCENE_ROMAN_QUEUER_2_RIGHT_2			equ			60
SCENE_ROMAN_QUEUER_2_RIGHT_3			equ			61
SCENE_ROMAN_QUEUER_2_DOWN_0			equ			62
SCENE_ROMAN_QUEUER_2_DOWN_1			equ			63
SCENE_ROMAN_QUEUER_2_DOWN_2			equ			64
SCENE_ROMAN_QUEUER_2_DOWN_3			equ			65
SCENE_ROMAN_QUEUER_2_LEFT_0			equ			66
SCENE_ROMAN_QUEUER_2_LEFT_1			equ			67
SCENE_ROMAN_QUEUER_2_LEFT_2			equ			68
SCENE_ROMAN_QUEUER_2_LEFT_3			equ			69
		dw	roman_queuer_scene_2_up_0
		dw	roman_queuer_scene_2_up_1
		dw	roman_queuer_scene_2_up_2	
		dw	roman_queuer_scene_2_up_1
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





SCENE_ROMAN_QUEUER_3_UP_0				equ			70
SCENE_ROMAN_QUEUER_3_UP_1				equ			71
SCENE_ROMAN_QUEUER_3_UP_2				equ			72
SCENE_ROMAN_QUEUER_3_UP_3				equ			73
SCENE_ROMAN_QUEUER_3_RIGHT_0			equ			74
SCENE_ROMAN_QUEUER_3_RIGHT_1			equ			75
SCENE_ROMAN_QUEUER_3_RIGHT_2			equ			76
SCENE_ROMAN_QUEUER_3_RIGHT_3			equ			77
SCENE_ROMAN_QUEUER_3_DOWN_0			equ			78
SCENE_ROMAN_QUEUER_3_DOWN_1			equ			79
SCENE_ROMAN_QUEUER_3_DOWN_2			equ			80
SCENE_ROMAN_QUEUER_3_DOWN_3			equ			81
SCENE_ROMAN_QUEUER_3_LEFT_0			equ			82
SCENE_ROMAN_QUEUER_3_LEFT_1			equ			83
SCENE_ROMAN_QUEUER_3_LEFT_2			equ			84
SCENE_ROMAN_QUEUER_3_LEFT_3			equ			85
		dw	roman_queuer_scene_3_up_0
		dw	roman_queuer_scene_3_up_1
		dw	roman_queuer_scene_3_up_2	
		dw	roman_queuer_scene_3_up_1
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














SCENE_SCRIB_DOWN_0			equ			86
SCENE_SCRIB_DOWN_1			equ			87
SCENE_SCRIB_DOWN_2			equ			88
SCENE_SCRIB_DOWN_3			equ			89
		dw	scribe_scene_down_0
		dw	scribe_scene_down_1
		dw	scribe_scene_down_2
		dw	scribe_scene_down_1				

SCENE_SOLDIER_DOWN_0		equ			90
SCENE_SOLDIER_DOWN_1		equ			91
		dw	soldier_scene_down_0
		dw	soldier_scene_down_1





player_scene_up_0:
	dw ISO_SPRITES_X_BASE + 124,ISO_SPRITES_Y_BASE + 68
	db 18,33
	db -8,-30

player_scene_up_1:
	dw ISO_SPRITES_X_BASE + 62,ISO_SPRITES_Y_BASE + 34
	db 14,34
	db -6,-31

player_scene_up_2:
	dw ISO_SPRITES_X_BASE + 17,ISO_SPRITES_Y_BASE + 101
	db 17,32
	db -8,-30

player_scene_down_0:
	dw ISO_SPRITES_X_BASE + 0,ISO_SPRITES_Y_BASE + 68
	db 21,33
	db -10,-30

player_scene_down_1:
	dw ISO_SPRITES_X_BASE + 21,ISO_SPRITES_Y_BASE + 68
	db 15,33
	db -7,-30

player_scene_down_2:
	dw ISO_SPRITES_X_BASE + 36,ISO_SPRITES_Y_BASE + 68
	db 17,33
	db -9,-30

player_scene_right_0:
	dw ISO_SPRITES_X_BASE + 71,ISO_SPRITES_Y_BASE + 68
	db 21,33
	db -11,-30

player_scene_right_1:
	dw ISO_SPRITES_X_BASE + 92,ISO_SPRITES_Y_BASE + 68
	db 15,33
	db -8,-30

player_scene_right_2:
	dw ISO_SPRITES_X_BASE + 107,ISO_SPRITES_Y_BASE + 68
	db 17,33
	db -8,-30

player_scene_left_0:
	dw ISO_SPRITES_X_BASE + 53,ISO_SPRITES_Y_BASE + 68
	db 18,33
	db -9,-30

player_scene_left_1:
	dw ISO_SPRITES_X_BASE + 48,ISO_SPRITES_Y_BASE + 34
	db 14,34
	db -7,-31

player_scene_left_2:
	dw ISO_SPRITES_X_BASE + 0,ISO_SPRITES_Y_BASE + 101
	db 17,32
	db -8,-30

roman_queuer_scene_0_up_0:
	dw ISO_SPRITES_X_BASE + 80,ISO_SPRITES_Y_BASE + 101
	db 18,32
	db -8,-29

roman_queuer_scene_0_up_1:
	dw ISO_SPRITES_X_BASE + 156,ISO_SPRITES_Y_BASE + 68
	db 14,33
	db -6,-30

roman_queuer_scene_0_up_2:
	dw ISO_SPRITES_X_BASE + 91,ISO_SPRITES_Y_BASE + 133
	db 17,31
	db -8,-29

roman_queuer_scene_0_down_0:
	dw ISO_SPRITES_X_BASE + 0,ISO_SPRITES_Y_BASE + 133
	db 21,31
	db -10,-28

roman_queuer_scene_0_down_1:
	dw ISO_SPRITES_X_BASE + 34,ISO_SPRITES_Y_BASE + 101
	db 14,32
	db -7,-29

roman_queuer_scene_0_down_2:
	dw ISO_SPRITES_X_BASE + 21,ISO_SPRITES_Y_BASE + 133
	db 16,31
	db -9,-28

roman_queuer_scene_0_right_0:
	dw ISO_SPRITES_X_BASE + 54,ISO_SPRITES_Y_BASE + 133
	db 21,31
	db -10,-28

roman_queuer_scene_0_right_1:
	dw ISO_SPRITES_X_BASE + 66,ISO_SPRITES_Y_BASE + 101
	db 14,32
	db -6,-29

roman_queuer_scene_0_right_2:
	dw ISO_SPRITES_X_BASE + 75,ISO_SPRITES_Y_BASE + 133
	db 16,31
	db -6,-28

roman_queuer_scene_0_left_0:
	dw ISO_SPRITES_X_BASE + 48,ISO_SPRITES_Y_BASE + 101
	db 18,32
	db -9,-29

roman_queuer_scene_0_left_1:
	dw ISO_SPRITES_X_BASE + 142,ISO_SPRITES_Y_BASE + 68
	db 14,33
	db -7,-30

roman_queuer_scene_0_left_2:
	dw ISO_SPRITES_X_BASE + 37,ISO_SPRITES_Y_BASE + 133
	db 17,31
	db -8,-29

roman_queuer_scene_1_up_0:
	dw ISO_SPRITES_X_BASE + 154,ISO_SPRITES_Y_BASE + 133
	db 18,31
	db -8,-28

roman_queuer_scene_1_up_1:
	dw ISO_SPRITES_X_BASE + 112,ISO_SPRITES_Y_BASE + 101
	db 14,32
	db -6,-29

roman_queuer_scene_1_up_2:
	dw ISO_SPRITES_X_BASE + 91,ISO_SPRITES_Y_BASE + 164
	db 17,30
	db -8,-28

roman_queuer_scene_1_down_0:
	dw ISO_SPRITES_X_BASE + 0,ISO_SPRITES_Y_BASE + 164
	db 21,30
	db -10,-27

roman_queuer_scene_1_down_1:
	dw ISO_SPRITES_X_BASE + 108,ISO_SPRITES_Y_BASE + 133
	db 14,31
	db -7,-28

roman_queuer_scene_1_down_2:
	dw ISO_SPRITES_X_BASE + 21,ISO_SPRITES_Y_BASE + 164
	db 16,30
	db -9,-27

roman_queuer_scene_1_right_0:
	dw ISO_SPRITES_X_BASE + 54,ISO_SPRITES_Y_BASE + 164
	db 21,30
	db -11,-27

roman_queuer_scene_1_right_1:
	dw ISO_SPRITES_X_BASE + 140,ISO_SPRITES_Y_BASE + 133
	db 14,31
	db -7,-28

roman_queuer_scene_1_right_2:
	dw ISO_SPRITES_X_BASE + 75,ISO_SPRITES_Y_BASE + 164
	db 16,30
	db -7,-27

roman_queuer_scene_1_left_0:
	dw ISO_SPRITES_X_BASE + 122,ISO_SPRITES_Y_BASE + 133
	db 18,31
	db -9,-28

roman_queuer_scene_1_left_1:
	dw ISO_SPRITES_X_BASE + 98,ISO_SPRITES_Y_BASE + 101
	db 14,32
	db -7,-29

roman_queuer_scene_1_left_2:
	dw ISO_SPRITES_X_BASE + 37,ISO_SPRITES_Y_BASE + 164
	db 17,30
	db -8,-28

soldier_scene_up_0:
	dw ISO_SPRITES_X_BASE + 217,ISO_SPRITES_Y_BASE + 0
	db 25,34
	db -12,-31

soldier_scene_up_1:
	dw ISO_SPRITES_X_BASE + 0,ISO_SPRITES_Y_BASE + 34
	db 24,34
	db -12,-31

soldier_scene_up_2:
	dw ISO_SPRITES_X_BASE + 24,ISO_SPRITES_Y_BASE + 34
	db 24,34
	db -12,-31

soldier_scene_down_0:
	dw ISO_SPRITES_X_BASE + 0,ISO_SPRITES_Y_BASE + 0
	db 26,34
	db -12,-31

soldier_scene_down_1:
	dw ISO_SPRITES_X_BASE + 26,ISO_SPRITES_Y_BASE + 0
	db 24,34
	db -12,-31

soldier_scene_down_2:
	dw ISO_SPRITES_X_BASE + 50,ISO_SPRITES_Y_BASE + 0
	db 24,34
	db -12,-31

soldier_scene_right_0:
	dw ISO_SPRITES_X_BASE + 147,ISO_SPRITES_Y_BASE + 0
	db 24,34
	db -11,-31

soldier_scene_right_1:
	dw ISO_SPRITES_X_BASE + 171,ISO_SPRITES_Y_BASE + 0
	db 23,34
	db -11,-31

soldier_scene_right_2:
	dw ISO_SPRITES_X_BASE + 194,ISO_SPRITES_Y_BASE + 0
	db 23,34
	db -11,-31

soldier_scene_left_0:
	dw ISO_SPRITES_X_BASE + 74,ISO_SPRITES_Y_BASE + 0
	db 25,34
	db -12,-31

soldier_scene_left_1:
	dw ISO_SPRITES_X_BASE + 123,ISO_SPRITES_Y_BASE + 0
	db 24,34
	db -11,-31

soldier_scene_left_2:
	dw ISO_SPRITES_X_BASE + 99,ISO_SPRITES_Y_BASE + 0
	db 24,34
	db -11,-32

centurion_scene_right_0:
	dw ISO_SPRITES_X_BASE + 76,ISO_SPRITES_Y_BASE + 34
	db 23,34
	db -11,-31

scribe_scene_down_0:
	dw ISO_SPRITES_X_BASE + 170,ISO_SPRITES_Y_BASE + 68
	db 26,33
	db -13-8,-30-3

scribe_scene_down_1:
	dw ISO_SPRITES_X_BASE + 196,ISO_SPRITES_Y_BASE + 68
	db 26,33
	db -13-8,-30-3

scribe_scene_down_2:
	dw ISO_SPRITES_X_BASE + 222,ISO_SPRITES_Y_BASE + 68
	db 25,33
	db -12-8,-30-3

roman_queuer_scene_2_up_0:
	dw ISO_SPRITES_X_BASE + 218,ISO_SPRITES_Y_BASE + 133
	db 18,31
	db -8,-28

roman_queuer_scene_2_up_1:
	dw ISO_SPRITES_X_BASE + 140,ISO_SPRITES_Y_BASE + 101
	db 14,32
	db -6,-29

roman_queuer_scene_2_up_2:
	dw ISO_SPRITES_X_BASE + 199,ISO_SPRITES_Y_BASE + 164
	db 17,30
	db -8,-28

roman_queuer_scene_2_down_0:
	dw ISO_SPRITES_X_BASE + 124,ISO_SPRITES_Y_BASE + 164
	db 21,30
	db -10,-27

roman_queuer_scene_2_down_1:
	dw ISO_SPRITES_X_BASE + 172,ISO_SPRITES_Y_BASE + 133
	db 14,31
	db -7,-28

roman_queuer_scene_2_down_2:
	dw ISO_SPRITES_X_BASE + 108,ISO_SPRITES_Y_BASE + 164
	db 16,30
	db -9,-27

roman_queuer_scene_2_right_0:
	dw ISO_SPRITES_X_BASE + 162,ISO_SPRITES_Y_BASE + 164
	db 21,30
	db -11,-27

roman_queuer_scene_2_right_1:
	dw ISO_SPRITES_X_BASE + 204,ISO_SPRITES_Y_BASE + 133
	db 14,31
	db -7,-28

roman_queuer_scene_2_right_2:
	dw ISO_SPRITES_X_BASE + 183,ISO_SPRITES_Y_BASE + 164
	db 16,30
	db -7,-27

roman_queuer_scene_2_left_0:
	dw ISO_SPRITES_X_BASE + 186,ISO_SPRITES_Y_BASE + 133
	db 18,31
	db -9,-28

roman_queuer_scene_2_left_1:
	dw ISO_SPRITES_X_BASE + 126,ISO_SPRITES_Y_BASE + 101
	db 14,32
	db -7,-29

roman_queuer_scene_2_left_2:
	dw ISO_SPRITES_X_BASE + 145,ISO_SPRITES_Y_BASE + 164
	db 17,30
	db -8,-28

roman_queuer_scene_3_up_0:
	dw ISO_SPRITES_X_BASE + 200,ISO_SPRITES_Y_BASE + 101
	db 18,32
	db -8,-29

roman_queuer_scene_3_up_1:
	dw ISO_SPRITES_X_BASE + 113,ISO_SPRITES_Y_BASE + 34
	db 14,33
	db -6,-30

roman_queuer_scene_3_up_2:
	dw ISO_SPRITES_X_BASE + 74,ISO_SPRITES_Y_BASE + 194
	db 17,31
	db -8,-29

roman_queuer_scene_3_down_0:
	dw ISO_SPRITES_X_BASE + 0,ISO_SPRITES_Y_BASE + 194
	db 21,31
	db -10,-28

roman_queuer_scene_3_down_1:
	dw ISO_SPRITES_X_BASE + 154,ISO_SPRITES_Y_BASE + 101
	db 14,32
	db -7,-29

roman_queuer_scene_3_down_2:
	dw ISO_SPRITES_X_BASE + 21,ISO_SPRITES_Y_BASE + 194
	db 16,31
	db -9,-28

roman_queuer_scene_3_right_0:
	dw ISO_SPRITES_X_BASE + 37,ISO_SPRITES_Y_BASE + 194
	db 21,31
	db -10,-28

roman_queuer_scene_3_right_1:
	dw ISO_SPRITES_X_BASE + 186,ISO_SPRITES_Y_BASE + 101
	db 14,32
	db -6,-29

roman_queuer_scene_3_right_2:
	dw ISO_SPRITES_X_BASE + 58,ISO_SPRITES_Y_BASE + 194
	db 16,31
	db -6,-28

roman_queuer_scene_3_left_0:
	dw ISO_SPRITES_X_BASE + 168,ISO_SPRITES_Y_BASE + 101
	db 18,32
	db -9,-29

roman_queuer_scene_3_left_1:
	dw ISO_SPRITES_X_BASE + 99,ISO_SPRITES_Y_BASE + 34
	db 14,33
	db -7,-30

roman_queuer_scene_3_left_2:
	dw ISO_SPRITES_X_BASE + 236,ISO_SPRITES_Y_BASE + 133
	db 17,31
	db -8,-29

permit_scene_down_0:
	dw ISO_SPRITES_X_BASE + 0,ISO_SPRITES_Y_BASE + 225
	db 16,16
	db -8,-13

regularExplosion_down_0:
	dw ISO_SPRITES_X_BASE + 48,ISO_SPRITES_Y_BASE + 225
	db 16,20
	db -8,-17

regularExplosion_down_1:
	dw ISO_SPRITES_X_BASE + 0,ISO_SPRITES_Y_BASE + 241
	db 12,15
	db -6,-12

regularExplosion_down_2:
	dw ISO_SPRITES_X_BASE + 12,ISO_SPRITES_Y_BASE + 241
	db 8,10
	db -4,-7

weaponlaser_down_0:
	dw ISO_SPRITES_X_BASE + 16,ISO_SPRITES_Y_BASE + 225
	db 16,16
	db -8,-15

weaponlaser_right_0:
	dw ISO_SPRITES_X_BASE + 32,ISO_SPRITES_Y_BASE + 225
	db 16,16
	db -8,-15



/*

weaponlaser_down_0:
	dw ISO_SPRITES_X_BASE + 16,ISO_SPRITES_Y_BASE + 225
	db 16,16
	db -8,-15

weaponlaser_right_0:
	dw ISO_SPRITES_X_BASE + 32,ISO_SPRITES_Y_BASE + 225
	db 16,16
	db -8,-15



;		x		y		+0+1 +2+3
;		w		h		+4   +5
;		isoOffsetX, isoOffsetY (desde el centro de la baldosa) +6 +7

player_scene_up_0:
	dw ISO_SPRITES_X_BASE + 124,ISO_SPRITES_Y_BASE + 68
	db 18,33
	db -8,-30

player_scene_up_1:
	dw ISO_SPRITES_X_BASE + 62,ISO_SPRITES_Y_BASE + 34
	db 14,34
	db -6,-31

player_scene_up_2:
	dw ISO_SPRITES_X_BASE + 17,ISO_SPRITES_Y_BASE + 101
	db 17,32
	db -8,-30

player_scene_down_0:
	dw ISO_SPRITES_X_BASE + 0,ISO_SPRITES_Y_BASE + 68
	db 21,33
	db -10,-30

player_scene_down_1:
	dw ISO_SPRITES_X_BASE + 21,ISO_SPRITES_Y_BASE + 68
	db 15,33
	db -7,-30

player_scene_down_2:
	dw ISO_SPRITES_X_BASE + 36,ISO_SPRITES_Y_BASE + 68
	db 17,33
	db -9,-30

player_scene_right_0:
	dw ISO_SPRITES_X_BASE + 71,ISO_SPRITES_Y_BASE + 68
	db 21,33
	db -11,-30

player_scene_right_1:
	dw ISO_SPRITES_X_BASE + 92,ISO_SPRITES_Y_BASE + 68
	db 15,33
	db -8,-30

player_scene_right_2:
	dw ISO_SPRITES_X_BASE + 0,ISO_SPRITES_Y_BASE + 225
	db 16,16
	db -8,-13


player_scene_left_0:
	dw ISO_SPRITES_X_BASE + 53,ISO_SPRITES_Y_BASE + 68
	db 18,33
	db -9,-30

player_scene_left_1:
	dw ISO_SPRITES_X_BASE + 48,ISO_SPRITES_Y_BASE + 34
	db 14,34
	db -7,-31

player_scene_left_2:
	dw ISO_SPRITES_X_BASE + 0,ISO_SPRITES_Y_BASE + 101
	db 17,32
	db -8,-30

roman_queuer_scene_0_up_0:
	dw ISO_SPRITES_X_BASE + 80,ISO_SPRITES_Y_BASE + 101
	db 18,32
	db -8,-29

roman_queuer_scene_0_up_1:
	dw ISO_SPRITES_X_BASE + 156,ISO_SPRITES_Y_BASE + 68
	db 14,33
	db -6,-30

roman_queuer_scene_0_up_2:
	dw ISO_SPRITES_X_BASE + 91,ISO_SPRITES_Y_BASE + 133
	db 17,31
	db -8,-29

roman_queuer_scene_0_down_0:
	dw ISO_SPRITES_X_BASE + 0,ISO_SPRITES_Y_BASE + 133
	db 21,31
	db -10,-28

roman_queuer_scene_0_down_1:
	dw ISO_SPRITES_X_BASE + 34,ISO_SPRITES_Y_BASE + 101
	db 14,32
	db -7,-29

roman_queuer_scene_0_down_2:
	dw ISO_SPRITES_X_BASE + 21,ISO_SPRITES_Y_BASE + 133
	db 16,31
	db -9,-28

roman_queuer_scene_0_right_0:
	dw ISO_SPRITES_X_BASE + 54,ISO_SPRITES_Y_BASE + 133
	db 21,31
	db -10,-28

roman_queuer_scene_0_right_1:
	dw ISO_SPRITES_X_BASE + 66,ISO_SPRITES_Y_BASE + 101
	db 14,32
	db -6,-29

roman_queuer_scene_0_right_2:
	dw ISO_SPRITES_X_BASE + 75,ISO_SPRITES_Y_BASE + 133
	db 16,31
	db -6,-28

roman_queuer_scene_0_left_0:
	dw ISO_SPRITES_X_BASE + 48,ISO_SPRITES_Y_BASE + 101
	db 18,32
	db -9,-29

roman_queuer_scene_0_left_1:
	dw ISO_SPRITES_X_BASE + 142,ISO_SPRITES_Y_BASE + 68
	db 14,33
	db -7,-30

roman_queuer_scene_0_left_2:
	dw ISO_SPRITES_X_BASE + 37,ISO_SPRITES_Y_BASE + 133
	db 17,31
	db -8,-29








scrib_scene_down_0:
	dw ISO_SPRITES_X_BASE + 124,ISO_SPRITES_Y_BASE + 68
	db 18,33
	db -8,-30

scrib_scene_down_1:
	dw ISO_SPRITES_X_BASE + 156,ISO_SPRITES_Y_BASE + 68
	db 14,33
	db -6,-30


soldier_scene_down_0:
	dw ISO_SPRITES_X_BASE + 124,ISO_SPRITES_Y_BASE + 68
	db 18,33
	db -8,-30

soldier_scene_down_1:
	dw ISO_SPRITES_X_BASE + 156,ISO_SPRITES_Y_BASE + 68
	db 14,33
	db -6,-30


permit_scene_down_0:
	dw ISO_SPRITES_X_BASE + 0,ISO_SPRITES_Y_BASE + 225
	db 16,16
	db -8,-13

regularExplosion_down_0:
	dw ISO_SPRITES_X_BASE + 48,ISO_SPRITES_Y_BASE + 225
	db 16,20
	db -8,-17

regularExplosion_down_1:
	dw ISO_SPRITES_X_BASE + 0,ISO_SPRITES_Y_BASE + 241
	db 12,15
	db -6,-12

regularExplosion_down_2:
	dw ISO_SPRITES_X_BASE + 12,ISO_SPRITES_Y_BASE + 241
	db 8,10
	db -4,-7	
	*/