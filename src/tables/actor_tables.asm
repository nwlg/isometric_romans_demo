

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
	db	1, 10, 01100000b, SCENE_GUY_RIGHT_0;SCENE_ENEMY_0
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
	db	0, #FF, 00100101b, SCENE_NPC_DOWN_0
	dw	LogicNpc_1
	dw	EnemyRegularKill
	dw	ShotCollisionRegular
	dw	IMPACT_SHAPE_COMMON
	dw	Npc1UpdateScene
	db	SCRIPT_INDEX_2_ACTOR_ACTION_SCRIB		;usable_script_table_index
	db	#ff										;not in use


;ROMAN_QUEUER_ID
	db	1, #FF, 00100100b, SCENE_GUY_UP_0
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
SCENE_PLAYER_UP_0			equ			0
SCENE_PLAYER_UP_1			equ			1
SCENE_PLAYER_UP_2			equ			2
SCENE_PLAYER_UP_3			equ			3
SCENE_PLAYER_RIGHT_0		equ			4
SCENE_PLAYER_RIGHT_1		equ			5
SCENE_PLAYER_RIGHT_2		equ			6
SCENE_PLAYER_RIGHT_3		equ			7
SCENE_PLAYER_DOWN_0			equ			8
SCENE_PLAYER_DOWN_1			equ			9
SCENE_PLAYER_DOWN_2			equ			10
SCENE_PLAYER_DOWN_3			equ			11
SCENE_PLAYER_LEFT_0			equ			12
SCENE_PLAYER_LEFT_1			equ			13
SCENE_PLAYER_LEFT_2			equ			14
SCENE_PLAYER_LEFT_3			equ			15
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


SCENE_ENEMY_0				equ			16
SCENE_ENEMY_1				equ			17
SCENE_ENEMY_2				equ			18
SCENE_ENEMY_3				equ			19
		dw	enemy_scene_0
		dw	enemy_scene_1
		dw	enemy_scene_2
		dw	enemy_scene_3


SCENE_WEAPONLASER_0			equ			20		;up down  3 , 1
SCENE_WEAPONLASER_1			equ			21		;left right 2, 0
		dw	weaponlaser_0
		dw	weaponlaser_1


SCENE_REGULAREXPLOSION_0	equ			22
SCENE_REGULAREXPLOSION_1	equ			23
SCENE_REGULAREXPLOSION_2	equ			24
		dw	regularExplosion_0
		dw	regularExplosion_1
		dw	regularExplosion_2


SCENE_GUY_UP_0			equ			25
SCENE_GUY_UP_1			equ			26
SCENE_GUY_UP_2			equ			27
SCENE_GUY_UP_3			equ			28
SCENE_GUY_RIGHT_0		equ			29
SCENE_GUY_RIGHT_1		equ			30
SCENE_GUY_RIGHT_2		equ			31
SCENE_GUY_RIGHT_3		equ			32
SCENE_GUY_DOWN_0			equ			33
SCENE_GUY_DOWN_1			equ			34
SCENE_GUY_DOWN_2			equ			35
SCENE_GUY_DOWN_3			equ			36
SCENE_GUY_LEFT_0			equ			37
SCENE_GUY_LEFT_1			equ			38
SCENE_GUY_LEFT_2			equ			39
SCENE_GUY_LEFT_3			equ			40
		dw	guy_scene_up_0
		dw	guy_scene_up_1
		dw	guy_scene_up_2	
		dw	guy_scene_up_1
		dw	guy_scene_right_0
		dw	guy_scene_right_1
		dw	guy_scene_right_2
		dw	guy_scene_right_1
		dw	guy_scene_down_0
		dw	guy_scene_down_1
		dw	guy_scene_down_2
		dw	guy_scene_down_1
		dw	guy_scene_left_0
		dw	guy_scene_left_1
		dw	guy_scene_left_2
		dw	guy_scene_left_1


