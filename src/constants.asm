ROMSLOT                     equ     #FFFE
RAMSLOT                     equ     #FFFD
THISSLT                     equ     #FFFC
TMP                         equ     #FFFB


STACK_POINTER               equ     #FFE0
MEM_START:                  equ     #C000
MEM_END:                    equ     #FC00


PSG_A	equ	0a0h	;reg address
PSG_W	equ	0a1h	;reg data WR
PSG_R	equ	0a2h	;reg data


ENASLT:   		equ 024h
RSLREG: 		equ 0138h
CLIKSW:			equ 0xF3DB
RDSLT:			equ	#000C
EXPTBL:         equ #FCC1
RG1SAV			equ	#F3E0
RG9SAV			equ	#FFE8
SNSMAT		    equ #0141





;g9k_base: 		equ 0x60
HINT:   		EQU #FD9F


MAX_ACTORS      equ   10

MAP2D_TILES_WIDTH		equ		16
MAP2D_TILES_HEIGHT		equ		16


MAPISO_TILES_WIDTH		equ		MAP2D_TILES_WIDTH*2			
MAPISO_TILES_HEIGHT		equ		MAP2D_TILES_HEIGHT*2		


ISO_TILES_Y_BASE						equ		256;512
ISO_SPRITES_Y_BASE_0						equ		ISO_TILES_Y_BASE
ISO_SPRITES_X_BASE_0						equ		256
ISO_SPRITES_Y_BASE_1						equ		ISO_TILES_Y_BASE
ISO_SPRITES_X_BASE_1						equ		512

;ISO_BACKGROUND_SAVE_SCRATCH_AREA		equ		640

CHARACTER_2D_WIDTH_HEIGHT				equ		10;16
CHARACTER_SPEED							EQU		3


ISO_TILE_WIDTH				equ		16
ISO_TILE_HEIGHT				equ		8


VBLANKS_PER_LOOP                equ     3
SCENE_CHANGE_MAX_DELAY		    equ		8

QUEUE_ITEM_SIZE		equ		12+2
QUEUE_MAX_NUM_ITEMS equ     50

SHOOTING_CADENCE    equ     10

STATUS_LOGIC_PANEL  EQU     6

;;;;;;;; TEXT

TEXT_X_INIT         equ 7   ;6px column
TOKEN_BUFFER_SIZE   equ 35
TEXT_LINE_X_LIMIT   equ TOKEN_BUFFER_SIZE+TEXT_X_INIT  ;max number of chars per line on panel
TEXT_Y_LIMIT        equ 5
BUFFER_SIZE         equ 5*TOKEN_BUFFER_SIZE

FONT_START_X        equ 1792

AVATAR_X_VRAM       equ 1536+4+2

;;;;;;;;; TRIGGERS
MAX_TRIGGERS_PER_ROOM   EQU 4
TRIGGER_RECORD_SIZE     EQU 8


;;;;;;;;;; MULTI THREAD SCRIPT ENGINE
THREAD_TOTAL_SIZE 		equ		128;64;96;128	;bytes
THREAD_LOCAL_MEM_SIZE	equ		10
MAX_NUMBER_THREADS		equ		4
;MAX_NUMBER_SCRIPTS		equ		4



;;;;;;;;;; DIRECTIONS
ENEMY_DIRECTION_RIGHT   equ     0
ENEMY_DIRECTION_DOWN    equ     1
ENEMY_DIRECTION_LEFT    equ     2
ENEMY_DIRECTION_UP      equ     3


;;;;;;;;;;; ROOM STRUCTURE CONSTANTS
ROOM_ACTOR_STRUCT_SIZE  equ     4

;;;;;;;;;;;;;;;;;;; G9K CONSTANTS BEGIN

; Port defines
G9K_VRAM		EQU	60h	; R/W
G9K_PALETTE		EQU	61h	; R/W
G9K_CMD_DATA		EQU	62h	; R/W
G9K_REG_DATA		EQU	63h	; R/W
G9K_REG_SELECT		EQU	64h	; W
G9K_STATUS		EQU	65h	; R
G9K_INT_FLAG		EQU	66h	; R/W
G9K_SYS_CTRL		EQU	67h	; W
G9K_OUTPUT_CTRL         EQU     6Fh     ; R/W

; Bit defines G9K_SYS_CTRL
G9K_SYS_CTRL_SRS	EQU	2	; Power on reset state
G9K_SYS_CTRL_MCKIN	EQU	1	; Select MCKIN terminal
G9K_SYS_CTRL_XTAL	EQU	0	; Select XTAL

