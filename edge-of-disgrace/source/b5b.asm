; b5b.asm : part 0F of Edge of Disgrace side 1b (texture zoomer) for NTSC. Made by mksrc.py from the original code and ed5b.py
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
L0a00
	jmp main
	jmp wend
L0a06
	sty $e0	; 0a06
L0a08
	sta $e1	; 0a08
L0a0a
	stx $e2	; 0a0a
L0a0c
	lda #<L0a29
	sta $fffe
L0a11
	inc $d012	; 0a11
L0a14
	inc $d019	; 0a14
L0a17
	tsx 	; 0a17
L0a18
	cli 	; 0a18
L0a19
	nop 	; 0a19
L0a1a
	nop 	; 0a1a
L0a1b
	nop 	; 0a1b
L0a1c
	nop 	; 0a1c
L0a1d
	nop 	; 0a1d
L0a1e
	nop 	; 0a1e
L0a1f
	nop 	; 0a1f
L0a20
	nop 	; 0a20
L0a21
	nop 	; 0a21
L0a22
	nop 	; 0a22
L0a23
	nop 	; 0a23
L0a24
	nop 	; 0a24
L0a25
	nop 	; 0a25
L0a26
	nop
	nop
	jmp L0a26
L0a29
	txs 	; 0a29
L0a2a
	ldy #$40	; 0a2a
L0a2c
	ldx #$00	; 0a2c
L0a2e
	sty $dc04	; 0a2e
L0a31
	stx $dc05	; 0a31
L0a34
	nop	; 0a34
	ldx #$05
L0a36
	dex 	; 0a36
L0a37
	bne L0a36	; 0a37
L0a39
	ldx #$70	; 0a39
L0a3b
	lda $d012	; 0a3b
L0a3e
	stx $d011	; 0a3e
L0a41
	cmp $d012	; 0a41
L0a44
	beq L0a46	; 0a44
L0a46
	lda #$00	; 0a46
L0a48
	sta $d020	; 0a48
L0a4b
	clc 	; 0a4b
L0a4c
	lda $10	; 0a4c
L0a4e
	adc $12	; 0a4e
L0a50
	sta $13	; 0a50
L0a52
	ldy $11	; 0a52
L0a54
	ldx $2d00,y	; 0a54
L0a57
	lda $2e00,y	; 0a57
L0a5a
	stx $dd02	; 0a5a
L0a5d
	sta $d018	; 0a5d
L0a60
	tya 	; 0a60
L0a61
	adc #$00	; 0a61
L0a63
	tay 	; 0a63
L0a64
	pha 	; 0a64
L0a65
	pla 	; 0a65
L0a66
	pha 	; 0a66
L0a67
	pla 	; 0a67
L0a68
	nop 	; 0a68
L0a69
	nop	; 0a69
	ldx L1159
L0a6c
	lda #$11	; 0a6c
L0a6e
	sta $dc0e	; 0a6e
L0a71
	stx $d021	; 0a71
L0a74
	ldx #$02	; 0a74
L0a76
	lda #$10	; 0a76
L0a78
	nop	; 0a78
	stx $d020
L0a7b
	sta $d011	; 0a7b
L0a7e
	sta L0acf+1	; 0a7e
L0a81
	lda #$19	; 0a81
L0a83
sta+2 $000f	; 0a83
L0a86
	nop 	; 0a86
L0a87
	nop 	; 0a87
L0a88
	lda $dc04	; 0a88
L0a8b
	eor #$1f	; 0a8b
L0a8d
	sta L0a90+1	; 0a8d
L0a90
	bpl L0a92	; 0a90
	!if >* != >(*+13) { !error "slide crosses a page ", * }
L0a92
	lda #$a9	; 0a92
L0a94
	lda #$a9	; 0a94
L0a96
	lda #$a9	; 0a96
L0a98
	lda #$a9	; 0a98
L0a9a
	lda #$a9	; 0a9a
L0a9c
	lda $ea	; 0a9c
L0a9e
	lda $00	; 0a9e
L0aa0
	jmp L0bf8	; 0aa0
	!fill PAD0,0
L0aa3
	ldx $2d00,y	; 0aa3
L0aa6
	lda $2e00,y	; 0aa6
L0aa9
	stx $dd02	; 0aa9
L0aac
	sta $d018	; 0aac
L0aaf
	lda $13	; 0aaf
L0ab1
	adc $12	; 0ab1
L0ab3
	sta $13	; 0ab3
L0ab5
	tya 	; 0ab5
L0ab6
	adc #$00	; 0ab6
L0ab8
	tay 	; 0ab8
L0ab9
	nop	; 0ab9
	lda $dc04
L0abc
	eor #$1f	; 0abc
L0abe
	sta L0ac1+1	; 0abe
L0ac1
	bpl L0ac3	; 0ac1
	!if >* != >(*+13) { !error "slide crosses a page ", * }
L0ac3
	lda #$a9	; 0ac3
L0ac5
	lda #$a9	; 0ac5
L0ac7
	lda #$a9	; 0ac7
L0ac9
	lda #$a9	; 0ac9
L0acb
	lda #$a9	; 0acb
L0acd
	lda $ea	; 0acd
L0acf
	lda #$10	; 0acf
L0ad1
	sta $d011	; 0ad1
L0ad4
	ldx $2d00,y	; 0ad4
L0ad7
	lda $2e00,y	; 0ad7
L0ada
	stx $dd02	; 0ada
L0add
	sta $d018	; 0add
L0ae0
	lda $13	; 0ae0
L0ae2
	adc $12	; 0ae2
L0ae4
	sta $13	; 0ae4
L0ae6
	tya 	; 0ae6
L0ae7
	adc #$00	; 0ae7
L0ae9
	tay 	; 0ae9
L0aea
	nop	; 0aea
	lda $dc04
L0aed
	eor #$1f	; 0aed
L0aef
	sta L0af2+1	; 0aef
L0af2
	bpl L0af4	; 0af2
	!if >* != >(*+13) { !error "slide crosses a page ", * }
L0af4
	lda #$a9	; 0af4
L0af6
	lda #$a9	; 0af6
L0af8
	lda #$a9	; 0af8
L0afa
	lda #$a9	; 0afa
L0afc
	lda #$a9	; 0afc
L0afe
	lda $ea	; 0afe
L0b00
	nop 	; 0b00
L0b01
	nop 	; 0b01
L0b02
	nop 	; 0b02
L0b03
	ldx $2d00,y	; 0b03
L0b06
	lda $2e00,y	; 0b06
L0b09
	stx $dd02	; 0b09
L0b0c
	sta $d018	; 0b0c
L0b0f
	lda $13	; 0b0f
L0b11
	adc $12	; 0b11
L0b13
	sta $13	; 0b13
L0b15
	tya 	; 0b15
L0b16
	adc #$00	; 0b16
L0b18
	tay 	; 0b18
L0b19
	nop	; 0b19
	lda $dc04
L0b1c
	eor #$1f	; 0b1c
L0b1e
	sta L0b21+1	; 0b1e
L0b21
	bpl L0b23	; 0b21
	!if >* != >(*+13) { !error "slide crosses a page ", * }
L0b23
	lda #$a9	; 0b23
L0b25
	lda #$a9	; 0b25
L0b27
	lda #$a9	; 0b27
L0b29
	lda #$a9	; 0b29
L0b2b
	lda #$a9	; 0b2b
L0b2d
	lda $ea	; 0b2d
L0b2f
	lda $0f	; 0b2f
L0b31
	bne L0b36	; 0b31
L0b33
	jmp L0c29	; 0b33
L0b36
	ldx $2d00,y	; 0b36
L0b39
	lda $2e00,y	; 0b39
L0b3c
	stx $dd02	; 0b3c
L0b3f
	sta $d018	; 0b3f
