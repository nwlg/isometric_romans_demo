
STATUS_REGULAREXPLOSION_LARGE		equ		0
STATUS_REGULAREXPLOSION_MEDIUM		equ		1
STATUS_REGULAREXPLOSION_SMALL		equ		2

REGULAREXPLOSION_MAX_COUNTER	equ		5


; ix - ACTOR ptr
Init_RegularExplosion:

			;ld		(ix+ACTOR.Moving),0
			ld		[ix+ACTOR.SpriteId], SCENE_REGULAREXPLOSION_0
			ld		[ix+ACTOR.Status],STATUS_REGULAREXPLOSION_LARGE
			ld		[ix+ACTOR.Counter],REGULAREXPLOSION_MAX_COUNTER
			ret

            


; ix - ACTOR ptr
Logic_RegularExplosion:
			dec		[ix+ACTOR.Counter]
			ret		nz
			ld		[ix+ACTOR.Counter],REGULAREXPLOSION_MAX_COUNTER
			ld		a,[ix+ACTOR.Status]
			inc		a
			cp		STATUS_REGULAREXPLOSION_SMALL+1
			jr		z,.kill
			ld		[ix+ACTOR.Status],a
			inc		[ix+ACTOR.SpriteId]
			ret

.kill:
			ld		[ix+ACTOR.Life],0			;kill
			ret