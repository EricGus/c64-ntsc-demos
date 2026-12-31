; b6a.asm : part 10 of Edge of Disgrace side 1b (box before the "Booze" zoomer) for NTSC. Made by mksrc.py from the original code and ed10.py
!to "p10.bin",plain
*=$a000
!binary "p10.org"
!ifndef TS { TS=$26 : BM=3 }
*=$a000
La000
	jmp La006	; a000
La003
	jmp La056	; a003
La006
	ldx #$04	; a006
La008
	lda #$e6	; a008
La00a
	sta $aff8,x	; a00a
La00d
	dex 	; a00d
La00e
	bpl La00a	; a00e
La010
	ldx #$02	; a010
La012
	lda #$e7	; a012
La014
	sta $affd,x	; a014
La017
	dex 	; a017
La018
	bpl La014	; a018
La01a
	jsr La064	; a01a
La01d
	jsr La0de	; a01d
La020
	lda $9f3d
-	cmp $9f3d
	beq -
	sei
	lda #0
	sta $1c
La02a
	lda #$00	; a02a
La02c
	sta $3fff	; a02c
La02f
	sta $a8	; a02f
La031
	sei 	; a031
La032
	lda #$3e	; a032
La034
	sta $dd02	; a034
La037
	lda #$0f	; a037
La039
	sta $fffe	; a039
La03c
	lda #$a2	; a03c
La03e
	sta $ffff	; a03e
La041
	ldx #$2e	; a041
La043
	lda La0a2,x	; a043
La046
	sta $d000,x	; a046
La049
	dex 	; a049
La04a
	bpl La043	; a04a
La04c
	lda #$f9
	sta $d012
	lda #$7f
La04e
	sta $dc0d	; a04e
La051
	lda $dc0d	; a051
La054
	cli 	; a054
La055
	rts 	; a055
La056
	lda #$b0	; a056
La058
	cmp $a1	; a058
La05a
	beq La058	; a05a
La05c
	lda #$20	; a05c
La05e
	cmp La0d1	; a05e
La061
	bne La05e	; a061
La063
	rts 	; a063
La064
	lda #$40	; a064
La066
	sta $dc04	; a066
La069
	lda #$00	; a069
La06b
	sta $dc05	; a06b
La06e
	lda #$1e	; a06e
La070
	cmp $d012	; a070
La073
	bne La070	; a073
La075
	jsr La08f	; a075
La078
	bne La07d	; a078
La07a
	bit $ea	; a07a
La07c
	nop 	; a07c
La07d
	jsr La095	; a07d
La080
	bne La084	; a080
La082
	bit $ea	; a082
La084
	jsr La093+1	; a084
La087
	beq La089	; a087
La089
	lda #$11	; a089
La08b
	sta $dc0e	; a08b
La08e
	rts 	; a08e
La08f
	ldx #$a2	; a08f
La091
	ldx #$a2	; a091
La093
	ldx #$a6	; a093
La095
	nop 	; a095
La096
	nop	; a096
	ldx #$07
La098
	dex 	; a098
La099
	bne La098	; a099
La09b
	lda $d012	; a09b
La09e
	cmp $d012	; a09e
La0a1
	rts 	; a0a1
La0a2
	!byte $40,$00,$50,$00,$60,$00,$70,$00,$80,$00,$e0,$00,$58,$00,$00,$00,$00,$08,$00,$00,$00,$00,$c8,$00
	!byte $be,$01,$01,$00,$60,$7f,$00,$00,$0a,$0a,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
La0d1
	!byte $00
La0d2
	!byte $02
La0d3
	!byte $02
La0d4
	!byte $03
La0d5
	!byte $02,$03,$07,$04,$0e,$05,$0e,$0a
La0dd
	!byte $0a
La0de
	ldx #$00	; a0de
La0e0
	lda #$08	; a0e0
La0e2
	cpx #$f8	; a0e2
La0e4
	bcc La0e8	; a0e4
La0e6
	lda #$00	; a0e6
La0e8
	sta $ae00,x	; a0e8
La0eb
	inx 	; a0eb
La0ec
	bne La0e0	; a0ec
La0ee
	ldy #$e0	; a0ee
La0f0
	tya 	; a0f0
La0f1
	sta $af00,x	; a0f1
La0f4
	; a0f4
La0fa
	clc 	; a0fa
La0fb
	adc #$08	; a0fb
La0fd
	tay 	; a0fd
La0fe
	lda #$00	; a0fe
La100
	cpx #$04	; a100
La102
	bcc La108	; a102
La104
	cpx #$24	; a104
La106
	bcc La10a	; a106
La108
	lda #$01	; a108
La10a
	sta $af40,x	; a10a
La10d
	inx 	; a10d
La10e
	cpx #$40	; a10e
La110
	bne La0f0	; a110
La112
	lda #$00	; a112
La114
	sta $a0	; a114
La116
	sta $a2	; a116
La118
	sta $a4	; a118
La11a
	sta $a6	; a11a
La11c
	sta La0d1	; a11c
La11f
	lda #$b0	; a11f
La121
	sta $a1	; a121
La123
	lda #$b2	; a123
La125
	sta $a3	; a125
La127
	lda #$b4	; a127
La129
	sta $a5	; a129
La12b
	lda #$b6	; a12b
La12d
	sta $a7	; a12d
La12f
	lda #$00	; a12f
La131
	sta $b0	; a131
La133
	lda #$1b	; a133
La135
	sta $b1	; a135
La137
	rts 	; a137

