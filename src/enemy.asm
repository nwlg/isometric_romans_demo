


;banners by figlet
;figlet -w 160 -f banner text







;   #                  #######                            
;  # #   #####  #####  #       #    # ###### #    # #   # 
; #   #  #    # #    # #       ##   # #      ##  ##  # #  
;#     # #    # #    # #####   # #  # #####  # ## #   #   
;####### #    # #    # #       #  # # #      #    #   #   
;#     # #    # #    # #       #   ## #      #    #   #   
;#     # #####  #####  ####### #    # ###### #    #   #   


;C -  Actor ID
;B -  Parameter
;HL - H=X,L=Y 2D location
; return
;   [new_actor_ptr] - ptr actor str
AddEnemy:	
		;search iy on actors for space
		;free slot is that one which:
		; ACTOR.id==0 && ACTOR.ControlFlags bit7 is 0

		ld		iy,actors
		ld		de,ACTOR
.loop:
		ld		a,(iy)
        inc     a           ;#FF?
		or      a
        ret     z
        dec     a           ;0? free?
		jp		z,.check_bit7_ControlFlags   
.next_slot:
        add		iy,de
        jp      .loop

.check_bit7_ControlFlags:
		;check if ControlFlagsb bit7 is 0		
		bit		7,(iy+ACTOR.ControlFlags)
		jr		nz,.next_slot		;got back, search another slot
		;free slot found!

; *************************************
; Adds Actor in a fixed struc position
; *************************************
;C -  Actor ID
;B -  Parameter
;HL - H=X,L=Y 2D location
;iy - ptr struct
; return
;   [new_actor_ptr] - ptr actor str
AddFixedActor:

.add_enemy1:		;leave this label, it's a way to create a new actor give already a free slot
		push    ix      ;(****)

		ld		[iy + ACTOR.id],c
		ld		[iy + ACTOR.Parameter],b
		ld		[iy + ACTOR.X],h
		ld		[iy + ACTOR.Y],l

		ld		[new_actor_ptr],iy			;save return value
		;xor		a
		;ld		[iy + ACTOR.Moving],a								;default is not moving

		ld		a,c
		dec		a							;table start on index 1

		;12*Val = 8*Val + 4*Val
/*		ld		h,0
		ld		l,a
[2]		add		hl,hl		;4*Val
		ld		d,h
		ld		e,l			;de=4*Val
		add		hl,hl		;hl=8*Val		
		add		hl,de
*/		
		;;17xN = 16xN + N
		ld		h,0
		ld		l,a			;N=a
[4]		add		hl,hl		;x16
		ld		d,0
		ld		e,a
		add		hl,de		;+N = 17xN
		ld		de,ActorSetupInfoTable
		add		hl,de		;hl source
		
		ld		de,ACTOR.Moving				;offset
		push	iy							;((*))

		add		iy,de
		push	iy
		pop		de			;de ready

		ld		bc,17;15;14;12
		ldir				;copies al initial values from ACTOR.Moving to ACTOR.shape_info_ptr

		;pop		iy


        ;init actor
        ld      hl,init_enemy_by_id_table
        ;ld      a,c
		;A had ActorId - 1
		inc		a
		call	getPointerHL2A        
        
        
        ;push    iy
        pop     ix						;((*))

        ld      de,.return_address
        push    de
        jp      (hl)

.return_address:


    	;
		;------------------------------
		;save backgrounds (both pages) which enemy is going to be drawn & write enemy on both pages
		ld		a,[ix+ACTOR.X]
		ld		[pxCartX],a
		ld		a,[ix+ACTOR.Y]
		ld		[pxCartY],a
		;;;ld		ix,enemy1
        push    ix
		call	getObjectIsoFrom2dPx
		;[isoX][isoY] ready ... beware of the current page!!!
		pop     ix
        

/*
		ld		a,(current_page_writting)
		and		#01
		ld		b,a
		ld		[isoY+1],a	;higher byte top or low page

		call	addObjectQueueIsoCoord

		ld		a,b
		cpl
		and		#01
		ld		[isoY+1],a	;higher byte top or low page, the other page		

		call	addObjectQueueIsoCoord
*/

		ld		a,(current_page_writting)
		or		a
		ld		a,[isoX+1]
		ld		b,a
		jr		z,.resetbit
;.setbit			
		set		1,a
		res		1,b
		jr		1f
.resetbit:
		res		1,a
		set		1,b
