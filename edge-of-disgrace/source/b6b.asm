; b6b.asm : part 11 of Edge of Disgrace side 1b ("Booze" zoomer) for NTSC. Made by mksrc.py from the original code and ed11.py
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
L0a00
	jmp L0a06	; 0a00
L0a03
	jmp L0a84	; 0a03
L0a06
	jsr howlate
	jsr L0ab3
	lda #$80
	sta $32
	lda #$05
	sta $33
	jsr L1048
	jsr slot
	jsr L0f3b
	jsr sync
L0a0c
	lda #$00	; 0a0c
L0a0e
	sta $dd0e	; 0a0e
L0a11
	lda #$7f	; 0a11
L0a13
	sta $dd0d	; 0a13
L0a16
	lda $dd0d	; 0a16
L0a19
	lda #<L0f00	; 0a19
L0a1b
	sta $fffa	; 0a1b
L0a1e
	lda #>L0f00	; 0a1e
L0a20
	sta $fffb	; 0a20
L0a23
	lda #<NMI1	; 0a23
L0a25
	sta $dd04	; 0a25
L0a28
	lda #>NMI1	; 0a28
L0a2a
	sta $dd05	; 0a2a
L0a2d
	lda #$11	; 0a2d
L0a2f
	sta $dd0e	; 0a2f
L0a32
	lda #$81	; 0a32
L0a34
	sta $dd0d	; 0a34
L0a37
	lda #$c6	; 0a37
L0a39
	sta $dd04	; 0a39
L0a3c
	lda #$42	; 0a3c
L0a3e
	sta $dd05	; 0a3e
L0a41
	cli
-	bit $d011
	bpl -
L0a4f
	bit $d011	; 0a4f
L0a52
	bmi L0a4f	; 0a52
L0a54
	sei 	; 0a54
L0a55
	lda #$00	; 0a55
L0a57
	sta $fffe	; 0a57
L0a5a
	lda #$0c	; 0a5a
L0a5c
	sta $ffff	; 0a5c
L0a5f
	ldx #$2e	; 0a5f
L0a61
	lda L0ad9,x	; 0a61
L0a64
	sta $d000,x	; 0a64
L0a67
	dex 	; 0a67
L0a68
	bpl L0a61	; 0a68
L0a6a
	lda #$7f	; 0a6a
L0a6c
	sta $dc0d	; 0a6c
L0a6f
	lda $dc0d	; 0a6f
L0a72
	lda #$3d	; 0a72
L0a74
	sta $dd02	; 0a74
L0a77
	cli 	; 0a77
L0a78
	jsr L1700
	lda #$20
	sta swscr
	sta swzoo
L0a83
	rts 	; 0a83
L0a84
	lda #$01	; 0a84
L0a86
	cmp $1459	; 0a86
L0a89
	bne L0a86	; 0a89
L0a8b
	lda #$ad	; 0a8b
L0a8d
	sta swzoo	; 0a8d
L0a90
	rts 	; 0a90
L0a91
	bit $d011	; 0a91
L0a94
	bmi L0a91	; 0a94
L0a96
	bit $d011	; 0a96
L0a99
	bpl L0a96	; 0a99
L0a9b
	sei
	nop
	nop
L0a9d
	ldy #$10	; 0a9d
L0a9f
	lda $d012	; 0a9f
L0aa2
	ldx #$08	; 0aa2
L0aa4
	dex 	; 0aa4
L0aa5
	bne L0aa4	; 0aa5
L0aa7
	nop	; 0aa7
	nop 
L0aa8
	nop 	; 0aa8
L0aa9
	nop 	; 0aa9
L0aaa
	cmp $d012	; 0aaa
L0aad
	beq L0aaf	; 0aad
L0aaf
	dey 	; 0aaf
L0ab0
	bne L0a9f	; 0ab0
L0ab2
	rts 	; 0ab2
L0ab3
	ldx #$00	; 0ab3
L0ab5
	txa 	; 0ab5
L0ab6
	asl	; 0ab6
