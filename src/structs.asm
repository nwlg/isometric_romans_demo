



		STRUCT CHARACTER_STR
character_center_2d_px_X		byte
character_center_2d_px_Y		byte
character_scratch_x				word	
character_scene_str_ptr			word		;ptr scenes table (list) (not actual scene!!)

character_scene_number			byte		;from 0 to N

character_scene_change_delay	byte
character_prev_Isopx_X_queue	ds 4
character_prev_Isopx_Y_queue	ds 4		
character_scene_queue			ds 2

character_tmp_isoX				word
character_tmp_isoY				word
		ENDSTRUCT





