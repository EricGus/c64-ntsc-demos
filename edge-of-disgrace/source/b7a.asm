; b7a.asm : part 14 of side 1b, NTSC version (made by mksrc.py from ed14.py)
; box that shakes and falls out of the picture
	!cpu 6510
	!to "p14.bin",plain
	*=$e000
FIRST=$10			; first interrupt: NTSC shows lines 0-12 at the bottom of the screen
Le000
	!byte $55,$55,$55,$55,$55,$55,$55,$55,$d5,$d5,$d5,$d5,$d5,$d5,$d5,$d5,$35,$35,$35,$35,$35,$35,$35,$35
	!byte $0d,$0d,$0d,$0d,$0d,$0d,$0d,$0d,$03,$03,$03,$03,$03,$03,$03,$03,$57,$57,$57,$57,$57,$57,$57,$57
	!byte $5c,$5c,$5c,$5c,$5c,$5c,$5c,$5c,$70,$70,$70,$70,$70,$70,$70,$70,$c0,$c0,$c0,$c0,$c0,$c0,$c0,$c0
	!byte $ff,$ff,$55,$55,$55,$55,$55,$55,$55,$55,$55,$55,$55,$55,$ff,$ff,$ff,$ff,$d5,$d5,$d5,$d5,$d5,$d5
	!byte $ff,$ff,$57,$57,$57,$57,$57,$57,$d5,$d5,$d5,$d5,$d5,$d5,$ff,$ff,$57,$57,$57,$57,$57,$57,$ff,$ff
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
Le400
	!byte $04
Le401
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
Le427
	!byte $08,$04,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08,$04,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$08,$04,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $08,$04,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08
Le4c8
	!byte $04,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08,$04,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$08,$04,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08
	!byte $04,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08,$04,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$08
Le590
	!byte $04,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08,$04,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$08,$04,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08
	!byte $04,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08,$04,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$08
Le658
	!byte $04,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08,$04,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$08,$04,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08
	!byte $04,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08,$04,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$08
Le720
	!byte $04,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08,$04,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$08,$04,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08
	!byte $04,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$08
Le7c0
	!byte $04
Le7c1
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
Le7e7
	!byte $08,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
Le900
	jmp Le906	; e900
Le903
	jmp Le953	; e903
Le906
	ldx #$00	; e906
Le908
	lda #$08	; e908
Le90a
	sta $d800,x	; e90a
Le90d
	sta $d900,x	; e90d
Le910
	sta $da00,x	; e910
Le913
	sta $db00,x	; e913
Le916
	inx 	; e916
Le917
	bne Le90a	; e917
Le919
	bit $d011	; e919
Le91c
	bmi Le919	; e91c
Le91e
	bit $d011	; e91e
Le921
	bpl Le91e	; e921
Le923
	sei 	; e923
Le924
	lda #$00	; e924
Le926
	sta $dd0e	; e926
Le929
	lda #$7f	; e929
Le92b
	sta $dc0d	; e92b
Le92e
	sta $dd0d	; e92e
Le931
	lda $dc0d	; e931
Le934
	lda $dd0d	; e934
Le937
	lda #$3f	; e937
Le939
	sta $dd02	; e939
Le93c
	lda #$00	; e93c
Le93e
	sta $fffe	; e93e
Le941
	lda #$ea	; e941
Le943
	sta $ffff	; e943
Le946
	ldx #$2e	; e946
Le948
	lda Le95a,x	; e948
Le94b
	sta $d000,x	; e94b
Le94e
	dex 	; e94e
Le94f
	bpl Le948	; e94f
Le951
	lda #FIRST
	sta $d012
	cli 
Le952
	rts 	; e952
Le953
	lda Le959	; e953
Le956
	beq Le953	; e956
Le958
	rts 	; e958
Le959
	!byte $00
Le95a
	!byte $00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$1b,$00,$00,$00,$00,$d8,$00
	!byte $98,$01,$01,$00,$00,$00,$00,$00,$06,$06,$04,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00

c1	!byte 0			; bottom edge: color of the two lines, color below
c2	!byte 6
bottom	clc
	adc #$f8
	bcc +
	cmp #7
	bcc +
parked	lda Lec7a
	sta c1
	sta c2
	lda #2
+	sta Lec76
	rts
second	bcc +			; second edge: line 256 or more?
	lda Lec79
	sta c1
	sta c2
	lda #2
	sta Lec75
	lda #9
	sta next+1
+	lda Lec74			; first edge comes after the first interrupt
	cmp #FIRST+4
	bcs +
	lda #FIRST+4
	sta Lec74
