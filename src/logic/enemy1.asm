
ENEMY1_SPEED_Y		equ		#0280
ENEMY1_SPEED_X		equ		#0280



; ix - ACTOR ptr
InitEnemy_1:

			ld		a,1
			ld		(ix+ACTOR.Moving),a

			xor		a
			ld		[ix+ACTOR.enemy_direction],a


			ld		[ix+ACTOR.SpriteId], SCENE_ENEMY_0

;   DE = SpeedX
;   HL = SpeedY
			ld		hl,0
			ld		de,ENEMY1_SPEED_X
			jp		SetActorSpeed

            









; ix - ACTOR ptr
LogicEnemy_1:

		//This is just a quick test...
		call	checkIfICanMoveDependingOnDirection
		;a=1 true, 0=false
		or		a
		jp		z,.change_dir
		;no change of dir ... so you're allowed to keep advancing
		ld		[ix+ACTOR.Moving],1
		ret

.change_dir:

		;first ... don't move for this iteration. We don't know if new direction/speed is going to be ok
		ld		[ix+ACTOR.Moving],0

		;owesome algorithm X-)
		ld		a,r
		ld		b,a
		ld		a,[ix+ACTOR.enemy_direction]
		add		b
		inc		a
		and		#03
		ld		[ix+ACTOR.enemy_direction],a

[2]		rlca	;Ax4			;4 bytes per index
		
		ld		d,0
		ld		e,a
		ld		hl,Enemy1_Speed_Table
		add		hl,de
		ld		e,[hl]
		inc		hl
		ld		d,[hl]
		inc		hl
		call	SetActorSpeedX
		ld		e,[hl]
		inc		hl
		ld		d,[hl]
		jp		SetActorSpeedY






;ret
;	;a=1 true, 0=false
checkIfICanMoveDependingOnDirection:
		ld		a,[ix+ACTOR.enemy_direction]
		call	jumpIndex
		dw	character_can_move_right
		dw	character_can_move_down
		dw	character_can_move_left
		dw	character_can_move_up






Enemy1UpdateScene:
//update_enemy1_variables:
		;call	might_change_scene	
		ld		h,SCENE_ENEMY_0
		ld		l,SCENE_ENEMY_3
		ld		b,3
		jp		Anim3FramesActor





Enemy1_Speed_Table:
;enemy_direction					byte	;0right 1down 2left 3up
		;dw		speedX , speedY
		dw		ENEMY1_SPEED_X, #0000
		dw		#0000, ENEMY1_SPEED_Y
		dw		-ENEMY1_SPEED_X, #0000
		dw		#0000, -ENEMY1_SPEED_Y