L0b42
	lda $13	; 0b42
L0b44
	adc $12	; 0b44
L0b46
	sta $13	; 0b46
L0b48
	tya 	; 0b48
L0b49
	adc #$00	; 0b49
L0b4b
	tay 	; 0b4b
L0b4c
	nop	; 0b4c
	lda $dc04
L0b4f
	eor #$1f	; 0b4f
L0b51
	sta L0b54+1	; 0b51
L0b54
	bpl L0b56	; 0b54
	!if >* != >(*+13) { !error "slide crosses a page ", * }
L0b56
	lda #$a9	; 0b56
L0b58
	lda #$a9	; 0b58
L0b5a
	lda #$a9	; 0b5a
L0b5c
	lda #$a9	; 0b5c
L0b5e
	lda #$a9	; 0b5e
L0b60
	lda $ea	; 0b60
L0b62
	ldx $2d00,y	; 0b62
L0b65
	lda #$1f	; 0b65
L0b67
	sta $d011	; 0b67
L0b6a
	lda $2e00,y	; 0b6a
L0b6d
	stx $dd02	; 0b6d
L0b70
	sta $d018	; 0b70
L0b73
	lda $13	; 0b73
L0b75
	adc $12	; 0b75
L0b77
	sta $13	; 0b77
L0b79
	tya 	; 0b79
L0b7a
	adc #$00	; 0b7a
L0b7c
	tay 	; 0b7c
L0b7d
	nop	; 0b7d
	lda $dc04
L0b80
	eor #$1f	; 0b80
L0b82
	sta L0b85+1	; 0b82
L0b85
	bpl L0b87	; 0b85
	!if >* != >(*+13) { !error "slide crosses a page ", * }
L0b87
	lda #$a9	; 0b87
L0b89
	lda #$a9	; 0b89
L0b8b
	lda #$a9	; 0b8b
L0b8d
	lda #$a9	; 0b8d
L0b8f
	lda #$a9	; 0b8f
L0b91
	lda $ea	; 0b91
L0b93
	lda #$18	; 0b93
L0b95
	sta L0acf+1	; 0b95
L0b98
	ldx $2d00,y	; 0b98
L0b9b
	lda $2e00,y	; 0b9b
L0b9e
	stx $dd02	; 0b9e
L0ba1
	sta $d018	; 0ba1
L0ba4
	lda $13	; 0ba4
L0ba6
	adc $12	; 0ba6
L0ba8
	sta $13	; 0ba8
L0baa
	tya 	; 0baa
L0bab
	adc #$00	; 0bab
L0bad
	tay 	; 0bad
L0bae
	nop	; 0bae
	lda $dc04
L0bb1
	eor #$1f	; 0bb1
L0bb3
	sta L0bb6+1	; 0bb3
L0bb6
	bpl L0bb8	; 0bb6
	!if >* != >(*+13) { !error "slide crosses a page ", * }
L0bb8
	lda #$a9	; 0bb8
L0bba
	lda #$a9	; 0bba
L0bbc
	lda #$a9	; 0bbc
L0bbe
	lda #$a9	; 0bbe
L0bc0
	lda #$a9	; 0bc0
L0bc2
	lda $ea	; 0bc2
L0bc4
dec+2 $000f	; 0bc4
L0bc7
	ldx $2d00,y	; 0bc7
L0bca
	lda $2e00,y	; 0bca
L0bcd
	stx $dd02	; 0bcd
L0bd0
	sta $d018	; 0bd0
L0bd3
	lda $13	; 0bd3
L0bd5
	adc $12	; 0bd5
L0bd7
	sta $13	; 0bd7
L0bd9
	tya 	; 0bd9
L0bda
	adc #$00	; 0bda
L0bdc
	tay 	; 0bdc
L0bdd
	nop	; 0bdd
	lda $dc04
L0be0
	eor #$1f	; 0be0
L0be2
	sta L0be5+1	; 0be2
L0be5
	bpl L0be7	; 0be5
	!if >* != >(*+13) { !error "slide crosses a page ", * }
L0be7
	lda #$a9	; 0be7
L0be9
	lda #$a9	; 0be9
L0beb
	lda #$a9	; 0beb
L0bed
	lda #$a9	; 0bed
L0bef
	lda #$a9	; 0bef
L0bf1
	lda $ea	; 0bf1
L0bf3
	lda #$10	; 0bf3
L0bf5
	sta $d011	; 0bf5
L0bf8
	ldx $2d00,y	; 0bf8
L0bfb
	lda $2e00,y	; 0bfb
L0bfe
	stx $dd02	; 0bfe
L0c01
	sta $d018	; 0c01
L0c04
	lda $13	; 0c04
L0c06
	adc $12	; 0c06
L0c08
	sta $13	; 0c08
L0c0a
	tya 	; 0c0a
L0c0b
	adc #$00	; 0c0b
L0c0d
	tay 	; 0c0d
L0c0e
	nop	; 0c0e
	lda $dc04
L0c11
	eor #$1f	; 0c11
L0c13
	sta L0c16+1	; 0c13
L0c16
	bpl L0c18	; 0c16
	!if >* != >(*+13) { !error "slide crosses a page ", * }
L0c18
	lda #$a9	; 0c18
L0c1a
	lda #$a9	; 0c1a
L0c1c
	lda #$a9	; 0c1c
L0c1e
	lda #$a9	; 0c1e
L0c20
	lda #$a9	; 0c20
L0c22
	lda $ea	; 0c22
L0c24
	lda $00	; 0c24
L0c26
	jmp L0aa3	; 0c26
L0c29
	lda $00	; 0c29
L0c2b
	nop	; 0c2b
	lda #$00
L0c2d
	ldx #$70	; 0c2d
L0c2f
	sta $d020	; 0c2f
L0c32
	stx $d011	; 0c32
L0c35
	lda #$3c	; 0c35
L0c37
	sta $dd02	; 0c37
L0c3a
	lda #$b0	; 0c3a
L0c3c
	sta $d018	; 0c3c
L0c3f
	nop 	; 0c3f
L0c40
	lda $dc04	; 0c40
L0c43
	eor #$1f	; 0c43
L0c45
	sta L0c48+1	; 0c45
L0c48
	bpl L0c4a	; 0c48
	!if >* != >(*+13) { !error "slide crosses a page ", * }
L0c4a
	lda #$a9	; 0c4a
L0c4c
	lda #$a9	; 0c4c
L0c4e
	lda #$a9	; 0c4e
L0c50
	lda #$a9	; 0c50
L0c52
	lda #$a9	; 0c52
L0c54
	lda $ea	; 0c54
L0c56
	ldx #$06	; 0c56
L0c58
	dex 	; 0c58
L0c59
	bne L0c58	; 0c59
L0c5b
	lda #$00	; 0c5b
L0c5d
	sta $d015	; 0c5d
L0c60
	nop	; 0c60
	lda $dc04
L0c63
	eor #$1f	; 0c63
L0c65
	sta L0c68+1	; 0c65
L0c68
	bpl L0c6a	; 0c68
	!if >* != >(*+13) { !error "slide crosses a page ", * }
L0c6a
	lda #$a9	; 0c6a
L0c6c
	lda #$a9	; 0c6c
L0c6e
	lda #$a9	; 0c6e
L0c70
	lda #$a9	; 0c70
L0c72
	lda #$a9	; 0c72
L0c74
	lda $ea	; 0c74
L0c76
	lda #$0a	; 0c76
L0c78
	sta $d021	; 0c78
L0c7b
	ldx #$10	; 0c7b
L0c7d
	lda #$0a	; 0c7d
L0c7f
	stx $d011	; 0c7f
L0c82
	bit $ea	; 0c82
	sta $d020
L0c85
	lda #<L0d41
	sta $fffe
	lda #>L0d41
	sta $ffff