seth	cmp #28
	bcs +
	lda #28
+	sta $d012
	rts
getb	lda ($a2),y
	cmp #$30
	bcs +
	cmp #BM
	bcc +
	lda #BM
+	rts
fade	lda $9f3d
	beq +
	jmp Laa52
+	rts
move	lda $9f3d
	beq +
	jsr La64f
	jmp La9af
+	lda $a8			; sprites and colors are needed again, but nothing moves on
	pha
	lda $b0
	pha
	lda $b1
	pha
	jsr La64f
	pla
	sta $b1
	pla
	sta $b0
	pla
	sta $a8
	rts

	!if * > $a200 { !error "too long before $a200: ", * }
	!fill $a200-*,0
La200
	jmp La212	; a200
La203
	jmp La300	; a203
La206
	jmp La3fc	; a206
La209
	jmp La41c	; a209
La20c
	jmp La500	; a20c
La20f
	jmp La61c	; a20f
La212
	pha 	; a212
La213
	txa 	; a213
La214
	pha 	; a214
La215
	tya 	; a215
La216
	pha 	; a216
La217
	lda $01	; a217
La219
	pha 	; a219
La21a
	lda #$35	; a21a
La21c
	sta $01	; a21c
La21e
	lda #$08	; a21e
La220
	sta $d011	; a220
La223
	jsr fade	; a223
La226
	ldy La0d1	; a226
La229
	lda ($a0),y	; a229
La22b
	cmp #$38	; a22b
La22d
	bcs La23f	; a22d
La22f
	jsr seth	; a22f
La232
	jsr getb	; a232
La234
	sta La393+1	; a234
La237
	lda #$03	; a237
La239
	sta $fffe	; a239
La23c
	jmp La261	; a23c
La23f
	ldx #$00	; a23f
La241
	inx 	; a241
La242
	sbc #$06	; a242
La244
	cmp #$37	; a244
La246
	bcs La241	; a246
La248
	stx La436+1	; a248
La24b
	sta $d012	; a24b
La24e
	adc #$01	; a24e
La250
	and #$07	; a250
La252
	ora #$18	; a252
La254
	sta $d011	; a254
La257
	jsr getb	; a257
La259
	sta La5c5+1	; a259
La25c
	lda #$09	; a25c
La25e
	sta $fffe	; a25e
La261
	lda ($a6),y	; a261
La263
	sta $bd	; a263
La265
	lsr	; a265
La266
	sta $bf	; a266
La268
	lda ($a4),y	; a268
La26a
	sta $bc	; a26a
La26c
	ror	; a26c
La26d
	sta $be	; a26d
La26f
	jsr move	; a26f
La275
	inc $d019	; a275
La278
	lda $dc0d	; a278
La27b
	cli 	; a27b
La27c
	jsr $9000	; a27c
La27f
	pla 	; a27f
La280
	sta $01	; a280
La282
	pla 	; a282
La283
	tay 	; a283
La284
	pla 	; a284
La285
	tax 	; a285
La286
	pla 	; a286
La287
	rti 	; a287
	!if * > $a300 { !error "too long before $a300: ", * }
	!fill $a300-*,0
La300
	pha 	; a300
La301
	txa 	; a301
La302
	pha 	; a302
La303
	tya 	; a303
La304
	pha 	; a304
La305
	lda $01	; a305
La307
	pha 	; a307
La308
	lda #$35	; a308
La30a
	sta $01	; a30a
La30c
	sec 	; a30c
La30d
	lda #TS	; a30d
La30f
	sbc $dc04	; a30f
La312
	and #$07	; a312
La314
	sta La317+1	; a314
La317
	bpl La319	; a317
	!if >* != >(*+8) { !error "slide crosses a page ", * }
La319
	ora #$09	; a319
La31b
	ora #$09	; a31b
La31d
	ora #$09	; a31d
La31f
	ora $ea	; a31f
La321
	nop	; a321
	lda #$00
La323
	sta $d020	; a323
La326
	sta $d021	; a326
La329
	lda $d012	; a329
La32c
	clc 	; a32c
La32d
	adc #$01	; a32d
La32f
	sta $d001	; a32f
La332
	sta $d003	; a332
La335
	sta $d005	; a335
La338
	sta $d007	; a338
La33b
	sta $d009	; a33b
La33e
	sta $d00b	; a33e
La341
	sta $d00d	; a341
La344
	lda #$7f	; a344
La346
	sta $d015	; a346
La349
	ldx #$0b	; a349
La34b
	dex 	; a34b
La34c
	bne La34b	; a34c
La34e
	nop	; a34e
	nop 
La34f
	lda #$03	; a34f
La351
	ldy #$13	; a351
La353
	dec $d016	; a353
La356
	sta $d021	; a356
La359
	inc $d016	; a359
La35c
	nop 	; a35c
La35d
	nop 	; a35d
La35e
	bit $ea	; a35e
La35f
	nop 	; a35f
La360
	nop 	; a360
La361
	nop 	; a361
La362
	nop 	; a362
La363
	nop 	; a363
La364
	nop 	; a364
La365
	nop 	; a365
La366
	nop 	; a366
La367
	nop 	; a367
La368
	nop 	; a368
La369
	nop 	; a369
La36a
	nop 	; a36a
La36b
	nop 	; a36b
La36c
	dec $d016	; a36c
La36f
	inc $d016	; a36f
La372
	lda $00	; a372
La374
	dey 	; a374
La375
	bne La35e	; a375
La377
	nop 	; a377
La378
	ldx $d012	; a378
