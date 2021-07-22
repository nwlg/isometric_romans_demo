	include		"constants.asm"
	include		"structs.asm"


	map		#c000
	
mem_start:				#0
	
slotvar					#1
wait_for_vdp_int		#1


InterruptTicks              #1  ; always updated on int
TickCounter                 #1  ; always updated on logic iteration. One of these could involve several of InterruptTicks
GameTickFlag                #1  ; if b0==1 no logic will be run
GameStatus                  #1
SubStatus                   #1
waitCounter                 #1  ; generic wait counter


control_status			#1



;vram_first_pattern_name	dw	0


copy_generic_struct		#12 ;	12 bytes G9K_COPY_XY_XY  2 src x    2 src y   2 dst x    2 dst y    2 w    2 h 



cartX:				#1
cartY:				#1
pxCartX: 			#1
pxCartY: 			#1
isoX:	 			#2
isoY:	 			#2
scrollViewPortY: 	#1
scrollViewPortX: 	#2

;character_center_2d_px_X		db		3*16
;character_center_2d_px_Y		db		8*16


isoX_tile_start		#1		;(0-31)
isoY_tile_start		#1		;(0-31)
isoX_tile_end		#1		;(0-31)
isoY_tile_end		#1		;(0-31)
iso_char_depth		#1		;(0-31)



;;;char_prev_Isopx_X_queue			ds		2*2		;each isoX is double byte		
;[char_prev_Isopx_X_queue+0,char_prev_Isopx_X_queue+1] where char_prev_Isopx_X_queue+0 is the latest, char_prev_Isopx_X_queue+1 is the oldest
;;;char_prev_Isopx_Y_queue			ds		2*2		;each isoY is double byte


current_page_writting			#1		;0 , !=0


;characters
player				#CHARACTER_STR
enemy1				#CHARACTER_STR

enemy_direction:				#1		;0right 1down 2left 3up

isoX_player:	 			#2
isoY_player:	 			#2
isoX_enemy1:	 			#2
isoY_enemy1:	 			#2

mem_end:			#0