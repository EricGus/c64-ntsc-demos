import ed5a
PART='u11.bin'; BASE=0xa00; NAME='b6b'; ZPR=(0,0); ZP={}; SLIDE={}
CODE=[(0xa00,0xad8),(0xc00,0xcec),(0xd00,0xe17),(0xf00,0xfa2),(0x1048,0x1152)]
DATA=[(0xad8,0xafb),(0xfa2,0xfac)]
HEAD='''; b6b.asm : part 11 of Edge of Disgrace side 1b ("Booze" zoomer) for NTSC. Made by mksrc.py from the original code and ed11.py
; The original does everything for a frame in one interrupt: up to 18530 cycles, an NTSC frame has 17095.
; Here the picture is drawn by a "worker" that the next frame may interrupt. The interrupt itself only swaps the two
; picture buffers, sets up the rows and plays the music. The mathematics for the next step is done in time left over,
; (up to QN steps ahead), and the one frame in six without music (nothing moves in it) lets the worker catch up.
!to "p11.bin",plain
*=$0a00
!binary "p11.org"
QU=$1d00 : QS=$56 : QN=3			; queue of calculated steps: 40 masks, 40 columns, 6 path values each
G2=$abbd+38 : G3=$af9a+76 : G4=$be27+114	; generated drawing routines: LDX abs,Y instead of LDX zp, one byte more per column
EXTRA=$1e10		; not used by the original while this part runs ($1c00-$1cff is a table, zeros included)
!ifndef NMI1 { NMI1=$7ee6 : W1=0 }
L0fac=$0fac : L1152=$1152 : L11b3=$11b3 : L1237=$1237 : L125f=$125f : L12ce=$12ce : L13d1=$13d1 : L1459=$1459 : L145c=$145c : L1700=$1700 : L1960=$1960 : L1902=$1902
*=$0a00
'''
ED={
 0xa8d:('=',0xa90,'sta swzoo'),
 # start. The mathematics comes first; then one more frame of the old picture, so that the set-up is done before line 47
 0xa06:('=',0xa0c,'''jsr howlate
	jsr L0ab3
	lda #$80
	sta $32
	lda #$05
	sta $33
	jsr L1048
	jsr slot
	jsr L0f3b
	jsr sync'''),
 0xa19:('=',0xa1b,'lda #<L0f00'), 0xa1e:('=',0xa20,'lda #>L0f00'),
 0xa23:('=',0xa25,'lda #<NMI1'), 0xa28:('=',0xa2a,'lda #>NMI1'),
 0xa37:('=',0xa39,'lda #$c6'), 0xa3c:('=',0xa3e,'lda #$42'),
 0xa41:('=',0xa4f,'cli\n-\tbit $d011\n\tbpl -'),
 0xa78:('=',0xa83,'''jsr L1700
	lda #$20
	sta swscr
	sta swzoo'''),
 # sync: no interrupt may come between (NTSC reaches line 0 during these 16 lines), 65 cycles per line
 0xa9b:('=',0xa9d,'sei\n\tnop\n\tnop'), 0xaa7:('<','nop'),
 # first lines of the picture
 0xc2b:('<','nop'),
 0xc2d:('=',0xc34,'lda #$00			; L0c2e: buffer on display, set by the interrupt\n\tnop\n\tnop\n\tnop'),
 0xc50:('=',0xc53,''),
 0xc5a:('<','adc #$11\n\tsta rd18+1		; next row, and bit 0 set'),
 0xc75:('<','nop'),
 0xc8f:('=',0xc99,'ldx L0d37+1\n\tinx\n\tstx L0d37+1\n\tnop\n\tnop\n\tnop'),
 0xca9:('<','nop'),
 0xcb1:('<','lda $1600,x\n\tclc\n\tadc #$11\n\tsta rd18+1		; after the $d011 write: that one has to come before cycle 12'),
 0xca3:('<','!fill W1,$ea'),
 0xcd3:('=',0xce2,'sta rln+1'),
 0xce2:('=',0xce4,'lda #<L0de8'),
 0xda9:('=',0xde8,'''pha
	txa
	pha
	tya
	pha
	jmp irq
	!fill $0dcf-*,0
; switches: other code writes $20 (on) or $ad (off) to these addresses
swscr	!byte $ad,0,0		; script
swspr	!byte $ad,0,0		; balls
swzoo	!byte $ad,0,0		; zoomer
text	lda L125f		; texture changes: LDA or JSR
	lda L12ce
	lda L13d1
	rts
	!fill $0de8-*,0'''),
 # row interrupt: 15 cycles shorter, up to 48 of them per frame
 0xde8:('=',0xe17,'''pha
rd18	lda #0
	sta $d018
	sta $d019		; bit 0 is set
rln	lda $1500
	bmi L0d9f
	sta $d011
	clc
	lda $28
	adc $20
	sta $28
	lda rln+1
	adc $21
	sta rln+1
	sta $d012
	lda rd18+1
	adc #$10
	sta rd18+1
	pla
	rti'''),
 0xf0f:('=',0xf11,'lda #<L0da9'),
 0xf26:('<','nop'),
 # what the row set-up needs comes from the finished step, not from the one being calculated
 0xf3b:('=',0xf3f,'lda sl+5\n\ttay\n\tldx sl+4'),
 0xf82:('=',0xf85,'rts'),
 0xf8d:('=',0xfa2,'rts'),
 0x10f1:('=',0x10f4,'lda sl'), 0x1136:('=',0x1139,'ldx sl+1'), 0x1142:('=',0x1152,'jmp mtail'),
}
NEW1='''
sl	!byte 0,0,0,0,0,0,0		; path values of the step in the finished buffer: $0fa3,$0fa2,$23,$22,$31,$30
ready	!byte 0
qn	!byte 0
rd	!byte 0
wr	!byte 0
busy	!byte 0
debt	!byte 0
sync=L0a91
prep=L0f57
slot	ldx #1
	ldy #0
-	lda L0fa2,x
	sta sl,y
	lda $22,x
	sta sl+2,y
	lda $30,x
	sta sl+4,y
	iny
	dex
	bpl -
	rts
mtail	sta $25
	clc
	lda $0c
	adc sl+3
	sta $24
	lda $25
	adc sl+2
	sta $25
	rts
gm	lda #0			; LDX QU+column,Y
	beq +
gc	lda #40
+	pha
	lda #$be
	jsr L1902
	pla
	clc
	adc $0f
	jsr L1902
	lda #>QU
	jmp L1902
qo	!byte 0,QS,2*QS
irq	lda swzoo
	cmp #$20
	bne nofl
	lda ready
	ldx $9f3d
	bne +
	ldx debt			; no music in this frame: only a late picture is shown
	beq nofl
	cmp #0
	beq nofl
	dec debt
	bpl flip
+	cmp #0
	bne flip
	inc debt
	bne nofl
flip	lda L0c2d+1
	eor #1
	sta L0c2d+1
	dec ready
nofl	lda $0b
	pha
	lda $0c
	pha
	jsr L0f3b
	pla
	sta $0c
	pla
	sta $0b
	jmp irq2
'''
NEW2='''
irq2	lda #<L0c00
	sta $fffe
	lda #>L0c00
	sta $ffff
	lda L0aeb
	sta $d012
	inc $d019
	lda $dc0d
	cli
	jsr $9000
	lda $9f3d
	cmp #5
	bne +
	lda swspr			; frame without music: balls stay where they are
	cmp #$20
	bne wk
	lda #$ff
	sta $d015
	bne wk
+	lda swspr
	cmp #$20
	bne wk
	jsr L1960
	jmp wk
we	dec busy
	lda ready			; buffers swapped just before that? then go on
	bne wx
	lda swzoo
	cmp #$20
	beq wk
wx	pla
	tay
	pla
	tax
	pla
	rti
wk	lda busy
	bne wx
	inc busy
wl	lda swzoo			; interrupts stay allowed: the first line's double interrupt can't wait
	cmp #$20
	bne we
	lda ready
	bne wp
	lda qn
	beq wp
draw	ldx rd				; back buffer is free: draw the oldest step in the queue
	ldy qo,x
	lda L0c2d+1
	beq +
	jsr G2
	jsr G4
	jmp ++
+	jsr $a7e0
	jsr G3
++	ldx #0
-	lda QU+80,y
	sta sl,x
	iny
	inx
	cpx #6
	bne -
	jsr text
	dec qn
	ldx rd
	jsr qnext
	stx rd
	inc ready
	jmp wl
wp	lda qn
	cmp #QN
	beq we
	lda swscr			; else calculate the next step
	cmp #$20
	bne +
	jsr extra
	jsr L145c
+	jsr prep
	ldx wr
	jsr qstore
	jmp wl
'''
NEW3='''
	*=$1758
	jsr gm
	!fill 10,$ea
	*=$179d
	lda #<G2
	sta $10
	lda #>G2
	*=$17b1
	jsr gm
	!fill 10,$ea
	*=$17f6
	lda #<G3
	sta $10
	lda #>G3
	*=$180a
	jsr gc
	!fill 10,$ea
	*=$1850
	lda #<G4
	sta $10
	lda #>G4
	*=$1864
	jsr gc
	!fill 10,$ea
	*=$1ba9
	!word L0ad8			; pointer of the last ball: stored into $7fff by the interrupt
	*=$1bac
qstore	ldy qo,x			; step calculated: into the queue
	ldx #0
-	lda $40,x
	sta QU,y
	lda $54,x
	sta QU+20,y
	lda $68,x
	sta QU+40,y
	lda $7c,x
	sta QU+60,y
	iny
	inx
	cpx #20
	bne -
	ldx #1
-	lda L0fa2,x
	sta QU+60,y
	lda $22,x
	sta QU+62,y
	lda $30,x
	sta QU+64,y
	iny
	dex
	bpl -
	inc qn
	ldx wr
	jsr qnext
	stx wr
	rts
qnext	inx
	cpx #QN
	bcc +
	ldx #0
+	rts
	!if * > $1c00 { !error "qstore too long 1 ", * }
	*=EXTRA
; one step along the path without a picture: when three pictures behind, and in every fourth
; picture as long as the scene is behind the music (it started late)
extra	lda debt
	cmp #3
	bcc +
	dec debt
	jmp L145c
+	lda late
	beq +
	inc every
	lda every
	and #3
	bne +
	dec late
	jmp L145c
+	rts
late	!byte 0
every	!byte 0
; how late is the start? The script waits for position $2198
howlate	sec
	lda $fe
	sbc #$98
	tax
	lda $ff
	sbc #$21
	bcc +
	beq ++
	ldx #255
++	stx late
+	rts
	!if * > EXTRA+$60 { !error "extra too long ", * }
	*=$1c00
	!if * > $1c00 { !error "qstore too long ", * }
'''
at=ed5a.at
ORDER=[(0xa00,0xad8),(0xad8,0xaf8),NEW1,at(0xc00),(0xc00,0xcec),at(0xd00),(0xd00,0xe17),NEW2,at(0xf00),(0xf00,0xfa2),at(0xfa2),(0xfa2,0xfac),'*=$1048',(0x1048,0x1152),at(0x1152),NEW3]