La37b
	nop 	; a37b
La37c
	nop 	; a37c
La37d
	nop 	; a37d
La37e
	nop
	nop
La380
	lda $ae00,x	; a380
La383
	sta $d011	; a383
La386
	dec $d017	; a386
La389
	dec $d016	; a389
La38c
	inc $d016	; a38c
La38f
	inc $d017	; a38f
La392
	inx 	; a392
La393
	cpx #$00	; a393
La395
	bne La37b	; a395
La397
	nop
	nop
	nop
	nop
	bit $ea
La39c
	lda #$00	; a39c
La39e
	sta $d015	; a39e
La3a1
	sta $d027	; a3a1
La3a4
	sta $d02c	; a3a4
La3a7
	dec $d016	; a3a7
La3aa
	sta $d021	; a3aa
La3ad
	inc $d016	; a3ad
La3b0
	sta $d028	; a3b0
La3b3
	sta $d02b	; a3b3
La3b6
	sta $d02d	; a3b6
La3b9
	inx 	; a3b9
La3ba
	lda $ae00,x	; a3ba
La3bd
	sta $d011	; a3bd
La3c0
	ldy #$10	; a3c0
La3c2
	dey 	; a3c2
La3c3
	bne La3c2	; a3c3
La3c5
	nop
	nop
	lda La0dd
La3c8
	sta $d020,y	; a3c8
La3cb
	sta $d021	; a3cb
La3ce
	inx 	; a3ce
La3cf
	inx 	; a3cf
La3d0
	lda $ae00,x	; a3d0
La3d3
	sta $d011	; a3d3
La3d6
	ldx #$00	; a3d6
La3d8
	ldy #$00	; a3d8
La3da
	lda $d012	; a3da
La3dd
	bpl La3e7	; a3dd
La3df
	cmp #$f9	; a3df
La3e1
	bcs La3e7	; a3e1
La3e3
	ldx #$06	; a3e3
La3e5
	ldy #$f9	; a3e5
La3e7
	stx $fffe	; a3e7
La3ea
	sty $d012	; a3ea
La3ed
	inc $d019	; a3ed
La3f0
	lda $dc0d	; a3f0
La3f3
	pla 	; a3f3
La3f4
	sta $01	; a3f4
La3f6
	pla 	; a3f6
La3f7
	tay 	; a3f7
La3f8
	pla 	; a3f8
La3f9
	tax 	; a3f9
La3fa
	pla 	; a3fa
La3fb
	rti 	; a3fb
La3fc
	pha 	; a3fc
La3fd
	lda $01	; a3fd
La3ff
	pha 	; a3ff
La400
	lda #$35	; a400
La402
	sta $01	; a402
La404
	lda #$00	; a404
La406
	sta $d011	; a406
La409
	sta $d012	; a409
La40c
	lda #$00	; a40c
La40e
	sta $fffe	; a40e
La411
	inc $d019	; a411
La414
	lda $dc0d	; a414
La417
	pla 	; a417
La418
	sta $01	; a418
La41a
	pla 	; a41a
La41b
	rti 	; a41b
La41c
	pha 	; a41c
La41d
	lda $01	; a41d
La41f
	pha 	; a41f
La420
	lda #$35	; a420
La422
	sta $01	; a422
La424
	clc 	; a424
La425
	lda $d012	; a425
La428
	adc #$06	; a428
La42a
	sta $d012	; a42a
La42d
	adc #$01	; a42d
La42f
	and #$07	; a42f
La431
	ora #$18	; a431
La433
	sta $d011	; a433
La436
	lda #$00	; a436
La438
	sbc #$00	; a438
La43a
	sta La436+1	; a43a
La43d
	bne La44c	; a43d
La43f
	lda #$0c	; a43f
La441
	sta $fffe	; a441
La444
	lda $d012	; a444
La447
	adc #$03	; a447
La449
	sta $d012	; a449
La44c
	inc $d019	; a44c
La44f
	lda $dc0d	; a44f
La452
	pla 	; a452
La453
	sta $01	; a453
La455
	pla 	; a455
La456
	rti 	; a456
	!if * > $a500 { !error "too long before $a500: ", * }
	!fill $a500-*,0
La500
	pha 	; a500
La501
	txa 	; a501
La502
	pha 	; a502
La503
	tya 	; a503
La504
	pha 	; a504
La505
	lda $01	; a505
La507
	pha 	; a507
La508
	lda #$35	; a508
La50a
	sta $01	; a50a
La50c
	sec 	; a50c
La50d
	lda #TS	; a50d
La50f
	sbc $dc04	; a50f
La512
	and #$07	; a512
La514
	sta La517+1	; a514
La517
	bpl La519	; a517
	!if >* != >(*+8) { !error "slide crosses a page ", * }
La519
	ora #$09	; a519
La51b
	ora #$09	; a51b
La51d
	ora #$09	; a51d
La51f
	ora $ea	; a51f
La521
	nop	; a521
	lda $d012
La524
	clc 	; a524
La525
	adc #$02	; a525
La527
	sta $d001	; a527
La52a
	sta $d003	; a52a
La52d
	sta $d005	; a52d
La530
	sta $d007	; a530
La533
	sta $d009	; a533
La536
	sta $d00b	; a536
La539
	sta $d00d	; a539
La53c
	lda #$7f	; a53c
La53e
	sta $d015	; a53e
La541
	ldx #$02	; a541
La543
	dex 	; a543
La544
	bne La543	; a544
La546
	nop	; a546
	nop 
La547
	nop 	; a547