L0ab7
	asl	; 0ab7
L0ab8
	asl	; 0ab8
L0ab9
	asl	; 0ab9
L0aba
	sta $1600,x	; 0aba
L0abd
	txa 	; 0abd
L0abe
	clc 	; 0abe
L0abf
	adc #$01	; 0abf
L0ac1
	and #$07	; 0ac1
L0ac3
	ora #$38	; 0ac3
L0ac5
	cpx #$f2	; 0ac5
L0ac7
	bcc L0acb	; 0ac7
L0ac9
	ora #$80	; 0ac9
L0acb
	cpx #$f9	; 0acb
L0acd
	bcc L0ad1	; 0acd
L0acf
	and #$f7	; 0acf
L0ad1
	sta $1500,x	; 0ad1
L0ad4
	inx 	; 0ad4
L0ad5
	bne L0ab5	; 0ad5
L0ad7
	rts 	; 0ad7
L0ad8
	!byte $00
L0ad9
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$19
L0aeb
	!byte $2f,$00,$00,$ff,$c8,$ff,$00,$01,$01,$00,$ff,$ff,$00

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

	!if * > $0c00 { !error "too long before $0c00: ", * }
	!fill $0c00-*,0
L0c00
	pha 	; 0c00
L0c01
	stx $e2	; 0c01
L0c03
	lda #$25	; 0c03
L0c05
	sta $fffe	; 0c05
L0c08
	inc $d012	; 0c08
L0c0b
	inc $d019	; 0c0b
L0c0e
	tsx 	; 0c0e
L0c0f
	cli 	; 0c0f
L0c10
	nop 	; 0c10
L0c11
	nop 	; 0c11
L0c12
	nop 	; 0c12
L0c13
	nop 	; 0c13
L0c14
	nop 	; 0c14
L0c15
	nop 	; 0c15
L0c16
	nop 	; 0c16
L0c17
	nop 	; 0c17
L0c18
	nop 	; 0c18
L0c19
	nop 	; 0c19
L0c1a
	nop 	; 0c1a
L0c1b
	nop 	; 0c1b
L0c1c
	nop 	; 0c1c
L0c1d
	nop 	; 0c1d
L0c1e
	nop 	; 0c1e
L0c1f
	nop 	; 0c1f
L0c20
	nop 	; 0c20
L0c21
	nop 	; 0c21
L0c22
	jmp L0c22	; 0c22
L0c25
	txs 	; 0c25
L0c26
	ldx #$07	; 0c26
L0c28
	dex 	; 0c28
L0c29
	bne L0c28	; 0c29
L0c2b
	nop	; 0c2b
	ldx $00
L0c2d
	lda #$00			; L0c2e: buffer on display, set by the interrupt
	nop
	nop
	nop
L0c34
	clc 	; 0c34
L0c35
	adc #$7a	; 0c35
L0c37
	sta $d011	; 0c37
L0c3a
	lda #$00	; 0c3a
L0c3c
	sta $d020	; 0c3c
L0c3f
	lda #$2a	; 0c3f
L0c41
	sta $fffe	; 0c41
L0c44
	lda #$0d	; 0c44
L0c46
	sta $ffff	; 0c46
L0c49
	lda $25	; 0c49
L0c4b
	eor #$ff	; 0c4b
L0c4d
	sta L0d37+1	; 0c4d
L0c50
	; 0c50
L0c53
	tax 	; 0c53
L0c54
	lda $1600,x	; 0c54
L0c57
	sta $d018	; 0c57
L0c5a
	adc #$11
	sta rd18+1		; next row, and bit 0 set
	lda L0ad8
L0c5d
	sta $7fff	; 0c5d
L0c60
	nop 	; 0c60
L0c61
	nop 	; 0c61
L0c62
	nop 	; 0c62
L0c63
	bit $00	; 0c63
L0c65
	lda #$7b	; 0c65
L0c67
	sta $d011	; 0c67
L0c6a
	lda $2a	; 0c6a