L0c8f
	lda #12	; 0c8f
L0c91
	sta $d012	; 0c91
L0c94
	inc $d019	; 0c94
L0c97
	lda $dc0d	; 0c97
L0c9a
	cli 	; 0c9a
L0c9b
	jsr $9000	; 0c9b
L0c9e
	jsr work	; 0c9e
L0ca7
	ldy $e0	; 0ca7
L0ca9
	lda $e1	; 0ca9
L0cab
	ldx $e2	; 0cab
L0cad
	rti 	; 0cad
	!fill PAD1,0
L0cae
	sty $e0	; 0cae
L0cb0
	sta $e1	; 0cb0
L0cb2
	stx $e2	; 0cb2
L0cb4
	sec 	; 0cb4
L0cb5
	lda #$1b	; 0cb5
L0cb7
	sbc $dc04	; 0cb7
L0cba
	sta L0cbd+1	; 0cba
L0cbd
	bpl L0cbf	; 0cbd
	!if >* != >(*+13) { !error "slide crosses a page ", * }
L0cbf
	lda #$a9	; 0cbf
L0cc1
	lda #$a9	; 0cc1
L0cc3
	lda #$a9	; 0cc3
L0cc5
	lda #$a9	; 0cc5
L0cc7
	lda #$a9	; 0cc7
L0cc9
	lda #$a9	; 0cc9
L0ccb
	lda #$a9	; 0ccb
L0ccd
	lda $ea	; 0ccd
L0ccf
	clc 	; 0ccf
L0cd0
	lda $10	; 0cd0
L0cd2
	adc $12	; 0cd2
L0cd4
	sta $13	; 0cd4
L0cd6
	ldy $11	; 0cd6
L0cd8
	ldx $2d00,y	; 0cd8
L0cdb
	lda $2e00,y	; 0cdb
L0cde
	stx L0d2d+1	; 0cde
L0ce1
	sta L0d2f+1	; 0ce1
L0ce4
	tya 	; 0ce4
L0ce5
	adc #$00	; 0ce5
L0ce7
	tay 	; 0ce7
L0ce8
	nop	; 0ce8
	sec 
L0ce9
	lda #$16	; 0ce9
L0ceb
	sbc $dc04	; 0ceb
L0cee
	sta L0cf1+1	; 0cee
L0cf1
	bpl L0cf3	; 0cf1
	!if >* != >(*+13) { !error "slide crosses a page ", * }
L0cf3
	lda #$a9	; 0cf3
L0cf5
	lda #$a9	; 0cf5
L0cf7
	lda #$a9	; 0cf7
L0cf9
	lda #$a9	; 0cf9
L0cfb
	lda #$a9	; 0cfb
L0cfd
	lda $ea	; 0cfd
L0cff
	nop 	; 0cff
L0d00
	lda #$70	; 0d00
L0d02
	sta $d011	; 0d02
L0d05
	nop	; 0d05
	sta $d020
L0d08
	nop 	; 0d08
L0d09
	nop 	; 0d09
L0d0a
	sec 	; 0d0a
L0d0b
	lda #$3f	; 0d0b
L0d0d
	sbc $dc04	; 0d0d
L0d10
	sta L0d13+1	; 0d10
L0d13
	bpl L0d15	; 0d13
	!if >* != >(*+22) { !error "slide crosses a page ", * }
L0d15
	lda #$a9	; 0d15
L0d17
	lda #$a9	; 0d17
L0d19
	lda #$a9	; 0d19
L0d1b
	lda #$a9	; 0d1b
L0d1d
	lda #$a9	; 0d1d
L0d1f
	lda #$a9	; 0d1f
L0d21
	lda #$a9	; 0d21
L0d23
	lda #$a9	; 0d23
L0d25
	lda #$a9	; 0d25
L0d27
	lda #$a9	; 0d27
L0d29
	lda #$a9	; 0d29
L0d2b
	lda $ea	; 0d2b
	nop
L0d2d
	ldx #$00	; 0d2d
L0d2f
	lda #$00	; 0d2f
L0d31
	stx $dd02	; 0d31
L0d34
	sta $d018	; 0d34
L0d37
	nop 	; 0d37
L0d38
	nop 	; 0d38
L0d39
	nop 	; 0d39
L0d3a
	nop 	; 0d3a
L0d3b
	ldx L1159	; 0d3b
L0d3e
	jmp L0a71	; 0d3e
L0d41
	pha 	; 0d41
L0d42
	txa 	; 0d42
L0d43
	pha 	; 0d43
L0d44
	tya 	; 0d44
L0d45
	pha 	; 0d45
L0d46
	jsr L1b77	; 0d46
L0d49
	lda #<L0cae
	sta $fffe
	lda #>L0cae
	sta $ffff
L0d53
	lda #$2e	; 0d53
L0d55
	sta $d012	; 0d55
L0d58
	inc $d019	; 0d58
L0d5b
	lda $dc0d	; 0d5b
L0d5e
	pla 	; 0d5e
L0d5f
	tay 	; 0d5f
L0d60
	pla 	; 0d60
L0d61
	tax 	; 0d61
L0d62
	pla 	; 0d62
L0d63
	rti 	; 0d63
L0d64
	jmp L0e13	; 0d64
L0d67
	jmp L0e3d	; 0d67
L0d6a
	pha 	; 0d6a
L0d6b
	txa 	; 0d6b
L0d6c
	pha 	; 0d6c
L0d6d
	tya 	; 0d6d
L0d6e
	pha 	; 0d6e
L0d6f
	lda $01	; 0d6f
L0d71
	pha 	; 0d71
L0d72
	lda #$35	; 0d72
L0d74
	sta $01	; 0d74
L0d76
	inc $d012	; 0d76
L0d79
	lda #<L0d8d
	sta $fffe
L0d7e
	inc $d019	; 0d7e
L0d81
	tsx 	; 0d81
L0d82
	cli 	; 0d82
L0d83
	nop 	; 0d83
L0d84
	nop 	; 0d84
L0d85
	nop 	; 0d85
L0d86
	nop 	; 0d86
L0d87
	nop 	; 0d87
L0d88
	nop 	; 0d88
L0d89
	nop 	; 0d89
L0d8a
	nop
	nop
	jmp L0d8a
L0d8d
	txs 	; 0d8d
L0d8e
	ldy #$81
	ldx #$01
L0d92
	sty $dd04	; 0d92
L0d95
	stx $dd05	; 0d95
L0d98
	lda #$f9	; 0d98
L0d9a
	sta $d012	; 0d9a
L0d9d
	lda #<L0d64
	sta $fffe
L0da2
	lda #$ff	; 0da2
L0da4
	sta $d015	; 0da4
L0da7
	lda #<L0f5e	; 0da7
L0da9
	sta L0f2b+1	; 0da9
L0dac
	nop
	nop
L0dad
	ldx #$70	; 0dad
L0daf
	lda $d012	; 0daf
L0db2
	stx $d011	; 0db2
L0db5
	cmp $d012	; 0db5
L0db8
	beq L0dba	; 0db8
L0dba
	lda #$00	; 0dba
L0dbc
	sta $d020	; 0dbc
L0dbf
	lda #$11	; 0dbf
L0dc1
	sta $dd0e	; 0dc1
L0dc4
	lda $dd0d	; 0dc4
L0dc7
	lda #$81	; 0dc7
L0dc9
	sta $dd0d	; 0dc9
L0dcc
	ldy #$03
	ldx #$01
L0dd0
	sty $dd04	; 0dd0
L0dd3
	stx $dd05	; 0dd3
L0dd6
	lda #$8f	; 0dd6
L0dd8
	sta $2ff8	; 0dd8
L0ddb
	sta $2ff9	; 0ddb
L0dde
	lda #$b2	; 0dde
L0de0
	sta $d018	; 0de0