+	rts
gone	lda Lec7a			; first edge below line 256: everything has its color
	sta c1
	sta c2
	lda #2
	sta Lec74
	rts

	!if * > $ea00 { !error "too long before $ea00: ", * }
	!fill $ea00-*,0
Lea00
	jmp Lea0c	; ea00
Lea03
	jmp Lea82	; ea03
Lea06
	jmp Lead0	; ea06
Lea09
	jmp Leb19	; ea09
Lea0c
	pha 	; ea0c
Lea0d
	lda $01	; ea0d
Lea0f
	pha 	; ea0f
Lea10
	lda #$35	; ea10
Lea12
	sta $01	; ea12
Lea14
	lda Lec7b	; ea14
Lea17
	sta $d022	; ea17
Lea1a
	lda Lec78	; ea1a
Lea1d
	sta $d016	; ea1d
Lea20
	lda Lecac	; ea20
Lea23
	beq Lea43	; ea23
Lea25
	lda Lec74	; ea25
Lea28
	sta $d012	; ea28
Lea2b
	lda #$9b	; ea2b
Lea2d
	sta $d011	; ea2d
Lea30
	lda Lec7a	; ea30
Lea33
	sta $d020	; ea33
Lea36
	sta $d021	; ea36
Lea39
	lda #$98	; ea39
Lea3b
	sta $d018	; ea3b
Lea3e
	lda #$09	; ea3e
Lea40
	jmp Lea74	; ea40
Lea43
	lda Lec74	; ea43
Lea46
	beq Lea5e	; ea46
Lea48
	sta $d012	; ea48
Lea4b
	lda Lec7a	; ea4b
Lea4e
	sta $d020	; ea4e
Lea51
	sta $d021	; ea51
Lea54
	lda #$98	; ea54
Lea56
	sta $d018	; ea56
Lea59
	lda #$03	; ea59
Lea5b
	jmp Lea74	; ea5b
Lea5e
	lda Lec75	; ea5e
Lea61
	sta $d012	; ea61
Lea64
	lda Lec79	; ea64
Lea67
	sta $d020	; ea67
Lea6a
	sta $d021	; ea6a
Lea6d
	lda #$9a	; ea6d
Lea6f
	sta $d018	; ea6f
Lea72
	lda #$06	; ea72
Lea74
	sta $fffe	; ea74
Lea77
	inc $d019	; ea77
Lea7a
	lda $dc0d	; ea7a
Lea7d
	pla 	; ea7d
Lea7e
	sta $01	; ea7e
Lea80
	pla 	; ea80
Lea81
	rti 	; ea81
Lea82
	pha 	; ea82
Lea83
	lda $01	; ea83
Lea85
	pha 	; ea85
Lea86
	lda #$35	; ea86
Lea88
	sta $01	; ea88
Lea8a
	sec 	; ea8a
Lea8b
	lda #$04	; ea8b
Lea8d
	sbc #$01	; ea8d
Lea8f
	bcs Lea8d	; ea8f
Lea91
	nop	; ea91
	nop 
Lea92
	lda #$9a	; ea92
Lea94
	sta $d018	; ea94
Lea97
	lda #$00	; ea97
Lea99
	sta $d020	; ea99
Lea9c
	sta $d021	; ea9c
Lea9f
	sec 	; ea9f
Leaa0
	lda #$14	; eaa0
Leaa2
	sbc #$01	; eaa2
Leaa4
	bcs Leaa2	; eaa4
Leaa6
	nop
	nop
	lda Lec79
Leaa9
	sta $d020	; eaa9
Leaac
	sta $d021	; eaac
Leaaf
	lda Lec75	; eaaf
Leab2
	sta $d012	; eab2
Leab5
	cmp #$30	; eab5
Leab7
	lda #$1b	; eab7
Leab9
	bcs Leabd	; eab9
Leabb
	ora #$80	; eabb
Leabd
	sta $d011	; eabd
Leac0
next	lda #6	; eac0
Leac2
	sta $fffe	; eac2
Leac5
	inc $d019	; eac5
Leac8
	lda $dc0d	; eac8
Leacb
	pla 	; eacb
Leacc
	sta $01	; eacc
Leace
	pla 	; eace
Leacf
	rti 	; eacf
Lead0
	pha 	; ead0
Lead1
	lda $01	; ead1
Lead3
	pha 	; ead3
Lead4
	lda #$35	; ead4
Lead6
	sta $01	; ead6
Lead8
	sec 	; ead8
Lead9
	lda #$05	; ead9
Leadb
	sbc #$01	; eadb
Leadd
	bcs Leadb	; eadd