L0c6c
	cmp #$03	; 0c6c
L0c6e
	bcc L0c86	; 0c6e
L0c70
	ldx #$07	; 0c70
L0c72
	dex 	; 0c72
L0c73
	bne L0c72	; 0c73
L0c75
	nop	; 0c75
	ldx $00
L0c77
	ldx $e2	; 0c77
L0c79
	lda #$3b	; 0c79
L0c7b
	sta $d011	; 0c7b
L0c7e
	lda #$0e	; 0c7e
L0c80
	sta $d020	; 0c80
L0c83
	jmp L0cc0	; 0c83
L0c86
	ldx #$05	; 0c86
L0c88
	dex 	; 0c88
L0c89
	bne L0c88	; 0c89
L0c8b
	adc $29	; 0c8b
L0c8d
	sta $29	; 0c8d
L0c8f
	ldx L0d37+1
	inx
	stx L0d37+1
	nop
	nop
	nop
L0c99
	lda #$3b	; 0c99
L0c9b
	sta $d011	; 0c9b
L0c9e
	lda #$0e	; 0c9e
L0ca0
	sta $d020	; 0ca0
	!fill W1,$ea
L0ca3
	lda $1600,x	; 0ca3
L0ca6
	sta $d018	; 0ca6
L0ca9
	nop	; 0ca9
	lda $d011
L0cac
	adc $2a	; 0cac
L0cae
	sta $d011	; 0cae
L0cb1
	lda $1600,x
	clc
	adc #$11
	sta rd18+1		; after the $d011 write: that one has to come before cycle 12
	clc 
L0cb2
	lda $28	; 0cb2
L0cb4
	adc $20	; 0cb4
L0cb6
	sta $28	; 0cb6
L0cb8
	lda #$00	; 0cb8
L0cba
	adc $21	; 0cba
L0cbc
	sta $2a	; 0cbc
L0cbe
	ldx $e2	; 0cbe
L0cc0
	lda $21	; 0cc0
L0cc2
	cmp #$06	; 0cc2
L0cc4
	bcc L0cc9	; 0cc4
L0cc6
	jmp L0d45	; 0cc6
L0cc9
	lda $2a	; 0cc9
L0ccb
	clc 	; 0ccb
L0ccc
	adc $29	; 0ccc
L0cce
	sta $29	; 0cce
L0cd0
	sta $d012	; 0cd0
L0cd3
	sta rln+1	; 0cd3
L0ce2
	lda #<L0de8	; 0ce2
L0ce4
	sta $fffe	; 0ce4
L0ce7
	inc $d019	; 0ce7
L0cea
	pla 	; 0cea
L0ceb
	rti 	; 0ceb
	!if * > $0d00 { !error "too long before $0d00: ", * }
	!fill $0d00-*,0
L0d00
	pha 	; 0d00
L0d01
	lda $1500	; 0d01
L0d04
	bpl L0d09	; 0d04
L0d06
	jmp L0d9f	; 0d06
L0d09
	sta $d011	; 0d09
L0d0c
	clc 	; 0d0c
L0d0d
	lda $2a	; 0d0d
L0d0f
	adc $29	; 0d0f
L0d11
	sta $29	; 0d11
L0d13
	sta L0d3d+1	; 0d13
L0d16
	lda $28	; 0d16
L0d18
	adc $20	; 0d18
L0d1a
	sta $28	; 0d1a
L0d1c
	lda #$00	; 0d1c
L0d1e
	adc $21	; 0d1e
L0d20
	sta $2a	; 0d20
L0d22
	nop 	; 0d22
L0d23
	nop 	; 0d23
L0d24
	nop 	; 0d24
L0d25
	nop 	; 0d25
L0d26
	nop 	; 0d26
L0d27
	jmp L0d34	; 0d27
L0d2a
	pha 	; 0d2a
L0d2b
	lda $1500	; 0d2b
L0d2e
	bpl L0d42	; 0d2e
L0d30
	jmp L0d9f	; 0d30