La548
	lda $d011	; a548
La54b
	ora #$78	; a54b
La54d
	ldx #$00	; a54d
La54f
	stx $d020	; a54f
La552
	sta $d011	; a552
La555
	lda #$02	; a555
La557
	sta $d021	; a557
La55a
	lda #$03	; a55a
La55c
	sta $d022	; a55c
La55f
	lda #$04	; a55f
La561
	sta $d023	; a561
La564
	lda #$05	; a564
La566
	sta $d024	; a566
La569
	ldx #$05	; a569
La56b
	dex 	; a56b
La56c
	bne La56b	; a56c
La56e
	nop	; a56e
	ldx $00
La570
	ldx #$c8	; a570
La572
	lda $d011	; a572
La575
	and #$5f	; a575
La577
	dec $d016	; a577
La57a
	sta $d011	; a57a
La57d
	stx $d016	; a57d
La580
	sec 	; a580
La581
	sbc #$04	; a581
La583
	ldy #$12	; a583
La585
	bit $ea	; a585
La586
	nop 	; a586
La587
	nop 	; a587
La588
	nop 	; a588
La589
	nop 	; a589
La58a
	nop 	; a58a
La58b
	nop 	; a58b
La58c
	nop 	; a58c
La58d
	nop 	; a58d
La58e
	nop 	; a58e
La58f
	nop 	; a58f
La590
	nop 	; a590
La591
	nop 	; a591
La592
	nop 	; a592
La593
	dec $d016	; a593
La596
	sta $d011	; a596
La599
	stx $d016	; a599
La59c
	sec 	; a59c
La59d
	sbc #$07	; a59d
La59f
	ora #$58	; a59f
La5a1
	nop
	nop
La5a3
	dey 	; a5a3
La5a4
	bne La589	; a5a4
La5a6
	nop
	nop
	bit $ea
La5aa
	nop 	; a5aa
La5ab
	nop 	; a5ab
La5ac
	nop
	nop
La5ae
	dec $d017	; a5ae
La5b1
	dec $d016	; a5b1
La5b4
	sta $d011	; a5b4
La5b7
	stx $d016	; a5b7
La5ba
	inc $d017	; a5ba
La5bd
	sec 	; a5bd
La5be
	sbc #$07	; a5be
La5c0
	ora #$58	; a5c0
La5c2
	ldy $d012	; a5c2
La5c5
	cpy #$00	; a5c5
La5c7
	bne La5aa	; a5c7
La5c9
	ldy $1c			; 0, one cycle more	; a5c9
La5cb
	sty $d025	; a5cb
La5ce
	sty $d02c	; a5ce
La5d1
	adc #$05	; a5d1
La5d3
	ora #$78	; a5d3
La5d5
	dec $d016	; a5d5
La5d8
	sta $d011	; a5d8
La5db
	stx $d016	; a5db
La5de
	sty $d026	; a5de
La5e1
	inc $d019	; a5e1
La5e4
	ldx $dc0d	; a5e4
La5e7
	ldx #$0c	; a5e7
La5e9
	dex 	; a5e9
La5ea
	bne La5e9	; a5ea
La5ec
	stx $d015	; a5ec
La5ef
	nop
	bit $ea
	and #$1f
La5f1
	ldx La0dd	; a5f1
La5f4
	stx $d021	; a5f4
La5f7
	stx $d020	; a5f7
La5fa
	sta $d011	; a5fa
La5fd
	ldx #$0f	; a5fd
La5ff
	lda $d012	; a5ff
La602
	clc 	; a602
La603
	adc #$04	; a603
La605
	cmp #$f8	; a605
La607
	bcc La60d	; a607
La609
	lda #$f9	; a609
La60b
	ldx #$06	; a60b
La60d
	sta $d012	; a60d
La610
	stx $fffe	; a610
La613
	pla 	; a613
La614
	sta $01	; a614
La616
	pla 	; a616
La617
	tay 	; a617
La618
	pla 	; a618
La619
	tax 	; a619
La61a
	pla 	; a61a
La61b
	rti 	; a61b
La61c
	pha 	; a61c
La61d
	lda $01	; a61d
La61f
	pha 	; a61f
La620
	lda #$35	; a620
La622
	sta $01	; a622
La624
	clc 	; a624
La625
	lda $d012	; a625
La628
	adc #$07	; a628
La62a
	and #$07	; a62a
La62c
	ora #$18	; a62c
La62e
	sta $d011	; a62e
La631
	lda $d012	; a631
La634
	adc #$06	; a634
La636
	cmp #$f7	; a636
La638
	bcc La641	; a638
La63a
	lda #$06	; a63a
La63c
	sta $fffe	; a63c
La63f
	lda #$f9	; a63f
La641
	sta $d012	; a641
La644
	inc $d019	; a644
La647
	lda $dc0d	; a647
La64a
	pla 	; a64a
La64b
	sta $01	; a64b
La64d
	pla 	; a64d
La64e
	rti 	; a64e
La64f
	lda #$3f	; a64f
La651
	sta $b3	; a651
La653
	sta $b5	; a653
La655
	sta $b7	; a655
La657
	sta $b9	; a657
La659
	sta $bb	; a659
La65b
	clc 	; a65b
La65c
	lda $b0	; a65c
La65e
	adc $bc	; a65e
La660
	tax 	; a660
La661
	lda $b1	; a661
La663
	adc $bd	; a663
La665
	cmp #$1b	; a665
La667
	bcs La66f	; a667
La669
	inc $a8	; a669