L0de3
	lda #$03	; 0de3
L0de5
	sta $d021	; 0de5
L0de8
	lda #$03	; 0de8
L0dea
	sta $d022	; 0dea
L0ded
	lda #$03	; 0ded
L0def
	sta $d023	; 0def
L0df2
	lda #$18	; 0df2
L0df4
	sta $d011	; 0df4
L0df7
	lda #$02	; 0df7
L0df9
	sta $d020	; 0df9
L0dfc
	lda #$d9	; 0dfc
L0dfe
	sta $d001	; 0dfe
L0e01
	sta $d003	; 0e01
L0e04
	inc $d019	; 0e04
L0e07
	lda $dc0d	; 0e07
L0e0a
	pla 	; 0e0a
L0e0b
	sta $01	; 0e0b
L0e0d
	pla 	; 0e0d
L0e0e
	tay 	; 0e0e
L0e0f
	pla 	; 0e0f
L0e10
	tax 	; 0e10
L0e11
	pla 	; 0e11
L0e12
	rti 	; 0e12
L0e13
	pha 	; 0e13
L0e14
	lda $01	; 0e14
L0e16
	pha 	; 0e16
L0e17
	lda #$35	; 0e17
L0e19
	sta $01	; 0e19
L0e1b
	lda #$10	; 0e1b
L0e1d
	sta $d011	; 0e1d
L0e20
	lda #$31	; 0e20
L0e22
	sta $d001	; 0e22
L0e25
	sta $d003	; 0e25
L0e28
	lda #$fe	; 0e28
L0e2a
	sta $d012	; 0e2a
L0e2d
	lda #<L0d67
	sta $fffe
L0e32
	inc $d019	; 0e32
L0e35
	lda $dc0d	; 0e35
L0e38
	pla 	; 0e38
L0e39
	sta $01	; 0e39
L0e3b
	pla 	; 0e3b
L0e3c
	rti 	; 0e3c
L0e3d
	pha 	; 0e3d
L0e3e
	txa 	; 0e3e
L0e3f
	pha 	; 0e3f
L0e40
	tya 	; 0e40
L0e41
	pha 	; 0e41
L0e42
	lda $01	; 0e42
L0e44
	pha 	; 0e44
L0e45
	lda #$35	; 0e45
L0e47
	sta $01	; 0e47
L0e49
	lda #$7f	; 0e49
L0e4b
	sta $dd0d	; 0e4b
L0e4e
	lda #$8e	; 0e4e
L0e50
	sta $2ff8	; 0e50
L0e53
	sta $2ff9	; 0e53
L0e56
	nop 	; 0e56
L0e57
	lda #$00	; 0e57
L0e59
	sta $d020	; 0e59
L0e5c
	lda #$78	; 0e5c
L0e5e
	sta $d011	; 0e5e
L0e61
	ldx #$0f	; 0e61
L0e63
	dex 	; 0e63
L0e64
	bne L0e63	; 0e64
L0e66
	nop 	; 0e66
L0e67
	lda #$00	; 0e67
L0e69
	sta $d015	; 0e69
L0e6c
	lda #$be	; 0e6c
L0e6e
	sta $d018	; 0e6e
L0e71
	lda #$3c	; 0e71
L0e73
	sta $dd02	; 0e73
L0e76
	lda #$0a	; 0e76
L0e78
	sta $d021	; 0e78
L0e7b
	sta $d020	; 0e7b
L0e7e
	lda #$18	; 0e7e
L0e80
	sta $d011	; 0e80
L0e83
	lda #$2e	; 0e83
L0e85
	sta $d012	; 0e85
L0e88
	jsr $9000	; 0e88
L0e8b
	lda $0e	; 0e8b
L0e8d
	cmp #$01	; 0e8d
L0e8f
	bne L0ecf	; 0e8f
L0e91
	lda cnt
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
	jsr ptrs
L0ecc
	jmp L0eda	; 0ecc
L0ecf
	jsr L0f77	; 0ecf
L0ed2
	jsr L1002	; 0ed2
L0ed5
	lda #<L0d6a
	sta $fffe
L0eda
	inc $d019	; 0eda
L0edd
	lda $dc0d	; 0edd
L0ee0
	pla 	; 0ee0
L0ee1
	sta $01	; 0ee1
L0ee3
	pla 	; 0ee3
L0ee4
	tay 	; 0ee4
L0ee5
	pla 	; 0ee5
L0ee6
	tax 	; 0ee6
L0ee7
	pla 	; 0ee7
L0ee8
	rti 	; 0ee8
	!fill PAD2,0
L0f00
	jmp L0f41	; 0f00
L0f03
	pha 	; 0f03
L0f04
	lda $01	; 0f04
L0f06
	pha 	; 0f06
L0f07
	lda #$35	; 0f07
L0f09
	sta $01	; 0f09
L0f0b
	sec 	; 0f0b
L0f0c
	lda #$e5	; 0f0c
L0f0e
	sbc $dd04	; 0f0e
L0f11
	sta L0f14+1	; 0f11
L0f14
	bpl L0f16	; 0f14
	!if >* != >(*+13) { !error "slide crosses a page ", * }
L0f16
	lda #$a9	; 0f16
L0f18
	lda #$a9	; 0f18
L0f1a
	lda #$a9	; 0f1a
L0f1c
	lda #$a9	; 0f1c
L0f1e
	lda #$a9	; 0f1e
L0f20
	lda #$a5	; 0f20
L0f22
	nop 	; 0f22
L0f23
	lda $d011	; 0f23
L0f26
	ora #$07	; 0f26
L0f28
	sta $d011	; 0f28
L0f2b
	lda L0f5e	; 0f2b
L0f2e
	sta $d018	; 0f2e
L0f31
	inc L0f2b+1	; 0f31
L0f34
	lda #<L0f00
	sta $fffa
L0f39
	lda $dd0d	; 0f39
L0f3c
	pla 	; 0f3c
L0f3d
	sta $01	; 0f3d
L0f3f
	pla 	; 0f3f
L0f40
	rti 	; 0f40
L0f41
	pha 	; 0f41
L0f42
	lda $01	; 0f42
L0f44
	pha 	; 0f44
L0f45
	lda #$35	; 0f45
L0f47
	sta $01	; 0f47
L0f49
	lda $d011	; 0f49
L0f4c
	and #$78	; 0f4c
L0f4e
	sta $d011	; 0f4e
L0f51
	lda #<L0f03
	sta $fffa
L0f56
	lda $dd0d	; 0f56
L0f59
	pla 	; 0f59
L0f5a
	sta $01	; 0f5a
L0f5c
	pla 	; 0f5c
L0f5d
	rti 	; 0f5d
L0f5e
	!byte $b8,$ba,$b2,$b8,$ba,$b2,$b8,$ba,$b2,$b8,$ba,$b2,$b8,$ba,$b2,$b8,$ba,$b2,$b8,$ba,$b2,$b8,$ba,$b2
	!byte $b8
L0f77
	clc 	; 0f77
L0f78
	lda bnd	; 0f78
L0f7b
	adc #$01	; 0f7b
L0f7d
	cmp #$1e	; 0f7d
L0f7f
	bcc L0f83	; 0f7f
L0f81
	lda #$00	; 0f81
L0f83
	sta bnd	; 0f83
L0f86
	lsr	; 0f86
L0f87
	bcs L0f8b	; 0f87
L0f89
	adc #$4c	; 0f89
L0f8b
	lsr	; 0f8b
L0f8c
	bcs L0f90	; 0f8c
L0f8e
	adc #$07	; 0f8e
L0f90
	tax 	; 0f90
L0f91
	ldy #$00	; 0f91
L0f93
	lda L0fb5,x	; 0f93
L0f96
	sta $2c01,y	; 0f96
L0f99
	sta $2c10,y	; 0f99