L0d33
	pha 	; 0d33
L0d34
	inc L0d37+1	; 0d34
L0d37
	lda $1600	; 0d37
L0d3a
	sta $d018	; 0d3a
L0d3d
	lda $1500	; 0d3d
L0d40
	bmi L0d9f	; 0d40
L0d42
	sta $d011	; 0d42
L0d45
	lda $2a	; 0d45
L0d47
	cmp #$08	; 0d47
L0d49
	bcc L0d7f	; 0d49
L0d4b
	cmp #$0e	; 0d4b
L0d4d
	bcc L0d6b	; 0d4d
L0d4f
	sec 	; 0d4f
L0d50
	sbc #$07	; 0d50
L0d52
	sta $2a	; 0d52
L0d54
	clc 	; 0d54
L0d55
	lda #$07	; 0d55
L0d57
	adc $29	; 0d57
L0d59
	sta $29	; 0d59
L0d5b
	sta $d012	; 0d5b
L0d5e
	sta L0d2b+1	; 0d5e
L0d61
	lda #$2a	; 0d61
L0d63
	sta $fffe	; 0d63
L0d66
	inc $d019	; 0d66
L0d69
	pla 	; 0d69
L0d6a
	rti 	; 0d6a
L0d6b
	lda $29	; 0d6b
L0d6d
	adc #$06	; 0d6d
L0d6f
	sta $d012	; 0d6f
L0d72
	sta L0d01+1	; 0d72
L0d75
	lda #$00	; 0d75
L0d77
	sta $fffe	; 0d77
L0d7a
	inc $d019	; 0d7a
L0d7d
	pla 	; 0d7d
L0d7e
	rti 	; 0d7e
L0d7f
	adc $29	; 0d7f
L0d81
	sta $29	; 0d81
L0d83
	sta $d012	; 0d83
L0d86
	sta L0d3d+1	; 0d86
L0d89
	lda $28	; 0d89
L0d8b
	adc $20	; 0d8b
L0d8d
	sta $28	; 0d8d
L0d8f
	lda #$00	; 0d8f
L0d91
	adc $21	; 0d91
L0d93
	sta $2a	; 0d93
L0d95
	lda #$33	; 0d95
L0d97
	sta $fffe	; 0d97
L0d9a
	inc $d019	; 0d9a
L0d9d
	pla 	; 0d9d
L0d9e
	rti 	; 0d9e
L0d9f
	and #$7f	; 0d9f
L0da1
	sta $d011	; 0da1
L0da4
	inc $d019	; 0da4
L0da7
	pla 	; 0da7
L0da8
	rti 	; 0da8
L0da9
	pha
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
	!fill $0de8-*,0
L0de8
	pha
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
	rti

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

	!if * > $0f00 { !error "too long before $0f00: ", * }
	!fill $0f00-*,0
L0f00
	sta $0d	; 0f00
L0f02
	lda #$70	; 0f02
L0f04
	sta $d020	; 0f04
L0f07
	sta $d011	; 0f07
L0f0a
	lda #$f7	; 0f0a
L0f0c
	sta $d012	; 0f0c
L0f0f
	lda #<L0da9	; 0f0f
L0f11
	sta $fffe	; 0f11
L0f14
	lda $d012	; 0f14
L0f17
	cmp $d012	; 0f17
L0f1a
	beq L0f17	; 0f1a
L0f1c
	sec 	; 0f1c
L0f1d
	lda #$05	; 0f1d
L0f1f
	sbc #$01	; 0f1f
L0f21
	bcs L0f1f	; 0f21
L0f23
	lda $dd0d	; 0f23
L0f26
	nop	; 0f26
	lda #$00
L0f28
	sta $7fff	; 0f28
L0f2b
	sta $d015	; 0f2b
L0f2e
	lda #$19	; 0f2e
L0f30
	sta $d011	; 0f30
L0f33
	lda #$06	; 0f33
L0f35
	sta $d020	; 0f35
L0f38
	lda $0d	; 0f38