1:
		ld		[isoX+1],a
		call	addObjectQueueIsoCoord

		ld		a,b
		ld		[isoX+1],a
		call	addObjectQueueIsoCoord


        pop     ix      ;(****)
		ret









;######                   #                  #######                                      #                              
;#     # #    # #    #   # #   #      #      #       #    # ###### #    # # ######  ####  #        ####   ####  #  ####  
;#     # #    # ##   #  #   #  #      #      #       ##   # #      ##  ## # #      #      #       #    # #    # # #    # 
;######  #    # # #  # #     # #      #      #####   # #  # #####  # ## # # #####   ####  #       #    # #      # #      
;#   #   #    # #  # # ####### #      #      #       #  # # #      #    # # #           # #       #    # #  ### # #      
;#    #  #    # #   ## #     # #      #      #       #   ## #      #    # # #      #    # #       #    # #    # # #    # 
;#     #  ####  #    # #     # ###### ###### ####### #    # ###### #    # # ######  ####  #######  ####   ####  #  ####

RunAllEnemiesLogic:
		ld		ix,player;laser;actors
.loop:
		ld		a,(ix)
		inc		a					;#ff? end of the list?
		ret		z
		bit		7,(ix+ACTOR.ControlFlags)	;it's being killed?
		jr		nz,1f
		dec		a					; if originally was 0, Z flag is set 
		jp		z,.next				; empty slot means , check next
		
		ld		a,(ix+ACTOR.Life)
		or		a
		jp		nz,.dontKill
		;Kill
		ld		hl,.next
		push	hl					;return after this jump
		jp		KillEnemy			;first step of actor killing

.dontKill:
		call	RunEnemyLogic		;regular operation

.next:

		ld		de,ACTOR	;so we don't need to keep DE value
		add		ix,de
		jp		.loop

1:
		call	KillEnemyByEngine
		jr		.next








;######                #######                            #                              
;#     # #    # #    # #       #    # ###### #    # #   # #        ####   ####  #  ####  
;#     # #    # ##   # #       ##   # #      ##  ##  # #  #       #    # #    # # #    # 
;######  #    # # #  # #####   # #  # #####  # ## #   #   #       #    # #      # #      
;#   #   #    # #  # # #       #  # # #      #    #   #   #       #    # #  ### # #      
;#    #  #    # #   ## #       #   ## #      #    #   #   #       #    # #    # # #    # 
;#     #  ####  #    # ####### #    # ###### #    #   #   #######  ####   ####  #  ####  
RunEnemyLogic:
		;common tasks
		inc     (ix+ACTOR.ANIM_CNT)

		;if conversation, check if update logic/movement
		ld		a,(conversation_on)
		or		a
		jr		z,1f		;no conversation -> carry on
		;ongoing conversation
		bit		1,[ix + ACTOR.ControlFlags]	;1 update logic if conversation?
		jr.		z, 2f 	;Z means no active, so don't update logic


1:
		;if ScriptControlled, don't run its logic
		bit		4,(ix+ACTOR.ControlFlags)			;what a nice instruction!
		jp		nz,.after_update_enemy_particular_logic		;do script engine stuff straight away if ScriptControlled
		;
		ld		de,.after_update_enemy_particular_logic
		push	de

		ld		l,(ix+ACTOR.update_logic_ptr+0)
		ld		h,(ix+ACTOR.update_logic_ptr+1)		
		jp		(hl)

.after_update_enemy_particular_logic:
		bit		3,[ix + ACTOR.ControlFlags]	; Human controlled? NZ-> yes
		call	z,MoveActor					; TODO: next code is MoveActor. Remove this jp
2:
		;check if animate on conversation
		ld		a,(conversation_on)
		or		a
		jr		z,1f		;no conversation -> carry on
		;ongoing conversation
		bit		0,[ix + ACTOR.ControlFlags]	;0 animate if conversation?
		ret		z
1:
		ld		l,(ix+ACTOR.update_scenes_ptr+0)
		ld		h,(ix+ACTOR.update_scenes_ptr+1)		

		jp		(hl)
		








;#     #                            #
;##   ##   ####   #    #  ######   # #     ####    #####   ####   #####
;# # # #  #    #  #    #  #       #   #   #    #     #    #    #  #    #
;#  #  #  #    #  #    #  #####  #     #  #          #    #    #  #    #
;#     #  #    #  #    #  #      #######  #          #    #    #  #####
;#     #  #    #   #  #   #      #     #  #    #     #    #    #  #   #
;#     #   ####     ##    ###### #     #   ####      #     ####   #    #

