
ROMAN_SOLDIER_STATUS_WAITING            equ     5
ROMAN_SOLDIER_STATUS_WALKING_RIGHT      equ     0
ROMAN_SOLDIER_STATUS_WALKING_DOWN       equ     1
ROMAN_SOLDIER_STATUS_WALKING_LEFT       equ     2
ROMAN_SOLDIER_STATUS_WALKING_UP         equ     3


ROMAN_SOLDIER_WALKING_RIGHT_COUNTER     equ     50
ROMAN_SOLDIER_WALKING_DOWN_COUNTER      equ     10
ROMAN_SOLDIER_WALKING_LEFT_COUNTER      equ     50
ROMAN_SOLDIER_WALKING_UP_COUNTER        equ     10


; ix - ACTOR ptr
InitRomanSoldier:
        ld      (ix+ACTOR.firstSpriteId),SCENE_SOLDIER_RIGHT_0

        ld      a,(ix+ACTOR.Parameter)
        ld      (ix+ACTOR.Status),a
        cp      5
        ret     z

        inc     (ix+ACTOR.Moving)


        ld      (ix+ACTOR.Status),ROMAN_SOLDIER_STATUS_WALKING_DOWN
        call    RomanSoldierSetCounterBasedOnStatus
        ld      a,(ix+ACTOR.Status)
        call    LogicEnemy_1.assign_new_speed



;SetFirstSpriteByDirection


; ix - ACTOR ptr
LogicRomanSoldier:
        ld      a,(ix+ACTOR.Status)
        cp      5
        ret     z

        dec     (ix+ACTOR.Counter)
        ret     nz

        inc     a
        and     #03                     ;0-3
        ld      (ix+ACTOR.Status),a
        call    LogicEnemy_1.assign_new_speed


RomanSoldierSetCounterBasedOnStatus:
        ld      a,(ix+ACTOR.Status)

        call    jumpIndex
        dw      .right
        dw      .down
        dw      .left
        dw      .up

.right:
        ld      (ix+ACTOR.Counter), ROMAN_SOLDIER_WALKING_RIGHT_COUNTER
        ld      a,ENEMY_DIRECTION_RIGHT
        jr      1f
.down:
        ld      (ix+ACTOR.Counter), ROMAN_SOLDIER_WALKING_DOWN_COUNTER
        ld      a,ENEMY_DIRECTION_DOWN
        ;ld      (ix+ACTOR.SpriteId), SCENE_SOLDIER_DOWN_0        
        jr      1f
.left:
        ld      (ix+ACTOR.Counter), ROMAN_SOLDIER_WALKING_LEFT_COUNTER
        ld      a,ENEMY_DIRECTION_LEFT
        ;ld      (ix+ACTOR.SpriteId), SCENE_SOLDIER_LEFT_0
        jr      1f
.up:
        ld      (ix+ACTOR.Counter), ROMAN_SOLDIER_WALKING_UP_COUNTER
        ld      a,ENEMY_DIRECTION_UP
        ;ld      (ix+ACTOR.SpriteId), SCENE_SOLDIER_UP_0        
1:      
        ld      (ix+ACTOR.enemy_direction),a
        jp      SetFirstSpriteByDirection






RomanSoldierUpdateScene:
        
        ld      a,(ix+ACTOR.Status)
        cp      5        
        jr      nz,1f       
        ld      b,7
        jp      Anim2FramesActor
1:        
        ld      b,3
        jp      Anim4FramesActor