L0f3a
	rti 	; 0f3a
L0f3b
	lda sl+5
	tay
	ldx sl+4
L0f3f
	sty $20	; 0f3f
L0f41
	stx $21	; 0f41
L0f43
	jsr L10f1	; 0f43
L0f46
	ldy $20	; 0f46
L0f48
	ldx $21	; 0f48
L0f4a
	lda $24	; 0f4a
L0f4c
	jsr $11b3	; 0f4c
L0f4f
	sta $27	; 0f4f
L0f51
	stx $26	; 0f51
L0f53
	jsr $1237	; 0f53
L0f56
	rts 	; 0f56
L0f57
	jsr $0fac	; 0f57
L0f5a
	jsr L1048	; 0f5a
L0f5d
	jsr $1152	; 0f5d
L0f60
	ldy $30	; 0f60
L0f62
	ldx $31	; 0f62
L0f64
	lda $34	; 0f64
L0f66
	jsr $11b3	; 0f66
L0f69
	sta $37	; 0f69
L0f6b
	stx $36	; 0f6b
L0f6d
	lda $36	; 0f6d
L0f6f
	sta $38	; 0f6f
L0f71
	lda $35	; 0f71
L0f73
	eor #$ff	; 0f73
L0f75
	tax 	; 0f75
L0f76
	lda $31	; 0f76
L0f78
	cmp #$06	; 0f78
L0f7a
	bcc L0f85	; 0f7a
L0f7c
	sec 	; 0f7c
L0f7d
	lda $37	; 0f7d
L0f7f
	jsr $a000	; 0f7f
L0f82
	rts	; 0f82
L0f85
	sec 	; 0f85
L0f86
	ldy $36	; 0f86
L0f88
	lda $37	; 0f88
L0f8a
	jsr $a31f	; 0f8a
L0f8d
	rts	; 0f8d
	!if * > $0fa2 { !error "too long before $0fa2: ", * }
	!fill $0fa2-*,0
L0fa2
	!byte $00
L0fa3
	!byte $7f,$00,$40,$00,$00,$33,$0a,$01,$03
	*=$1048
L1048
	lda L0fa3	; 1048
L104b
	ldx L0fa2	; 104b
L104e
	sta $0b	; 104e
L1050
	lda #$02	; 1050
L1052
	dex 	; 1052
L1053
	bmi L1058	; 1053
L1055
	asl	; 1055
L1056
	bne L1052	; 1056
L1058
	asl	; 1058
L1059
	cmp $0b	; 1059
L105b
	bcc L105f	; 105b
L105d
	sbc $0b	; 105d
L105f
	rol $09	; 105f
L1061
	asl	; 1061
L1062
	cmp $0b	; 1062
L1064
	bcc L1068	; 1064
L1066
	sbc $0b	; 1066
L1068
	rol $09	; 1068
L106a
	asl	; 106a
L106b
	cmp $0b	; 106b
L106d
	bcc L1071	; 106d
L106f
	sbc $0b	; 106f
L1071
	rol $09	; 1071
L1073
	asl	; 1073
L1074
	cmp $0b	; 1074
L1076
	bcc L107a	; 1076
L1078
	sbc $0b	; 1078
L107a
	rol $09	; 107a
L107c
	asl	; 107c
L107d
	cmp $0b	; 107d
L107f
	bcc L1083	; 107f
L1081
	sbc $0b	; 1081
L1083
	rol $09	; 1083
L1085
	asl	; 1085
L1086
	cmp $0b	; 1086
L1088
	bcc L108c	; 1088
L108a
	sbc $0b	; 108a
L108c
	rol $09	; 108c
L108e
	asl	; 108e
L108f
	cmp $0b	; 108f
L1091
	bcc L1095	; 1091
L1093
	sbc $0b	; 1093
L1095
	rol $09	; 1095
L1097
	asl	; 1097
L1098
	cmp $0b	; 1098
L109a
	bcc L109e	; 109a
L109c
	sbc $0b	; 109c
