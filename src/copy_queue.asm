; #####  ####### ######  #     #          #####  #     # ####### #     # #######
;#     # #     # #     #  #   #          #     # #     # #       #     # #
;#       #     # #     #   # #           #     # #     # #       #     # #
;#       #     # ######     #            #     # #     # #####   #     # #####
;#       #     # #          #            #   # # #     # #       #     # #
;#     # #     # #          #            #    #  #     # #       #     # #
; #####  ####### #          #             #### #  #####  #######  #####  #######




init_copies_queues:
		ld		hl,copy_queue_1 					
		ld		[current_copy_queue_item_pointer_read],hl
		ld		[current_copy_queue_item_pointer_write],hl
		ld		[hl],#ff		;clean queue		
		ret







;This guy 
; - if a command is in progress , just add a new one to copy queue
; - if not command is in progress
;                  if queue empty, just starts a new copy
;                  else
;                  adds a this new command on copy queue AND consumes copy from queue
; HL - ptr copy str
PerformCopyCheckingOnQueue:
		;check if command in progress
		IN      A,(G9K_STATUS)				;check on bit0
		RRA
		jr		nc,.no_command_in_progress
;.command_in_progress
		jp		addNewCommandToQueue


.no_command_in_progress:
		;no command in progress but maybe we don't allow commands right now
		G9kReadReg	G9K_INT_ENABLE
		bit		2,a
		jp		z,addNewCommandToQueue		;add to queue if commands are not allowed now
;------------------------
		ld		a,(writing_on_queue)
		or		a
		ret		nz
;------------------------
		ld		de,[current_copy_queue_item_pointer_read]			;reading queue head
		ld		a,[de]
		inc		a
		jr		nz,.not_empty_queue			;TODO ... podemos optimizar y poner la cabecera de la cola justo al principio
;empty queue
		;starts a new vdp copy
		di
		call		G9kCopyXYToXY
		ei
		ret
.not_empty_queue:
		;call	addNewCommandToQueue
		jp		addNewCommandToQueue


consume_copy_from_queue:
;------------------------
		ld		a,(writing_on_queue)
		or		a
		ret		nz
;------------------------
.skip_writing_on_queue_check:
		ld		hl,[current_copy_queue_item_pointer_read]
		ld		a,[hl]
		inc		a		;#FF ?
		ret		z		;queue is already with #FF as first byte... so it's ready for later use.
		
		push	hl

[2]		inc		hl                      ;skip queue item header (2 bytes)
//------------------------------ critical section
		di
		call	G9kCopyXYToXY			;first copy!, ... next will be triggered at isr routine
		;;;;;;;;;;;TODO: posiblemente esto no sea necesario. HL sale apuntando al siguiente item
		pop		hl
		ld		de,QUEUE_ITEM_SIZE
		add		hl,de
		;;;;;;;;;;;TODO: 
		ei
		ld		[current_copy_queue_item_pointer_read],hl		;leave pointer ready for next reading
//------------------------------ critical section
		ret




; HL - copy command ptr str
addNewCommandToQueue:
		;di
		ld		a,1
		ld		(writing_on_queue),a

		ld		de,[current_copy_queue_item_pointer_write]		;dest on de
		ld		a,1				;list item header, mark as in use!
		ld		[de],a			;list item header, mark as in use!
[2]		inc		de				;skip queue item header (2 bytes)
		ld		bc,12 			;bytes for sure
		ldir		
		;DE has the right value!!! de initial + 12 + 1 
		;di
		ld		a,#ff
		ld		[de],a			;mark end of queue
		;ei
		ld		[current_copy_queue_item_pointer_write],de			;ready for next writing

		xor		a
		ld		(writing_on_queue),a
;si no hay commando en progreso 
		IN      A,(G9K_STATUS)				;check on bit0
		RRA
		;jr		nc,.no_command_in_progress
		ret		c
;si hay algo en la cola ... consume
		jp		consume_copy_from_queue.skip_writing_on_queue_check



;cuando esta escribiendo debe dejar una marca
;cuando va a leer si esa marca esta on ... espera hasta no marca