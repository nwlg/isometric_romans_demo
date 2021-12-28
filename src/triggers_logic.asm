

; hl - ptr to Trigger List , for example TRIGGER_LIST_ROOM_0
; megarom page must be already set!!!
init_trigger_list: 
    ;ld  hl,TRIGGER_LIST_ROOM_0
    ld  de,ACTUAL_ROOM_TRIGGERS_TABLE
    ld  bc,MAX_TRIGGERS_PER_ROOM*TRIGGER_RECORD_SIZE
    ldir
    ret






process_triggers_list:
    ld      b,MAX_TRIGGERS_PER_ROOM
    ld      de,TRIGGER_RECORD_SIZE
    ld      iy,ACTUAL_ROOM_TRIGGERS_TABLE
.loop:    
    ld      a,[iy+0]
    inc     a           ;#FF?
    jr.     z,.next

    ;process trigger
    call    .process_trigger
    ;ret A true/false
    ;run script?
    or      a
    jr      z,.next
    push    iy
    push    bc
    push    de
    ld		c,(iy+0)            ;script number
	call	hook_script_thread  ;run script
    pop     de
    pop     bc
    pop     iy    
.next:
    add     iy,de
    djnz    .loop
    ret


.process_trigger:
    push    bc
    push    de
    
    ld      hl,.ret_address
    push    hl
    ;don't touch iy
    ld      l,(iy+1)
    ld      h,(iy+2)
    jp      (hl)
.ret_address:
    ;A is true/false return value
    pop     de
    pop     bc
    ret    



;;;; TRIGGERS code 
; they must return 
;   a == 0 condition false
;   a != 0 condition true

;(iy+3) = Controller AND MASK
TRIGGER_ON_CONTROLLER_PRESSED:
    ld      a,(control_status)
    and     (iy+3)              ;0-no pressed , != pressed
    ret


;(iy+3) = complex ... maybe index 2 actors collision table
TRIGGER_ON_ACTORS_COLISION:
    ret



;(iy+3)(iy+4) = actor str
;(iy+5)(iy+6) = center x,y
TRIGGER_ON_ACTOR_2D_COORDS:
    ld      l,(iy+3)
    ld      h,(iy+4)   
    ld      de,ACTOR.Y
    add     hl,de           ;hl pointing at actor Y
;Y
    ld      a,(hl)
    sub     (iy+6)          ;sub Y center
    jr      nc, .checkDistY
    neg
.checkDistY
    cp      8   ; radio
    jr.     nc,.no_collision      
;X
[2] inc     hl              ;hl pointing Actor.X
    ld      a,(hl)
    sub     (iy+5)          ;sub X center
    jr      nc, .checkDistX
    neg
.checkDistX 
    cp      8   ; radio
    jr      nc,.no_collision
    ld      a,1
    ret
.no_collision
    xor     a
    ret