;---------------------------------------------------------------------------
;
; Update the actor position adding its current speed values
;
; In:
;    IX = Pointer to actor
;---------------------------------------------------------------------------
MoveActor:
                    ;bit     7, (ix+ACTOR.id)                   ; Bit 7 = Killed
					ld		a,(ix+ACTOR.id)
					or		a
                    ret     z                              ; Is dying

                    ld      a, (ix+ACTOR.Moving)            ; 0=Does not move
                    and     a
                    ret     z                               ; Can't move
.common:
                    ld      b, 2                            ; 2 iterations: Y and X
                    push    ix                              ; Save pointer to actor

MoveActor2:
                    ld      e, (ix+ACTOR.SpeedYdec)
                    ld      d, (ix+ACTOR.SpeedY)            ; DE = Speed X or Y
                    ld      l, (ix+ACTOR.Ydec)
                    ld      h, (ix+ACTOR.Y)                 ; HL = X or Y
                    add     hl, de
                    ld      (ix+ACTOR.Ydec), l
                    ld      (ix+ACTOR.Y), h                 ; Update X or Y

                    inc     ix
                    inc     ix                              ; Offset to X related variables
                    djnz    MoveActor2

                    pop     ix                              ; Restore pointer to actor
                    ret	











; #####                ######                                     #####                                                       
;#     # #    # #    # #     # #        ##   #   # ###### #####  #     #  ####  #      #      #  ####  #  ####  #    #  ####  
;#       #    # #   #  #     # #       #  #   # #  #      #    # #       #    # #      #      # #      # #    # ##   # #      
;#       ###### ####   ######  #      #    #   #   #####  #    # #       #    # #      #      #  ####  # #    # # #  #  ####  
;#       #    # #  #   #       #      ######   #   #      #####  #       #    # #      #      #      # # #    # #  # #      # 
;#     # #    # #   #  #       #      #    #   #   #      #   #  #     # #    # #      #      # #    # # #    # #   ## #    # 
; #####  #    # #    # #       ###### #    #   #   ###### #    #  #####   ####  ###### ###### #  ####  #  ####  #    #  ####
ChkPlayerCollisions:
					ld		a,(playerDying)
					or		a
					ret		nz

					ld		iy,actors					
					ld		ix,player
					
.loop:
					ld		a,(iy+ACTOR.id)
					inc		a							;#ff?
					ret		z
					dec		a							;0?
					jr		z,.next
					bit     5, (iy+ACTOR.ControlFlags) 	;bit5, check player collision with this actor
					jr		z,.next
					; In:
					;   IX = Pointer to prota structure
					;   IY = Pointer to enemy structure
					call	ChkProtaHitByEnemy
					; Out:
					;	NC = no collision , C = collision
					;;;;;;ahora si se mata al prota y al enemigo o no etc
					jr		nc,.next
					;so there is contact player/actor
					;two options: usable or kill it
					;
					;check usable: bit2 and usable button , if not, kill
					bit     2, (iy+ACTOR.ControlFlags)
					jr		z,.kill
					ld		a,(control_status)			;1s2TRLDU
					bit		5,a							;second trigger
					jr		z,.next						;if not pressed, player is not killed, just check next actor
					ld		c,(iy+ACTOR.usable_script_table_index) ; script to be Run when this actor is going to be 'used'
					
					jp		hook_script_thread
					
					;;;;;;;;;;;;;;;;;cambiar!!!!
					;call		hook_script_thread
					;push	iy
					;pop		ix
					;ld 		iy,player
					;call	GetActorPositionFromProta					
					;ret
					;;;;;;;;;;;;;;;;;cambiar END!!!!

					;jr		$ ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

.kill:
					;;; prota is killed				
					ld		a,1
					ld		(playerDying),a
					call	nextStatus
					jp		KillEnemy		;removes player	and calls its been killed handler				

					;jp		EnemyRegularKill	;shows explosion

.next:
					ld		de,ACTOR
					add		iy,de
					jr		.loop










; Thinner version of ChkPlayerCollisions
; point to analize BC
; B = X
; C = Y
; ret
;		NC - there is NO contact, C - there is contact
ChkPlayerCollisionsToDontStepOnOtherActors:
					ld		iy,actors								