L109e
	rol $09	; 109e
L10a0
	asl	; 10a0
L10a1
	cmp $0b	; 10a1
L10a3
	bcc L10a7	; 10a3
L10a5
	sbc $0b	; 10a5
L10a7
	rol $08	; 10a7
L10a9
	asl	; 10a9
L10aa
	cmp $0b	; 10aa
L10ac
	bcc L10b0	; 10ac
L10ae
	sbc $0b	; 10ae
L10b0
	rol $08	; 10b0
L10b2
	asl	; 10b2
L10b3
	cmp $0b	; 10b3
L10b5
	bcc L10b9	; 10b5
L10b7
	sbc $0b	; 10b7
L10b9
	rol $08	; 10b9
L10bb
	asl	; 10bb
L10bc
	cmp $0b	; 10bc
L10be
	bcc L10c2	; 10be
L10c0
	sbc $0b	; 10c0
L10c2
	rol $08	; 10c2
L10c4
	asl	; 10c4
L10c5
	cmp $0b	; 10c5
L10c7
	bcc L10cb	; 10c7
L10c9
	sbc $0b	; 10c9
L10cb
	rol $08	; 10cb
L10cd
	asl	; 10cd
L10ce
	cmp $0b	; 10ce
L10d0
	bcc L10d4	; 10d0
L10d2
	sbc $0b	; 10d2
L10d4
	rol $08	; 10d4
L10d6
	asl	; 10d6
L10d7
	cmp $0b	; 10d7
L10d9
	bcc L10dd	; 10d9
L10db
	sbc $0b	; 10db
L10dd
	rol $08	; 10dd
L10df
	asl	; 10df
L10e0
	cmp $0b	; 10e0
L10e2
	bcc L10e6	; 10e2
L10e4
	sbc $0b	; 10e4
L10e6
	rol $08	; 10e6
L10e8
	lda $08	; 10e8
L10ea
	sta $30	; 10ea
L10ec
	lda $09	; 10ec
L10ee
	sta $31	; 10ee
L10f0
	rts 	; 10f0
L10f1
	lda sl	; 10f1
L10f4
	sta $0c	; 10f4
L10f6
	lda #$32	; 10f6
L10f8
	sta $0b	; 10f8
L10fa
	lda #$00	; 10fa
L10fc
	lsr $0c	; 10fc
L10fe
	bcc L1102	; 10fe
L1100
	adc $0b	; 1100
L1102
	ror	; 1102
L1103
	ror $0c	; 1103
L1105
	bcc L1109	; 1105
L1107
	adc $0b	; 1107
L1109
	ror	; 1109
L110a
	ror $0c	; 110a
L110c
	bcc L1110	; 110c
L110e
	adc $0b	; 110e
L1110
	ror	; 1110
L1111
	ror $0c	; 1111
L1113
	bcc L1117	; 1113
L1115
	adc $0b	; 1115
L1117
	ror	; 1117
L1118
	ror $0c	; 1118
L111a
	bcc L111e	; 111a
L111c
	adc $0b	; 111c
L111e
	ror	; 111e
L111f
	ror $0c	; 111f
L1121
	bcc L1125	; 1121
L1123
	adc $0b	; 1123
L1125
	ror	; 1125
L1126
	ror $0c	; 1126
L1128
	bcc L112c	; 1128
L112a
	adc $0b	; 112a
L112c
	ror	; 112c
L112d
	ror $0c	; 112d
L112f
	bcc L1133	; 112f
L1131
	adc $0b	; 1131
L1133
	ror	; 1133
L1134
	ror $0c	; 1134
L1136
	ldx sl+1	; 1136
L1139
	dex 	; 1139
L113a
	bmi L1142	; 113a
L113c
	lsr	; 113c
L113d
	ror $0c	; 113d
L113f
	jmp L1139	; 113f
L1142
	jmp mtail	; 1142
	!if * > $1152 { !error "too long before $1152: ", * }
	!fill $1152-*,0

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