La66b
	stx $b0	; a66b
La66d
	sta $b1	; a66d
La66f
	clc 	; a66f
La670
	lda $b0	; a670
La672
	adc $be	; a672
La674
	sta $b6	; a674
La676
	lda $b1	; a676
La678
	adc $bf	; a678
La67a
	cmp #$3f	; a67a
La67c
	bcs La6a2	; a67c
La67e
	sta $b7	; a67e
La680
	clc 	; a680
La681
	lda $b6	; a681
La683
	adc $bc	; a683
La685
	sta $b8	; a685
La687
	lda $b7	; a687
La689
	adc $bd	; a689
La68b
	cmp #$3f	; a68b
La68d
	bcs La6a2	; a68d
La68f
	sta $b9	; a68f
La691
	clc 	; a691
La692
	lda $b8	; a692
La694
	adc $bc	; a694
La696
	sta $ba	; a696
La698
	lda $b9	; a698
La69a
	adc $bd	; a69a
La69c
	cmp #$3f	; a69c
La69e
	bcs La6a2	; a69e
La6a0
	sta $bb	; a6a0
La6a2
	sec 	; a6a2
La6a3
	lda $b0	; a6a3
La6a5
	sbc $be	; a6a5
La6a7
	sta $b4	; a6a7
La6a9
	lda $b1	; a6a9
La6ab
	bmi La6c2	; a6ab
La6ad
	sbc $bf	; a6ad
La6af
	bcc La6c2	; a6af
La6b1
	sta $b5	; a6b1
La6b3
	sec 	; a6b3
La6b4
	lda $b4	; a6b4
La6b6
	sbc $bc	; a6b6
La6b8
	sta $b2	; a6b8
La6ba
	lda $b5	; a6ba
La6bc
	sbc $bd	; a6bc
La6be
	bcc La6c2	; a6be
La6c0
	sta $b3	; a6c0
La6c2
	ldx $bb	; a6c2
La6c4
	lda $af40,x	; a6c4
La6c7
	asl	; a6c7
La6c8
	ldx $b9	; a6c8
La6ca
	ora $af40,x	; a6ca
La6cd
	asl	; a6cd
La6ce
	ldx $b7	; a6ce
La6d0
	ora $af40,x	; a6d0
La6d3
	asl	; a6d3
La6d4
	ldx $b5	; a6d4
La6d6
	ora $af40,x	; a6d6
La6d9
	asl	; a6d9
La6da
	ldx $b3	; a6da
La6dc
	ora $af40,x	; a6dc
La6df
	ora #$60	; a6df
La6e1
	sta $d010	; a6e1
La6e4
	ldx $b3	; a6e4
La6e6
	lda $b2	; a6e6
La6e8
	lsr	; a6e8
La6e9
	lsr	; a6e9
La6ea
	lsr	; a6ea
La6eb
	lsr	; a6eb
La6ec
	lsr	; a6ec
La6ed
	ora $af00,x	; a6ed
La6f0
	sta $d000	; a6f0
La6f3
	ldx $b5	; a6f3
La6f5
	lda $b4	; a6f5
La6f7
	lsr	; a6f7
La6f8
	lsr	; a6f8
La6f9
	lsr	; a6f9
La6fa
	lsr	; a6fa
La6fb
	lsr	; a6fb
La6fc
	ora $af00,x	; a6fc
La6ff
	sta $d002	; a6ff
La702
	ldx $b7	; a702
La704
	lda $b6	; a704
La706
	lsr	; a706
La707
	lsr	; a707
La708
	lsr	; a708
La709
	lsr	; a709
La70a
	lsr	; a70a
La70b
	ora $af00,x	; a70b
La70e
	sta $d004	; a70e
La711
	ldx $b9	; a711
La713
	lda $b8	; a713
La715
	lsr	; a715
La716
	lsr	; a716
La717
	lsr	; a717
La718
	lsr	; a718
La719
	lsr	; a719
La71a
	ora $af00,x	; a71a
La71d
	sta $d006	; a71d
La720
	ldx $bb	; a720
La722
	lda $ba	; a722
La724
	lsr	; a724
La725
	lsr	; a725
La726
	lsr	; a726
La727
	lsr	; a727
La728
	lsr	; a728
La729
	ora $af00,x	; a729
La72c
	sta $d008	; a72c
La72f
	lda #$e8	; a72f
La731
	sta $d00a	; a731
La734
	lda #$58	; a734
La736
	sta $d00c	; a736
La739
	lda $fffe	; a739
La73c
	cmp #$09	; a73c
La73e
	beq La748	; a73e
La740
	cmp #$03	; a740
La742
	bne La747	; a742
La744
	jmp La900	; a744
La747
	rts 	; a747
La748
	lda #$60	; a748
La74a
	sta $d01c	; a74a
La74d
	ldy $a8	; a74d
La74f
	ldx #$00	; a74f
La751
	lda $b3,x	; a751
La753
	cmp #$3f	; a753
La755
	beq La75c	; a755
La757
	sec 	; a757
La758
	sbc #$07	; a758
La75a
	bcs La761	; a75a
La75c
	iny 	; a75c
La75d
	inx 	; a75d
La75e
	inx 	; a75e
La75f
	bne La751	; a75f
La761
	stx $a9	; a761
La763
	clc 	; a763
La764
	adc #$01	; a764
La766
	sta $ab	; a766
La768
	lda La0d2,y	; a768
La76b
	sta La555+1	; a76b
La76e
	sta $d02c	; a76e
La771
	lda $b1,x	; a771
