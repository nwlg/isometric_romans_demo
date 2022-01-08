


;banners by figlet
;figlet -w 160 -f banner text


PROTA_ID	                equ     1
ENEMY_1_ID                  equ     2
WEAPONLASER_ID              equ     3
REGULAREXPLOSION_ID			equ		4
NPC_1_ID					equ		5
ROMAN_QUEUER_ID				equ		6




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
		ld		h,0
		ld		l,a
[4]		add		hl,hl		;x16
		ld		de,ActorSetupInfoTable
		add		hl,de		;hl source
		
		ld		de,ACTOR.Moving				;offset
		push	iy							;((*))

		add		iy,de
		push	iy
		pop		de			;de ready

		ld		bc,15;14;12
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
;					dec		a							;0? skip itself TODO: remove this!!!
;					jr		z,.next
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
		ld		(ix+ACTOR.Life),0		; die player bullet
		scf								; kill player bullet (it doesn't carry on checking on more enemies)
		ret








init_enemy_by_id_table:
        dw      #ffff           	 	;empty  0
		dw		init_player_variables	;PROTA_ID
        dw      InitEnemy_1     	 	;ENEMY_1_ID
		dw      Init_WeaponLaser     	;WEAPONLASER_ID
		dw		Init_RegularExplosion	;REGULAREXPLOSION_ID
		dw		InitNpc_1				;NPC_1_ID
		dw		InitRomanQueuer			;ROMAN_QUEUER_ID



;Moving									byte	; 0 not moving
;Life									byte
;ControlFlags							byte	;b7:	killing this actor, b6 player shoot sensitive
;SpriteId								byte	;from 0 to N
;update_logic_ptr						word
;kill_logic_ptr							word
;shot_collision_ptr						word
;shape_info_ptr							word
;update_scenes_ptr						word
;usable_script_table_index				byte
;NOTINUSEYET							byte

ActorSetupInfoTable:
;PROTA_ID
	db	0, 10, 00001000b, SCENE_PLAYER_RIGHT_0	;player controlled
	dw	update_player_variables
	dw	EnemyRegularKill
	dw	#ffff							;main loop controls that
	dw	#ffff							;main loop controls that
	dw	update_player_scene
	db	#ff								;usable_script_table_index
	db	#ff								;not in use

;ENEMY_1_ID
	db	1, 10, 01100000b, SCENE_GUY_RIGHT_0;SCENE_ENEMY_0
	dw	LogicEnemy_1
	dw	EnemyRegularKill
	dw	ShotCollisionRegular
	dw	IMPACT_SHAPE_COMMON
	dw	Enemy1UpdateScene
	db	#ff								;usable_script_table_index
	db	#ff								;not in use


;WEAPONLASER_ID
	db	1, #FF, 00000000b, SCENE_WEAPONLASER_0
	dw	Logic_WeaponLaser
	dw	EmptyKill
	dw	#ffff				;N/A
	dw	#ffff				;N/A
	dw	NoAnim				;N/A
	db	#ff								;usable_script_table_index
	db	#ff								;not in use

;REGULAREXPLOSION_ID
	db	0, #FF, 00000000b, SCENE_REGULAREXPLOSION_0
	dw	Logic_RegularExplosion
	dw	EmptyKill
	dw	#ffff				;N/A	
	dw	#ffff				;N/A
	dw	NoAnim				;N/A
	db	#ff								;usable_script_table_index
	db	#ff								;not in use

;NPC_1_ID
	db	0, #FF, 00100100b, SCENE_NPC_RIGHT_0
	dw	LogicNpc_1
	dw	EnemyRegularKill
	dw	ShotCollisionRegular
	dw	IMPACT_SHAPE_COMMON
	dw	Npc1UpdateScene
	db	SCRIPT_INDEX_2_NPC_TALKS		;usable_script_table_index
	db	#ff								;not in use


;ROMAN_QUEUER_ID
	db	1, #FF, 00100100b, SCENE_GUY_UP_0
	dw	LogicRomanQueuer
	dw	EmptyKill
	dw	ShotCollisionRegular
	dw	IMPACT_SHAPE_COMMON
	dw	RomanQueuerUpdateScene
	db	SCRIPT_INDEX_2_NPC_TALKS		;usable_script_table_index
	db	#ff								;not in use









NoAnim:
	ret

/*

logic_enemy_by_id_table:
        dw      #ffff           			;empty  0
        dw      LogicEnemy_1    			;ENEMY_1_ID
		dw      Logic_WeaponLaser   		;WEAPONLASER_ID
		dw		Logic_RegularExplosion		;REGULAREXPLOSION_ID



kill_enemy_by_id_table:
        dw      #ffff           			;empty  0
        dw      EnemyRegularKill			;ENEMY_1_ID
		dw      EnemyRegularKill		   			;WEAPONLASER_ID
		dw		EmptyKill					;REGULAREXPLOSION_ID


life_enemy_by_id_table:
		db		#ff
		db		10							;ENEMY_1_ID
		db		#ff							;WEAPONLASER_ID
		db		#ff							;REGULAREXPLOSION_ID


*/






IMPACT_SHAPE_COMMON			equ				ImpactAreasInfo+0
IMPACT_SHAPE_LARGE			equ				ImpactAreasInfo+4
IMPACT_SHAPE_NPC_USE		equ				ImpactAreasInfo+8
;----------------------------------------------------------------------------
; Shapes/sizes of actors used to check "touch" events
;
; Offset Y, radius Y, offset X, radius X
;----------------------------------------------------------------------------
ImpactAreasInfo:    
					db 	0,  9,  0,  9			;Común 											;IMPACT_SHAPE_COMMON
					db  8,  7,  16,15			;Large											;IMPACT_SHAPE_LARGE
					db	0,  6, 0, 6				;Npc use										;IMPACT_SHAPE_NPC_USE
					;db  24,16,  24,16			;Boss Cangrejo 									;
					;db	4,  6,  4,  6			;Boss Kraken ojo								;








scenes_table:
SCENE_PLAYER_UP_0			equ			0
SCENE_PLAYER_UP_1			equ			1
SCENE_PLAYER_UP_2			equ			2
SCENE_PLAYER_UP_3			equ			3
SCENE_PLAYER_RIGHT_0		equ			4
SCENE_PLAYER_RIGHT_1		equ			5
SCENE_PLAYER_RIGHT_2		equ			6
SCENE_PLAYER_RIGHT_3		equ			7
SCENE_PLAYER_DOWN_0			equ			8
SCENE_PLAYER_DOWN_1			equ			9
SCENE_PLAYER_DOWN_2			equ			10
SCENE_PLAYER_DOWN_3			equ			11
SCENE_PLAYER_LEFT_0			equ			12
SCENE_PLAYER_LEFT_1			equ			13
SCENE_PLAYER_LEFT_2			equ			14
SCENE_PLAYER_LEFT_3			equ			15
		dw	player_scene_up_0
		dw	player_scene_up_1
		dw	player_scene_up_2	
		dw	player_scene_up_1
		dw	player_scene_right_0
		dw	player_scene_right_1
		dw	player_scene_right_2
		dw	player_scene_right_1
		dw	player_scene_down_0
		dw	player_scene_down_1
		dw	player_scene_down_2
		dw	player_scene_down_1
		dw	player_scene_left_0
		dw	player_scene_left_1
		dw	player_scene_left_2
		dw	player_scene_left_1				


SCENE_ENEMY_0				equ			16
SCENE_ENEMY_1				equ			17
SCENE_ENEMY_2				equ			18
SCENE_ENEMY_3				equ			19
		dw	enemy_scene_0
		dw	enemy_scene_1
		dw	enemy_scene_2
		dw	enemy_scene_3


SCENE_WEAPONLASER_0			equ			20		;up down  3 , 1
SCENE_WEAPONLASER_1			equ			21		;left right 2, 0
		dw	weaponlaser_0
		dw	weaponlaser_1


SCENE_REGULAREXPLOSION_0	equ			22
SCENE_REGULAREXPLOSION_1	equ			23
SCENE_REGULAREXPLOSION_2	equ			24
		dw	regularExplosion_0
		dw	regularExplosion_1
		dw	regularExplosion_2


SCENE_GUY_UP_0			equ			25
SCENE_GUY_UP_1			equ			26
SCENE_GUY_UP_2			equ			27
SCENE_GUY_UP_3			equ			28
SCENE_GUY_RIGHT_0		equ			29
SCENE_GUY_RIGHT_1		equ			30
SCENE_GUY_RIGHT_2		equ			31
SCENE_GUY_RIGHT_3		equ			32
SCENE_GUY_DOWN_0			equ			33
SCENE_GUY_DOWN_1			equ			34
SCENE_GUY_DOWN_2			equ			35
SCENE_GUY_DOWN_3			equ			36
SCENE_GUY_LEFT_0			equ			37
SCENE_GUY_LEFT_1			equ			38
SCENE_GUY_LEFT_2			equ			39
SCENE_GUY_LEFT_3			equ			40
		dw	guy_scene_up_0
		dw	guy_scene_up_1
		dw	guy_scene_up_2	
		dw	guy_scene_up_1
		dw	guy_scene_right_0
		dw	guy_scene_right_1
		dw	guy_scene_right_2
		dw	guy_scene_right_1
		dw	guy_scene_down_0
		dw	guy_scene_down_1
		dw	guy_scene_down_2
		dw	guy_scene_down_1
		dw	guy_scene_left_0
		dw	guy_scene_left_1
		dw	guy_scene_left_2
		dw	guy_scene_left_1


		dw	#ffff						;empty!!!!

SCENE_NPC_RIGHT_0			equ			42
SCENE_NPC_RIGHT_1			equ			43
		dw	npc_scene_right_0
		dw	npc_scene_right_1



enemy_scene_0:
	dw	ISO_SPRITES_X_BASE + 16*2, ISO_SPRITES_Y_BASE + 65
	dw	 16,	20,		-8, -16 
enemy_scene_1:
	dw	ISO_SPRITES_X_BASE + 16*3, ISO_SPRITES_Y_BASE + 65
	dw	 16,	24,		-8, -21 
enemy_scene_2:
	dw	ISO_SPRITES_X_BASE + 16*4, ISO_SPRITES_Y_BASE + 65
	dw	 16,	29,		-8, -26 
enemy_scene_3:
	dw	ISO_SPRITES_X_BASE + 16*5, ISO_SPRITES_Y_BASE + 65
	dw	 16,	24,		-8, -21 


weaponlaser_0:
	dw	ISO_SPRITES_X_BASE + 16*6, ISO_SPRITES_Y_BASE + 65
	dw	 16,	18,		-8, -14 
weaponlaser_1:
	dw	ISO_SPRITES_X_BASE + 16*7, ISO_SPRITES_Y_BASE + 65
	dw	 16,	18,		-8, -14 	


regularExplosion_0:
	dw	ISO_SPRITES_X_BASE + 16*8, ISO_SPRITES_Y_BASE + 65
	dw	 16,	18,		-8, -14 	
regularExplosion_1:
	dw	ISO_SPRITES_X_BASE + 16*9, ISO_SPRITES_Y_BASE + 65
	dw	 16,	13,		-8, -10 	
regularExplosion_2:
	dw	ISO_SPRITES_X_BASE + 16*10, ISO_SPRITES_Y_BASE + 65
	dw	 16,	8,		-8, -6 	





player_scene_up_0:
;		x		y		
;		w		h		isoOffsetX, isoOffsetY (desde el centro de la baldosa)
	dw	ISO_SPRITES_X_BASE + 54, ISO_SPRITES_Y_BASE + 34
	dw	17, 	30,		-10,	-30

player_scene_up_1:
	dw	ISO_SPRITES_X_BASE + 72, ISO_SPRITES_Y_BASE + 33
	dw	14, 	32,		 -8,	-31

player_scene_up_2:
	dw	ISO_SPRITES_X_BASE + 87, ISO_SPRITES_Y_BASE + 34
	dw	18, 	31,		 -10,	-30



player_scene_down_0:
	dw	ISO_SPRITES_X_BASE + 0, ISO_SPRITES_Y_BASE + 1
	dw	16, 	31,		-10,	-31

player_scene_down_1:
	dw	ISO_SPRITES_X_BASE + 17, ISO_SPRITES_Y_BASE + 0
	dw	14, 	32,		 -8,	-31

player_scene_down_2:
	dw	ISO_SPRITES_X_BASE + 32, ISO_SPRITES_Y_BASE + 1
	dw	21, 	31,		 -11,	-30



player_scene_left_0:
	dw	ISO_SPRITES_X_BASE + 54, ISO_SPRITES_Y_BASE + 1
	dw	17, 	30,		  -9,	-30

player_scene_left_1:
	dw	ISO_SPRITES_X_BASE + 72, ISO_SPRITES_Y_BASE + 0
	dw	14, 	32,		 -8,	-31

player_scene_left_2:
	dw	ISO_SPRITES_X_BASE + 87, ISO_SPRITES_Y_BASE + 1
	dw	18, 	31,		 -10,	-30



player_scene_right_0:
	dw	ISO_SPRITES_X_BASE + 0, ISO_SPRITES_Y_BASE + 34
	dw	16, 	31,		  -9,	-30

player_scene_right_1:
	dw	ISO_SPRITES_X_BASE + 17, ISO_SPRITES_Y_BASE + 33
	dw	14, 	32,		 -8,	-31

player_scene_right_2:
	dw	ISO_SPRITES_X_BASE + 32, ISO_SPRITES_Y_BASE + 34
	dw	18, 	31,		 -12,	-30









guy_scene_up_0:
;		x		y		
;		w		h		isoOffsetX, isoOffsetY (desde el centro de la baldosa)
	dw	ISO_SPRITES_X_BASE + 54 +106, ISO_SPRITES_Y_BASE + 34
	dw	17, 	30,		-10,	-30

guy_scene_up_1:
	dw	ISO_SPRITES_X_BASE + 72 +106, ISO_SPRITES_Y_BASE + 33
	dw	14, 	32,		 -8,	-31

guy_scene_up_2:
	dw	ISO_SPRITES_X_BASE + 87 +106, ISO_SPRITES_Y_BASE + 34
	dw	18, 	31,		 -10,	-30



guy_scene_down_0:
	dw	ISO_SPRITES_X_BASE + 0 +106, ISO_SPRITES_Y_BASE + 1
	dw	16, 	31,		-10,	-31

guy_scene_down_1:
	dw	ISO_SPRITES_X_BASE + 17 +106, ISO_SPRITES_Y_BASE + 0
	dw	14, 	32,		 -8,	-31

guy_scene_down_2:
	dw	ISO_SPRITES_X_BASE + 32 +106, ISO_SPRITES_Y_BASE + 1
	dw	21, 	31,		 -11,	-30



guy_scene_left_0:
	dw	ISO_SPRITES_X_BASE + 54 +106, ISO_SPRITES_Y_BASE + 1
	dw	17, 	30,		  -9,	-30

guy_scene_left_1:
	dw	ISO_SPRITES_X_BASE + 72 +106, ISO_SPRITES_Y_BASE + 0
	dw	14, 	32,		 -8,	-31

guy_scene_left_2:
	dw	ISO_SPRITES_X_BASE + 87 +106, ISO_SPRITES_Y_BASE + 1
	dw	18, 	31,		 -10,	-30



guy_scene_right_0:
	dw	ISO_SPRITES_X_BASE + 0 +106, ISO_SPRITES_Y_BASE + 34
	dw	16, 	31,		  -9,	-30

guy_scene_right_1:
	dw	ISO_SPRITES_X_BASE + 17 +106, ISO_SPRITES_Y_BASE + 33
	dw	14, 	32,		 -8,	-31

guy_scene_right_2:
	dw	ISO_SPRITES_X_BASE + 32 +106, ISO_SPRITES_Y_BASE + 34
	dw	18, 	31,		 -12,	-30




npc_scene_right_0:
	dw	ISO_SPRITES_X_BASE + 212, ISO_SPRITES_Y_BASE + 0
	dw	14, 	32,		 -8,	-31

npc_scene_right_1:
	dw	ISO_SPRITES_X_BASE + 227, ISO_SPRITES_Y_BASE + 0
	dw	16, 	32,		 -8,	-31	