.loop:
					ld		a,(iy+ACTOR.id)
					inc		a							;#ff?
					ret		z							;NC is set if a was #FF before inc a
					dec		a							;0? skip empty slot
					jr		z,.next
					bit     5, (iy+ACTOR.ControlFlags) 	;bit5, check player collision with this actor
					jr		z,.next
					; In:
					;   IX = Pointer to prota structure
					;   IY = Pointer to enemy structure
					call	ChkPointXYHitByEnemy
					
					; Out:
					;	NC = no collision , C = collision
					
					ret		c				;exit if collision, returning C

.next:
					ld		de,ACTOR
					add		iy,de
					jr		.loop




















; #####                ######                                     #####                             
;#     # #    # #    # #     # #        ##   #   # ###### #####  #     # #    #  ####  #####  ####  
;#       #    # #   #  #     # #       #  #   # #  #      #    # #       #    # #    #   #   #      
;#       ###### ####   ######  #      #    #   #   #####  #    #  #####  ###### #    #   #    ####  
;#       #    # #  #   #       #      ######   #   #      #####        # #    # #    #   #        # 
;#     # #    # #   #  #       #      #    #   #   #      #   #  #     # #    # #    #   #   #    # 
; #####  #    # #    # #       ###### #    #   #   ###### #    #  #####  #    #  ####    #    ####  

ChkPlayerShots:
					ld		ix,laser					;just one at the moment!
					;take info about damage etc
					ld		a,(ix+ACTOR.id)
					or		a
					ret		z							;ret if not in use. Eventually we could have more shots!

					;check on all active enemy actors
					ld		iy,actors
.loop:
					ld		a,(iy+ACTOR.id)
					inc		a							;#ff?
					ret		z
					dec		a							;0?
					jr		z,.next
                    bit     6, (iy+ACTOR.ControlFlags)     ; b6 = Check player shots
                    jr    	z,.next                        ; This actor is not affected by player's shots


					call	ChkEneHitByShot
					; C means collision, NC no collision
					call	c,ManageShotCollision
					;	NC - shot still alive, C - kill shot
					; ix - shot structure
					jp		c,KillEnemy					;Kill shot and exits this ChkPlayerShots
														;Be careful if we've got more than one player shot!

.next:
					ld		de,ACTOR
					add		iy,de
					jr		.loop

					ret









; #####                #######               #     #         ######         #####                      
;#     # #    # #    # #       #    # ###### #     # # ##### #     # #   # #     # #    #  ####  ##### 
;#       #    # #   #  #       ##   # #      #     # #   #   #     #  # #  #       #    # #    #   #   
;#       ###### ####   #####   # #  # #####  ####### #   #   ######    #    #####  ###### #    #   #   
;#       #    # #  #   #       #  # # #      #     # #   #   #     #   #         # #    # #    #   #   
;#     # #    # #   #  #       #   ## #      #     # #   #   #     #   #   #     # #    # #    #   #   
; #####  #    # #    # ####### #    # ###### #     # #   #   ######    #    #####  #    #  ####    #

;----------------------------------------------------------------------------
;
; Check if a enemy is hit by a weapon
;
; In:
;   IX = Pointer to player shot structure
;   IY = Pointer to enemy structure
; Out:
;	NC = no collision , C = collision
;----------------------------------------------------------------------------

ChkEneHitByShot:    
					ld		l,(iy+ACTOR.shape_info_ptr+0)
					ld		h,(iy+ACTOR.shape_info_ptr+1)
					;out if #ffff, actually if just h==#ff
					inc		h
					ret		z			;out if h==#ff	and NC no collision
					dec		h

                    ld      a, (iy+ACTOR.Y)                 ; Enemy Y
                    add     a, (hl)                         ; Actor shape offsetY
                    inc     hl
                    sub     (ix+ACTOR.Y)              		; Shot Y
                    jr      nc, ChkEnemyHitByShot2

                    neg

ChkEnemyHitByShot2: 
                    cp      (hl)                            ; Detection area radious Y (NY / 2)
                    ret     nc                              ; Different Y range
															; C means collision, NC no collision

                    inc     hl
                    ld      a, (iy+ACTOR.X)                 ; Enemy X
                    add     a, (hl)                         ; Add shape/size offset X
                    inc     hl
                    sub     (ix+ACTOR.X)
                    jr      nc, ChkEnemyHitByShot3

                    neg

ChkEnemyHitByShot3: 
                    cp      (hl)                            ; Shape radious X
                    ret										; C means collision, NC no collision
					;ret     nc                             ; Different X range




