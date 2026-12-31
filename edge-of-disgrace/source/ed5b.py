PART='u0f.bin'; BASE=0x800; NAME='b5b'; ZPR=(0x14c3,0x16ac); SLIDE={0xd13:22}
CODE=[(0xa00,0xee9),(0xf00,0xf5e),(0xf77,0xfb5),(0x1002,0x103d),(0x10c2,0x10fb),(0x126e,0x1287),(0x12b7,0x1495),(0x14c3,0x16ac),(0x1b77,0x1cd0)]
DATA=[(0xf5e,0xf77),(0xfb5,0x1002),(0x103d,0x1052),(0x10fb,0x112a),(0x1159,0x1160),(0x1287,0x12b7),(0x1495,0x14c3),(0x1b74,0x1b77),(0x1ce0,0x1ced)]
HEAD='''; b5b.asm : part 0F of Edge of Disgrace side 1b (texture zoomer) for NTSC. Made by mksrc.py from the original code and ed5b.py
!to "p0f.bin",plain
!ifndef PAD0 { PAD0=16 : PAD1=0 : PAD2=3 }
*=$0800
!binary "p0f.org"
P10=$40 : P11=$41 : P12=$42 : P20=$43 : P21=$44		; the path's results for a coming frame
pend=$45 : cnt=$46 : wr=$47 : rd=$48 : bon=$51 : debt=$49 : vv=$4a : t1=$4b : t2=$4c
zlo=$4d : zhi=$4e : tp=$4f	; and $50
N=4				; frames prepared ahead
FC=$1a00			; N fill routines, built over the set-up code
COL=$179f			; 38 columns
r10=$6a : r11=r10+N : r12=r11+N : r20=r12+N : r21=r20+N : rs=r21+N : rend=rs+N	; the queue, up to $85
fs=$60 : e0=$61 : e1=$62 : e2=$63 : g0=$64 : g1=$65 : g2=$66 : bt=$67 : bi=$68 : msb=$69
; one run of equal table values: fills up to byte .e of the fill routine, then lowers the value by .g
!macro seg .e,.g {
	ldy .e
	cpy fs
	beq .n
	lda #$60
	sta (t1),y
	clc
	lda t1
	adc fs
	sta fj+1
	lda t2
	adc #0
	sta fj+2
	sty fs
	lda vv
	jsr fj
	cpy #192		; the last RTS stays
	beq .n
	lda #$8d
	sta (t1),y
.n	lda vv
	sec
	sbc .g
	sta vv
}
; one distance of the ring gives two x and two y positions
!macro ball .tab,.yi,.xi,.yc,.xc {
	ldx bi
	lda .tab,x
	jsr L1cb2
	tax
	clc
	adc #3
	sta $d001+2*.yi
	txa
	clc
	adc #$20
	sta $d000+2*.xi
	bcc .a
	lda msb
	ora #1<<.xi
	sta msb
.a	txa
	eor #$ff
	tax
	clc
	adc #3
	sta $d001+2*.yc
	txa
	clc
	adc #$20
	sta $d000+2*.xc
	bcc .b
	lda msb
	ora #1<<.xc
	sta msb
.b
}
!macro slide .n { !if (>(*)) != (>(*+.n)) { !error "slide crosses a page" } }
*=$0a00
'''
S=lambda a:('<','nop')
ED={
 0xaa3:('<','!fill PAD0,0'),
 0xcae:('<','!fill PAD1,0'),
 0xa00:('=',0xa06,'jmp main\n\tjmp wend'),
 # the second interrupt comes 2 cycles later in the line: it must still hit the NOPs, not the JMP behind them (3 cycles: a third delay)
 0xa26:('<','nop\n\tnop'),
 # first zoomer frame: stable raster and line timer for 65 cycles
 0xa2a:('=',0xa2c,'ldy #$40'),
 0xa34:('<','nop'), 0xa69:('<','nop'), 0xd05:('<','nop'), 0xa78:('<','nop'), 0xc2b:('<','nop'), 0xc82:('<','bit $ea'),
 # every line: 2 cycles more, before its timer read
 **{a:S(a) for a in (0xab9,0xaea,0xb19,0xb4c,0xb7d,0xbae,0xbdd,0xc0e,0xc60)},
 # frame start
 0xce8:('<','nop'),
 0xd0b:('=',0xd0d,'lda #$3f'),
 0xd2d:('<','nop'),
 # work after the picture
 0xc9e:('=',0xca7,'jsr work'),
 # colour bars: timer 2
 0xd8e:('=',0xd92,'ldy #$81\n\tldx #$01'),
 # low byte of a table's address
 0xda7:('=',0xda9,'lda #<L0f5e'),
 0xd8a:('<','nop\n\tnop'),
 0xdac:('=',0xdad,'nop\n\tnop'),
 0xdcc:('=',0xdd0,'ldy #$03\n\tldx #$01'),
 0xf0c:('=',0xf0e,'lda #$e5'),
 0xe91:('=',0xecc,'''lda cnt
	cmp #N-1
	bcc L0ed5		; not enough prepared yet: picture stays
	jsr work2
	lda #$f8
	sta $2c00
	lda #$f9
	sta $2c27
	lda #<L0a06
	sta $fffe
	lda #>L0a06
	sta $ffff
	lda #5
	ldx #7
-	sta $d027,x
	dex
	bpl -
	lda #$97
	ldx #$3e
	jsr ptrs'''),
 0xd49:('=',0xd53,'lda #<L0cae\n\tsta $fffe\n\tlda #>L0cae\n\tsta $ffff'),
 0xc85:('=',0xc8f,'lda #<L0d41\n\tsta $fffe\n\tlda #>L0d41\n\tsta $ffff'),
 # the balls' interrupt: line 12 instead of 0. The music starts at line 257 and was cut in the middle of a voice (PAL has 49 lines more)
 0xc8f:('=',0xc91,'lda #12'),
 0xa0c:('=',0xa11,'lda #<L0a29\n\tsta $fffe'),
 0xd79:('=',0xd7e,'lda #<L0d8d\n\tsta $fffe'),
 0xd9d:('=',0xda2,'lda #<L0d64\n\tsta $fffe'),
 0xe2d:('=',0xe32,'lda #<L0d67\n\tsta $fffe'),
 0xed5:('=',0xeda,'lda #<L0d6a\n\tsta $fffe'),
 0xf34:('=',0xf39,'lda #<L0f00\n\tsta $fffa'),
 0xf51:('=',0xf56,'lda #<L0f03\n\tsta $fffa'),
 # colour bars have their own scroll position
 0xf78:('=',0xf7b,'lda bnd'),
 0xf83:('=',0xf86,'sta bnd'),
 0x10c8:('=',0x10dc,'lda #<L0f03\n\tsta $fffa\n\tlda #>L0f03\n\tsta $fffb\n\tlda #<L0d6a\n\tsta $fffe\n\tlda #>L0d6a\n\tsta $ffff'),
 # path: results go to variables of its own
 0x1523:('=',0x1527,'lda #2\n\tsta pend'),
 # balls: stand still in the frame without music
 0x1b77:('<','lda $9f3d\n\tcmp #5\n\tbne +\n\tlda bon\n\tsta $d015\n\trts\n+'), 0x1bd4:('=',0x1bd7,'sta bon\n\tsta $d015'),
 0x1bdf:('=',0x1be9,''),
}
# ball pictures: unrolled
ED[0x1c07]=('=',0x1c92,'''sta bi
	lda #0
	sta msb
	+ball $1da0,0,3,7,4
	+ball $1dc0,1,5,6,2
	+ball $1d80,2,1,5,6
	+ball $1de0,3,7,4,0
	lda msb
	sta $d010''')