; Register defines
G9K_WRITE_ADDR		EQU	0	; W
G9K_READ_ADDR		EQU	3	; W
G9K_SCREEN_MODE0	EQU	6	; R/W
G9K_SCREEN_MODE1	EQU	7	; R/W
G9K_CTRL		EQU	8	; R/W
G9K_INT_ENABLE          EQU     9       ; R/W
G9K_INT_V_LINE_LO	EQU	10	; R/W	
G9K_INT_V_LINE_HI	EQU	11	; R/W
G9K_INT_H_LINE		EQU	12	; R/W	
G9K_PALETTE_CTRL	EQU	13	; W
G9K_PALETTE_PTR		EQU	14	; W
G9K_BACK_DROP_COLOR 	EQU     15      ; R/W
G9K_DISPLAY_ADJUST	EQU	16	; R/W
G9K_SCROLL_LOW_Y	EQU     17      ; R/W
G9K_SCROLL_HIGH_Y	EQU     18      ; R/W
G9K_SCROLL_LOW_X	EQU     19      ; R/W
G9K_SCROLL_HIGH_X	EQU     20      ; R/W
G9K_SCROLL_LOW_Y_B	EQU     21      ; R/W
G9K_SCROLL_HIGH_Y_B	EQU     22      ; R/W
G9K_SCROLL_LOW_X_B	EQU     23      ; R/W
G9K_SCROLL_HIGH_X_B	EQU     24      ; R/W
G9K_PAT_GEN_TABLE   	EQU     25      ; R/W
G9K_LCD_CTRL        	EQU     26      ; R/W
G9K_PRIORITY_CTRL  	EQU     27      ; R/W
G9K_SPR_PAL_CTRL	EQU	28	; W
G9K_SC_X		EQU	32	; W
G9K_SC_Y		EQU	34	; W
G9K_DS_X		EQU	36	; W
G9K_DS_Y		EQU	38	; W
G9K_NX			EQU	40	; W
G9K_NY			EQU	42	; W
G9K_ARG			EQU	44	; W
G9K_LOP			EQU	45	; W
G9K_WRITE_MASK		EQU	46	; W
G9K_FC			EQU	48	; W
G9K_BC			EQU	50	; W
G9K_OPCODE		EQU	52	; W

; Register Select options
G9K_DIS_INC_READ	EQU	64
G9K_DIS_INC_WRITE	EQU	128

; Bit defines G9K_SCREEN_MODE0 (register 6)
G9K_SCR0_STANDBY	EQU	192	; Stand by mode
G9K_SCR0_BITMAP		EQU	128	; Select Bit map mode
G9K_SCR0_P2		EQU	64	; Select P1 mode
G9K_SCR0_P1		EQU	0	; Select P1 mode
G9K_SCR0_DTCLK		EQU	32	; Master Dot clock not divided
G9K_SCR0_DTCLK2		EQU	16	; Master Dot clock divided by 2
G9K_SCR0_DTCLK4		EQU	0	; Master Dot clock divided by 4
G9K_SCR0_XIM2048	EQU	12	; Image size = 2048
G9K_SCR0_XIM1024	EQU	8	; Image size = 1024
G9K_SCR0_XIM512		EQU	4	; Image size = 512
G9K_SCR0_XIM256		EQU	0	; Image size = 256
G9K_SCR0_16BIT		EQU	3	; 16 bits/dot
G9K_SCR0_8BIT		EQU	2	; 8 bits/dot
G9K_SCR0_4BIT		EQU	1	; 4 bits/dot
G9K_SCR0_2BIT		EQU	0	; 2 bits/dot

; Bit defines G9K_SCREEN_MODE1 (register 7)
G9K_SCR1_C25M		EQU	64	; Select 640*480 mode
G9K_SCR1_SM1		EQU	32	; Selection of 263 lines during non interlace , else 262
G9K_SCR1_SM		EQU	16	; Selection of horizontal frequency 1H=fsc/227.5
G9K_SCR1_PAL		EQU	8	; Select PAL, else NTSC
G9K_SCR1_EO		EQU	4	; Select of vertical resoltion of twice the non-interlace resolution
G9K_SCR1_IL		EQU	2	; Select Interlace
G9K_SCR1_HSCN		EQU	1	; Select High scan mode

; Bit defines G9K_CTRL    (Register 8)
G9K_CTRL_DISP		EQU	128	; Display VRAM
G9K_CTRL_DIS_SPD	EQU	64	; Disable display sprite (cursor)
G9K_CTRL_YSE		EQU	32	; /YS Enable
G9K_CTRL_VWTE		EQU	16	; VRAM Serial data bus control during digitization
G9K_CTRL_VWM		EQU	8	; VRAM write control during digitization
G9K_CTRL_DMAE		EQU	4	; Enable DMAQ output
G9K_CTRL_VRAM512	EQU	2	; VRAM=512KB
G9K_CTRL_VRAM256	EQU	1	; VRAM=256KB
G9K_CTRL_VRAM128	EQU	0	; VRAM=128KB

; Bit defines G9K_INT_ENABLE (register 9)
G9K_INT_IECE	        EQU     4       ; Command end interrupt enable control
G9K_INT_IEH	        EQU     2       ; Display position interrupt enable
G9K_INT_IEV	        EQU     1       ; Int. enable during vertical retrace line interval

