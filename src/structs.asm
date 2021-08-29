



		STRUCT ACTOR
id								byte		;#00 means slot available


;all these stuff is 2D
Ydec 		    	BYTE
Y 		    		BYTE	;center
Xdec 		    	BYTE
X 		    		BYTE	;center
SpeedYdec 	    	BYTE
SpeedY 		    	BYTE
SpeedXdec 	    	BYTE
SpeedX 		    	BYTE

character_tmp_isoX				word
character_tmp_isoY				word


Moving									byte	; 0 not moving

SpriteId								byte		;from 0 to N
ControlFlags							byte		;bit:7 killing this actor
WrittingPageWhenStartedKillingActor		byte		;used just when ControlFlags bit7 is on					
ANIM_CNT								byte

character_prev_Isopx_X_queue	ds 4
character_prev_Isopx_Y_queue	ds 4		
character_scene_queue			ds 2


update_logic_ptr				word
direction						byte
enemy_direction					byte	;0right 1down 2left 3up

		ENDSTRUCT
;32 bytes!