Leadf
	nop	; eadf
	lda #$00
Leae1
	sta $d020	; eae1
Leae4
	sta $d021	; eae4
Leae7
	sec 	; eae7
Leae8
	lda #$14	; eae8
Leaea
	sbc #$01	; eaea
Leaec
	bcs Leaea	; eaec
Leaee
	nop
	nop
	lda #$98
Leaf0
	sta $d018	; eaf0
Leaf3
	lda Lec7a	; eaf3
Leaf6
	sta $d020	; eaf6
Leaf9
	sta $d021	; eaf9
Leafc
	lda Lec76	; eafc
Leaff
	sta $d012	; eaff
Leb02
	bmi Leb09	; eb02
Leb04
	lda #$9b	; eb04
Leb06
	sta $d011	; eb06
Leb09
	lda #$09	; eb09
Leb0b
	sta $fffe	; eb0b
Leb0e
	inc $d019	; eb0e
Leb11
	lda $dc0d	; eb11
Leb14
	pla 	; eb14
Leb15
	sta $01	; eb15
Leb17
	pla 	; eb17
Leb18
	rti 	; eb18
Leb19
	pha 	; eb19
Leb1a
	txa 	; eb1a
Leb1b
	pha 	; eb1b
Leb1c
	tya 	; eb1c
Leb1d
	pha 	; eb1d
Leb1e
	lda $01	; eb1e
Leb20
	pha 	; eb20
Leb21
	lda #$35	; eb21
Leb23
	sta $01	; eb23
Leb25
	sec 	; eb25
Leb26
	lda #$02	; eb26
Leb28
	sbc #$01	; eb28
Leb2a
	bcs Leb28	; eb2a
Leb2c
	lda #$9a	; eb2c
Leb2e
	sta $d018	; eb2e
Leb31
	lda c1	; eb31
Leb33
	sta $d020	; eb33
Leb36
	sta $d021	; eb36
Leb39
	sec 	; eb39
Leb3a
	lda #$15	; eb3a
Leb3c
	sbc #$01	; eb3c
Leb3e
	bcs Leb3c	; eb3e
Leb40
	nop
	nop
	lda c2
Leb43
	sta $d020	; eb43
Leb46
	sta $d021	; eb46
Leb49
	lda $9f3d
	beq nomove
fall	lda Lecad
Leb4c
	jsr Leb71	; eb4c
Leb4f
nomove
	lda #FIRST
Leb51
	sta $d012	; eb51
Leb54
	lda #$1b	; eb54
Leb56
	sta $d011	; eb56
Leb59
	lda #$00	; eb59
Leb5b
	sta $fffe	; eb5b
Leb5e
	inc $d019	; eb5e
Leb61
	lda $dc0d	; eb61
Leb64
	cli 	; eb64
Leb65
	jsr $9000	; eb65
Leb68
	pla 	; eb68
Leb69
	sta $01	; eb69
Leb6b
	pla 	; eb6b
Leb6c
	tay 	; eb6c
Leb6d
	pla 	; eb6d
Leb6e
	tax 	; eb6e
Leb6f
	pla 	; eb6f
Leb70
	rti 	; eb70
Leb71
	ldx Lec73	; eb71
Leb74
	inc Lec73	; eb74
Leb77
	cpx #$24	; eb77
Leb79
	bcc Leba6	; eb79
Leb7b
	lda #$ad	; eb7b
Leb7d
	sta Leb4c	; eb7d
Leb80
	lda #$20	; eb80
Leb82
	sta fall	; eb82
Leb85
	ldx #$25	; eb85
Leb87
	lda #$09	; eb87
Leb89
	sta Le401,x	; eb89
Leb8c
	lda #$0a	; eb8c
Leb8e
	sta Le7c1,x	; eb8e
Leb91
	dex 	; eb91
Leb92
	bpl Leb87	; eb92
Leb94
	ldx #$0b	; eb94
Leb96
	stx Le400	; eb96
Leb99
	inx 	; eb99
Leb9a
	stx Le427	; eb9a
Leb9d
	inx 	; eb9d
Leb9e
	stx Le7c0	; eb9e
Leba1
	inx 	; eba1
Leba2
	stx Le7e7	; eba2
Leba5
	rts 	; eba5
Leba6
	lda Lec2b,x	; eba6
Leba9
	lsr	; eba9
Lebaa
	lsr	; ebaa
Lebab
	lsr	; ebab
Lebac
	lsr	; ebac
Lebad
	tay 	; ebad
Lebae
	clc 	; ebae
Lebaf
	adc #$30	; ebaf
Lebb1
	cmp #$33	; ebb1