L0f9c
	sta $2c1f,y	; 0f9c
L0f9f
	inx 	; 0f9f
L0fa0
	iny 	; 0fa0
L0fa1
	cpy #$08	; 0fa1
L0fa3
	bcc L0f93	; 0fa3
L0fa5
	lda L0fb5,x	; 0fa5
L0fa8
	sta $2c01,y	; 0fa8
L0fab
	sta $2c10,y	; 0fab
L0fae
	inx 	; 0fae
L0faf
	iny 	; 0faf
L0fb0
	cpy #$0f	; 0fb0
L0fb2
	bcc L0fa5	; 0fb2
L0fb4
	rts 	; 0fb4
L0fb5
	!byte $00,$01,$02,$03,$04,$05,$06,$07,$08,$09,$0a,$0b,$0c,$0d,$0e,$00,$01,$02,$03,$04,$05,$06,$07,$08
	!byte $09,$0a,$0b,$0c,$0d,$0e,$00,$01,$02,$03,$04,$05,$06,$07,$0f,$10,$11,$12,$13,$14,$15,$16,$17,$18
	!byte $19,$1a,$1b,$1c,$1d,$0f,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$1a,$1b,$1c,$1d,$0f,$10,$11,$12
	!byte $13,$14,$15,$16
L1001
	!byte $0c
L1002
	lda $0e	; 1002
L1004
	beq L101d	; 1004
L1006
	cmp #$03	; 1006
L1008
	beq L100b	; 1008
L100a
	rts 	; 100a
L100b
	lda L1001	; 100b
L100e
	cmp #$0d	; 100e
L1010
	bne L1015	; 1010
L1012
	inc $0e	; 1012
L1014
	rts 	; 1014
L1015
	tax 	; 1015
L1016
	inx 	; 1016
L1017
	stx L1001	; 1017
L101a
	jmp L1028	; 101a
L101d
	lda L1001	; 101d
L1020
	bne L1023	; 1020
L1022
	rts 	; 1022
L1023
	tax 	; 1023
L1024
	dex 	; 1024
L1025
	stx L1001	; 1025
L1028
	lsr	; 1028
L1029
	tay 	; 1029
L102a
	lda L103d,y	; 102a
L102d
	sta L0de3+1	; 102d
L1030
	lda L1044,y	; 1030
L1033
	sta L0de8+1	; 1033
L1036
	lda L104b,y	; 1036
L1039
	sta L0ded+1	; 1039
L103c
	rts 	; 103c
L103d
	!byte $00,$06,$0b,$04,$0e,$05,$03
L1044
	!byte $06,$0b,$04,$0e,$05,$03,$03
L104b
	!byte $0e,$0e,$05,$05,$03,$03,$03
L10c2
	sei 	; 10c2
L10c3
	lda #$3c	; 10c3
L10c5
	sta $dd02	; 10c5
L10c8
	lda #<L0f03
	sta $fffa
	lda #>L0f03
	sta $fffb
	lda #<L0d6a
	sta $fffe
	lda #>L0d6a
	sta $ffff
L10dc
	ldx #$2e	; 10dc
L10de
	lda L10fb,x	; 10de
L10e1
	sta $d000,x	; 10e1
L10e4
	dex 	; 10e4
L10e5
	bpl L10de	; 10e5
L10e7
	lda #$7f	; 10e7
L10e9
	sta $dc0d	; 10e9
L10ec
	lda $dc0d	; 10ec
L10ef
	cli 	; 10ef
L10f0
	lda #$8f	; 10f0
L10f2
	ldx #$07	; 10f2
L10f4
	sta $2ff8,x	; 10f4
L10f7
	dex 	; 10f7
L10f8
	bpl L10f4	; 10f8
L10fa
	rts 	; 10fa
L10fb
	!byte $08,$31,$50,$31,$08,$5b,$50,$5b,$08,$85,$50,$85,$08,$af,$50,$af,$aa,$18,$2e,$00,$00,$03,$d8,$ff
	!byte $be,$01,$01,$00,$ff,$00,$00,$00,$0a,$0a,$06,$0e,$00,$00,$02,$00,$00,$00,$00,$00,$00,$00,$00
L1159
	!byte $00
L115a
	!byte $80
L115b
	!byte $00
L115c
	!byte $80
L115d
	!byte $72
L115e
	!byte $ff
L115f
	!byte $00
L1495
	!byte $00,$06,$05,$03,$00,$07
L149b
	!byte $fa,$10,$25,$7a,$18,$e4
L14a1
	!byte $ff,$7f,$00,$00,$55,$00
L14a7
	!byte $00,$23,$00,$13,$00,$40
L14ad
	!byte $58,$01,$40,$01,$75,$01
L14b3
	!byte $00,$40,$54,$00,$00,$35
L14b9
	!byte $af,$01,$02,$64,$ae,$01
L14bf
	!byte $00
L14c0
	!byte $00
L14c1
	!byte $b0
L14c2
	!byte $00
L14c3
	dec L14c1	; 14c3
L14c6
	bne L152d	; 14c6
L14c8
	lda #$b0	; 14c8
L14ca
	sta L14c1	; 14ca
L14cd
	ldx L14c2	; 14cd
L14d0
	lda L1495,x	; 14d0
L14d3
	tay 	; 14d3
L14d4
	and #$01	; 14d4
L14d6
	sta L152d+1	; 14d6
L14d9
	beq L14ed	; 14d9
L14db
	lda L149b,x	; 14db
L14de
	asl	; 14de
L14df
	and #$7f	; 14df
L14e1
	sta L14bf	; 14e1
L14e4
	lda #$00	; 14e4
L14e6
	rol	; 14e6
L14e7
	sta L14c0	; 14e7
L14ea
	jmp L14f8	; 14ea
L14ed
	lda L149b,x	; 14ed
L14f0
	sta L115e	; 14f0
L14f3
	lda L14a1,x	; 14f3
L14f6
	sta $26	; 14f6
L14f8
	tya 	; 14f8
L14f9
	lsr	; 14f9
L14fa
	tay 	; 14fa
L14fb
	and #$01	; 14fb
L14fd
	sta L158a+1	; 14fd
L1500
	beq L1507	; 1500
L1502
	lda L14a7,x	; 1502
L1505
	sta $14	; 1505
L1507
	lda L14ad,x	; 1507
L150a
	sta $15	; 150a
L150c
	tya 	; 150c
L150d
	lsr	; 150d
L150e
	and #$01	; 150e
L1510
	sta L1621+1	; 1510
L1513
	beq L151a	; 1513
L1515
	lda L14b3,x	; 1515
L1518
	sta $24	; 1518
L151a
	lda L14b9,x	; 151a
L151d
	sta $25	; 151d
L151f
	cpx #$05	; 151f
L1521
	bne L1529	; 1521
L1523
	lda #2
	sta pend
L1527
	bne L152a	; 1527
L1529
	inx 	; 1529
L152a
	stx L14c2	; 152a
L152d
	lda #$01	; 152d
L152f
	beq L1560	; 152f
L1531
	ldx L14bf	; 1531
L1534
	lda $2300,x	; 1534
L1537
	sta L115e	; 1537
L153a
	sta $22	; 153a
L153c
	sta P12	; 153c
L153e
	ldy L14c0	; 153e
L1541
	bne L154e	; 1541
L1543
	cpx #$7f	; 1543
L1545
	bne L154b	; 1545
L1547
	ldy #$01	; 1547
L1549
	bne L1557	; 1549
L154b
	inx 	; 154b
L154c
	bcc L1557	; 154c
L154e
	cpx #$00	; 154e
L1550
	bne L1556	; 1550
L1552
	ldy #$00	; 1552
L1554
	beq L1557	; 1554
L1556
	dex 	; 1556
L1557
	sty L14c0	; 1557