SCENE_PERMIT_0				equ			41
		dw	permit_scene_0

SCENE_NPC_DOWN_0			equ			42
SCENE_NPC_DOWN_1			equ			43
		dw	npc_scene_down_0
		dw	npc_scene_down_1

SCENE_SOLDIER_DOWN_0		equ			44
SCENE_SOLDIER_DOWN_1		equ			45
		dw	soldier_scene_down_0
		dw	soldier_scene_down_1



enemy_scene_0:
	;dw	ISO_SPRITES_X_BASE + 16*2, ISO_SPRITES_Y_BASE + 65
	;dw	 16,	20,		-8, -16 
enemy_scene_1:
	;dw	ISO_SPRITES_X_BASE + 16*3, ISO_SPRITES_Y_BASE + 65
	;dw	 16,	24,		-8, -21 
enemy_scene_2:
	;dw	ISO_SPRITES_X_BASE + 16*4, ISO_SPRITES_Y_BASE + 65
	;dw	 16,	29,		-8, -26 
enemy_scene_3:
	;dw	ISO_SPRITES_X_BASE + 16*5, ISO_SPRITES_Y_BASE + 65
	;dw	 16,	24,		-8, -21 


weaponlaser_0:
	dw	ISO_SPRITES_X_BASE + 16*6, ISO_SPRITES_Y_BASE + 65
	dw	 16,	18,		-8, -14 
weaponlaser_1:
	dw	ISO_SPRITES_X_BASE + 16*7, ISO_SPRITES_Y_BASE + 65
	dw	 16,	18,		-8, -14 	


regularExplosion_0:
	dw	ISO_SPRITES_X_BASE + 16*8, ISO_SPRITES_Y_BASE + 65
	dw	 16,	18,		-8, -14 	
regularExplosion_1:
	dw	ISO_SPRITES_X_BASE + 16*9, ISO_SPRITES_Y_BASE + 65
	dw	 16,	13,		-8, -10 	
regularExplosion_2:
	dw	ISO_SPRITES_X_BASE + 16*10, ISO_SPRITES_Y_BASE + 65
	dw	 16,	8,		-8, -6 	





player_scene_up_0:
;		x		y		
;		w		h		isoOffsetX, isoOffsetY (desde el centro de la baldosa)
	dw	ISO_SPRITES_X_BASE + 54, ISO_SPRITES_Y_BASE + 34
	dw	17, 	30,		-10,	-30


player_scene_up_1:
	dw	ISO_SPRITES_X_BASE + 72, ISO_SPRITES_Y_BASE + 33
	dw	14, 	32,		 -8,	-31

player_scene_up_2:
	dw	ISO_SPRITES_X_BASE + 87, ISO_SPRITES_Y_BASE + 34
	dw	18, 	31,		 -10,	-30


player_scene_down_0:
	dw	ISO_SPRITES_X_BASE + 0, ISO_SPRITES_Y_BASE + 1
	dw	16, 	31,		-10,	-31

player_scene_down_1:
	dw	ISO_SPRITES_X_BASE + 17, ISO_SPRITES_Y_BASE + 0
	dw	14, 	32,		 -8,	-31

player_scene_down_2:
	dw	ISO_SPRITES_X_BASE + 32, ISO_SPRITES_Y_BASE + 1
	dw	21, 	31,		 -11,	-30



player_scene_left_0:
	dw	ISO_SPRITES_X_BASE + 54, ISO_SPRITES_Y_BASE + 1
	dw	17, 	30,		  -9,	-30

player_scene_left_1:
	dw	ISO_SPRITES_X_BASE + 72, ISO_SPRITES_Y_BASE + 0
	dw	14, 	32,		 -8,	-31

player_scene_left_2:
	dw	ISO_SPRITES_X_BASE + 87, ISO_SPRITES_Y_BASE + 1
	dw	18, 	31,		 -10,	-30



