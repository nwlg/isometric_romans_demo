




; ix - CHARACTER_STR ptr
InitEnemy_1:

            ret












; ix - CHARACTER_STR ptr
LogicEnemy_1:
//update_enemy1_variables:
		//This is just a quick test... of course this is absolutely crap ... use a jump table or so
		ld		a,[ix+CHARACTER_STR.enemy_direction]
		or		a
		jr.		z,.right
		dec		a
		jr.		z,.down
		dec		a
		jr.		z,.left
		jr.		.up
.end:		
		ret
.up:
		call	character_can_move_up
		or		a
		jp		z,.change_dir	
		call	might_change_scene	
		ld		a,[ix + CHARACTER_STR.character_center_2d_px_Y]
[CHARACTER_SPEED]		dec		a
		ld		[ix + CHARACTER_STR.character_center_2d_px_Y],a		
		jp		.end
		
.down:
		call	character_can_move_down
		or		a
		jp		z,.change_dir
		call	might_change_scene
		ld		a,[ix + CHARACTER_STR.character_center_2d_px_Y]
[CHARACTER_SPEED]		inc		a
		ld		[ix + CHARACTER_STR.character_center_2d_px_Y],a
		jp		.end
		
.left:
		call	character_can_move_left
		or		a
		jp		z,.change_dir
		call	might_change_scene
		ld		a,[ix + CHARACTER_STR.character_center_2d_px_X]
[CHARACTER_SPEED]		dec		a
		ld		[ix + CHARACTER_STR.character_center_2d_px_X],a
		jp		.end
		
.right:
		call	character_can_move_right
		or		a
		jp		z,.change_dir
		call	might_change_scene
		ld		a,[ix + CHARACTER_STR.character_center_2d_px_X]
[CHARACTER_SPEED]		inc		a
		ld		[ix + CHARACTER_STR.character_center_2d_px_X],a
		jp		.end

.change_dir:
		;owesome algorithm X-)
		ld		a,r
		ld		b,a
		ld		a,[ix+CHARACTER_STR.enemy_direction]
		add		b
		inc		a
		and		#03
		ld		[ix+CHARACTER_STR.enemy_direction],a
		jp		.end		;or ret

