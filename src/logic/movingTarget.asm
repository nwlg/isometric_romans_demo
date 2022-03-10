
ENEMY1_SPEED_Y		equ		#0280
ENEMY1_SPEED_X		equ		#0280

MAX_SLIDING_COUNTER		equ		40

MOVINGTARGET_STATUS_MOVING	equ	0
MOVINGTARGET_STATUS_DYING	equ	1
MOVINGTARGET_STATUS_DEAD	equ	2

; ix - ACTOR ptr
InitMovingTarget:

			ld		a,1
			ld		(ix+ACTOR.Moving),a
			ld		(ix+ACTOR.Status),MOVINGTARGET_STATUS_MOVING

			ld		[ix+ACTOR.Counter],MAX_SLIDING_COUNTER
			ld		[ix+ACTOR.ActorScriptedKillScriptNumber],SCRIPT_INDEX_11_ACTOR_ACTION_MOVING_TARGET_IS_HIT

			ld      a,(ix+ACTOR.Parameter)
			ld		[ix+ACTOR.enemy_direction],a	//right
			jp		MovingTargetUpdateSpeedBasedOnDirection

            


LogicMovingTargetStopping:
			;nothing to do
			ret


; ix - ACTOR ptr
LogicMovingTarget:

		dec		[ix+ACTOR.Counter]
		ret		nz

		ld		[ix+ACTOR.Counter],MAX_SLIDING_COUNTER
		ld		a,[ix+ACTOR.enemy_direction]
		cpl
		ld		[ix+ACTOR.enemy_direction],a
		;ret

;A - direction
MovingTargetUpdateSpeedBasedOnDirection:
		or		a
		ld		hl,0
		jr		z,.right
;left
		ld		de,-ENEMY1_SPEED_X
		jp		SetActorSpeed
.right:
		ld		de,ENEMY1_SPEED_X
		jp		SetActorSpeed


/*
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

		push	af

		call	jumpIndex
		dw	    .Enemy1StartSceneRight
		dw		.Enemy1StartSceneDown
		dw	    .Enemy1StartSceneLeft
		dw	    .Enemy1StartSceneUp

.Enemy1StartSceneRight:
		ld		a,SCENE_ROMAN_QUEUER_0_RIGHT_0
		jr		1f
.Enemy1StartSceneDown:
		ld		a,SCENE_ROMAN_QUEUER_0_DOWN_0
		jr		1f
.Enemy1StartSceneLeft:
		ld		a,SCENE_ROMAN_QUEUER_0_LEFT_0
		jr		1f
.Enemy1StartSceneUp:
		ld		a,SCENE_ROMAN_QUEUER_0_UP_0

1:
		ld		(ix+ACTOR.SpriteId),a

		pop		af
*/
Generic_assign_new_speed:
[2]		rlca	;Ax4			;4 bytes per index
		
		ld		d,0
		ld		e,a
		ld		hl,Enemy1_Speed_Table
		add		hl,de

		ex		de,hl

		push	ix
		pop		hl


		ld		bc,ACTOR.SpeedYdec
		add		hl,bc
		ex		de,hl		;hl is the right source, de is the right dest
		ld		bc,4
		ldir
		ret





;ret
;	;a=1 true, 0=false
checkIfICanMoveDependingOnDirection:
		ld		a,[ix+ACTOR.enemy_direction]
		call	jumpIndex
		dw	character_can_move_right
		dw	character_can_move_down
		dw	character_can_move_left
		dw	character_can_move_up






MovingTargetUpdateScene:
		ld		b,(ix+ACTOR.Status)	;0-2
		djnz	.end ;dont jump if 1
		;if b was 1

.it_is_MOVINGTARGET_STATUS_DYING:						;1
		ld		a,[ix+ACTOR.Counter]
		dec		a
		ld		[ix+ACTOR.Counter],a
		jr		z,.end_end
		and		#03
		ret		nz
		ld		a,(ix+ACTOR.SpriteId)
		cp		SCENE_TARGETHIT_3
		ret		z
		ld		hl,SCENE_TARGETHIT_0*256+SCENE_TARGETHIT_3
		ld		b,0
		jp		AnimNFramesActor

.end:		
		djnz	.regularmovement	;2 0r 0							;2
.end_end:		
		ld		[ix+ACTOR.SpriteId],SCENE_TARGETDONE_0
		ld		(ix+ACTOR.Status),MOVINGTARGET_STATUS_DEAD
		ret

.regularmovement:										;0		
		;it was 0
		ld		hl,SCENE_TARGET_0*256+SCENE_TARGET_3
		ld		b,3
		jp		AnimNFramesActor


//update_enemy1_variables:

		;call	might_change_scene	
		/*ld		h,SCENE_ENEMY_0
		ld		l,SCENE_ENEMY_3
		ld		b,3
		jp		Anim3FramesActor*/



;		ld		hl,#191c ; SCENE_ROMAN_QUEUER_0_UP_3<<8 | SCENE_ROMAN_QUEUER_0_UP_0
;		ld		b,7
;		jp		AnimNFramesActor
/*
		ld		a,(ix+ACTOR.enemy_direction)
		call	jumpIndex

		dw	    .Enemy1SceneRight
		dw		.Enemy1SceneDown
		dw	    .Enemy1SceneLeft
		dw	    .Enemy1SceneUp

.Enemy1SceneRight:
		ld		hl,(SCENE_ROMAN_QUEUER_0_RIGHT_0<<8)|SCENE_ROMAN_QUEUER_0_RIGHT_3
		jr		1f
.Enemy1SceneDown:
		ld		hl,(SCENE_ROMAN_QUEUER_0_DOWN_0<<8)|SCENE_ROMAN_QUEUER_0_DOWN_3
		jr		1f
.Enemy1SceneLeft:
		ld		hl,(SCENE_ROMAN_QUEUER_0_LEFT_0<<8)|SCENE_ROMAN_QUEUER_0_LEFT_3
		jr		1f
.Enemy1SceneUp:	
		ld		hl,(SCENE_ROMAN_QUEUER_0_UP_0<<8)|SCENE_ROMAN_QUEUER_0_UP_3
1:
		ld		b,3
		jp		AnimNFramesActor
*/




Enemy1_Speed_Table:
;enemy_direction					byte	;0right 1down 2left 3up
		;dw		speedY , speedX
		dw		#0000, ENEMY1_SPEED_X
		dw		ENEMY1_SPEED_Y, #0000
		dw		#0000, -ENEMY1_SPEED_X
		dw		-ENEMY1_SPEED_Y, #0000
		