; Bit Defines G9K_PALETTE_CTRL  (Register 13)
G9K_PAL_CTRL_YUV	EQU	192	; YUV mode
G9K_PAL_CTRL_YJK	EQU	128	; YJK mode
G9K_PAL_CTRL_256	EQU	64	; 256 color mode
G9K_PAL_CTRL_PAL	EQU	0	; Pallete mode
G9K_PAL_CTRL_YAE	EQU	32	; Enable YUV/YJK RGB mixing mode

; Bit defines G9K_LOP           (Register 45)
G9K_LOP_TP		EQU	16
G9K_LOP_WCSC		EQU	12
G9K_LOP_WCNOTSC		EQU	3
G9K_LOP_WCANDSC		EQU	8
G9K_LOP_WCORSC		EQU	14
G9K_LOP_WCEORSC		EQU	6

; Bit defines G9K_ARG
G9K_ARG_MAJ		EQU	1
G9K_ARG_NEG		EQU	2
G9K_ARG_DIX		EQU	4
G9K_ARG_DIY		EQU	8

; Blitter Commands G9K_OPCODE    (Register 52)
G9K_OPCODE_STOP		EQU	00h	; Command being excuted is stopped 
G9K_OPCODE_LMMC		EQU	10h     ; Data is transferred from CPU to VRAM rectangle area
G9K_OPCODE_LMMV		EQU	20h     ; VRAM rectangle area is painted out
G9K_OPCODE_LMCM		EQU	30h     ; VRAM rectangle area is transferred to CPU
G9K_OPCODE_LMMM		EQU	40h     ; Rectangle area os transferred from VRAM to VRAM
G9K_OPCODE_CMMC		EQU	050h    ; CPU character data is color-developed and transferred to VRAM rectangle area
G9K_OPCODE_CMMK		EQU	060h    ; Kanji ROM data is is color-developed and transferred to VRAM rectangle area
G9K_OPCODE_CMMM		EQU	070h    ; VRAM character data is color-developed and transferred to VRAM rectangle area 
G9K_OPCODE_BMXL		EQU	080h    ; Data on VRAM linear address is transferred to VRAM rectangle area
G9K_OPCODE_BMLX		EQU	090h    ; VRAM rectangle area is transferred to VRAM linear address 
G9K_OPCODE_BMLL		EQU	0A0h    ; Data on VRAM linear address is transferred to VRAM linear address 
G9K_OPCODE_LINE		EQU	0B0h    ; Straight line is drawer on X-Y co-ordinates
G9K_OPCODE_SRCH		EQU	0C0h    ; Border color co-ordinates on X-Y are detected
G9K_OPCODE_POINT	EQU	0D0h    ; Color code on specified point on X-Y is read out
G9K_OPCODE_PSET		EQU	0E0h    ; Drawing is executed at drawing point on X-Y co-ordinates
G9K_OPCODE_ADVN		EQU	0F0h    ; Drawing point on X-Y co-ordinates is shifted

; Bit defines G9K_STATUS
G9K_STATUS_TR           EQU     128
G9K_STATUS_VR           EQU     64
G9K_STATUS_HR           EQU     32
G9K_STATUS_BD           EQU     16
G9K_STATUS_MSC          EQU     4
G9K_STATUS_EO           EQU     2
G9K_STATUS_CE           EQU     1

; Mode select defines for SetScreenMode
G9K_MODE_P1		EQU	0	; Pattern mode 0 256 212
G9K_MODE_P2		EQU	1	; Pattern mode 1 512 212
G9K_MODE_B1		EQU	2	; Bitmap mode 1 256 212
G9K_MODE_B2		EQU	3	; Bitmap mode 2 384 240
G9K_MODE_B3		EQU	4	; Bitmap mode 3 512 212
G9K_MODE_B4		EQU	5	; Bitmap mode 4 768 240
G9K_MODE_B5		EQU	6	; Bitmap mode 5 640 400 (VGA)
G9K_MODE_B6		EQU	7	; Bitmap mode 6 640 480 (VGA)
G9K_MODE_B7		EQU	8	; Bitmap mode 7 1024 212 (Undocumented v9990 mode)

; Fixed VRAM addresses
G9K_SCRA_PAT_NAME_TABLE EQU     07C000h
G9K_SCRB_PAT_NAME_TABLE EQU     07E000h
G9K_P1_SPR_ATTRIB_TABLE EQU     03FE00h
G9K_P2_SPR_ATTRIB_TABLE EQU     07BE00h

G9K_CURSOR0_ATTRIB      EQU     07FE00h
G9K_CURSOR1_ATTRIB      EQU     07FE08h

G9K_CURSOR0_PAT_DATA    EQU     07FF00h
G9K_CURSOR1_PAT_DATA    EQU     07FF80h

G9K_RED                 EQU     32
G9K_GREEN               EQU     1024
G9K_BLUE                EQU     1


G9K_WRITE_MASK_LAYER_A	EQU	000FFh
G9K_WRITE_MASK_LAYER_B	EQU	0FF00h



;;;;;;;;;;;;;;;;;;; G9K CONSTANTS END






