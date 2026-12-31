; Robot Brothers, NTSC fix (unofficial). Code that lives in the holes at $3F90-$3FFF and $0FC0-$0FFF while the demo runs.
; An "extra" frame is one in which music, movement and scroller stand still. One frame in six is extra, so the show
; keeps its PAL speed. While a face is still being drawn at the moment of the picture change, extra frames come early.
credit = $3f8f			; +1 every frame, -6 for every extra frame
	* = $3f90
; start of the interrupt at line 241 (was ASL $D019)
tick	asl $d019
	lda #64			; sample timer: one interval of a single line per frame. NTSC has an odd number of
	sta $dd04		; lines, and this keeps the samples on the lines without a badline: 132 a frame
	ldx #0
	stx extra
	lda #241
-	cmp $d012
	beq -
delay	!fill 9, $ea		; the timer runs out at about cycle 18 of line 242: write clearly after that
	lda #129
	sta $dd04		; two NTSC lines again
	inc credit
	lda $37
	lsr
	bcs odd
	lda $3c			; even step: the picture changes now
	bne hold		; the face isn't finished: wait a frame
	rts
odd	lda credit		; regular extra frames only here, where text and head don't move
	cmp #6			; signed: early extra frames make it negative
	bmi go
	ldx $42
	beq hold
	cmp #12
	bpl hold		; speech: keep some for unfinished faces
go	rts
hold	lda credit
	sec
	sbc #6
	sta credit
	dec extra
	pla
	pla
; sprites first, then speech, then music: the sprites have to be ready when the picture starts
sprites	jsr $7080		; the demo changes this target at the forehead scene
spcall = sprites+1
	lda $42
	beq +
	jmp $092a
+
; after the speech data (was LDA $41, BEQ)
after	bit extra
	bpl +
	jmp $09b1		; extra frame: done
+	lda $41
	beq +
	jmp $0955
+	jmp $095c
	!if * > $4000 { !error "part 1 too long" }	; $4000 is graphics: the empty character of a face
	* = $0fc0
; end of the second interrupt: the scroller moves on even steps, but not twice in an extra frame
scroll	lda $37
	ora extra
	lsr
	bcs +
	jmp $71d9
+	jmp $71e2
extra	!byte 0
partend
	!if * > $1000 { !error "part 2 too long" }