La773
	cmp #$07	; a773
La775
	bcs La79f	; a775
La777
	lda La0d1,y	; a777
La77a
	sta $d025	; a77a
La77d
	lda $cffe,x	; a77d
La780
	adc #$20	; a780
La788
	sec 	; a788
La789
	sbc #$0a	; a789
La78b
	bcc La79f	; a78b
La78d
	pha 	; a78d
La78e
	and #$03	; a78e
La790
	cmp #$03	; a790
La792
	bne La797	; a792
La794
	inc $d00a	; a794
La797
	pla 	; a797
La798
	lsr	; a798
La799
	lsr	; a799
La79a
	clc 	; a79a
La79b
	adc #$e8	; a79b
La79d
	bne La7a1	; a79d
La79f
	lda #$e7	; a79f
La7a1
	sta $affd	; a7a1
La7a4
	ldx #$00	; a7a4
La7a6
	lda #$00	; a7a6
La7a8
	sta $ac00,x	; a7a8
La7ab
	inx 	; a7ab
La7ac
	cpx $ab	; a7ac
La7ae
	bne La7a8	; a7ae
La7b0
	ldx $a9	; a7b0
La7b2
	lda $b2,x	; a7b2
La7b4
	lsr	; a7b4
La7b5
	lsr	; a7b5
La7b6
	lsr	; a7b6
La7b7
	lsr	; a7b7
La7b8
	lsr	; a7b8
La7b9
	ora #$08	; a7b9
La7bb
	ldx $ab	; a7bb
La7bd
	sta $abff,x	; a7bd
La7c0
	lda La0d3,y	; a7c0
La7c3
	sta $d7ff,x	; a7c3
La7c6
	cpx #$28	; a7c6
La7c8
	bcc La7cd	; a7c8
La7ca
	jmp La8b1	; a7ca
La7cd
	stx $aa	; a7cd
La7cf
	ldx $a9	; a7cf
La7d1
	inx 	; a7d1
La7d2
	inx 	; a7d2
La7d3
	stx $a9	; a7d3
La7d5
	iny 	; a7d5
La7d6
	lda $b3,x	; a7d6
La7d8
	sec 	; a7d8
La7d9
	sbc #$06	; a7d9
La7db
	cmp #$29	; a7db
La7dd
	bcc La7e1	; a7dd
La7df
	lda #$29	; a7df
La7e1
	sta $ab	; a7e1
La7e3
	ldx $aa	; a7e3
La7e5
	lda #$08	; a7e5
La7e7
	sta $ac00,x	; a7e7
La7ea
	lda La0d2,y	; a7ea
La7ed
	sta $d800,x	; a7ed
La7f0
	inx 	; a7f0
La7f1
	cpx $ab	; a7f1
La7f3
	bne La7e5	; a7f3
La7f5
	ldx $a9	; a7f5
La7f7
	lda $b2,x	; a7f7
La7f9
	lsr	; a7f9
La7fa
	lsr	; a7fa
La7fb
	lsr	; a7fb
La7fc
	lsr	; a7fc
La7fd
	lsr	; a7fd
La7fe
	ora #$40	; a7fe
La800
	ldx $ab	; a800
La802
	sta $abff,x	; a802
La805
	lda La0d2,y	; a805
La808
	sta $d7ff,x	; a808
La80b
	lda La0d3,y	; a80b
La80e
	sta La55a+1	; a80e
La811
	cpx #$28	; a811
La813
	bcc La818	; a813
La815
	jmp La8b1	; a815
La818
	stx $aa	; a818
La81a
	ldx $a9	; a81a
La81c
	inx 	; a81c
La81d
	inx 	; a81d
La81e
	stx $a9	; a81e
La820
	iny 	; a820
La821
	lda $b3,x	; a821
La823
	sec 	; a823
La824
	sbc #$06	; a824
La826
	cmp #$29	; a826
La828
	bcc La82c	; a828
La82a
	lda #$29	; a82a
La82c
	sta $ab	; a82c
La82e
	ldx $aa	; a82e
La830
	lda #$40	; a830
La832
	sta $ac00,x	; a832
La835
	inx 	; a835
La836
	cpx $ab	; a836
La838
	bne La832	; a838
La83a
	ldx $a9	; a83a
La83c
	lda $b2,x	; a83c
La83e
	lsr	; a83e
La83f
	lsr	; a83f
La840
	lsr	; a840
La841
	lsr	; a841
La842
	lsr	; a842
La843
	ora #$48	; a843
La845
	ldx $ab	; a845
La847
	sta $abff,x	; a847
La84a
	lda La0d3,y	; a84a
La84d
	sta $d7ff,x	; a84d
La850
	cpx #$28	; a850
La852
	bcc La857	; a852
La854
	jmp La8b1	; a854
La857
	stx $aa	; a857
La859
	ldx $a9	; a859
La85b
	inx 	; a85b
La85c
	inx 	; a85c
La85d
	stx $a9	; a85d
La85f
	iny 	; a85f
La860
	lda $b3,x	; a860
La862
	sec 	; a862
La863
	sbc #$06	; a863
La865
	cmp #$29	; a865
La867
	bcc La86b	; a867
La869
	lda #$29	; a869
La86b
	sta $ab	; a86b
La86d
	ldx $aa	; a86d
La86f
	lda #$08	; a86f
La871
	sta $ac00,x	; a871
La874
	lda La0d2,y	; a874
La877
	sta $d800,x	; a877
La87a
	inx 	; a87a
La87b
	cpx $ab	; a87b
