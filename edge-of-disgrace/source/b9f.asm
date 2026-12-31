; b9f.asm : part 1F of side 1b (big star, closing picture), changes for NTSC
; The star is 9 rows of 4 sprites, two sets take turns. The original's interrupt list counts with 312 lines. New list:
; one interrupt per row, line numbers for 263 lines, rows above the picture left out (their lines 0-12 would
; show at the bottom), the music comes first and the list is built one frame ahead.
	!cpu 6510
	!to "p1f.bin",plain
	*=$3600
	!binary "p1f.org"

yl=$24
yh=$25
main=$26			; main interrupt is in the list
low=$27				; rows at the bottom edge
lat=$28				; picture of the star (0/1) for the whole frame
switched=$29			; this frame's list is in use
cur=$3c2e
list=$3c2f
t11=$3c30
t12=$3c4e
th=$3c6c

	*=$366f				; X positions, constant
	!byte $60,0,$90,0,$c0,0,$f0,0,$60,0,$90,0,$c0,0,$f0,0,0
	!byte $0b,$0d			; first interrupt

	*=$3727
	ldx cur
	lda t11,x
	and #$80
	ora #$33
	sta $d011
	lda #$78
	sta $d018
	lda t12,x
	sta $d012
	lda th,x
	sta $fffe
	inc cur
	inc $d019
	lda $dc0d
	cli
	jmp mainrest
	!if * > $375e { !error "main ", * }
	!fill $375e-*,0

	*=$370c
	jmp seta
	jmp off
	*=$3700
	jmp seta
	jmp setb
	jmp seta
	jmp setb

	*=$375f
!macro in { pha
	txa
	pha
	lda $01
	pha
	lda #$35
	sta $01 }
seta	+in
	ldx cur
	lda ty-1,x			; (cur: next entry already)
	sta $d001
	sta $d003
	sta $d005
	sta $d007
	lda $d015
	ora #$0f
	sta $d015
	clc
	lda tp-1,x
	adc lat
	sta $5ff8
	adc #2
	sta $5ff9
	adc #2
	sta $5ffa
	adc #2
	sta $5ffb
	jmp $38aa
setb	+in
	ldx cur
	lda ty-1,x			; (cur: next entry already)
	sta $d009
	sta $d00b
	sta $d00d
	sta $d00f
	lda $d015
	ora #$f0
	sta $d015
	clc
	lda tp-1,x
	adc lat
	sta $5ffc
	adc #2
	sta $5ffd
	adc #2
	sta $5ffe
	adc #2
	sta $5fff
	jmp $38aa
off	+in				; end of the frame: sprites off, on with the other list
	lda #0
	sta $d015
	lda #$fd			; empty sprite ($7f40)
	ldx #7
-	sta $5ff8,x
	dex
	bpl -
	lda $1f
	sta lat
	ldx list
	stx cur
	stx switched
	inc switched
	jmp $38aa
mainrest lda $9f3d			; a frame without music: no motion, same list again
	pha
	lda #0
	sta switched
	jsr $9000			; first, so that nothing cuts the music in two
	pla
	beq +
-	lda switched			; the list for the next frame goes where this one's was
	beq -
	jsr $3c8e
	jsr build
+	jsr $3e95
	jmp $3756
	!if * > $38aa { !error "handlers ", * }
	!fill $38aa-*,0

	*=$3756				; (end of the main interrupt, as in the original)
	pla
	sta $01
	pla
	tay
	pla
	tax
	pla
	rti

	*=$3958				; first interrupt again
	lda #$0d
	sta $d012
	lda #$33
	sta $d011

	*=$3969				; closing picture: next interrupt in line 20. The original's line 0 is over when
	!byte 20			; the music call ends, and every other call was lost

	*=$3a23
build	lda list
	eor #$0f
	tay
	lda $3c8a
	beq star
	lda #$12			; star is gone: closing picture
	sta th,y
	lda #20				; same frame still, or one music call is lost
	sta t12,y
	lda #$3b
	sta t11,y
	sty list
	rts
star	sec
	lda $22
	sbc #$80
	sta yl
	lda $23
	sbc #0
	sta yh
	ldx #0
	stx main
	stx low
row	lda yh
	bmi next
	bne high
	lda yl				; line 12-255
	cmp #12
	bcc next
	sta ty,y
	cmp #243
	bcc +
	inc low
+	sec
	sbc #19				; interrupt after the set's last row, not before line 9
	bcc +
	cmp #9
	bcs ++
+	lda #9
++	jsr add
	jmp next
high	lda yl
	cmp #19				; from line 275 on: not visible
	bcs done
	inc low
	cmp #7
	bcs wrap
	sta ty,y			; line 256-262
	adc #237
	jsr add
	jmp next
wrap	sbc #7				; next frame's line 0-11
	pha
	jsr addmain
	pla
	sta ty,y
	cmp #7
	lda #254
	bcs +
	lda ty,y			; Y 0-6 would match at line 256-262, too: set it after that
	cmp #6
	lda #0				; (6: line 0 of the next frame)
	bcs +
	lda ty,y
	adc #1
	jsr add
	lda #$8b
	sta t11-1,y
	bne done
+	jsr add
	jmp done
next	clc
	lda yl
	adc #21
	sta yl
	bcc +
	inc yh
+	inx
	cpx #9
	bne row
done	lda main
	bne +
	jsr addmain
+	ldx #5
	lda low
	beq +
	ldx #13
+	txa
	sta t12,y
	lda #$0f
	sta th,y
	lda #$0b
	sta t11,y
	lda list
	eor #$0f
	sta list
	rts
add	sta t12,y			; row X at interrupt line A
	lda #$0b
	sta t11,y
	txa
	and #1
	beq +
	lda #3
+	sta th,y
	txa
	asl
	asl
	asl
	adc #$18
	sta tp,y
	iny
	rts
addmain	lda #249
	sta t12,y
	lda #$0b
	sta t11,y
	lda #$1b
	sta th,y
	inc main
	iny
	rts
ty	!fill 30,0
tp	!fill 30,0
	!if * > $3c2e { !error "list ", * }
	!fill $3c2e-*,0
