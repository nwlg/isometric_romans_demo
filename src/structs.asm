



		STRUCT CHARACTER_STR
id								byte		;#00 means slot available
;character_center_2d_px_X		byte
;character_center_2d_px_Y		byte



;all these stuff is 2D
Ydec 		    	BYTE
Y 		    		BYTE	;center
Xdec 		    	BYTE
X 		    		BYTE	;center
SpeedYdec 	    	BYTE
SpeedY 		    	BYTE
SpeedXdec 	    	BYTE
SpeedX 		    	BYTE

Moving				byte	; 0 not moving


;character_scratch_x				word	
;character_scene_str_ptr			word		;ptr scenes table (list) (not actual scene!!)

SpriteId						byte		;from 0 to N
;character_scene_number
ANIM_CNT						byte

;character_scene_change_delay	byte
character_prev_Isopx_X_queue	ds 4
character_prev_Isopx_Y_queue	ds 4		
character_scene_queue			ds 2

;current isoX isoY
character_tmp_isoX				word
character_tmp_isoY				word

update_logic_ptr				word
direction						byte
enemy_direction					byte	;0right 1down 2left 3up

foo								ds	2
		ENDSTRUCT
;32 bytes!