La87d
	bne La86f	; a87d
La87f
	ldx $a9	; a87f
La881
	lda $b2,x	; a881
La883
	lsr	; a883
La884
	lsr	; a884
La885
	lsr	; a885
La886
	lsr	; a886
La887
	lsr	; a887
La888
	ora #$80	; a888
La88a
	ldx $ab	; a88a
La88c
	sta $abff,x	; a88c
La88f
	lda La0d2,y	; a88f
La892
	sta $d7ff,x	; a892
La895
	lda La0d3,y	; a895
La898
	sta La55f+1	; a898
La89b
	cpx #$28	; a89b
La89d
	bcc La8a2	; a89d
La89f
	jmp La8b1	; a89f
La8a2
	lda #$80	; a8a2
La8a4
	sta $ac00,x	; a8a4
La8a7
	inx 	; a8a7
La8a8
	cpx #$28	; a8a8
La8aa
	bne La8a4	; a8aa
La8ac
	inc $a9	; a8ac
La8ae
	inc $a9	; a8ae
La8b0
	iny 	; a8b0
La8b1
	ldx $a9	; a8b1
La8b3
	lda $d000,x	; a8b3
La8b6
	cmp #$50	; a8b6
La8b8
	bcc La8be	; a8b8
La8ba
	cmp #$89	; a8ba
La8bc
	bcc La8bf	; a8bc
La8be
	dey 	; a8be
La8bf
	sec 	; a8bf
La8c0
	sbc #$59	; a8c0
La8c2
	bcc La8d8	; a8c2
La8c4
	cmp #$30	; a8c4
La8c6
	bcs La8d8	; a8c6
La8c8
	pha 	; a8c8
La8c9
	and #$03	; a8c9
La8cb
	bne La8d0	; a8cb
La8cd
	dec $d00c	; a8cd
La8d0
	pla 	; a8d0
La8d1
	lsr	; a8d1
La8d2
	lsr	; a8d2
La8d3
	clc 	; a8d3
La8d4
	adc #$f4	; a8d4
La8d6
	bne La8da	; a8d6
La8d8
	lda #$e7	; a8d8
La8da
	sta $affe	; a8da
La8dd
	lda La0d2,y	; a8dd
La8e0
	sta $d026	; a8e0
La8e3
	lda La0d3,y	; a8e3
La8e6
	sta $d02d	; a8e6
La8e9
	lda #$e6	; a8e9
La8eb
	sta $aff8	; a8eb
La8ee
	sta $aff9	; a8ee
La8f1
	sta $affa	; a8f1
La8f4
	sta $affb	; a8f4
La8f7
	sta $affc	; a8f7
La8fa
	lda #$00	; a8fa
La8fc
	sta $d027	; a8fc
La8ff
	rts 	; a8ff
La900
	lda La9ad	; a900
La903
	cmp #$02	; a903
La905
	bcc La909	; a905
La907
	bcs La959	; a907
La909
	lda La0d3	; a909
La90c
	sta $d027	; a90c
La90f
	sta $d02c	; a90f
La912
	lda La0d5	; a912
La915
	sta $d02b	; a915
La918
	sta $d02d	; a918
La91b
	lda #$00	; a91b
La91d
	sta $d028	; a91d
La920
	sta $d029	; a920
La923
	lda La0d4	; a923
La926
	sta La34f+1	; a926
La929
	sec 	; a929
La92a
	lda $d002	; a92a
La92d
	sbc #$30	; a92d
La92f
	sta $d00a	; a92f
La932
	lda #$e8	; a932
La934
	sta $d000	; a934
La937
	lda #$e7	; a937
La939
	sta $aff8	; a939
La93c
	sta $affb	; a93c
La93f
	sta $affc	; a93f
La942
	sta $affe	; a942
La945
	lda #$71	; a945
La947
	sta $d01c	; a947
La94a
	clc 	; a94a
La94b
	lda $d004	; a94b
La94e
	adc #$02	; a94e
La950
	sta $d008	; a950
La953
	adc #$2e	; a953
La955
	sta $d00c	; a955
La958
	rts 	; a958
La959
	lda #$0e	; a959
La95b
	sta $d027	; a95b
La95e
	sta $d02b	; a95e
La961
	sta $d02c	; a961
La964
	sta $d02d	; a964
La967
	lda #$e6	; a967
La969
	sta $affa	; a969
La96c
	sta $affb	; a96c
La96f
	lda #$e7	; a96f
La971
	sta $aff8	; a971
La974
	sta $affc	; a974
La977
	sta $affd	; a977
La97a
	sta $affe	; a97a
La97d
	clc 	; a97d
La97e
	lda $d004	; a97e
La981
	adc #$02	; a981
La983
	sta $d008	; a983
La986
	clc 	; a986
La987
	adc #$30	; a987
La989
	sta $d00c	; a989
La98c
	sec 	; a98c
La98d
	lda $d002	; a98d
La990
	sbc #$30	; a990
La992
	sta $d000	; a992
La995
	cmp #$e0	; a995
La997
	bcc La99b	; a997
La999
	lda #$e0	; a999
La99b
	sta $d00a	; a99b
La99e
	lda #$05	; a99e
La9a0
	sta La34f+1	; a9a0
La9a3
	lda #$79	; a9a3
La9a5
	sta $d01c	; a9a5
La9a8
	rts 	; a9a8
La9a9
	!byte $20
La9aa
	!byte $00
La9ab
	!byte $03
La9ac
	!byte $00
La9ad
	!byte $00