ED[0x1c9a]=('=',0x1cb1,'''lda L1ce9,x
	pha
	lda L1ceb,x
	tax
	pla
	jmp ptrs''')
# path code: zero page of its own
ZP={'$10':'P10','$11':'P11','$12':'P12','$20':'P20','$21':'P21'}
MAIN='''
main	bit $d011
	bpl main
-	bit $d011
	bmi -
	lda #0
	sta $0e
	sta $3fff
	sta cnt
	sta wr
	sta rd
	sta pend
	sta debt
	sta bon
	sta tp
	jsr L10c2
	lda #$0b
	ldx #$25
-	sta $d801,x
	dex
	bpl -
	lda #$0a
	sta $d800
	sta $d827
	jsr tabs
	dec $01
	jsr L12ec
	inc $01
	ldx #$3f
-	lda $24c0,x
	sta $4780,x
	sta $8780,x
	sta $c780,x
	lda $25c0,x
	sta $4f80,x
	sta $8f80,x
	sta $cf80,x
	dex
	bpl -
	lda #0
	sta $15
	lda #$7f
	sta $25
	jsr gen			; builds columns and fill routines over the set-up code
	lda #1			; bars stand still from here
	sta $0e
	clc
	lda bnd
	adc #$65
	sta L115b
ml	lda $0e
	cmp #2
	beq mx
	lda pend
	bne ml			; last frame is in the queue
	lda cnt
	cmp #N
	bcs ml
	jsr prod
	inc cnt
	jmp ml
mx	jsr L10c2
	lda #$1e
	sta bnd
	jmp L0f77
wend	inc $0e
	lda #4
-	cmp $0e
	bne -
	rts
bnd	!byte 0

; ---- runs behind the picture: takes the next prepared frame
work	lda $9f3d
	cmp #5
	bne +
	lda debt		; no music in this frame: picture stands still...
	beq wx
	dec debt		; ...unless an earlier one could not be drawn
+	lda cnt
	bne work2
	inc debt
	rts
work2	ldx rd
	lda r10,x
	sta $10
	lda r11,x
	sta $11
	lda r12,x
	sta $12
	lda thi,x
	sta tp+1
	lda rs,x
	ldy #0
	sty zhi
	asl
	rol zhi
	asl
	rol zhi
	sta zlo
	lda rend,x
	beq +
	sta $0e
+	ldy r20,x
	lda r21,x
	pha
	inx
	txa
	and #N-1
	sta rd
	pla
	tax
	clc
	jsr COL
	dec cnt
wx	rts
thi	!byte $26,$27,$29,$2a
flo	!byte <FC,<(FC+193),<(FC+386),<(FC+579)
fhi	!byte >FC,>(FC+193),>(FC+386),>(FC+579)

; ---- prepares one frame: path, then the table "start fraction -> which of the next three pixels step"
prod	jsr L14c3
	jsr L158a
	jsr L1621
	ldx wr
	lda P10
	sta r10,x
	lda P11
	sta r11,x
	lda P12
	sta r12,x
	lda P20
	and #$fc		; fractions in steps of 4/256 pixel: the table needs 64 entries
	sta r20,x
	lda P21
	sta r21,x
	lda $22
	sta rs,x
	lda pend
	sta rend,x
mktab	ldy #4			; value in the topmost entries: 4 + carries of 2s and 3s
	lda $22
	lsr
	lsr
	sta e0			; m1 = entries that step at pixel 1
	lda $22
	asl
	bcc +
	iny
	iny			; counts for 2s and for 3s
+	sta t1
	lsr
	lsr
	sta e1
	lda t1
	clc
	adc $22
	bcc +
	iny
+	lsr
	lsr
	sta e2
	sty vv
	; sort: m1 lowers the value by 2, the others by 1
	ldx #2
	stx g0
	dex
	stx g1
	stx g2
	lda e1
	cmp e2
	bcc +
	ldy e2
	sta e2
	sty e1
+	lda e0
	cmp e1
	bcc sorted
	beq sorted
	ldy e1
	sty e0
	sta e1
	ldy #1
	sty g0
	ldy #2
	sty g1
	cmp e2
	bcc sorted
	beq sorted
	ldy e2
	sty e1
	sta e2
	ldy #1
	sty g1
	ldy #2
	sty g2
sorted	lda e0			; entry -> byte offset, times 3
	asl
	adc e0
	sta e0
	lda e1
	asl
	adc e1
	sta e1
	lda e2
	asl
	adc e2
	sta e2
	ldx wr
	lda flo,x
	sta t1
	lda fhi,x
	sta t2
	inx
	txa
	and #N-1
	sta wr
	lda #0
	sta fs
	+seg e0,g0
	+seg e1,g1
	+seg e2,g2
	lda fs
	cmp #192
	beq +
	clc
	adc t1
	sta fj+1
	lda t2
	adc #0
	sta fj+2
	lda vv
fj	jmp $ffff
+	rts

gs	lda (tp),y
	ora $2b00,x
	sta $2c01
	tya
	adc zlo
	tay
	txa
	adc zhi
	tax

; ---- ball pictures: A for the first bank, X for the others
ptrs
	sta $2ff8
	sta $2ff9
	sta $2ffa
	sta $2ffb
	sta $2ffc
	sta $2ffd
	sta $2ffe
	sta $2fff
	stx $6ff8
	stx $aff8
	stx $eff8
	stx $6ff9
	stx $aff9
	stx $eff9
	stx $6ffa
	stx $affa
	stx $effa
	stx $6ffb
	stx $affb
	stx $effb
	stx $6ffc
	stx $affc
	stx $effc
	stx $6ffd
	stx $affd
	stx $effd
	stx $6ffe
	stx $affe
	stx $effe
	stx $6fff
	stx $afff
	stx $efff
	rts

'''
TABS='''
	!if * > FC { !error "no room before the set-up code ", * }
	!fill FC-*,0
; ---- set-up code: used once, then overwritten by the fill routines
tabs	ldx #0
	txa
-	pha
	asl
	asl
	asl
	sta $2b00,x
	pla
	clc
	adc #1
	cmp #$1e
	bcc +
	lda #0
+	inx
	bne -
'''
TAIL='''
	!if * > $1d80 { !error "set-up code too long" }
	!fill FC+4*193-*,0
; ---- builds the 38 columns and the N fill routines
gen	ldx #0
	lda #<COL
	sta $04
	lda #>COL
	sta $05
	lda #1
	sta gs+6		; $2c01...
-	ldy #15
gl	lda gs,y
	sta ($04),y
	dey
	bpl gl
	inc gs+6
	lda #16
	jsr gadd
	inx
	cpx #38
	bne -
	lda #$60
	ldy #0
	sta ($04),y
	lda #<FC
	sta $04
	lda #>FC
	sta $05
	ldx #0
gf	lda #252		; topmost entry first
	sta t1
-	ldy #0
	lda #$8d
	sta ($04),y
	iny
	lda t1
	sta ($04),y
	iny
	lda thi,x
	sta ($04),y
	lda #3
	jsr gadd
	lda t1
	sec
	sbc #4
	sta t1
	bcs -
	ldy #0
	lda #$60
	sta ($04),y
	lda #1
	jsr gadd
	inx
	cpx #N
	bne gf
	rts
gadd	clc
	adc $04
	sta $04
	bcc +
	inc $05
+	rts
	!if * > $1d80 { !error "gen too long ", * }
	!fill $1d80-*,0
'''
ORDER=[(0xa00,0xee9),'\t!fill PAD2,0',(0xf00,0xf5e),(0xf5e,0xf77),(0xf77,0xfb5),(0xfb5,0x1002),(0x1002,0x103d),(0x103d,0x1052),(0x10c2,0x10fb),(0x10fb,0x112a),(0x1159,0x1160),(0x1495,0x14c3),(0x14c3,0x16ac),'\trts',(0x1b74,0x1b77),(0x1b77,0x1cd0),(0x1ce0,0x1ced),MAIN,'\t!if >L0d6a != >L0d64 or >L0d67 != >L0d64 or >L0d8d != >L0d64 { !error "interrupt entries in different pages" }\n\t!if >L0f00 != >L0f03 { !error "NMI entries in different pages" }\n\t!if >L0f5e != >(L0f5e+24) { !error "table crosses a page" }\n\t!if * > COL { !error "code reaches the columns ", * }\n'+TABS,(0x126e,0x1287),(0x1287,0x12b7),(0x12b7,0x1495),TAIL]
