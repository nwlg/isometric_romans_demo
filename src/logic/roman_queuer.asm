; This is basically a NPC following several states (Status)
; Parameter 
;       0 -> no parameter (default behaviour)
;       X -> init on Status X
;
; ACTOR.local_value_0 stores type of queuer character
; ACTOR.local_value_1 stores base sprite scene


ROMAN_QUEUER_STATUS_TOWARDS_TABLE          equ     0
ROMAN_QUEUER_STATUS_WAIT_AT_TABLE          equ     1
ROMAN_QUEUER_STATUS_EXIT_FROM_TABLE        equ     2
ROMAN_QUEUER_STATUS_GOING_DOWN             equ     3
ROMAN_QUEUER_STATUS_TURNING_TO_QUEUE       equ     4
ROMAN_QUEUER_STATUS_WALKING_TOWADS_QUEUE_0 equ     5
ROMAN_QUEUER_STATUS_WAIT_QUEUE_0           equ     6
ROMAN_QUEUER_STATUS_WALKING_TOWADS_QUEUE_1 equ     7
ROMAN_QUEUER_STATUS_WAIT_QUEUE_1           equ     8
ROMAN_QUEUER_STATUS_WALKING_TOWADS_QUEUE_3 equ     9
ROMAN_QUEUER_STATUS_WAIT_QUEUE_3           equ     10
ROMAN_QUEUER_STATUS_WALKING_OUT            equ     11
ROMAN_QUEUER_STATUS_END                    equ     12


ROMAN_QUEUER_STATUS_TOWARDS_TABLE_COUNTER          equ     73
ROMAN_QUEUER_STATUS_WAIT_AT_TABLE_COUNTER          equ     60
ROMAN_QUEUER_STATUS_EXIT_FROM_TABLE_COUNTER        equ     18
ROMAN_QUEUER_STATUS_GOING_DOWN_COUNTER             equ     65
ROMAN_QUEUER_STATUS_TURNING_TO_QUEUE_COUNTER       equ     19
ROMAN_QUEUER_STATUS_WALKING_TOWADS_QUEUE_0_COUNTER equ     20
ROMAN_QUEUER_STATUS_WAIT_QUEUE_0_COUNTER           equ     60
ROMAN_QUEUER_STATUS_WALKING_TOWADS_QUEUE_1_COUNTER equ     20
ROMAN_QUEUER_STATUS_WAIT_QUEUE_1_COUNTER           equ     60
ROMAN_QUEUER_STATUS_WALKING_TOWADS_QUEUE_3_COUNTER equ     20
ROMAN_QUEUER_STATUS_WAIT_QUEUE_3_COUNTER           equ     60
ROMAN_QUEUER_STATUS_WALKING_OUT_COUNTER            equ     30





; ix - ACTOR ptr
InitRomanQueuer:
        ld      a,(ix+ACTOR.SpriteId)
        ld      (ix+ACTOR.local_value_1),a              ;save base scene

        ld      a,r
        and     #03                     ;val between 0-3
[4]     rlca                            ;x16
        ld      (ix+ACTOR.local_value_0),a                      ;character type

        call    RomanQueuerFixSceneBasedOnType


        ld      a,(ix+ACTOR.Parameter)
        or      a
        jr      z,1f
        ld      (ix+ACTOR.Status),a        
        jr      LogicRomanQueuer.param
1:        
        ld      (ix+ACTOR.enemy_direction), ENEMY_DIRECTION_UP
        ld      (ix+ACTOR.Status), ROMAN_QUEUER_STATUS_TOWARDS_TABLE ;TODO: check if can be removed
        ld      (ix+ACTOR.Counter), ROMAN_QUEUER_STATUS_TOWARDS_TABLE_COUNTER
        jp      RomanQueuerSetupChangeDirection
        



; ix - ACTOR ptr
LogicRomanQueuer:
        dec     [ix+ACTOR.Counter]
        ret     nz

        inc     [ix+ACTOR.Status]
.param
        ld      a,[ix+ACTOR.Status]
        dec     a                       ;we don't map .STATUS_TOWARDS_TABLE
		call	jumpIndex

        ;dw  .STATUS_TOWARDS_TABLE
        dw  .STATUS_WAIT_AT_TABLE
        dw  .STATUS_EXIT_FROM_TABLE
        dw  .STATUS_GOING_DOWN
        dw  .STATUS_TURNING_TO_QUEUE
        dw  .STATUS_WALKING_TOWADS_QUEUE_0
        dw  .STATUS_WAIT_QUEUE_0
        dw  .STATUS_WALKING_TOWADS_QUEUE_1
        dw  .STATUS_WAIT_QUEUE_1
        dw  .STATUS_WALKING_TOWADS_QUEUE_3
        dw  .STATUS_WAIT_QUEUE_3
        dw  .STATUS_WALKING_OUT
        dw  .STATUS_END


;.STATUS_TOWARDS_TABLE:        
.STATUS_WAIT_AT_TABLE:
        dec     [ix+ACTOR.Moving]
        ld      [ix+ACTOR.Counter],ROMAN_QUEUER_STATUS_WAIT_AT_TABLE_COUNTER
        ret

