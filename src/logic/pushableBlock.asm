
PUSHABLE_BLOCK_STATUS_IDLE      equ     0
PUSHABLE_BLOCK_STATUS_START_MOVING      equ     1
PUSHABLE_BLOCK_STATUS_MOVING      equ     2
    

PUSHABLE_BLOCK_SPEED            equ     #0200
PUSHABLE_BLOCK_MAX_STEPS        equ     8


InitPushableBlock:
        ld      (ix+ACTOR.Status),PUSHABLE_BLOCK_STATUS_IDLE
        ret


LogicPushableBlock:
        ld      a,(ix+ACTOR.Status)
        or      a
        ret     z

        dec     a
        call     jumpIndex
        dw      .startMoving
        dw      .moving


.startMoving:
        inc     (ix+ACTOR.Moving)           ;move!
        inc     (ix+ACTOR.Status)
        ld      (ix+ACTOR.Counter),PUSHABLE_BLOCK_MAX_STEPS      

        ld      iy,player
        call	GetActorPositionFromProta
        ld      (ix+ACTOR.enemy_direction),a    ;save direction
        ;a - 0-3
        ;check if item can be pushed
        call    PushableBlockCheckCanAdvance
        or      a
        jr.     z,.moving_end
        
        ld      a,(ix+ACTOR.enemy_direction)
        ;a
        call     jumpIndex
        dw      .right
        dw      .down
        dw      .left
        dw      .up
.right:
        ld      DE,PUSHABLE_BLOCK_SPEED
        ld      hl,0
        jr      1f

.down:
        ld      DE,0
        ld      hl,PUSHABLE_BLOCK_SPEED
        jr      1f

.left:
        ld      DE,-PUSHABLE_BLOCK_SPEED
        ld      hl,0
        jr      1f

.up:
        ld      DE,0
        ld      hl,-PUSHABLE_BLOCK_SPEED
1:
        jp      SetActorSpeed


.moving:
        dec     (ix+ACTOR.Counter)
        ret     nz
.moving_end:        
        ld      (ix+ACTOR.Status),PUSHABLE_BLOCK_STATUS_IDLE
        ld      (ix+ACTOR.Moving),0           ;don't move!
        ret

PushableBlockCheckCanAdvance:  
        ld      a,(ix+ACTOR.enemy_direction)    
        call     jumpIndex
        dw      character_can_move_right
        dw      character_can_move_down
        dw      character_can_move_left
        dw      character_can_move_up  

        ;a==0 false else true

