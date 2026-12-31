; Edge of Disgrace, disk 0: the opening (star, portraits, "proudly present") for NTSC (263 lines of 65 cycles)
; Patches on the unpacked program, $0801-$FEFF. The demo is by Booze Design; unofficial fix, NTSC only.
!cpu 6510
!initmem 0
off1	= 13			; first line after the visible picture (its bottom goes on to line 12): star sprites off
setup	= 18			; sprites for the next frame; the first useful row starts at line 22
topmin	= 14
early	= 6			; the same two, when the star is at the top: no row reaches the lower border then
setup2	= 10
gone	= 16			; sprite Y that never shows: line 16 is over when the sprites are set up, and they're off when it comes
list	= $f2e8			; start of the interrupt list in use: 0 or 15
t011	= $f2e9
t012	= $f307
tvec	= $f325
part	= $f343			; 0 = star, else a picture

; loader, copied to $0200: bit timing for the faster clock, as on side 1a
*=$0bc8: !byte $24,$00
*=$0bd3: !byte $08
*=$0bde: !byte $28
*=$0bec: !byte $9d,$f0,$03
*=$0bfc: !byte $90,$ca

; music: wrapper that leaves out one call in six
*=$e000: jmp music
*=$e8e4
cnt	!byte 5
music	dec cnt
	bpl +
	lda #5
	sta cnt
	rts
+	inc $fe
	bne +
	inc $ff
+	jmp $e006
!if * > $e900 { !error "music" }

; wait for the lower border: the interrupt at 250 now hides lines 256-262
*=$e968: jsr low
	nop
	nop
*=$ebd9: 
-	lda $d012		; one step per frame: line 48 is never hidden
	cmp #48
	bne -
	beq $ebe3
*=$ec72: !byte $0b,off1		; first interrupt

*=$ed28: !byte $33		; line 250: next line is below 256
*=$ed4a: jsr build		; the list must be ready before line 6, so it's made first
	jsr step
	jsr $eb24
	jsr draw
; next row of a group: 42 lines further, and through the end of the frame
*=$ee44
next	clc
	adc #42
	bcc +
	cmp #7
	bcc +
	sbc #7
+	rts
!if * > $ee57 { !error "next" }
*=$ee61: lda $d001
	jsr next
*=$eeae: lda $d009
	jsr next

; line 250 of the pictures: the next interrupt is set before the music, not after it
*=$ef7a
	lda part
	bne pic
	sta $1f			; 0
	lda #$ff
	sta $22
	lda #1
	sta $23
	jsr build
	lda #$0f
	ldx #off1
	bne +
pic	lda #$12
	ldx #38
+	sta $fffe
	stx $d012
	inc $d019
	lda $dc0d
	cli
	jsr $eb24
	lda cnt
	cmp #5
	beq $efba		; no music in this frame: no step either
	!fill $efb4-*,$ea
!if * != $efb4 { !error "pic" }

*=t011
	!fill 30,$3b		; the same for every line

*=$f0dc
build	lda list
	eor #15
	sta new+1
	tay
	ldx #0
	lda part
	beq star
	ldx #$33
	lda #$12
	sta tvec,y
	lda #38
	jmp last
star	stx late+1
	lda #off1
	sta offl+1
	lda #setup
	sta setl+1
	sec
	lda $22
	sbc #$80
	sta $24
	lda $23
	sbc #0
	sta $25
-	lda $25			; skip rows that end above the picture
	bmi +
	bne found
	lda $24
	cmp #topmin
	bcs found
+	lda $24
	clc
	adc #21
	sta $24
	bcc +
	inc $25
+	inx
	cpx #7
	bne -			; all rows above the picture
	lda #early
	sta offl+1
	jmp none
found	lda $25
	beq +
	lda $24
	cmp #7
	bcc ++
	jmp none
+	lda $24
	cmp #40
	bcs ++
	lda #early
	sta offl+1
	lda $24
	cmp #22
	bcs ++
	lda #setup2
	sta setl+1
++	jsr map
	sta ya+1
	jsr plus21
	jsr map
	sta yb+1
	lda $f2e0,x		; even row first: group A shows it, odd: group B
	bne odd
ya	lda #0
	sta $26
yb	lda #0
	sta $27
	jmp +
odd	lda ya+1
	sta $27
	lda yb+1
	sta $26
+	lda $f2d2,x
	sta $28
	lda $f2d9,x
	sta $29
setl	lda #setup
	sta t012,y
	lda #$0c
	sta tvec,y
	iny
	lda #15			; a group moves on 36 lines after its row began
	jsr plus
-	lda $25
	bne lower
	lda $24
	cmp #246
	bcc +
	lda #246
+	sta t012,y
	lda $f2e0,x
	sta tvec,y
	iny
	lda $24
	clc
	adc #21
	sta $24
	bcc +
	inc $25
+	inx
	cpx #7
	bne -
	beq none
lower	lda $24
	cmp #7			; next row would start at line 6 of the next frame or later
	bcs none
	lda $f2e0,x
	ora #$80
	sta late+1
	lda $24
	sta latel+1
none	lda #250
	sta t012,y
	lda #$1b
	sta tvec,y
	iny
	ldx #$33
late	lda #0
	beq +
	ldx #$b3
	and #$7f
	pha
latel	lda #0			; on its own line, 256-262: after line 256 + Y, so there's no early match
	sta t012,y
	pla
	sta tvec,y
	iny
+	lda #$0f
	sta tvec,y
offl	lda #off1
last	sta t012,y
	stx $ed28		; line 250 sets this for the interrupt after it
new	lda #0
	sta list		; only now is the new list in use
	rts
plus21	lda #21
plus	clc
	adc $24
	sta $24
	bcc +
	inc $25
+	rts
map	lda $25			; line -> sprite Y. A row that starts at 263 or later can't be set up at the top:
	beq mlow		; its Y, 0-6, would match at 256-262 already, 7 lines too early
	lda $24
	cmp #7
	bcs mout
	rts
mlow	lda $24
	rts
mout	lda #gone
	rts
step	lda cnt
	cmp #5
	beq +
	jmp $f347
draw	dec wait4		; a drawing takes 2.6 frames; every 4th frame leaves the unpacker enough time
	bne +
	inc wait4
	lda $f86b
	bne +
	lda #4
	sta wait4
	jmp $f86c
+	rts
wait4	!byte 1
low	lda $d012		; lines 256-262 and 0-31
	cmp #32
	bcs low
	rts
!if * > $f2d2 { !error "build" }
