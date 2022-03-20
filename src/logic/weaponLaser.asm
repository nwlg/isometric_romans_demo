
WEAPONLASER_SPEED_Y		equ		#0580
WEAPONLASER_SPEED_X		equ		#0580



; ix - ACTOR ptr
Init_WeaponLaser:
			;parameter_0 is direction

			ld		[ix+ACTOR.ActorScriptedKillScriptNumber],SCRIPT_INDEX_15_PILUM_REACTION

			ld		a,1
			ld		(ix+ACTOR.Moving),a

			ld		a,[parameter_0]
			ld		[ix+ACTOR.enemy_direction],a
			call	WeaponLaser_set_speed

			ld		a,[parameter_0]
			bit		0,a
			jr		z,.zero			
			ld		a,SCENE_WEAPONLASER_0
			jr		1f
.zero:		
			ld		a,SCENE_WEAPONLASER_1
1:
			ld		[ix+ACTOR.SpriteId], a

			ret

            






; ix - ACTOR ptr
Logic_WeaponLaser:

			call	checkIfICanMoveDependingOnDirection
			;a=1 true, 0=false
			or		a
			ret		nz
			xor		a
			ld		(ix+ACTOR.Life),a			;Kills Actor
			inc		a
			ld		(FLAG3),a			;this is a way to set a flag saying "shot dies but it didn't hit another actor"
			ret



;A - direction
WeaponLaser_set_speed:
[2]		rlca	;Ax4			;4 bytes per index
		ld		d,0
		ld		e,a
		ld		hl,WeaponLaser_Speed_Table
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






WeaponLaser_Speed_Table:
;enemy_direction					byte	;0right 1down 2left 3up
		;dw		speedX , speedY
		dw		WEAPONLASER_SPEED_X, #0000
		dw		#0000, WEAPONLASER_SPEED_Y
		dw		-WEAPONLASER_SPEED_X, #0000
		dw		#0000, -WEAPONLASER_SPEED_Y