L155a
	stx L14bf	; 155a
L155d
	jmp L1589	; 155d
L1560
	lda $26	; 1560
L1562
	asl	; 1562
L1563
	sta $27	; 1563
L1565
	bcs L1575	; 1565
L1567
	adc L115f	; 1567
L156a
	sta L115f	; 156a
L156d
	bcc L1572	; 156d
L156f
	inc L115e	; 156f
L1572
	jmp L1582	; 1572
L1575
	lda L115f	; 1575
L1578
	sbc $27	; 1578
L157a
	sta L115f	; 157a
L157d
	bcs L1582	; 157d
L157f
	dec L115e	; 157f
L1582
	lda L115e	; 1582
L1585
	sta $22	; 1585
L1587
	sta P12	; 1587
L1589
	rts 	; 1589
L158a
	lda #$00	; 158a
L158c
	beq L15ac	; 158c
L158e
	clc 	; 158e
L158f
	lda $14	; 158f
L1591
	adc $15	; 1591
L1593
	cmp #$60	; 1593
L1595
	bcc L1599	; 1595
L1597
	sbc #$60	; 1597
L1599
	sta $14	; 1599
L159b
	ldy $14	; 159b
L159d
	lda $21a0,y	; 159d
L15a0
	sta L115c	; 15a0
L15a3
	lda $22a0,y	; 15a3
L15a6
	sta L115d	; 15a6
L15a9
	jmp L15e0	; 15a9
L15ac
	lda $15	; 15ac
L15ae
	asl	; 15ae
L15af
	sta $27	; 15af
L15b1
	bcs L15ca	; 15b1
L15b3
	adc L115c	; 15b3
L15b6
	sta L115c	; 15b6
L15b9
	lda L115d	; 15b9
L15bc
	adc #$00	; 15bc
L15be
	cmp #$a0	; 15be
L15c0
	bcc L15c4	; 15c0
L15c2
	sbc #$18	; 15c2
L15c4
	sta L115d	; 15c4
L15c7
	jmp L15e0	; 15c7
L15ca
	lda L115c	; 15ca
L15cd
	sbc $27	; 15cd
L15cf
	sta L115c	; 15cf
L15d2
	lda L115d	; 15d2
L15d5
	sbc #$00	; 15d5
L15d7
	cmp #$50	; 15d7
L15d9
	bcs L15dd	; 15d9
L15db
	adc #$18	; 15db
L15dd
	sta L115d	; 15dd
L15e0
	lda P12	; 15e0
L15e2
	asl	; 15e2
L15e3
	sta P10	; 15e3
L15e5
	lda #$00	; 15e5
L15e7
	rol	; 15e7
L15e8
	sta P11	; 15e8
L15ea
	lda P12	; 15ea
L15ec
	adc P10	; 15ec
L15ee
	sta P10	; 15ee
L15f0
	lda #$00	; 15f0
L15f2
	adc P11	; 15f2
L15f4
	asl P10	; 15f4
L15f6
	rol	; 15f6
L15f7
	asl P10	; 15f7
L15f9
	rol	; 15f9
L15fa
	asl P10	; 15fa
L15fc
	rol	; 15fc
L15fd
	sta P11	; 15fd
L15ff
	lda P12	; 15ff
L1601
	adc P10	; 1601
L1603
	sta P10	; 1603
L1605
	lda #$00	; 1605
L1607
	adc P11	; 1607
L1609
	asl P10	; 1609
L160b
	rol	; 160b
L160c
	asl P10	; 160c
L160e
	rol	; 160e
L160f
	sta P11	; 160f
L1611
	sec 	; 1611
L1612
	lda L115c	; 1612
L1615
	sbc P10	; 1615
L1617
	sta P10	; 1617
L1619
	lda L115d	; 1619
L161c
	sbc P11	; 161c
L161e
	sta P11	; 161e
L1620
	rts 	; 1620
L1621
	lda #$00	; 1621
L1623
	beq L1643	; 1623
L1625
	clc 	; 1625
L1626
	lda $24	; 1626
L1628
	adc $25	; 1628
L162a
	cmp #$a0	; 162a
L162c
	bcc L1630	; 162c
L162e
	sbc #$a0	; 162e
L1630
	sta $24	; 1630
L1632
	ldx $24	; 1632
L1634
	lda $2100,x	; 1634
L1637
	sta L115a	; 1637
L163a
	lda $2200,x	; 163a
L163d
	sta L115b	; 163d
L1640
	jmp L1677	; 1640
L1643
	lda $25	; 1643
L1645
	asl	; 1645
L1646
	sta $27	; 1646
L1648
	bcs L1661	; 1648
L164a
	adc L115a	; 164a
L164d
	sta L115a	; 164d
L1650
	lda L115b	; 1650
L1653
	adc #$00	; 1653
L1655
	cmp #$80	; 1655
L1657
	bcc L165b	; 1657
L1659
	sbc #$1e	; 1659
L165b
	sta L115b	; 165b
L165e
	jmp L1677	; 165e
L1661
	lda L115a	; 1661
L1664
	sbc $27	; 1664
L1666
	sta L115a	; 1666
L1669
	lda L115b	; 1669
L166c
	sbc #$00	; 166c
L166e
	cmp #$50	; 166e
L1670
	bcs L1674	; 1670
L1672
	adc #$1e	; 1672
L1674
	sta L115b	; 1674
L1677
	lda $22	; 1677
L1679
	asl	; 1679
L167a
	sta P20	; 167a
L167c
	lda #$00	; 167c
L167e
	rol	; 167e
L167f
	sta P21	; 167f
L1681
	asl P20	; 1681
L1683
	rol P21	; 1683
L1685
	lda $22	; 1685
L1687
	adc P20	; 1687
L1689
	sta P20	; 1689
L168b
	lda #$00	; 168b
L168d
	adc P21	; 168d
L168f
	asl P20	; 168f
L1691
	rol	; 1691
L1692
	asl P20	; 1692
L1694
	rol	; 1694
L1695
	asl P20	; 1695
L1697
	rol	; 1697
L1698
	asl P20	; 1698
L169a
	rol	; 169a
L169b
	sta P21	; 169b
L169d
	sec 	; 169d
L169e
	lda L115a	; 169e
L16a1
	sbc P20	; 16a1
L16a3
	sta P20	; 16a3
L16a5
	lda L115b	; 16a5
L16a8
	sbc P21	; 16a8
L16aa
	sta P21	; 16aa
	rts
L1b74
	!byte $00
L1b75
	!byte $e1
L1b76
	!byte $00
L1b77
	lda $9f3d
	cmp #5
	bne +
	lda bon
	sta $d015
	rts
+
	lda L1b74
L1b7a
	cmp #$01	; 1b7a
L1b7c
	bcc L1b87	; 1b7c
L1b7e
	beq L1ba3	; 1b7e
L1b80
	cmp #$03	; 1b80
L1b82
	bcc L1ba3	; 1b82
L1b84
	beq L1bb9	; 1b84
L1b86
	rts 	; 1b86
L1b87
	dec L1b75	; 1b87
L1b8a
	bne L1b94	; 1b8a
L1b8c
	lda #$20	; 1b8c
L1b8e
	sta L1b75	; 1b8e
L1b91
	inc L1b76	; 1b91
L1b94
	ldx L1b76	; 1b94
L1b97
	lda L1ce0,x	; 1b97
L1b9a
	cpx #$08	; 1b9a
L1b9c
	bne L1bd4	; 1b9c
L1b9e
	inc L1b74	; 1b9e
L1ba1
	bne L1bd4	; 1ba1
L1ba3
	inc L1b75	; 1ba3
L1ba6
	lda L1b75	; 1ba6
L1ba9
	cmp #$12	; 1ba9
L1bab
	bne L1bb0	; 1bab
