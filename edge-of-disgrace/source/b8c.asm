; b8c.asm : part 1C of side 1b (dot figures), NTSC version: changes over the original code
; PAL calculates and draws one picture per frame and needs 97% of it. NTSC frames are shorter: five pictures
; in six frames, the next picture calculated ahead (three sets of code instead of two), drawing in the interrupt.
	!cpu 6510
	!to "p1c.bin",plain
	*=$0a00
	!binary "p1c.org"

cnt=$08
ready=$09			; pictures calculated, not shown yet
shown=$0a			; set on the screen
credit=$0b			; pictures that are due
erase=$0c			; 1: take the last picture off
next=$0d			; set to calculate next
c0=$20				; generator: code sets, three pointers each
d0=$26
t=$2c				; pointer, then variables (all used by the figures' tables later)
tt=$2e
var=$30
px=$38
PER=65*48				; cycles between two switches of the character set
FIRST=56*65-1			; start of the timer to the first one

	*=$0a28
	lda #<(FIRST-1)
	sta $dd04
	lda #>(FIRST-1)
	sta $dd05
	*=$0a45
	lda #<(PER-1)
	sta $dd04
	lda #>(PER-1)
	sta $dd05

	*=$0b91
run	sta cnt
--	jsr $13ad			; angles, sizes, products
-	lda ready
	cmp #2
	bcs -
	ldx next
	lda clo,x
	sta j1+1
	lda chi,x
	sta j1+2
j1	jsr $3000
	inc ready
	jsr turn
	sta next
	dec cnt
	bne --
	rts
turn	ldx next
	lda succ,x
	rts
succ	!byte 1,2,0
finish	lda ready			; $0bd7 in the original: wait for the last picture, then erase it
	bne finish
	inc erase
-	lda erase
	bne -
	rts

	!if * > $0bd7 { !error "run ", * }
	!fill $0bd7-*,0
	*=$0bd7
	jmp finish
	!fill $0bef-*,0
	*=$0bef
sync	bit $d011
	bmi sync
-	bit $d011
	bpl -
	jmp sync2
	!if * > $0c14 { !error "sync ", * }
	!fill $0c14-*,0
	*=$0c14
sync3	lda #$11
	sta $dc0e
	rts
	!fill $0c2d-*,0
	*=$0c2d+9			; sprites 4 and 5: Y=29, not stretched (Y=8 would show at the bottom, too)
	!byte 29
	*=$0c2d+11
	!byte 29
	*=$0c2d+$17
	!byte $c0

	*=$0caf			; new generator. A = figure 0-2
	pha
	ldx #0
	stx ready
	stx credit
	stx next
	inx
	inx
	stx shown
	cmp #2
	bne +
	jsr $11fa			; its tables at $8d00-$8fff were overwritten
+	pla
	tax
	lda plo,x
	sta t
	lda phi,x
	sta t+1
	ldy #PLEN-1
-	lda (t),y
	sta parm,y
	dey
	bpl -
	ldx #5				; pointers
-	lda pcl,x
	sta clo,x
	lda pch,x
	sta chi,x
	dex
	bpl -
	ldx #2
-	txa
	asl
	tay
	lda clo,x
	sta c0,y
	lda chi,x
	sta c0+1,y
	lda dlo,x
	sta d0,y
	lda dhi,x
	sta d0+1,y
	dex
	bpl -
	lda pjmp
	sta sub+1
	lda pjmp+1
	sta sub+2
	lda pct
	sta gc+1
	lda pct+1
	sta gc+2
	lda pdt
	sta gd+1
	lda pdt+1
	sta gd+2
	lda pat
	sta ga+1
	lda pat+1
	sta ga+2
	ldx #1
-	lda pt,x
	sta t1+1,x
	lda pt+2,x
	sta t2+1,x
	lda pt+4,x
	sta t3+1,x
	dex
	bpl -
	ldx #0
point	stx px
	ldy lenc			; calculation
	dey
gc	lda tc1,y
	sta (c0),y
	sta (c0+2),y
	sta (c0+4),y
	dey
	bpl gc
	ldy lend
	dey
gd	lda td1,y
	sta (d0),y
	sta (d0+2),y
	sta (d0+4),y
	dey
	bpl gd
	jsr coord
	ldx #0				; addresses of the drawing code: offset there, offset here
ga	ldy at1,x
	bmi +
	inx
	lda ga+1
	sta gb+1
	lda ga+2
	sta gb+2
gb	lda at1,x
	sta var
	inx
	clc
	adc d0
	sta (c0),y
	iny
	lda d0+1
	adc #0
	sta (c0),y
	dey
	clc
	lda var
	adc d0+2
	sta (c0+2),y
	iny
	lda d0+3
	adc #0
	sta (c0+2),y
	dey
	clc
	lda var
	adc d0+4
	sta (c0+4),y
	iny
	lda d0+5
	adc #0
	sta (c0+4),y
	jmp ga
+	ldx #4				; next point
-	clc
	lda c0,x
	adc lenc
	sta c0,x
	bcc +
	inc c0+1,x
+	clc
	lda d0,x
	adc lend
	sta d0,x
	bcc +
	inc d0+1,x
+	dex
	dex
	bpl -
	ldx px
	inx
	cpx num
	beq done
	txa
	ldy #2				; drawing code in two pieces
-	cmp split,y
	beq +
--	dey
	bpl -
	jmp point
+	jsr piece
	txa
	jmp --
done	ldy #0
	sty credit
	lda #$60
	ldx #10
-	sta (c0,x)
	dex
	dex
	bpl -
	ldx ptab
	ldy ptab+1
	jsr tab
	lda #$80			; constants
	ldy pcon
	beq +
	sta $20
	sta $84
	sta $e8
	sta $52
	sta $b6
	sta $f0
	rts
+	sta $20
	sta $60
	sta $80
	sta $40
	sta $70
	sta $90
	rts

piece	tya
	asl
	tax
	lda d0,x
	sta t
	lda d0+1,x
	sta t+1
	sty var
	lda split+6,y
	sta d0+1,x
	pha
	lda split+3,y
	sta d0,x
	ldy #1
	sta (t),y
	iny
	pla
	sta (t),y
	ldy #0
	lda #$4c
	sta (t),y
	ldy var
	ldx px
	inx
	rts

put	sta (c0),y
	sta (c0+2),y
	sta (c0+4),y
	rts
coord	ldx px
t1	lda $2600,x
	bpl +
	ora #$10			; only the first figure has negative values here
+	and #$7f
	clc
	adc add1
	ldy #1
	jsr put
	adc add1+1
	ldy #8
	jsr put
	ldy #2
t2	lda $2700,x
	jsr axis
	ldy #4
t3	lda $2800,x
axis	sta var				; sign: ADC or SBC
	and #$80
	ora #$65
	jsr put
	pha
	tya
	clc
	adc #7
	tay
	pla
	jsr put
	tya
	sec
	sbc #6
	tay
	lsr				; 3: 1, 5: 2
	and #2				; 3: 0, 5: 2
	tax
	lda var
	and #$7f
	clc
	adc add1+2,x
	jsr put
	pha
	tya
	clc
	adc #7
	tay
	pla
	adc add1+3,x
	jsr put
	ldx px
	rts
	!if * > $11b3 { !error "generator ", * }
	!fill $11b3-*,0

; the interrupts, 48 lines apart: character sets, colors, music
!macro in { pha
	lda $01
	pha
	lda #$35
	sta $01 }
	*=$1300
h0	+in
	jmp bottom
h2	+in				; line 58
	lda #<h3
	sta $fffa
	lda $dd0d
	lda #0
	sta $d020
	sta $d021
out	pla
	sta $01
	pla
	rti
h3	+in				; line 106
	lda #$7a
	sta $d018
	lda #$1b
	sta $d011
	lda #<h4
	sta $fffa
	lda $dd0d
	jmp out
h4	+in				; line 154
	lda #$7c
	sta $d018
	lda #<(PER-16-1)
	sta $dd04
	lda #<h5
	sta $fffa
	lda $dd0d
	jmp out
h5	+in				; line 202
	lda #$7e
	sta $d018
	lda #<(71*65+16-1)
	sta $dd04
	lda #>(71*65+16-1)
	sta $dd05
	lda #<h0
	sta $fffa
	lda $dd0d
	txa
	pha
	tya
	pha
	jsr $9000
	pla
	tay
	pla
	tax
	jmp out
	!if >h5 != $13 { !error "page" }
	!if * > $13ad { !error "handlers ", * }
	!fill $13ad-*,0
	*=$0a17
	lda #<h2

	*=$15ed
	jmp products

	*=$1d00
bottom	lda #$13			; line 250: color, then the drawing
	sta $d011
	lda #<(PER-1)
	sta $dd04
	lda #>(PER-1)
	sta $dd05
	lda #<h2
	sta $fffa
	lda #6
	sta $d020
	sta $d021
	lda #$78
	sta $d018
	lda $dd0d
	txa
	pha
	tya
	pha
	ldx credit			; no picture due in a frame without music
	lda $9f3d
	cmp #5
	beq +
	inx
	cpx #3
	bcs +
	stx credit
+	lda erase
	beq +
	jsr off
	dec erase
	jmp exit
+	lda credit
	beq exit
	lda ready
	beq exit
	jsr off
	ldx shown
	lda succ,x
	sta shown
	ldy #$ff
	jsr draw
	dec ready
	dec credit
exit	pla
	tay
	pla
	tax
	jmp out
off	ldy #0
draw	ldx shown
	lda dlo,x
	sta j2+1
	lda dhi,x
	sta j2+2
	tya
	tax
	lda #0
j2	jmp $a100

products lda #$34
	sta $01
sub	jsr $15f0
	lda #$35
	sta $01
	rts

sync2	lda #0
	sta erase
	sta ready
	sta credit
-	lda #1				; line 257
	cmp $d012
	bne -
	jsr d1a
	bne +
	bit $ea
	nop
+	jsr d1a+6
	bne +
	bit $ea
+	jsr d1a+5
	beq +
+	jmp sync3
d1a	!byte $a2,$a2,$a2,$a2,$a2,$a6,$ea,$a2,7	; three entries, one line each
-	dex
	bne -
	nop
	lda $d012
	cmp $d012
	rts

tab	lda #$34			; table of products X to Y-1: pages $a1-$ac are now $d0-$db, below the I/O chips
	sta $01
	lda #0
	sta $04
	lda #$d0
	sta $05
	sty tabe+1
--	lda $11b3,x
	lsr
	sta $06
	eor #$7f
	clc
	adc #1
	sta $07
	ldy #0
-	clc
	lda $06
	adc $11b3,x
	sta $06
	lda $07
	sta ($04),y
	adc #0
	sta $07
	iny
	bne -
	inc $05
	lda $05
	cmp #$dc
	bne +
	lda #$ad
	sta $05
+	cmp #$bf			; $a0 and $bf take the dots outside the picture
	bne +
	inc $05
+	inx
tabe	cpx #$32
	bcc --
	lda #$35
	sta $01
	rts

LD=$a5
AD=$65
	; calculation, address operands are filled in
tc1	!byte LD,0,AD,0,AD,0,$a8,LD,0,AD,0,AD,0		; one dot
	!byte $8d,0,0,$29,$f8,$19,0,$cb,$8d,0,0,$b9,0,$cc,$8d,0,0
tc2	!byte LD,0,AD,0,AD,0,$a8,LD,0,AD,0,AD,0,$aa		; two or four dots
	!byte $bd,0,$cd,$8d,0,0, $bd,0,$ce,$8d,0,0, $8a		; masks (15, 21)
	!byte $29,$f8,$19,0,$cb,$8d,0,0,$49,$ff,$8d,0,0		; 33, 38
	!byte $b9,0,$cc,$8d,0,0,$49,$1f,$8d,0,0			; 44, 49
LC2=*-tc2
	!byte $b9,0,$8e,$8d,0,0, $b9,0,$8f,$8d,0,0		; masks (55, 61)
	!byte $b9,0,$ca,$1d,0,$cf,$8d,0,0,$49,$ff,$8d,0,0	; 70, 75
	!byte $bd,0,$8d,$8d,0,0,$49,$1f,$8d,0,0			; 81, 86
LC3=*-tc2
	; drawing
td1	!byte $ad,0,$cd,$8f,0,$a0
td2	!byte $a9,0,$8f,0,$a0,$a9,0,$8f,0,$a0,$a9,0,$8f,0,$a0,$a9,0,$8f,0,$a0
	; offset of the operand there, offset in the drawing code
at1	!byte 14,1,22,4,28,5,$ff
at2	!byte 18,1,24,6,33,3,38,8,44,4,49,9,$ff
at3	!byte 18,1,24,6,33,3,38,8,44,4,49,9,55,11,61,16,70,13,75,18,81,14,86,19,$ff
!macro fig .n,.lc,.ld,.tc,.td,.at,.sub,.p,.q,.k,.t1,.t2,.t3 {
	!byte .n,.lc,.ld
	!word .tc,.td,.at,.sub
	!byte .p,.q,.k
	!word .t1,.t2,.t3 }
!macro six .a,.b,.c,.d,.e,.f {
	!byte <.a,<.b,<.c,<.d,<.e,<.f,>.a,>.b,>.c,>.d,>.e,>.f }
p1	+fig 0,30,6,tc1,td1,at1,$15f0,0,8,0,$2600,$2700,$2800
	!byte $20,$20,$60,$10,$80,$10
	+six $3000,$4e01,$6c02,$a100,$a701,$ad02
	!byte 0,0,0,0,0,0,0,0,0
p2	+fig 160,LC2,10,tc2,td2,at2,$17d8,8,$30,1,$2900,$29a0,$2a40
	!byte $20,$32,$84,$32,$e8,$08
	+six $2c00,$4be1,$6bc2,$a100,$a741,$8ba3
	!byte 0,146,111,0,<$2600,<$268d,0,>$2600,>$268d
p3	+fig 91,LC3,20,tc2,td2,at3,$1ad3,$30,$47,1,$2ae0,$2b3b,$2b96
	!byte $e8,$08,$84,$32,$20,$32
	+six $2c00,$4b49,$6a92,$a100,$c000,$b800
	!byte 0,0,89,0,0,<$a81d,0,0,>$a81d
PLEN=*-p3
plo	!byte <p1,<p2,<p3
phi	!byte >p1,>p2,>p3
parm					; the current figure's values, not stored in the file
num=parm
lenc=parm+1
lend=parm+2
pct=parm+3
pdt=parm+5
pat=parm+7
pjmp=parm+9
ptab=parm+11
pcon=parm+13
pt=parm+14
add1=parm+20
pcl=parm+26
pch=parm+32
split=parm+38
clo=parm+PLEN
dlo=clo+3
chi=clo+6
dhi=clo+9
	!fill $2000-*,0
	!if parm+PLEN+12 > $2000 { !error "too long ", parm+PLEN+12 }