;callee must use RET to return to ManageShotCollision caller
; iy - actor enemy structure
; ix - player bullet
;ret 
;	NC - shot still alive, C - kill shot
ManageShotCollision:
				ld		l,(iy+ACTOR.shot_collision_ptr+0)
				ld		h,(iy+ACTOR.shot_collision_ptr+1)
				jp		(hl)

				





;----------------------------------------------------------------------------
;
; Check if a prota is hit by enemy
;
; In:
;   IX = Pointer to prota structure
;   IY = Pointer to enemy structure
; Out:
;	NC = no collision , C = collision
;----------------------------------------------------------------------------
ChkProtaHitByEnemy:
					ld		l,(iy+ACTOR.shape_info_ptr+0)
					ld		h,(iy+ACTOR.shape_info_ptr+1)
					;out if #ffff, actually if just h==#ff
					inc		h
					ret		z			;out if h==#ff	and NC no collision
					dec		h

                    ld      a, (iy+ACTOR.Y)                 ; Enemy Y
                    add     a, (hl)                         ; Actor shape offsetY
                    inc     hl
                    sub     (ix+ACTOR.Y)              		; Prota Y
                    jr      nc, ChkProtaHitByEnemy2

                    neg

ChkProtaHitByEnemy2: 
                    cp      (hl)                            ; Detection area radious Y (NY / 2)
                    ret     nc                              ; Different Y range
															; C means collision, NC no collision

                    inc     hl
                    ld      a, (iy+ACTOR.X)                 ; Enemy X
                    add     a, (hl)                         ; Add shape/size offset X
                    inc     hl
                    sub     (ix+ACTOR.X)					; Prota X
                    jr      nc, ChkProtaHitByEnemy3

                    neg

ChkProtaHitByEnemy3: 
                    cp      (hl)                            ; Shape radious X
                    ret										; C means collision, NC no collision
					;ret     nc                             ; Different X range






;TODO: check if we cannot duplicate much code
;similar to ChkProtaHitByEnemy
; In:
;   BC = B=X,C=Y
;   IY = Pointer to enemy structure
; Out:
;	NC = no collision , C = collision
ChkPointXYHitByEnemy:
					;ld		l,(iy+ACTOR.shape_info_ptr+0)
					;ld		h,(iy+ACTOR.shape_info_ptr+1)
					ld		hl,IMPACT_SHAPE_NPC_USE
					;out if #ffff, actually if just h==#ff
					inc		h
					ret		z			;out if h==#ff	and NC no collision
					dec		h

                    ld      a, (iy+ACTOR.Y)                 ; Enemy Y
                    add     a, (hl)                         ; Actor shape offsetY
                    inc     hl
                    sub     c			              		; Point Y
                    jr      nc, ChkPointXYHitByEnemy2

                    neg

ChkPointXYHitByEnemy2: 
                    cp      (hl)                            ; Detection area radious Y (NY / 2)
                    ret     nc                              ; Different Y range
															; C means collision, NC no collision

                    inc     hl
                    ld      a, (iy+ACTOR.X)                 ; Enemy X
                    add     a, (hl)                         ; Add shape/size offset X
                    inc     hl
                    sub     b								; Point X
                    jr      nc, ChkPointXYHitByEnemy3

                    neg

ChkPointXYHitByEnemy3: 
                    cp      (hl)                            ; Shape radious X
                    ret										; C means collision, NC no collision




;ix - object actor
;iy - prota (or whatever actor)
;return
;	a - 0 right, 1 down, 2 left, 3 up
GetActorPositionFromProta:
;first are we going to take into account X or Y axis? |x-x'| |y-y'|  ->   > y, < x
					ld		a,(iy+ACTOR.X)
					and		#f8
					sub		(ix+ACTOR.X)
					ld		d,a
					jr		nc,1f
					neg
1:					
					ld		b,a		;save for later

					ld		a,(iy+ACTOR.Y)
					and		#f8
					sub		(ix+ACTOR.Y)
					ld		e,a
					jr		nc,1f
					neg
1:					
					cp		b				;a-b ? a>=b nc Y, a<b C X	
					jr		nc,.y
;.x
					bit		7,d
					jr		nz,1f
					ld		a,2
					ret
1:
					xor		a
					ret					

.y:
					bit		7,e
					jr		nz,1f
					ld		a,3
					ret
1:
					ld		a,1
					ret					