L1bad
	inc L1b74	; 1bad
L1bb0
	lda #$01	; 1bb0
L1bb2
	sta L1bec+1	; 1bb2
L1bb5
	lda #$ff	; 1bb5
L1bb7
	bne L1bd4	; 1bb7
L1bb9
	dec L1b75	; 1bb9
L1bbc
	bne L1bc6	; 1bbc
L1bbe
	lda #$02	; 1bbe
L1bc0
	sta L1b75	; 1bc0
L1bc3
	dec L1b76	; 1bc3
L1bc6
	ldx L1b76	; 1bc6
L1bc9
	bne L1bce	; 1bc9
L1bcb
	inc L1b74	; 1bcb
L1bce
	lda L1ce0,x	; 1bce
L1bd1
	jmp L1bd4	; 1bd1
L1bd4
	sta bon
	sta $d015
L1bd7
	sta $d01d	; 1bd7
L1bda
	lda #$0d	; 1bda
L1bdc
	sta $d026	; 1bdc
L1bdf
	; 1bdf
L1be9
	clc 	; 1be9
L1bea
	lda #$30	; 1bea
L1bec
	adc #$00	; 1bec
L1bee
	cmp #$60	; 1bee
L1bf0
	bcc L1bf4	; 1bf0
L1bf2
	sbc #$60	; 1bf2
L1bf4
	sta L1bea+1	; 1bf4
L1bf7
	tax 	; 1bf7
L1bf8
	lda $22a0,x	; 1bf8
L1bfb
	sec 	; 1bfb
L1bfc
	sbc #$25	; 1bfc
L1bfe
	sta $0d	; 1bfe
L1c00
	lda #$00	; 1c00
L1c02
	inc L1c00+1	; 1c02
L1c05
	and #$1f	; 1c05
L1c07
	sta bi
	lda #0
	sta msb
	+ball $1da0,0,3,7,4
	+ball $1dc0,1,5,6,2
	+ball $1d80,2,1,5,6
	+ball $1de0,3,7,4,0
	lda msb
	sta $d010
L1c92
	lda #$00	; 1c92
L1c94
	eor #$01	; 1c94
L1c96
	sta L1c92+1	; 1c96
L1c99
	tax 	; 1c99
L1c9a
	lda L1ce9,x
	pha
	lda L1ceb,x
	tax
	pla
	jmp ptrs
L1cb1
	rts 	; 1cb1
L1cb2
	tay 	; 1cb2
L1cb3
	clc 	; 1cb3
L1cb4
	adc $0d	; 1cb4
L1cb6
	tax 	; 1cb6
L1cb7
	tya 	; 1cb7
L1cb8
	sec 	; 1cb8
L1cb9
	sbc $0d	; 1cb9
L1cbb
	bcs L1cbf	; 1cbb
L1cbd
	eor #$ff	; 1cbd
L1cbf
	tay 	; 1cbf
L1cc0
	sec 	; 1cc0
L1cc1
	lda $1e00,x	; 1cc1
L1cc4
	sbc $1e00,y	; 1cc4
L1cc7
	lda $1f00,x	; 1cc7
L1cca
	sbc $1f00,y	; 1cca
L1ccd
	eor #$7f	; 1ccd
L1ccf
	rts 	; 1ccf
L1ce0
	!byte $00,$04,$05,$07,$0f,$2f,$af,$ef,$ff
L1ce9
	!byte $93,$97
L1ceb
	!byte $1e,$3e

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


	!if >L0d6a != >L0d64 or >L0d67 != >L0d64 or >L0d8d != >L0d64 { !error "interrupt entries in different pages" }
	!if >L0f00 != >L0f03 { !error "NMI entries in different pages" }
	!if >L0f5e != >(L0f5e+24) { !error "table crosses a page" }
	!if * > COL { !error "code reaches the columns ", * }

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

L126e
	ldy #$00	; 126e
L1270
	lda L1287,y	; 1270
L1273
	sta $2e00,x	; 1273
L1276
	lda L129f,y	; 1276
L1279
	sta $2d00,x	; 1279
L127c
	iny 	; 127c
L127d
	cpy #$18	; 127d
L127f
	bcc L1283	; 127f
L1281
	ldy #$00	; 1281
L1283
	inx 	; 1283
L1284
	bne L1270	; 1284
L1286
	rts 	; 1286
L1287
	!byte $bc,$be,$b0,$b2,$b4,$b6,$b8,$ba,$bc,$be,$b0,$b2,$b8,$ba,$bc,$be,$b0,$b2,$b4,$b6,$b8,$ba,$bc,$be
L129f
	!byte $3c,$3c,$3d,$3d,$3d,$3d,$3d,$3d,$3d,$3d,$3e,$3e,$3e,$3e,$3e,$3e,$3f,$3f,$3f,$3f,$3f,$3f,$3f,$3f
L12b7
	lda #$00	; 12b7
L12b9
	sta $04	; 12b9
L12bb
	ldy $09	; 12bb
L12bd
	lda ($04),y	; 12bd
L12bf
	sta $0a	; 12bf
L12c1
	ldy #$03	; 12c1
L12c3
	lda #$00	; 12c3
L12c5
	asl $0a	; 12c5
L12c7
	rol	; 12c7
L12c8
	asl $0a	; 12c8
L12ca
	rol	; 12ca
L12cb
	sta $0b	; 12cb
L12cd
	asl	; 12cd
L12ce
	asl	; 12ce
L12cf
	ora $0b	; 12cf
L12d1
	sta $0b	; 12d1
L12d3
	asl	; 12d3
L12d4
	asl	; 12d4
L12d5
	asl	; 12d5
L12d6
	asl	; 12d6
L12d7
	ora $0b	; 12d7
L12d9
	sta $5e,x	; 12d9
L12db
	inx 	; 12db
L12dc
	dey 	; 12dc
L12dd
	bpl L12c3	; 12dd
L12df
	clc 	; 12df
L12e0
	lda #$18	; 12e0
L12e2
	adc $04	; 12e2
L12e4
	sta $04	; 12e4
L12e6
	cmp #$c0	; 12e6
L12e8
	bcc L12bb	; 12e8
L12ea
	inx 	; 12ea
L12eb
	rts 	; 12eb
L12ec
	lda #$00	; 12ec
L12ee
	sta $09	; 12ee
L12f0
	ldx #$00	; 12f0
L12f2
	lda #$24	; 12f2
L12f4
	sta $05	; 12f4
L12f6
	jsr L12b7	; 12f6
L12f9
	lda #$25	; 12f9
L12fb
	sta $05	; 12fb
L12fd
	jsr L12b7	; 12fd
L1300
	ldx #$1d	; 1300
L1302
	lda $5e,x	; 1302
L1304
	tay 	; 1304
L1305
	and #$33	; 1305
L1307
	sta $0a	; 1307
L1309
	tya 	; 1309
L130a
	and #$cc	; 130a
L130c
	sta $0b	; 130c
L130e
	lda $7f,x	; 130e
L1310
	tay 	; 1310
L1311
	and #$cc	; 1311
L1313
	ora $0a	; 1313
L1315
	sta $5e,x	; 1315
L1317
	tya 	; 1317
L1318
	and #$33	; 1318
L131a
	ora $0b	; 131a
L131c
	sta $7f,x	; 131c
L131e
	dex 	; 131e
L131f
	bpl L1302	; 131f
L1321
	lda $5e	; 1321
L1323
	sta $7c	; 1323
L1325
	lda $5f	; 1325
L1327
	sta $7d	; 1327
L1329
	lda $60	; 1329
L132b
	sta $7e	; 132b
L132d
	lda $7f	; 132d
L132f
	sta $9d	; 132f
L1331
	lda $80	; 1331
L1333
	sta $9e	; 1333
L1335
	lda $81	; 1335