player_scene_right_0:
	dw	ISO_SPRITES_X_BASE + 0, ISO_SPRITES_Y_BASE + 34
	dw	16, 	31,		  -9,	-30

player_scene_right_1:
	dw	ISO_SPRITES_X_BASE + 17, ISO_SPRITES_Y_BASE + 33
	dw	14, 	32,		 -8,	-31

player_scene_right_2:
	dw	ISO_SPRITES_X_BASE + 32, ISO_SPRITES_Y_BASE + 34
	dw	18, 	31,		 -12,	-30









guy_scene_up_0:
;		x		y		
;		w		h		isoOffsetX, isoOffsetY (desde el centro de la baldosa)
	dw	ISO_SPRITES_X_BASE + 54 +106, ISO_SPRITES_Y_BASE + 34
	dw	17, 	30,		-10,	-30


guy_scene_up_1:
	dw	ISO_SPRITES_X_BASE + 72 +106, ISO_SPRITES_Y_BASE + 33
	dw	14, 	32,		 -8,	-31

guy_scene_up_2:
	dw	ISO_SPRITES_X_BASE + 87 +106, ISO_SPRITES_Y_BASE + 34
	dw	18, 	31,		 -10,	-30



guy_scene_down_0:
	dw	ISO_SPRITES_X_BASE + 0 +106, ISO_SPRITES_Y_BASE + 1
	dw	16, 	31,		-10,	-31

guy_scene_down_1:
	dw	ISO_SPRITES_X_BASE + 17 +106, ISO_SPRITES_Y_BASE + 0
	dw	14, 	32,		 -8,	-31

guy_scene_down_2:
	dw	ISO_SPRITES_X_BASE + 32 +106, ISO_SPRITES_Y_BASE + 1
	dw	21, 	31,		 -11,	-30



guy_scene_left_0:
	dw	ISO_SPRITES_X_BASE + 54 +106, ISO_SPRITES_Y_BASE + 1
	dw	17, 	30,		  -9,	-30

guy_scene_left_1:
	dw	ISO_SPRITES_X_BASE + 72 +106, ISO_SPRITES_Y_BASE + 0
	dw	14, 	32,		 -8,	-31

guy_scene_left_2:
	dw	ISO_SPRITES_X_BASE + 87 +106, ISO_SPRITES_Y_BASE + 1
	dw	18, 	31,		 -10,	-30



guy_scene_right_0:
	dw	ISO_SPRITES_X_BASE + 0 +106, ISO_SPRITES_Y_BASE + 34
	dw	16, 	31,		  -9,	-30

guy_scene_right_1:
	dw	ISO_SPRITES_X_BASE + 17 +106, ISO_SPRITES_Y_BASE + 33
	dw	14, 	32,		 -8,	-31

guy_scene_right_2:
	dw	ISO_SPRITES_X_BASE + 32 +106, ISO_SPRITES_Y_BASE + 34
	dw	18, 	31,		 -12,	-30




npc_scene_down_0:
	dw	ISO_SPRITES_X_BASE + 212, ISO_SPRITES_Y_BASE + 0
	dw	14, 	32,		 -8,	-31

npc_scene_down_1:
	dw	ISO_SPRITES_X_BASE + 227, ISO_SPRITES_Y_BASE + 0
	dw	16, 	32,		 -8,	-31	


soldier_scene_down_0:
	dw	ISO_SPRITES_X_BASE + 212, ISO_SPRITES_Y_BASE + 34
	dw	16, 	31,		 -10,	-30

soldier_scene_down_1:
	dw	ISO_SPRITES_X_BASE + 229, ISO_SPRITES_Y_BASE + 33
	dw	14, 	32,		 -8,	-31	


permit_scene_0:
	dw	ISO_SPRITES_X_BASE + 79, ISO_SPRITES_Y_BASE + 112
	dw	16, 	16,		 -9,	-14