Lebb3
	bne Lebb7	; ebb3
Lebb5
	sbc #$01	; ebb5
Lebb7
	sta Lec75	; ebb7
Lebba
	lda Lec8c,y	; ebba
Lebbd
	sta Lead9+1	; ebbd
Lebc0
	lda Lec94,y	; ebc0
Lebc3
	sta Leae8+1	; ebc3
Lebc6
	lda Lec2b,x	; ebc6
Lebc9
	and #$0f	; ebc9
Lebcb
	tay 	; ebcb
Lebcc
	clc 	; ebcc
Lebcd
	adc #$f1	; ebcd
Lebcf
	cmp #$f3	; ebcf
Lebd1
	bne Lebd5	; ebd1
Lebd3
	sbc #$01	; ebd3
Lebd5
	sta Lec76	; ebd5
Lebd8
	lda Lec9c,y	; ebd8
Lebdb
	sta Leb26+1	; ebdb
Lebde
	lda Leca4,y	; ebde
Lebe1
	sta Leb3a+1	; ebe1
Lebe4
	lda Lec4f,x	; ebe4
Lebe7
	lsr	; ebe7
Lebe8
	lsr	; ebe8
Lebe9
	lsr	; ebe9
Lebea
	lsr	; ebea
Lebeb
	lsr	; ebeb
Lebec
	sta $a2	; ebec
Lebee
	lda #$d8	; ebee
Lebf0
	adc #$00	; ebf0
Lebf2
	sta Lec78	; ebf2
Lebf5
	lda $a2	; ebf5
Lebf7
	clc 	; ebf7
Lebf8
	adc #$01	; ebf8
Lebfa
	ldy #$00	; ebfa
Lebfc
	jsr Lec0e	; ebfc
Lebff
	lda Lec4f,x	; ebff
Lec02
	and #$0f	; ec02
Lec04
	lsr	; ec04
Lec05
	clc 	; ec05
Lec06
	adc #$05	; ec06
Lec08
	ldy #$27	; ec08
Lec0a
	jsr Lec0e	; ec0a
Lec0d
	rts 	; ec0d
Lec0e
	sta $a2	; ec0e
Lec10
	clc 	; ec10
Lec11
	lda $a2	; ec11
Lec13
	sta Le400,y	; ec13
Lec16
	sta Le4c8,y	; ec16
Lec19
	sta Le590,y	; ec19
Lec1c
	sta Le658,y	; ec1c
Lec1f
	sta Le720,y	; ec1f
Lec22
	tya 	; ec22
Lec23
	adc #$28	; ec23
Lec25
	tay 	; ec25
Lec26
	cpy #$c8	; ec26
Lec28
	bcc Lec11	; ec28
Lec2a
	rts 	; ec2a
Lec2b
	!byte $45,$70,$07,$74,$21,$16,$63,$32,$06,$64,$10,$55,$61,$15,$57,$23,$45,$02,$16,$43,$06,$45,$14,$37
	!byte $05,$37,$16,$07,$25,$16,$37,$26,$37,$26,$17,$27
Lec4f
	!byte $46,$12,$64,$00,$21,$54,$26,$05,$61,$23,$52,$15,$02,$20,$41,$14,$43,$20,$34,$43,$14,$00,$23,$33
	!byte $32,$13,$20,$21,$00,$21,$12,$21,$00,$01,$12,$00
Lec73
	!byte $00
Lec74
	!byte $00
Lec75
	!byte $30
Lec76
	!byte $f6,$00
Lec78
	!byte $d8
Lec79
	!byte $06
Lec7a
	!byte $0e
Lec7b
	!byte $04
Lec7c
	!byte $03,$03,$03,$07,$03,$03,$03,$03
Lec84
	!byte $15,$0d,$0d,$15,$15,$15,$15,$15
Lec8c
	!byte $05,$05,$05,$09,$05,$05,$05,$05
Lec94
	!byte $14,$0c,$0c,$14,$14,$14,$14,$14
Lec9c
	!byte $02,$02,$06,$02,$02,$02,$02
Leca3
	!byte $02
Leca4
	!byte $0d,$0d,$15,$15,$15,$15,$15
Lecab
	!byte $15
Lecac
	!byte $00
Lecad
	lda Lecac	; ecad
Lecb0
	cmp #$01	; ecb0
Lecb2
	bne Lecb7	; ecb2
Lecb4
	jmp Led5b	; ecb4
Lecb7
	bcc Lecbd	; ecb7
Lecb9
	sta Le959	; ecb9
Lecbc
	rts 	; ecbc
