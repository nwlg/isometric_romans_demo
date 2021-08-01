	include		"constants.asm"
	include		"structs.asm"


	org				#c000
	
mem_start:				
	
slotvar					db	0
wait_for_vdp_int		db	0


InterruptTicks              db	0  ; always updated on int
TickCounter                 db	0  ; always updated on logic iteration. One of these could involve several of InterruptTicks
GameTickFlag                db	0  ; if b0==1 no logic will be run
GameStatus                  db	0
SubStatus                   db	0
waitCounter                 db	0  ; generic wait counter


control_status				db	0



;vram_first_pattern_name	dw	0


copy_generic_struct		ds 12 ;	12 bytes G9K_COPY_XY_XY  2 src x    2 src y   2 dst x    2 dst y    2 w    2 h 



cartX:				db	0
cartY:				db	0
pxCartX: 			db	0
pxCartY: 			db	0
isoX:	 			dw	0
isoY:	 			dw	0
scrollViewPortY: 	db	0
scrollViewPortX: 	dw	0

;character_center_2d_px_X		db		3*16
;character_center_2d_px_Y		db		8*16


isoX_tile_start		db	0		;(0-31)
isoY_tile_start		db	0		;(0-31)
isoX_tile_end		db	0		;(0-31)
isoY_tile_end		db	0		;(0-31)
iso_char_depth		db	0		;(0-31)



;;;char_prev_Isopx_X_queue			ds		2*2		;each isoX is double byte		
;[char_prev_Isopx_X_queue+0,char_prev_Isopx_X_queue+1] where char_prev_Isopx_X_queue+0 is the latest, char_prev_Isopx_X_queue+1 is the oldest
;;;char_prev_Isopx_Y_queue			ds		2*2		;each isoY is double byte


current_page_writting			db	0		;0 , !=0


scratch_area_x_management		ds MAX_ACTORS



;characters
player				ds CHARACTER_STR
actors				ds (CHARACTER_STR*MAX_ACTORS),#00
					db #ff
;enemy1



mem_end:			