L1337
	sta $9f	; 1337
L1339
	lda #$00	; 1339
L133b
	sta $04	; 133b
L133d
	lda $09	; 133d
L133f
	asl	; 133f
L1340
	asl	; 1340
L1341
	asl	; 1341
L1342
	adc #$30	; 1342
L1344
	cmp #$90	; 1344
L1346
	bcc L134b	; 1346
L1348
	clc 	; 1348
L1349
	adc #$10	; 1349
L134b
	sta $05	; 134b
L134d
	lda #$00	; 134d
L134f
	sta $08	; 134f
L1351
	ldx $08	; 1351
L1353
	lda $5e,x	; 1353
L1355
	ldy #$00	; 1355
L1357
	sta ($04),y	; 1357
L1359
	and #$fc	; 1359
L135b
	sta $0a	; 135b
L135d
	lda $5f,x	; 135d
L135f
	and #$03	; 135f
L1361
	ora $0a	; 1361
L1363
	ldy #$08	; 1363
L1365
	sta ($04),y	; 1365
L1367
	and #$f0	; 1367
L1369
	sta $0a	; 1369
L136b
	lda $5f,x	; 136b
L136d
	and #$0f	; 136d
L136f
	ora $0a	; 136f
L1371
	ldy #$10	; 1371
L1373
	sta ($04),y	; 1373
L1375
	and #$fc	; 1375
L1377
	sta $0a	; 1377
L1379
	lda $60,x	; 1379
L137b
	and #$03	; 137b
L137d
	ora $0a	; 137d
L137f
	ldy #$18	; 137f
L1381
	sta ($04),y	; 1381
L1383
	and #$c0	; 1383
L1385
	sta $0a	; 1385
L1387
	lda $5f,x	; 1387
L1389
	and #$3f	; 1389
L138b
	ora $0a	; 138b
L138d
	ldy #$20	; 138d
L138f
	sta ($04),y	; 138f
L1391
	and #$fc	; 1391
L1393
	sta $0a	; 1393
L1395
	lda $60,x	; 1395
L1397
	and #$03	; 1397
L1399
	ora $0a	; 1399
L139b
	ldy #$28	; 139b
L139d
	sta ($04),y	; 139d
L139f
	and #$f0	; 139f
L13a1
	sta $0a	; 13a1
L13a3
	lda $60,x	; 13a3
L13a5
	and #$0f	; 13a5
L13a7
	ora $0a	; 13a7
L13a9
	ldy #$30	; 13a9
L13ab
	sta ($04),y	; 13ab
L13ad
	and #$fc	; 13ad
L13af
	sta $0a	; 13af
L13b1
	lda $61,x	; 13b1
L13b3
	and #$03	; 13b3
L13b5
	ora $0a	; 13b5
L13b7
	ldy #$38	; 13b7
L13b9
	sta ($04),y	; 13b9
L13bb
	clc 	; 13bb
L13bc
	txa 	; 13bc
L13bd
	adc #$21	; 13bd
L13bf
	tax 	; 13bf
L13c0
	inc $04	; 13c0
L13c2
	lda $04	; 13c2
L13c4
	and #$3f	; 13c4
L13c6
	cmp #$02	; 13c6
L13c8
	bcs L13cd	; 13c8
L13ca
	jmp L1353	; 13ca
L13cd
	clc 	; 13cd
L13ce
	lda #$3e	; 13ce
L13d0
	adc $04	; 13d0
L13d2
	sta $04	; 13d2
L13d4
	bcc L13d8	; 13d4
L13d6
	inc $05	; 13d6
L13d8
	inc $08	; 13d8
L13da
	lda $08	; 13da
L13dc
	cmp #$1e	; 13dc
L13de
	bcs L13e3	; 13de
L13e0
	jmp L1351	; 13e0
L13e3
	inc $09	; 13e3
L13e5
	lda $09	; 13e5
L13e7
	cmp #$18	; 13e7
L13e9
	bcs L13ee	; 13e9
L13eb
	jmp L12f0	; 13eb
L13ee
	lda #$00	; 13ee
L13f0
	sta $04	; 13f0
L13f2
	lda #$30	; 13f2
L13f4
	sta $05	; 13f4
L13f6
	lda #$00	; 13f6
L13f8
	sta $08	; 13f8
L13fa
	ldx #$00	; 13fa
L13fc
	ldy #$00	; 13fc
L13fe
	lda ($04),y	; 13fe
L1400
	ldy #$02	; 1400
L1402
	sta ($04),y	; 1402
L1404
	ldy #$04	; 1404
L1406
	sta ($04),y	; 1406
L1408
	ldy #$06	; 1408
L140a
	sta ($04),y	; 140a
L140c
	ldy #$01	; 140c
L140e
	lda ($04),y	; 140e
L1410
	ldy #$03	; 1410
L1412
	sta ($04),y	; 1412
L1414
	ldy #$05	; 1414
L1416
	sta ($04),y	; 1416
L1418
	ldy #$07	; 1418
L141a
	sta ($04),y	; 141a
L141c
	clc 	; 141c
L141d
	lda #$08	; 141d
L141f
	adc $04	; 141f
L1421
	sta $04	; 1421
L1423
	bcc L1427	; 1423
L1425
	inc $05	; 1425
L1427
	inx 	; 1427
L1428
	cpx #$f0	; 1428
L142a
	bcc L13fc	; 142a
L142c
	lda #$00	; 142c
L142e
	sta $04	; 142e
L1430
	inc $05	; 1430
L1432
	lda $05	; 1432
L1434
	cmp #$90	; 1434
L1436
	bne L143a	; 1436
L1438
	lda #$a0	; 1438
L143a
	sta $05	; 143a
L143c
	inc $08	; 143c
L143e
	lda $08	; 143e
L1440
	cmp #$18	; 1440
L1442
	bcc L13fa	; 1442
L1444
	lda #$c0	; 1444
L1446
	sta $04	; 1446
L1448
	lda #$37	; 1448
L144a
	sta $05	; 144a
L144c
	ldx #$17	; 144c
L144e
	ldy #$00	; 144e
L1450
	lda #$fc	; 1450
L1452
	sta ($04),y	; 1452
L1454
	iny 	; 1454
L1455
	sta ($04),y	; 1455
L1457
	iny 	; 1457
L1458
	sta ($04),y	; 1458
L145a
	iny 	; 145a
L145b
	sta ($04),y	; 145b
L145d
	iny 	; 145d
L145e
	sta ($04),y	; 145e
L1460
	iny 	; 1460
L1461
	sta ($04),y	; 1461
L1463
	iny 	; 1463
L1464
	sta ($04),y	; 1464
L1466
	iny 	; 1466
L1467
	sta ($04),y	; 1467
L1469
	iny 	; 1469
L146a
	lda #$3f	; 146a
L146c
	sta ($04),y	; 146c
L146e
	iny 	; 146e
L146f
	sta ($04),y	; 146f
L1471
	iny 	; 1471
L1472
	sta ($04),y	; 1472
L1474
	iny 	; 1474
L1475
	sta ($04),y	; 1475
L1477
	iny 	; 1477
L1478
	sta ($04),y	; 1478
L147a
	iny 	; 147a
L147b
	sta ($04),y	; 147b
L147d
	iny 	; 147d
L147e
	sta ($04),y	; 147e
L1480
	iny 	; 1480
L1481
	sta ($04),y	; 1481
L1483
	iny 	; 1483
L1484
	clc 	; 1484
L1485
	lda $05	; 1485
L1487
	adc #$08	; 1487
L1489
	cmp #$97	; 1489
L148b
	bne L148f	; 148b
L148d
	lda #$a7	; 148d
L148f
	sta $05	; 148f
L1491
	dex 	; 1491
L1492
	bpl L144e	; 1492
L1494
	rts 	; 1494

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

