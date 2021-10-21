		MACRO SetASCII16Bank2 megaromPage
; Write gfx9000 register
; modifies: A
		LD	A,megaromPage
		ld	(#77FF), A
		ENDM




;;;;;;;;;;;;;;;;;;;; G9K MACROS BEGIN

		MACRO G9kReadReg register
; Read Gfx9000 register
; Result in A
		LD	A,register
		OUT	(G9K_REG_SELECT),A
		IN	A,(G9K_REG_DATA)
		ENDM


		MACRO	G9kCmdWait
; Wait for command execution completion
; Modifies A
		IN	A,(G9K_STATUS)
		RRA
		JR	C,$-3
		ENDM

		MACRO G9kWriteReg register,data
; Write gfx9000 register
; modifies: A
		LD	A,register
		OUT	(G9K_REG_SELECT),A
		LD	A,data
		OUT	(G9K_REG_DATA),A
		ENDM




        MACRO G9kWaitVsync
; Wait for Vsync
                IN      A,(G9K_STATUS)
                AND     A,G9K_STATUS_VR
		JR	NZ,$-4

                IN      A,(G9K_STATUS)
                AND     A,G9K_STATUS_VR
		JR	Z,$-4
                ENDM
		

		MACRO G9kWaitComReady	
; Wait for Command data ready	
		IN      A,(G9K_STATUS)
		RLA
		JR	NC,$-3
		ENDM


;add A to HL	
		MACRO 	ADD_HL_A
		add	a,l
		ld	l,a
		jr	nc,1f
		inc	h
1		
		ENDM	



macro	GET_BIT_FROM_BITSTREAM
	add	a,a		; shift out new bit
	jp	nz,.done	; if remaining value isn't zere, we're done
	
	ld	a,[hl]		; get 8 bits from bitstream
	inc	hl		; increase source data address
	
	rla                     ; [bit 0 will be set!!!!]
.done:
endmacro


;;;;;;;;;;;;;;;;;;;; G9K MACROS END