La9ae
	!byte $46
La9af
	lda La9ad	; a9af
La9b2
	bne La9ba	; a9b2
La9b4
	dec La9ae	; a9b4
La9b7
	bmi La9ba	; a9b7
La9b9
	rts 	; a9b9
La9ba
	clc 	; a9ba
La9bb
	lda La9a9	; a9bb
La9be
	adc La9ab	; a9be
La9c1
	sta La9a9	; a9c1
La9c4
	lda La9aa	; a9c4
La9c7
	adc La9ac	; a9c7
La9ca
	sta La9aa	; a9ca
La9cd
	sec 	; a9cd
La9ce
	lda $b0	; a9ce
La9d0
	sbc La9a9	; a9d0
La9d3
	sta $b0	; a9d3
La9d5
	lda $b1	; a9d5
La9d7
	sbc La9aa	; a9d7
La9da
	sta $b1	; a9da
La9dc
	lda La0d1	; a9dc
La9df
	cmp #$20	; a9df
La9e1
	bne La9ea	; a9e1
La9e3
	lda $a1	; a9e3
La9e5
	cmp #$b1	; a9e5
La9e7
	bne La9ea	; a9e7
La9e9
	rts 	; a9e9
La9ea
	inc La0d1	; a9ea
La9ed
	bne La9f7	; a9ed
La9ef
	inc $a1	; a9ef
La9f1
	inc $a3	; a9f1
La9f3
	inc $a5	; a9f3
La9f5
	inc $a7	; a9f5
La9f7
	lda La9ad	; a9f7
La9fa
	cmp #$01	; a9fa
La9fc
	bcc Laa07	; a9fc
La9fe
	beq Laa1a	; a9fe
Laa00
	cmp #$03	; aa00
Laa02
	bcc Laa2f	; aa02
Laa04
	beq Laa48	; aa04
Laa06
	rts 	; aa06
Laa07
	lda La0d1	; aa07
Laa0a
	cmp #$40	; aa0a
Laa0c
	bne Laa06	; aa0c
Laa0e
	inc La9ad	; aa0e
Laa11
	lda #$00	; aa11
Laa13
	sta La9ab	; aa13
Laa16
	sta La9ac	; aa16
Laa19
	rts 	; aa19
Laa1a
	lda La0d1	; aa1a
Laa1d
	cmp #$73	; aa1d
Laa1f
	bne Laa06	; aa1f
Laa21
	inc La9ad	; aa21
Laa24
	lda #$fb	; aa24
Laa26
	sta La9ab	; aa26
Laa29
	lda #$ff	; aa29
Laa2b
	sta La9ac	; aa2b
Laa2e
	rts 	; aa2e
Laa2f
	lda La0d1	; aa2f
Laa32
	cmp #$b0	; aa32
Laa34
	bne Laa06	; aa34
Laa36
	inc La9ad	; aa36
Laa39
	lda #$00	; aa39
Laa3b
	sta La9ab	; aa3b
Laa3e
	sta La9ac	; aa3e
Laa41
	sta La9a9	; aa41
Laa44
	sta La9aa	; aa44
Laa47
	rts 	; aa47
Laa48
	lda #$f0	; aa48
Laa4a
	sta $b0	; aa4a
Laa4c
	lda #$1a	; aa4c
Laa4e
	sta $b1	; aa4e
Laa50
	rts 	; aa50
Laa51
	!byte $00
Laa52
	lda Laa51	; aa52
Laa55
	bmi Laa77	; aa55
Laa57
	inc Laa51	; aa57
Laa5a
	lsr	; aa5a
Laa5b
	cmp #$05	; aa5b
Laa5d
	bcc Laa7a	; aa5d
Laa5f
	cmp #$15	; aa5f
Laa61
	bcs Laa67	; aa61
Laa63
	cmp #$0a	; aa63
Laa65
	bcs Laa88	; aa65
Laa67
	cmp #$27	; aa67
Laa69
	bcs Laa6f	; aa69
Laa6b
	cmp #$1e	; aa6b
Laa6d
	bcs Laa92	; aa6d
Laa6f
	cmp #$39	; aa6f
Laa71
	bcs Laa77	; aa71
Laa73
	cmp #$32	; aa73
Laa75
	bcs Laa78	; aa75
Laa77
	rts 	; aa77
Laa78
	sbc #$2d	; aa78
Laa7a
	tax 	; aa7a
Laa7b
	lda Laa9c,x	; aa7b
Laa7e
	sta $d020	; aa7e
Laa81
	sta $d021	; aa81
Laa84
	sta La0dd	; aa84
Laa87
	rts 	; aa87
Laa88
	sbc #$0a	; aa88
Laa8a
	tax 	; aa8a
Laa8b
	lda Laaa8,x	; aa8b
Laa8e
	sta La0d5	; aa8e
Laa91
	rts 	; aa91
Laa92
	sbc #$1e	; aa92
Laa94
	tax 	; aa94
Laa95
	lda Laab3,x	; aa95
Laa98
	sta La0d4	; aa98
Laa9b
	rts 	; aa9b
Laa9c
	!byte $0a,$0c,$0f,$07,$01,$0d,$03,$05,$0e,$04,$0b,$06
Laaa8
	!byte $02,$08,$0c,$0a,$0f,$07,$01,$01,$07,$0f,$0a
Laab3
	!byte $03,$0d,$01,$01,$0d,$03,$05,$0c,$08,$00,$00
	!if * > $ac00 { !error "too long before $ac00: ", * }
	!fill $ac00-*,0