;Usually player calls this routine to use a close object/actor
; navigates through other actors looking for 'usable flag'
; if that flag is found , checks distance.
; if distance is so close, runs script on found actor

; ix - actor who will use whatever object/actor around
UseAnyActorAround:




				ret













;#    #                 #######                            
;#   #  # #      #      #       #    # ###### #    # #   # 
;#  #   # #      #      #       ##   # #      ##  ##  # #  
;###    # #      #      #####   # #  # #####  # ## #   #   
;#  #   # #      #      #       #  # # #      #    #   #   
;#   #  # #      #      #       #   ## #      #    #   #   
;#    # # ###### ###### ####### #    # ###### #    #   # 


;ix - enemy structure
;We need to do this in two main loops. 
; This is called in the logic bit, so current writing page is cleaned of this actor
; We leave a flag on ControlFlags (Bit 7) to set this actor is being killed
; And we write down current writing page on WrittingPageWhenStartedKillingActor
; the be sure it's going to be killed when 
; ControlFlags bit7 is on and WrittingPageWhenStartedKillingActor is != the the current writing one
KillEnemy:
		set		7,(ix+ACTOR.ControlFlags)		;marked as being killed
		ld		(ix+ACTOR.id), 0			;don't take into account at many loops
		
		;run Kill hook for this actor
        ld		l,[ix + ACTOR.kill_logic_ptr+0]
        ld		h,[ix + ACTOR.kill_logic_ptr+1]
		jp		(hl)




;second killing stage
;if id==0 and ControlFlags bit7 set 
;		check if WrittingPageWhenStartedKillingActor!=current_page_writting
;				 true => set ControlFlags bit7
KillEnemyByEngine:
		ld		a,(ix+ACTOR.id)
		or		a
		ret		nz
		bit		7,(ix+ACTOR.ControlFlags)
		ret		z
		ld		a,(current_page_writting)
		cp		(ix+ACTOR.WrittingPageWhenStartedKillingActor)
		ret		z		;not yet if they are equal
		res		7,(ix+ACTOR.ControlFlags)		;now it's totally dead!
		ret







;;;;;;;;;;;;;;;;;;;
; Killing logics
;;;;;;;;;;;;;;;;;;;
EmptyKill:
		ld		a,(current_page_writting)
		ld		(ix+ACTOR.WrittingPageWhenStartedKillingActor),a
		ret





ActorScriptedKill:
		;regular kill
		call	EnemyRegularKill
ActorScriptedKillNoExplosion:
		ld		a,[ix+ACTOR.ActorScriptedKillScriptNumber]
		ld		c,a
		push	ix
		call	hook_script_thread
		pop		ix		
		ret


EnemyRegularKill:

		;spawn explosion
		ld		c,REGULAREXPLOSION_ID
		ld		h,[ix+ACTOR.X]
		ld		l,[ix+ACTOR.Y]
		jp		AddEnemy







;;;;;;;;;;;;;;;;;;;;;;;
; Collision behaviours
;;;;;;;;;;;;;;;;;;;;;;;
; iy - actor enemy structure
; ix - player bullet
;ret 
;	NC - shot still alive, C - kill shot
ShotCollisionRegular:		
		ld		(iy+ACTOR.Life),0		; die enemy
		;sfx?		
		;ld		(ix+ACTOR.Life),0		; die player bullet
		scf								; kill player bullet (it doesn't carry on checking on more enemies)
		ret


ShotCollisionTarget:
		ld		hl,LogicMovingTargetStopping
		ld		(iy+ACTOR.update_logic_ptr+0),l
		ld		(iy+ACTOR.update_logic_ptr+1),h
		dec		(iy+ACTOR.Moving)			;stop
		ld		(iy+ACTOR.Counter), 4*5		;5 steps .. targethit0-3 and targetstay				
											;every 4 frames changes
		ld		(iy+ACTOR.ControlFlags),0			;not shootable from now
		ld		(iy+ACTOR.Status),MOVINGTARGET_STATUS_DYING
		ld		(iy+ACTOR.SpriteId),SCENE_TARGETHIT_0

		;call script											
		ld		a,[iy+ACTOR.ActorScriptedKillScriptNumber]
		ld		c,a
		push	ix
		call	hook_script_thread
		pop		ix

		;ld		(ix+ACTOR.Life),0		; die player bullet
		scf								; kill player bullet (it doesn't carry on checking on more enemies)
		ret



	include	"tables/actor_tables.asm"