.STATUS_EXIT_FROM_TABLE:
        ld      [ix+ACTOR.enemy_direction],ENEMY_DIRECTION_RIGHT
        ld      [ix+ACTOR.Moving],1
        ld      [ix+ACTOR.Counter],ROMAN_QUEUER_STATUS_EXIT_FROM_TABLE_COUNTER
        jr.     RomanQueuerSetupChangeDirection

.STATUS_GOING_DOWN:
        ld      [ix+ACTOR.enemy_direction],ENEMY_DIRECTION_DOWN
        ld      [ix+ACTOR.Counter],ROMAN_QUEUER_STATUS_GOING_DOWN_COUNTER
        jr.     RomanQueuerSetupChangeDirection

.STATUS_TURNING_TO_QUEUE:
        ld      [ix+ACTOR.enemy_direction],ENEMY_DIRECTION_RIGHT
        ld      [ix+ACTOR.Counter],ROMAN_QUEUER_STATUS_TURNING_TO_QUEUE_COUNTER
        jr.     RomanQueuerSetupChangeDirection
        
.STATUS_WALKING_TOWADS_QUEUE_0:
        ld      [ix+ACTOR.enemy_direction],ENEMY_DIRECTION_UP
        ld      [ix+ACTOR.Counter],ROMAN_QUEUER_STATUS_WALKING_TOWADS_QUEUE_0_COUNTER
        jr.     RomanQueuerSetupChangeDirection

.STATUS_WAIT_QUEUE_0:
        ld      [ix+ACTOR.enemy_direction],ENEMY_DIRECTION_UP
        ld      [ix+ACTOR.Moving],0
        ld      [ix+ACTOR.Counter],ROMAN_QUEUER_STATUS_WAIT_QUEUE_0_COUNTER
        jr.     RomanQueuerSetupChangeDirection

.STATUS_WALKING_TOWADS_QUEUE_1:
        inc     [ix+ACTOR.Moving]
        ld      [ix+ACTOR.Counter],ROMAN_QUEUER_STATUS_WALKING_TOWADS_QUEUE_1_COUNTER
        ret

.STATUS_WAIT_QUEUE_1:
        dec     [ix+ACTOR.Moving]
        ld      [ix+ACTOR.Counter],ROMAN_QUEUER_STATUS_WAIT_QUEUE_1_COUNTER
        ret

.STATUS_WALKING_TOWADS_QUEUE_3:
        inc     [ix+ACTOR.Moving]
        ld      [ix+ACTOR.Counter],ROMAN_QUEUER_STATUS_WALKING_TOWADS_QUEUE_3_COUNTER
        ret

.STATUS_WAIT_QUEUE_3:
        dec     [ix+ACTOR.Moving]
        ld      [ix+ACTOR.Counter],ROMAN_QUEUER_STATUS_WAIT_QUEUE_3_COUNTER
        ret

.STATUS_WALKING_OUT:
        inc     [ix+ACTOR.Moving]
        ld      [ix+ACTOR.Counter],ROMAN_QUEUER_STATUS_WALKING_OUT_COUNTER
        ret

.STATUS_END:
        jp      KillEnemy


RomanQueuerUpdateScene:
        ld      a,[ix+ACTOR.Moving]
        or      a
        ret     z        
        ld      a,(ix+ACTOR.local_value_1)
        ld      (ix+ACTOR.SpriteId),a
        call    Enemy1UpdateScene
        ld      a,(ix+ACTOR.SpriteId)
        ld      (ix+ACTOR.local_value_1),a
        jp      RomanQueuerFixSceneBasedOnType




;enemy_direction					byte	;0right 1down 2left 3up
;Enemy1_Speed_Table
;ENEMY_DIRECTION_RIGHT

; checks (ix+ACTOR.enemy_direction)
RomanQueuerSetupChangeDirection:
        ;new speed
        ld      a,[ix+ACTOR.enemy_direction]
        call    LogicEnemy_1.assign_new_speed

        ;new direction first scene
        ld      a,[ix+ACTOR.enemy_direction]
		call	jumpIndex

		dw	    .right
		dw	    .down
		dw	    .left
		dw	    .up

.right:
		ld		a,SCENE_ROMAN_QUEUER_0_RIGHT_0
		jr		1f
.down:
		ld		a,SCENE_ROMAN_QUEUER_0_DOWN_0
		jr		1f
.left:
		ld		a,SCENE_ROMAN_QUEUER_0_LEFT_0
		jr		1f
.up:
		ld		a,SCENE_ROMAN_QUEUER_0_UP_0
1:
        ld      [ix+ACTOR.SpriteId],a
        ld      (ix+ACTOR.local_value_1),a

        ;ret


RomanQueuerFixSceneBasedOnType:
                ld              a,(ix+ACTOR.local_value_0)
                add             a,(ix+ACTOR.SpriteId)
                ld              (ix+ACTOR.SpriteId),a
                ret