Lecbd
	clc 	; ecbd
Lecbe
	lda Leda3	; ecbe
Lecc1
	adc #$40	; ecc1
Lecc3
	sta Leda3	; ecc3
Lecc6
	bcc Leccb	; ecc6
Lecc8
	inc Leda4	; ecc8
Leccb
	clc 	; eccb
Leccc
	lda Leda1	; eccc
Leccf
	adc Leda3	; eccf
Lecd2
	sta Leda1	; ecd2
Lecd5
	lda Leda2	; ecd5
Lecd8
	adc Leda4	; ecd8
Lecdb
	cmp #$38	; ecdb
Lecdd
	bcc Lece1	; ecdd
Lecdf
	lda #$38	; ecdf
Lece1
	sta Leda2	; ece1
Lece4
	jsr bottom	; ece4
Lecea
	lda Led9c	; ecea
Leced
	beq Lecf3	; eced
Lecef
	dec Led9c	; ecef
Lecf2
	rts 	; ecf2
Lecf3
	jsr Led7a	; ecf3
Lecf6
	bcc Lecfe	; ecf6
Lecf8
	inc Lecac	; ecf8
Lecfb
	jmp Led5e	; ecfb
Lecfe
	clc 	; ecfe
Lecff
	adc #$04	; ecff
Led01
	sta Lec74	; ed01
Led04
	clc 	; ed04
Led05
	adc #$2f	; ed05
Led07
	sta Lec75	; ed07
Led0a
	jsr second	; ed0a
	lda Lec74
Led0d
	and #$07	; ed0d
Led0f
	tay 	; ed0f
Led10
	lda Lec74	; ed10
Led13
	cmp #$30	; ed13
Led15
	bcc Led1b	; ed15
Led17
	cmp #$f8	; ed17
Led19
	bcc Led1d	; ed19
Led1b
	ldy #$07	; ed1b
Led1d
	cpy #$03	; ed1d
Led1f
	bne Led23	; ed1f
Led21
	sbc #$01	; ed21
Led23
	sta Lec74	; ed23
Led26
	lda Lec7c,y	; ed26
Led29
	sta Lea8b+1	; ed29
Led2c
	lda Lec84,y	; ed2c
Led2f
	sta Leaa0+1	; ed2f
Led32
	lda Lec75	; ed32
Led35
	and #$07	; ed35
Led37
	tay 	; ed37
Led38
	lda Lec75	; ed38
Led3b
	cmp #$30	; ed3b
Led3d
	bcc Led43	; ed3d
Led3f
	cmp #$f8	; ed3f
Led41
	bcc Led45	; ed41
Led43
	ldy #$07	; ed43
Led45
	cpy #$03	; ed45
Led47
	bne Led4b	; ed47
Led49
	sbc #$01	; ed49
Led4b
	sta Lec75	; ed4b
Led4e
	lda Lec8c,y	; ed4e
Led51
	sta Lead9+1	; ed51
Led54
	lda Lec94,y	; ed54
Led57
	sta Leae8+1	; ed57
Led5a
	rts 	; ed5a
Led5b
	jsr Led7a	; ed5b
Led5e
	clc 	; ed5e
Led5f
	adc #$04	; ed5f
Led61
	cmp #$30	; ed61
Led63
	bcc Led6a	; ed63
Led65
	lda #$30	; ed65
Led67
	inc Lecac	; ed67
Led6a
	jsr gone	; ed6a
Led6d
	lda Leca3	; ed6d
Led70
	sta Leb26+1	; ed70
Led73
	lda Lecab	; ed73
Led76
	sta Leb3a+1	; ed76
Led79
	rts 	; ed79
Led7a
	clc 	; ed7a
Led7b
	lda Led9f	; ed7b
Led7e
	adc #$40	; ed7e
Led80
	sta Led9f	; ed80
Led83
	bcc Led88	; ed83
Led85
	inc Leda0	; ed85
Led88
	clc 	; ed88
Led89
	lda Led9d	; ed89
Led8c
	adc Led9f	; ed8c
Led8f
	sta Led9d	; ed8f
Led92
	lda Led9e	; ed92
Led95
	adc Leda0	; ed95
Led98
	sta Led9e	; ed98
Led9b
	rts 	; ed9b
Led9c
	!byte $0a
Led9d
	!byte $00
Led9e
	!byte $00
Led9f
	!byte $00
Leda0
	!byte $00
Leda1
	!byte $00
Leda2
	!byte $00
Leda3
	!byte $00
Leda4
	!byte $00
	!if * > $edc0 { !error "too long before $edc0: ", * }
	!fill $edc0-*,0
