; b5a.asm : part 0E of Edge of Disgrace side 1b (box before the zoomer) for NTSC. Made by mksrc.py from the original code and ed5a.py
!to "p0e.bin",plain
*=$6000
!binary "p0e.org"
!ifndef TS { TS=$26 : BM=3 }
*=$6000
L6000
	jmp L6006	; 6000
L6003
	jmp L6053	; 6003
L6006
	ldx #$04	; 6006
L6008
	lda #$e6	; 6008
L600a
	sta $6ff8,x	; 600a
L600d
	dex 	; 600d
L600e
	bpl L600a	; 600e
L6010
	ldx #$02	; 6010
L6012
	lda #$e7	; 6012
L6014
	sta $6ffd,x	; 6014
L6017
	dex 	; 6017
L6018
	bpl L6014	; 6018
L601a
	jsr L60dd	; 601a
L601d
	lda #$00	; 601d
L601f
	sta $18	; 601f
L6021
	lda $9f3d
-	cmp $9f3d
	beq -
	sei
	lda #0
	sta $1c
L602b
	jsr L6062	; 602b
L602e
	sei 	; 602e
L602f
	lda #$3d	; 602f
L6031
	sta $dd02	; 6031
L6034
	lda #$0f	; 6034
L6036
	sta $fffe	; 6036
L6039
	lda #$62	; 6039
L603b
	sta $ffff	; 603b
L603e
	ldx #$2e	; 603e
L6040
	lda L60a3,x	; 6040
L6043
	sta $d000,x	; 6043
L6046
	dex 	; 6046
L6047
	bpl L6040	; 6047
L6049
	lda #$f9
	sta $d012
	lda #$7f
L604b
	sta $dc0d	; 604b
L604e
	lda $dc0d	; 604e
L6051
	cli 	; 6051
L6052
	rts 	; 6052
L6053
	lda #$03	; 6053
L6055
	cmp L6af2	; 6055
L6058
	bne L6055	; 6058
L605a
	lda #$a0	; 605a
L605c
	cmp L60d2	; 605c
L605f
	bne L605c	; 605f
L6061
	rts 	; 6061
L6062
	lda #$40	; 6062
L6064
	sta $dc04	; 6064
L6067
	lda #$00	; 6067
L6069
	sta $dc05	; 6069
L606c
	ldx $d012	; 606c
L606f
	inx 	; 606f
L6070
	inx 	; 6070
L6071
	cpx $d012	; 6071
L6074
	bne L6071	; 6074
L6076
	jsr L6090	; 6076
L6079
	bne L607e	; 6079
L607b
	bit $ea	; 607b
L607d
	nop 	; 607d
L607e
	jsr L6096	; 607e
L6081
	bne L6085	; 6081
L6083
	bit $ea	; 6083
L6085
	jsr L6094+1	; 6085
L6088
	beq L608a	; 6088
L608a
	lda #$11	; 608a
L608c
	sta $dc0e	; 608c
L608f
	rts 	; 608f
L6090
	ldx #$a2	; 6090
L6092
	ldx #$a2	; 6092
L6094
	ldx #$a6	; 6094
L6096
	nop 	; 6096
L6097
	nop	; 6097
	ldx #$07
L6099
	dex 	; 6099
L609a
	bne L6099	; 609a
L609c
	lda $d012	; 609c
L609f
	cmp $d012	; 609f
L60a2
	rts 	; 60a2
L60a3
	!byte $40,$00,$50,$00,$60,$00,$70,$00,$80,$00,$e0,$00,$58,$00,$00,$00,$00,$08,$00,$00,$00,$00,$c8,$00
	!byte $be,$01,$01,$00,$60,$7f,$00,$00,$03,$03,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
L60d2
	!byte $00
L60d3
	!byte $01
L60d4
	!byte $0d,$03,$05,$0e,$04,$02,$06,$02,$0b
L60dd
	ldx #$00	; 60dd
L60df
	lda #$08	; 60df
L60e1
	cpx #$f8	; 60e1
L60e3
	bcc L60e7	; 60e3
L60e5
	lda #$00	; 60e5
L60e7
	sta $6e00,x	; 60e7
L60ea
	inx 	; 60ea
L60eb
	bne L60df	; 60eb
L60ed
	ldy #$e0	; 60ed
L60ef
	tya 	; 60ef
L60f0
	sta $6f00,x	; 60f0
L60f3
	; 60f3
L60f9
	clc 	; 60f9
L60fa
	adc #$08	; 60fa
L60fc
	tay 	; 60fc
L60fd
	lda #$00	; 60fd
L60ff
	cpx #$04	; 60ff
L6101
	bcc L6107	; 6101
L6103
	cpx #$24	; 6103
L6105
	bcc L6109	; 6105
L6107
	lda #$01	; 6107
L6109
	sta $6f40,x	; 6109
L610c
	inx 	; 610c
L610d
	cpx #$40	; 610d
L610f
	bne L60ef	; 610f
L6111
	lda #$00	; 6111
L6113
	sta $10	; 6113
L6115
	sta $12	; 6115
L6117
	sta $14	; 6117
L6119
	sta $16	; 6119
L611b
	sta L60d2	; 611b
L611e
	lda #$70	; 611e
L6120
	sta $11	; 6120
L6122
	lda #$72	; 6122
L6124
	sta $13	; 6124
L6126
	lda #$74	; 6126
L6128
	sta $15	; 6128
L612a
	lda #$76	; 612a
L612c
	sta $17	; 612c
L612e
	lda #$00	; 612e
L6130
	sta $20	; 6130
L6132
	lda #$1b	; 6132
L6134
	sta $21	; 6134
L6136
	rts 	; 6136

seta	cmp #14			; top line: not in lines an NTSC picture shows at the bottom
	bcs +
	lda #14
+	sta $d012
	rts
seth	cmp #28			; the routine started here draws until line 262. The music starts at line 11 and must be done before that:
	bcs +			; else it is called again while unfinished. Lines 13-40 aren't shown on NTSC
	lda #28
+	sta $d012
	rts
s6	lda $d008
	clc
	adc #$30
	cmp #$5d
	bcc +
	lda #$5d
+	rts
getb	lda ($12),y
	cmp #$30
	bcs +
	cmp #BM
	bcc +
	lda #BM
+	rts
move	lda $9f3d
	beq +
	jmp L6750
+	lda $18			; sprites and colors are needed again, but nothing moves on
	pha
	lda $20
	pha
	lda $21
	pha
	lda L6aee
	pha
	lda L6aee+1
	pha
	jsr L6750
	pla
	sta L6aee+1
	pla
	sta L6aee
	pla
	sta $21
	pla
	sta $20
	pla
	sta $18
	rts

	!if * > $6200 { !error "too long before $6200: ", * }
	!fill $6200-*,0
L6200
	jmp L621b	; 6200
L6203
	jmp L62bf	; 6203
L6206
	jmp L62fa	; 6206
L6209
	jmp L631c	; 6209
L620c
	jmp L6400	; 620c
L620f
	jmp L64fd	; 620f
L6212
	jmp L651d	; 6212
L6215
	jmp L6600	; 6215
L6218
	jmp L671d	; 6218
L621b
	pha 	; 621b
L621c
	txa 	; 621c
L621d
	pha 	; 621d
L621e
	tya 	; 621e
L621f
	pha 	; 621f
L6220
	lda $01	; 6220
L6222
	pha 	; 6222
L6223
	lda #$35	; 6223
L6225
	sta $01	; 6225
L6227
	lda #$08	; 6227
L6229
	sta $d011	; 6229
L622c
	ldy L60d2	; 622c
L622f
	lda ($10),y	; 622f
L6231
	cmp #$38	; 6231
L6233
	bcs L6259	; 6233
L6235
	cmp #$10	; 6235
L6237
	bcs L6249	; 6237
L6239
	jsr seta	; 6239
L623c
	jsr getb	; 623c
L623e
	sta L6307+1	; 623e
L6241
	lda #$03	; 6241
L6243
	sta $fffe	; 6243
L6246
	jmp L628c	; 6246
L6249
	jsr seth	; 6249
L624c
	jsr getb	; 624c
L624e
	sta L6493+1	; 624e
L6251
	lda #$0c	; 6251
L6253
	sta $fffe	; 6253
L6256
	jmp L627b	; 6256
L6259
	ldx #$00	; 6259
L625b
	inx 	; 625b
L625c
	sbc #$06	; 625c
L625e
	cmp #$37	; 625e
L6260
	bcs L625b	; 6260
L6262
	stx L6537+1	; 6262
L6265
	sta $d012	; 6265
L6268
	adc #$01	; 6268
L626a
	and #$07	; 626a
L626c
	ora #$18	; 626c
L626e
	sta $d011	; 626e
L6271
	lda ($12),y	; 6271
L6273
	sta L66c5+1	; 6273
L6276
	lda #$12	; 6276
L6278
	sta $fffe	; 6278
L627b
	lda ($16),y	; 627b
L627d
	sta $2d	; 627d
L627f
	lsr	; 627f
L6280
	sta $2f	; 6280
L6282
	lda ($14),y	; 6282
L6284
	sta $2c	; 6284
L6286
	ror	; 6286
L6287
	sta $2e	; 6287
L6289
	jsr move	; 6289
L628c
	lda $9f3d
	beq L62ac
	inc L60d2
L628f
	bne L6299	; 628f
L6291
	inc $11	; 6291
L6293
	inc $13	; 6293
L6295
	inc $15	; 6295
L6297
	inc $17	; 6297
L6299
	lda $11	; 6299
L629b
	cmp #$72	; 629b
L629d
	bcc L62a9	; 629d
L629f
	lda L60d2	; 629f
L62a2
	cmp #$00	; 62a2
L62a4
	bne L62a9	; 62a4
L62a6
	jsr L6111	; 62a6
L62a9
	jsr L6af3	; 62a9
L62ac
	inc $d019	; 62ac
L62af
	lda $dc0d	; 62af
L62b2
	cli 	; 62b2
L62b3
	jsr $9000	; 62b3
L62b6
	pla 	; 62b6
L62b7
	sta $01	; 62b7
L62b9
	pla 	; 62b9
L62ba
	tay 	; 62ba
L62bb
	pla 	; 62bb
L62bc
	tax 	; 62bc
L62bd
	pla 	; 62bd
L62be
	rti 	; 62be
L62bf
	pha 	; 62bf
L62c0
	lda $01	; 62c0
L62c2
	pha 	; 62c2
L62c3
	lda #$35	; 62c3
L62c5
	sta $01	; 62c5
L62c7
	sec 	; 62c7
L62c8
	lda #$05	; 62c8
L62ca
	sbc #$01	; 62ca
L62cc
	bcs L62ca	; 62cc
L62ce
	lda #$00	; 62ce
L62d0
	sta $d020	; 62d0
L62d3
	sta $d021	; 62d3
L62d6
	sec 	; 62d6
L62d7
	lda #$15	; 62d7
L62d9
	sbc #$01	; 62d9
L62db
	bcs L62d9	; 62db
L62dd
	nop	; 62dd
	lda #$03
L62df
	sta $d020	; 62df
L62e2
	sta $d021	; 62e2
L62e5
	lda #$06	; 62e5
L62e7
	sta $fffe	; 62e7
L62ea
	lda #$f9	; 62ea
L62ec
	sta $d012	; 62ec
L62ef
	inc $d019	; 62ef
L62f2
	lda $dc0d	; 62f2
L62f5
	pla 	; 62f5
L62f6
	sta $01	; 62f6
L62f8
	pla 	; 62f8
L62f9
	rti 	; 62f9
L62fa
	pha 	; 62fa
L62fb
	lda $01	; 62fb
L62fd
	pha 	; 62fd
L62fe
	lda #$35	; 62fe
L6300
	sta $01	; 6300
L6302
	lda #$09	; 6302
L6304
	sta $fffe	; 6304
L6307
	lda #$00	; 6307
L6309
	sta $d012	; 6309
L630c
	lda #$80	; 630c
L630e
	sta $d011	; 630e
L6311
	inc $d019	; 6311
L6314
	lda $dc0d	; 6314
L6317
	pla 	; 6317
L6318
	sta $01	; 6318
L631a
	pla 	; 631a
L631b
	rti 	; 631b
L631c
	pha 	; 631c
L631d
	lda $01	; 631d
L631f
	pha 	; 631f
L6320
	lda #$35	; 6320
L6322
	sta $01	; 6322
L6324
	sec 	; 6324
L6325
	lda #$05	; 6325
L6327
	sbc #$01	; 6327
L6329
	bcs L6327	; 6329
L632b
	lda #$00	; 632b
L632d
	sta $d020	; 632d
L6330
	sta $d021	; 6330
L6333
	lda #$00	; 6333
L6335
	sta $fffe	; 6335
L6338
	lda #$00	; 6338
L633a
	sta $d012	; 633a
L633d
	sta $d011	; 633d
L6340
	inc $d019	; 6340
L6343
	lda $dc0d	; 6343
L6346
	sec 	; 6346
L6347
	lda #$11	; 6347
L6349
	sbc #$01	; 6349
L634b
	bcs L6349	; 634b
L634d
	nop	; 634d
	lda #$0a
L634f
	sta $d020	; 634f
L6352
	sta $d021	; 6352
L6355
	pla 	; 6355
L6356
	sta $01	; 6356
L6358
	pla 	; 6358
L6359
	rti 	; 6359
	!if * > $6400 { !error "too long before $6400: ", * }
	!fill $6400-*,0
L6400
	pha 	; 6400
L6401
	txa 	; 6401
L6402
	pha 	; 6402
L6403
	tya 	; 6403
L6404
	pha 	; 6404
L6405
	lda $01	; 6405
L6407
	pha 	; 6407
L6408
	lda #$35	; 6408
L640a
	sta $01	; 640a
L640c
	sec 	; 640c
L640d
	lda #TS	; 640d
L640f
	sbc $dc04	; 640f
L6412
	and #$07	; 6412
L6414
	sta L6417+1	; 6414
L6417
	bpl L6419	; 6417
	!if >* != >(*+8) { !error "slide crosses a page ", * }
L6419
	ora #$09	; 6419
L641b
	ora #$09	; 641b
L641d
	ora #$09	; 641d
L641f
	ora $ea	; 641f
L6421
	nop	; 6421
	lda #$00
L6423
	sta $d020	; 6423
L6426
	sta $d021	; 6426
L6429
	lda $d012	; 6429
L642c
	clc 	; 642c
L642d
	adc #$01	; 642d
L642f
	sta $d001	; 642f
L6432
	sta $d003	; 6432
L6435
	sta $d005	; 6435
L6438
	sta $d007	; 6438
L643b
	sta $d009	; 643b
L643e
	sta $d00b	; 643e
L6441
	sta $d00d	; 6441
L6444
	lda #$7f	; 6444
L6446
	sta $d015	; 6446
L6449
	ldx #$0b	; 6449
L644b
	dex 	; 644b
L644c
	bne L644b	; 644c
L644e
	nop	; 644e
	nop 
L644f
	lda #$03	; 644f
L6451
	ldy #$13	; 6451
L6453
	dec $d016	; 6453
L6456
	sta $d021	; 6456
L6459
	inc $d016	; 6459
L645c
	nop 	; 645c
L645d
	nop 	; 645d
L645e
	bit $ea	; 645e
L645f
	nop 	; 645f
L6460
	nop 	; 6460
L6461
	nop 	; 6461
L6462
	nop 	; 6462
L6463
	nop 	; 6463
L6464
	nop 	; 6464
L6465
	nop 	; 6465
L6466
	nop 	; 6466
L6467
	nop 	; 6467
L6468
	nop 	; 6468
L6469
	nop 	; 6469
L646a
	nop 	; 646a
L646b
	nop 	; 646b
L646c
	dec $d016	; 646c
L646f
	inc $d016	; 646f
L6472
	lda $00	; 6472
L6474
	dey 	; 6474
L6475
	bne L645e	; 6475
L6477
	nop 	; 6477
L6478
	ldx $d012	; 6478
L647b
	nop 	; 647b
L647c
	nop 	; 647c
L647d
	nop 	; 647d
L647e
	nop
	nop
L6480
	lda $6e00,x	; 6480
L6483
	sta $d011	; 6483
L6486
	dec $d017	; 6486
L6489
	dec $d016	; 6489
L648c
	inc $d016	; 648c
L648f
	inc $d017	; 648f
L6492
	inx 	; 6492
L6493
	cpx #$00	; 6493
L6495
	bne L647b	; 6495
L6497
	nop
	nop
	nop
	nop
	bit $ea
L649c
	lda #$00	; 649c
L649e
	sta $d015	; 649e
L64a1
	sta $d027	; 64a1
L64a4
	sta $d02c	; 64a4
L64a7
	dec $d016	; 64a7
L64aa
	sta $d021	; 64aa
L64ad
	inc $d016	; 64ad
L64b0
	sta $d028	; 64b0
L64b3
	sta $d02b	; 64b3
L64b6
	sta $d02d	; 64b6
L64b9
	inx 	; 64b9
L64ba
	lda $6e00,x	; 64ba
L64bd
	sta $d011	; 64bd
L64c0
	ldy $00	; 64c0
L64c2
	ldy #$10	; 64c2
L64c4
	dey 	; 64c4
L64c5
	bne L64c4	; 64c5
L64c7
	nop
	nop
	lda #$0a
L64c9
	sta $d020	; 64c9
L64cc
	sta $d021	; 64cc
L64cf
	inx 	; 64cf
L64d0
	inx 	; 64d0
L64d1
	lda $6e00,x	; 64d1
L64d4
	sta $d011	; 64d4
L64d7
	ldx #$00	; 64d7
L64d9
	ldy #$00	; 64d9
L64db
	lda $d012	; 64db
L64de
	bpl L64e8	; 64de
L64e0
	cmp #$f9	; 64e0
L64e2
	bcs L64e8	; 64e2
L64e4
	ldx #$0f	; 64e4
L64e6
	ldy #$f9	; 64e6
L64e8
	stx $fffe	; 64e8
L64eb
	sty $d012	; 64eb
L64ee
	inc $d019	; 64ee
L64f1
	lda $dc0d	; 64f1
L64f4
	pla 	; 64f4
L64f5
	sta $01	; 64f5
L64f7
	pla 	; 64f7
L64f8
	tay 	; 64f8
L64f9
	pla 	; 64f9
L64fa
	tax 	; 64fa
L64fb
	pla 	; 64fb
L64fc
	rti 	; 64fc
L64fd
	pha 	; 64fd
L64fe
	lda $01	; 64fe
L6500
	pha 	; 6500
L6501
	lda #$35	; 6501
L6503
	sta $01	; 6503
L6505
	lda #$00	; 6505
L6507
	sta $d011	; 6507
L650a
	sta $d012	; 650a
L650d
	lda #$00	; 650d
L650f
	sta $fffe	; 650f
L6512
	inc $d019	; 6512
L6515
	lda $dc0d	; 6515
L6518
	pla 	; 6518
L6519
	sta $01	; 6519
L651b
	pla 	; 651b
L651c
	rti 	; 651c
L651d
	pha 	; 651d
L651e
	lda $01	; 651e
L6520
	pha 	; 6520
L6521
	lda #$35	; 6521
L6523
	sta $01	; 6523
L6525
	clc 	; 6525
L6526
	lda $d012	; 6526
L6529
	adc #$06	; 6529
L652b
	sta $d012	; 652b
L652e
	adc #$01	; 652e
L6530
	and #$07	; 6530
L6532
	ora #$18	; 6532
L6534
	sta $d011	; 6534
L6537
	lda #$00	; 6537
L6539
	sbc #$00	; 6539
L653b
	sta L6537+1	; 653b
L653e
	bne L654d	; 653e
L6540
	lda #$15	; 6540
L6542
	sta $fffe	; 6542
L6545
	lda $d012	; 6545
L6548
	adc #$03	; 6548
L654a
	sta $d012	; 654a
L654d
	inc $d019	; 654d
L6550
	lda $dc0d	; 6550
L6553
	pla 	; 6553
L6554
	sta $01	; 6554
L6556
	pla 	; 6556
L6557
	rti 	; 6557
	!if * > $6600 { !error "too long before $6600: ", * }
	!fill $6600-*,0
L6600
	pha 	; 6600
L6601
	txa 	; 6601
L6602
	pha 	; 6602
L6603
	tya 	; 6603
L6604
	pha 	; 6604
L6605
	lda $01	; 6605
L6607
	pha 	; 6607
L6608
	lda #$35	; 6608
L660a
	sta $01	; 660a
L660c
	sec 	; 660c
L660d
	lda #TS	; 660d
L660f
	sbc $dc04	; 660f
L6612
	and #$07	; 6612
L6614
	sta L6617+1	; 6614
L6617
	bpl L6619	; 6617
	!if >* != >(*+8) { !error "slide crosses a page ", * }
L6619
	ora #$09	; 6619
L661b
	ora #$09	; 661b
L661d
	ora #$09	; 661d
L661f
	ora $ea	; 661f
L6621
	nop	; 6621
	lda $d012
L6624
	clc 	; 6624
L6625
	adc #$02	; 6625
L6627
	sta $d001	; 6627
L662a
	sta $d003	; 662a
L662d
	sta $d005	; 662d
L6630
	sta $d007	; 6630
L6633
	sta $d009	; 6633
L6636
	sta $d00b	; 6636
L6639
	sta $d00d	; 6639
L663c
	lda #$7f	; 663c
L663e
	sta $d015	; 663e
L6641
	ldx #$02	; 6641
L6643
	dex 	; 6643
L6644
	bne L6643	; 6644
L6646
	nop	; 6646
	nop 
L6647
	nop 	; 6647
L6648
	lda $d011	; 6648
L664b
	ora #$78	; 664b
L664d
	ldx #$00	; 664d
L664f
	stx $d020	; 664f
L6652
	sta $d011	; 6652
L6655
	lda #$02	; 6655
L6657
	sta $d021	; 6657
L665a
	lda #$03	; 665a
L665c
	sta $d022	; 665c
L665f
	lda #$04	; 665f
L6661
	sta $d023	; 6661
L6664
	lda #$05	; 6664
L6666
	sta $d024	; 6666
L6669
	ldx #$05	; 6669
L666b
	dex 	; 666b
L666c
	bne L666b	; 666c
L666e
	nop	; 666e
	ldx $00
L6670
	ldx #$c8	; 6670
L6672
	lda $d011	; 6672
L6675
	and #$5f	; 6675
L6677
	dec $d016	; 6677
L667a
	sta $d011	; 667a
L667d
	stx $d016	; 667d
L6680
	sec 	; 6680
L6681
	sbc #$04	; 6681
L6683
	ldy #$12	; 6683
L6685
	bit $ea	; 6685
L6686
	nop 	; 6686
L6687
	nop 	; 6687
L6688
	nop 	; 6688
L6689
	nop 	; 6689
L668a
	nop 	; 668a
L668b
	nop 	; 668b
L668c
	nop 	; 668c
L668d
	nop 	; 668d
L668e
	nop 	; 668e
L668f
	nop 	; 668f
L6690
	nop 	; 6690
L6691
	nop 	; 6691
L6692
	nop 	; 6692
L6693
	dec $d016	; 6693
L6696
	sta $d011	; 6696
L6699
	stx $d016	; 6699
L669c
	sec 	; 669c
L669d
	sbc #$07	; 669d
L669f
	ora #$58	; 669f
L66a1
	nop
	nop
L66a3
	dey 	; 66a3
L66a4
	bne L6689	; 66a4
L66a6
	nop
	nop
	bit $ea
L66aa
	nop 	; 66aa
L66ab
	nop 	; 66ab
L66ac
	nop
	nop
L66ae
	dec $d017	; 66ae
L66b1
	dec $d016	; 66b1
L66b4
	sta $d011	; 66b4
L66b7
	stx $d016	; 66b7
L66ba
	inc $d017	; 66ba
L66bd
	sec 	; 66bd
L66be
	sbc #$07	; 66be
L66c0
	ora #$58	; 66c0
L66c2
	ldy $d012	; 66c2
L66c5
	cpy #$00	; 66c5
L66c7
	bne L66aa	; 66c7
L66c9
	ldy $1c			; 0, one cycle more	; 66c9
L66cb
	sty $d025	; 66cb
L66ce
	sty $d02c	; 66ce
L66d1
	adc #$05	; 66d1
L66d3
	ora #$78	; 66d3
L66d5
	dec $d016	; 66d5
L66d8
	sta $d011	; 66d8
L66db
	stx $d016	; 66db
L66de
	sty $d026	; 66de
L66e1
	ldx #$0c	; 66e1
L66e3
	dex 	; 66e3
L66e4
	bne L66e3	; 66e4
L66e6
	inc $d019	; 66e6
L66e9
	ldx $dc0d	; 66e9
L66ec
	ldx #$00	; 66ec
L66ee
	stx $d015	; 66ee
L66f1
	nop
	bit $ea
	and #$1f
L66f3
	ldx #$0a	; 66f3
L66f5
	stx $d021	; 66f5
L66f8
	stx $d020	; 66f8
L66fb
	sta $d011	; 66fb
L66fe
	ldx #$18	; 66fe
L6700
	lda $d012	; 6700
L6703
	clc 	; 6703
L6704
	adc #$04	; 6704
L6706
	cmp #$f8	; 6706
L6708
	bcc L670e	; 6708
L670a
	lda #$f9	; 670a
L670c
	ldx #$0f	; 670c
L670e
	sta $d012	; 670e
L6711
	stx $fffe	; 6711
L6714
	pla 	; 6714
L6715
	sta $01	; 6715
L6717
	pla 	; 6717
L6718
	tay 	; 6718
L6719
	pla 	; 6719
L671a
	tax 	; 671a
L671b
	pla 	; 671b
L671c
	rti 	; 671c
L671d
	pha 	; 671d
L671e
	lda $01	; 671e
L6720
	pha 	; 6720
L6721
	lda #$35	; 6721
L6723
	sta $01	; 6723
L6725
	clc 	; 6725
L6726
	lda $d012	; 6726
L6729
	adc #$07	; 6729
L672b
	and #$07	; 672b
L672d
	ora #$18	; 672d
L672f
	sta $d011	; 672f
L6732
	lda $d012	; 6732
L6735
	adc #$06	; 6735
L6737
	cmp #$f7	; 6737
L6739
	bcc L6742	; 6739
L673b
	lda #$0f	; 673b
L673d
	sta $fffe	; 673d
L6740
	lda #$f9	; 6740
L6742
	sta $d012	; 6742
L6745
	inc $d019	; 6745
L6748
	lda $dc0d	; 6748
L674b
	pla 	; 674b
L674c
	sta $01	; 674c
L674e
	pla 	; 674e
L674f
	rti 	; 674f
L6750
	lda #$3f	; 6750
L6752
	sta $23	; 6752
L6754
	sta $25	; 6754
L6756
	sta $27	; 6756
L6758
	sta $29	; 6758
L675a
	sta $2b	; 675a
L675c
	clc 	; 675c
L675d
	lda $20	; 675d
L675f
	adc $2c	; 675f
L6761
	tax 	; 6761
L6762
	lda $21	; 6762
L6764
	adc $2d	; 6764
L6766
	cmp #$1b	; 6766
L6768
	bcs L6770	; 6768
L676a
	inc $18	; 676a
L676c
	stx $20	; 676c
L676e
	sta $21	; 676e
L6770
	clc 	; 6770
L6771
	lda $20	; 6771
L6773
	adc $2e	; 6773
L6775
	sta $26	; 6775
L6777
	lda $21	; 6777
L6779
	adc $2f	; 6779
L677b
	cmp #$3f	; 677b
L677d
	bcs L67a3	; 677d
L677f
	sta $27	; 677f
L6781
	clc 	; 6781
L6782
	lda $26	; 6782
L6784
	adc $2c	; 6784
L6786
	sta $28	; 6786
L6788
	lda $27	; 6788
L678a
	adc $2d	; 678a
L678c
	cmp #$3f	; 678c
L678e
	bcs L67a3	; 678e
L6790
	sta $29	; 6790
L6792
	clc 	; 6792
L6793
	lda $28	; 6793
L6795
	adc $2c	; 6795
L6797
	sta $2a	; 6797
L6799
	lda $29	; 6799
L679b
	adc $2d	; 679b
L679d
	cmp #$3f	; 679d
L679f
	bcs L67a3	; 679f
L67a1
	sta $2b	; 67a1
L67a3
	sec 	; 67a3
L67a4
	lda $20	; 67a4
L67a6
	sbc $2e	; 67a6
L67a8
	sta $24	; 67a8
L67aa
	lda $21	; 67aa
L67ac
	bmi L67c3	; 67ac
L67ae
	sbc $2f	; 67ae
L67b0
	bcc L67c3	; 67b0
L67b2
	sta $25	; 67b2
L67b4
	sec 	; 67b4
L67b5
	lda $24	; 67b5
L67b7
	sbc $2c	; 67b7
L67b9
	sta $22	; 67b9
L67bb
	lda $25	; 67bb
L67bd
	sbc $2d	; 67bd
L67bf
	bcc L67c3	; 67bf
L67c1
	sta $23	; 67c1
L67c3
	ldx $2b	; 67c3
L67c5
	lda $6f40,x	; 67c5
L67c8
	asl	; 67c8
L67c9
	ldx $29	; 67c9
L67cb
	ora $6f40,x	; 67cb
L67ce
	asl	; 67ce
L67cf
	ldx $27	; 67cf
L67d1
	ora $6f40,x	; 67d1
L67d4
	asl	; 67d4
L67d5
	ldx $25	; 67d5
L67d7
	ora $6f40,x	; 67d7
L67da
	asl	; 67da
L67db
	ldx $23	; 67db
L67dd
	ora $6f40,x	; 67dd
L67e0
	ora #$60	; 67e0
L67e2
	sta $d010	; 67e2
L67e5
	ldx $23	; 67e5
L67e7
	lda $22	; 67e7
L67e9
	lsr	; 67e9
L67ea
	lsr	; 67ea
L67eb
	lsr	; 67eb
L67ec
	lsr	; 67ec
L67ed
	lsr	; 67ed
L67ee
	ora $6f00,x	; 67ee
L67f1
	sta $d000	; 67f1
L67f4
	ldx $25	; 67f4
L67f6
	lda $24	; 67f6
L67f8
	lsr	; 67f8
L67f9
	lsr	; 67f9
L67fa
	lsr	; 67fa
L67fb
	lsr	; 67fb
L67fc
	lsr	; 67fc
L67fd
	ora $6f00,x	; 67fd
L6800
	sta $d002	; 6800
L6803
	ldx $27	; 6803
L6805
	lda $26	; 6805
L6807
	lsr	; 6807
L6808
	lsr	; 6808
L6809
	lsr	; 6809
L680a
	lsr	; 680a
L680b
	lsr	; 680b
L680c
	ora $6f00,x	; 680c
L680f
	sta $d004	; 680f
L6812
	ldx $29	; 6812
L6814
	lda $28	; 6814
L6816
	lsr	; 6816
L6817
	lsr	; 6817
L6818
	lsr	; 6818
L6819
	lsr	; 6819
L681a
	lsr	; 681a
L681b
	ora $6f00,x	; 681b
L681e
	sta $d006	; 681e
L6821
	ldx $2b	; 6821
L6823
	lda $2a	; 6823
L6825
	lsr	; 6825
L6826
	lsr	; 6826
L6827
	lsr	; 6827
L6828
	lsr	; 6828
L6829
	lsr	; 6829
L682a
	ora $6f00,x	; 682a
L682d
	sta $d008	; 682d
L6830
	lda #$e8	; 6830
L6832
	sta $d00a	; 6832
L6835
	lda #$58	; 6835
L6837
	sta $d00c	; 6837
L683a
	clc 	; 683a
L683b
	lda L6aee	; 683b
L683e
	adc L6af0	; 683e
L6841
	sta L6aee	; 6841
L6844
	lda L6aef	; 6844
L6847
	adc L6af1	; 6847
L684a
	sta L6aef	; 684a
L684d
	sec 	; 684d
L684e
	lda $20	; 684e
L6850
	sbc L6aee	; 6850
L6853
	sta $20	; 6853
L6855
	lda $21	; 6855
L6857
	sbc L6aef	; 6857
L685a
	sta $21	; 685a
L685c
	lda $fffe	; 685c
L685f
	cmp #$12	; 685f
L6861
	beq L686b	; 6861
L6863
	cmp #$0c	; 6863
L6865
	bne L686a	; 6865
L6867
	jmp L6a23	; 6867
L686a
	rts 	; 686a
L686b
	lda #$60	; 686b
L686d
	sta $d01c	; 686d
L6870
	ldy $18	; 6870
L6872
	ldx #$00	; 6872
L6874
	lda $23,x	; 6874
L6876
	cmp #$3f	; 6876
L6878
	beq L687f	; 6878
L687a
	sec 	; 687a
L687b
	sbc #$07	; 687b
L687d
	bcs L6884	; 687d
L687f
	iny 	; 687f
L6880
	inx 	; 6880
L6881
	inx 	; 6881
L6882
	bne L6874	; 6882
L6884
	stx $19	; 6884
L6886
	clc 	; 6886
L6887
	adc #$01	; 6887
L6889
	sta $1b	; 6889
L688b
	lda L60d3,y	; 688b
L688e
	sta L6655+1	; 688e
L6891
	sta $d02c	; 6891
L6894
	lda $21,x	; 6894
L6896
	cmp #$07	; 6896
L6898
	bcs L68c2	; 6898
L689a
	lda L60d2,y	; 689a
L689d
	sta $d025	; 689d
L68a0
	lda $cffe,x	; 68a0
L68a3
	adc #$20	; 68a3
L68ab
	sec 	; 68ab
L68ac
	sbc #$0a	; 68ac
L68ae
	bcc L68c2	; 68ae
L68b0
	pha 	; 68b0
L68b1
	and #$03	; 68b1
L68b3
	cmp #$03	; 68b3
L68b5
	bne L68ba	; 68b5
L68b7
	inc $d00a	; 68b7
L68ba
	pla 	; 68ba
L68bb
	lsr	; 68bb
L68bc
	lsr	; 68bc
L68bd
	clc 	; 68bd
L68be
	adc #$e8	; 68be
L68c0
	bne L68c4	; 68c0
L68c2
	lda #$e7	; 68c2
L68c4
	sta $6ffd	; 68c4
L68c7
	ldx #$00	; 68c7
L68c9
	lda #$00	; 68c9
L68cb
	sta $6c00,x	; 68cb
L68ce
	inx 	; 68ce
L68cf
	cpx $1b	; 68cf
L68d1
	bne L68cb	; 68d1
L68d3
	ldx $19	; 68d3
L68d5
	lda $22,x	; 68d5
L68d7
	lsr	; 68d7
L68d8
	lsr	; 68d8
L68d9
	lsr	; 68d9
L68da
	lsr	; 68da
L68db
	lsr	; 68db
L68dc
	ora #$08	; 68dc
L68de
	ldx $1b	; 68de
L68e0
	sta $6bff,x	; 68e0
L68e3
	lda L60d4,y	; 68e3
L68e6
	sta $d7ff,x	; 68e6
L68e9
	cpx #$28	; 68e9
L68eb
	bcc L68f0	; 68eb
L68ed
	jmp L69d4	; 68ed
L68f0
	stx $1a	; 68f0
L68f2
	ldx $19	; 68f2
L68f4
	inx 	; 68f4
L68f5
	inx 	; 68f5
L68f6
	stx $19	; 68f6
L68f8
	iny 	; 68f8
L68f9
	lda $23,x	; 68f9
L68fb
	sec 	; 68fb
L68fc
	sbc #$06	; 68fc
L68fe
	cmp #$29	; 68fe
L6900
	bcc L6904	; 6900
L6902
	lda #$29	; 6902
L6904
	sta $1b	; 6904
L6906
	ldx $1a	; 6906
L6908
	lda #$08	; 6908
L690a
	sta $6c00,x	; 690a
L690d
	lda L60d3,y	; 690d
L6910
	sta $d800,x	; 6910
L6913
	inx 	; 6913
L6914
	cpx $1b	; 6914
L6916
	bne L6908	; 6916
L6918
	ldx $19	; 6918
L691a
	lda $22,x	; 691a
L691c
	lsr	; 691c
L691d
	lsr	; 691d
L691e
	lsr	; 691e
L691f
	lsr	; 691f
L6920
	lsr	; 6920
L6921
	ora #$40	; 6921
L6923
	ldx $1b	; 6923
L6925
	sta $6bff,x	; 6925
L6928
	lda L60d3,y	; 6928
L692b
	sta $d7ff,x	; 692b
L692e
	lda L60d4,y	; 692e
L6931
	sta L665a+1	; 6931
L6934
	cpx #$28	; 6934
L6936
	bcc L693b	; 6936
L6938
	jmp L69d4	; 6938
L693b
	stx $1a	; 693b
L693d
	ldx $19	; 693d
L693f
	inx 	; 693f
L6940
	inx 	; 6940
L6941
	stx $19	; 6941
L6943
	iny 	; 6943
L6944
	lda $23,x	; 6944
L6946
	sec 	; 6946
L6947
	sbc #$06	; 6947
L6949
	cmp #$29	; 6949
L694b
	bcc L694f	; 694b
L694d
	lda #$29	; 694d
L694f
	sta $1b	; 694f
L6951
	ldx $1a	; 6951
L6953
	lda #$40	; 6953
L6955
	sta $6c00,x	; 6955
L6958
	inx 	; 6958
L6959
	cpx $1b	; 6959
L695b
	bne L6955	; 695b
L695d
	ldx $19	; 695d
L695f
	lda $22,x	; 695f
L6961
	lsr	; 6961
L6962
	lsr	; 6962
L6963
	lsr	; 6963
L6964
	lsr	; 6964
L6965
	lsr	; 6965
L6966
	ora #$48	; 6966
L6968
	ldx $1b	; 6968
L696a
	sta $6bff,x	; 696a
L696d
	lda L60d4,y	; 696d
L6970
	sta $d7ff,x	; 6970
L6973
	cpx #$28	; 6973
L6975
	bcc L697a	; 6975
L6977
	jmp L69d4	; 6977
L697a
	stx $1a	; 697a
L697c
	ldx $19	; 697c
L697e
	inx 	; 697e
L697f
	inx 	; 697f
L6980
	stx $19	; 6980
L6982
	iny 	; 6982
L6983
	lda $23,x	; 6983
L6985
	sec 	; 6985
L6986
	sbc #$06	; 6986
L6988
	cmp #$29	; 6988
L698a
	bcc L698e	; 698a
L698c
	lda #$29	; 698c
L698e
	sta $1b	; 698e
L6990
	ldx $1a	; 6990
L6992
	lda #$08	; 6992
L6994
	sta $6c00,x	; 6994
L6997
	lda L60d3,y	; 6997
L699a
	sta $d800,x	; 699a
L699d
	inx 	; 699d
L699e
	cpx $1b	; 699e
L69a0
	bne L6992	; 69a0
L69a2
	ldx $19	; 69a2
L69a4
	lda $22,x	; 69a4
L69a6
	lsr	; 69a6
L69a7
	lsr	; 69a7
L69a8
	lsr	; 69a8
L69a9
	lsr	; 69a9
L69aa
	lsr	; 69aa
L69ab
	ora #$80	; 69ab
L69ad
	ldx $1b	; 69ad
L69af
	sta $6bff,x	; 69af
L69b2
	lda L60d3,y	; 69b2
L69b5
	sta $d7ff,x	; 69b5
L69b8
	lda L60d4,y	; 69b8
L69bb
	sta L665f+1	; 69bb
L69be
	cpx #$28	; 69be
L69c0
	bcc L69c5	; 69c0
L69c2
	jmp L69d4	; 69c2
L69c5
	lda #$80	; 69c5
L69c7
	sta $6c00,x	; 69c7
L69ca
	inx 	; 69ca
L69cb
	cpx #$28	; 69cb
L69cd
	bne L69c7	; 69cd
L69cf
	inc $19	; 69cf
L69d1
	inc $19	; 69d1
L69d3
	iny 	; 69d3
L69d4
	ldx $19	; 69d4
L69d6
	lda $d000,x	; 69d6
L69d9
	cmp #$50	; 69d9
L69db
	bcc L69e1	; 69db
L69dd
	cmp #$89	; 69dd
L69df
	bcc L69e2	; 69df
L69e1
	dey 	; 69e1
L69e2
	sec 	; 69e2
L69e3
	sbc #$59	; 69e3
L69e5
	bcc L69fb	; 69e5
L69e7
	cmp #$30	; 69e7
L69e9
	bcs L69fb	; 69e9
L69eb
	pha 	; 69eb
L69ec
	and #$03	; 69ec
L69ee
	bne L69f3	; 69ee
L69f0
	dec $d00c	; 69f0
L69f3
	pla 	; 69f3
L69f4
	lsr	; 69f4
L69f5
	lsr	; 69f5
L69f6
	clc 	; 69f6
L69f7
	adc #$f4	; 69f7
L69f9
	bne L69fd	; 69f9
L69fb
	lda #$e7	; 69fb
L69fd
	sta $6ffe	; 69fd
L6a00
	lda L60d3,y	; 6a00
L6a03
	sta $d026	; 6a03
L6a06
	lda L60d4,y	; 6a06
L6a09
	sta $d02d	; 6a09
L6a0c
	lda #$e6	; 6a0c
L6a0e
	sta $6ff8	; 6a0e
L6a11
	sta $6ff9	; 6a11
L6a14
	sta $6ffa	; 6a14
L6a17
	sta $6ffb	; 6a17
L6a1a
	sta $6ffc	; 6a1a
L6a1d
	lda #$00	; 6a1d
L6a1f
	sta $d027	; 6a1f
L6a22
	rts 	; 6a22
L6a23
	lda L6af2	; 6a23
L6a26
	cmp #$02	; 6a26
L6a28
	bcc L6a2c	; 6a28
L6a2a
	bcs L6a9e	; 6a2a
L6a2c
	lda $d004	; 6a2c
L6a2f
	clc 	; 6a2f
L6a30
	adc #$02	; 6a30
L6a32
	cmp #$80	; 6a32
L6a34
	bcc L6a3c	; 6a34
L6a36
	cmp #$f0	; 6a36
L6a38
	bcs L6a3c	; 6a38
L6a3a
	lda #$80	; 6a3a
L6a3c
	sta $d002	; 6a3c
L6a3f
	cmp #$f0	; 6a3f
L6a41
	lda $d010	; 6a41
L6a44
	bcc L6a48	; 6a44
L6a46
	and #$fd	; 6a46
L6a48
	sta $d010	; 6a48
L6a4b
	lda $d002	; 6a4b
L6a4e
	clc 	; 6a4e
L6a4f
	adc #$30	; 6a4f
L6a51
	cmp #$25	; 6a51
L6a53
	bcs L6a57	; 6a53
L6a55
	lda #$25	; 6a55
L6a57
	cmp #$80	; 6a57
L6a59
	bcc L6a5d	; 6a59
L6a5b
	lda #$80	; 6a5b
L6a5d
	sta $d008	; 6a5d
L6a60
	lda $d004	; 6a60
L6a63
	clc 	; 6a63
L6a64
	adc #$02	; 6a64
L6a66
	cmp #$5d	; 6a66
L6a68
	bcs L6a6c	; 6a68
L6a6a
	jsr s6	; 6a6a
L6a6c
	cmp #$f0	; 6a6c
L6a6e
	bcc L6a72	; 6a6e
L6a70
	jsr s6	; 6a70
L6a72
	sta $d00c	; 6a72
L6a75
	lda #$e8	; 6a75
L6a77
	sta $d000	; 6a77
L6a7a
	lda #$e7	; 6a7a
L6a7c
	sta $6ff8	; 6a7c
L6a7f
	sta $6ff9	; 6a7f
L6a82
	sta $6ffc	; 6a82
L6a85
	sta $6ffe	; 6a85
L6a88
	lda #$05	; 6a88
L6a8a
	sta $d028	; 6a8a
L6a8d
	sta $d02b	; 6a8d
L6a90
	sta $d02d	; 6a90
L6a93
	lda #$03	; 6a93
L6a95
	sta $d027	; 6a95
L6a98
	lda #$73	; 6a98
L6a9a
	sta $d01c	; 6a9a
L6a9d
	rts 	; 6a9d
L6a9e
	lda #$02	; 6a9e
L6aa0
	sta $d027	; 6aa0
L6aa3
	sta $d02b	; 6aa3
L6aa6
	sta $d02c	; 6aa6
L6aa9
	sta $d02d	; 6aa9
L6aac
	lda #$e6	; 6aac
L6aae
	sta $6ffa	; 6aae
L6ab1
	sta $6ffb	; 6ab1
L6ab4
	lda #$e7	; 6ab4
L6ab6
	sta $6ff8	; 6ab6
L6ab9
	sta $6ffc	; 6ab9
L6abc
	sta $6ffd	; 6abc
L6abf
	sta $6ffe	; 6abf
L6ac2
	clc 	; 6ac2
L6ac3
	lda $d004	; 6ac3
L6ac6
	adc #$02	; 6ac6
L6ac8
	sta $d008	; 6ac8
L6acb
	clc 	; 6acb
L6acc
	adc #$30	; 6acc
L6ace
	sta $d00c	; 6ace
L6ad1
	sec 	; 6ad1
L6ad2
	lda $d002	; 6ad2
L6ad5
	sbc #$30	; 6ad5
L6ad7
	sta $d000	; 6ad7
L6ada
	cmp #$e0	; 6ada
L6adc
	bcc L6ae0	; 6adc
L6ade
	lda #$e0	; 6ade
L6ae0
	sta $d00a	; 6ae0
L6ae3
	lda #$06	; 6ae3
L6ae5
	sta L644f+1	; 6ae5
L6ae8
	lda #$79	; 6ae8
L6aea
	sta $d01c	; 6aea
L6aed
	rts 	; 6aed
L6aee
	!byte $1e
L6aef
	!byte $00
L6af0
	!byte $00
L6af1
	!byte $00
L6af2
	!byte $00
L6af3
	lda L6af2	; 6af3
L6af6
	cmp #$01	; 6af6
L6af8
	bcc L6b03	; 6af8
L6afa
	beq L6b1d	; 6afa
L6afc
	cmp #$03	; 6afc
L6afe
	bcc L6b37	; 6afe
L6b00
	beq L6b50	; 6b00
L6b02
	rts 	; 6b02
L6b03
	lda L60d2	; 6b03
L6b06
	cmp #$81	; 6b06
L6b08
	bne L6b02	; 6b08
L6b0a
	inc L6af2	; 6b0a
L6b0d
	lda #$02	; 6b0d
L6b0f
	sta L6af0	; 6b0f
L6b12
	lda #$c0	; 6b12
L6b14
	sta L6aee	; 6b14
L6b17
	lda #$ff	; 6b17
L6b19
	sta L6aef	; 6b19
L6b1c
	rts 	; 6b1c
L6b1d
	lda L60d2	; 6b1d
L6b20
	cmp #$01	; 6b20
L6b22
	bne L6b02	; 6b22
L6b24
	inc L6af2	; 6b24
L6b27
	lda #$fd	; 6b27
L6b29
	sta L6af0	; 6b29
L6b2c
	lda #$ff	; 6b2c
L6b2e
	sta L6af1	; 6b2e
L6b31
	lda #$b5	; 6b31
L6b33
	sta L6aee	; 6b33
L6b36
	rts 	; 6b36
L6b37
	lda L60d2	; 6b37
L6b3a
	cmp #$59	; 6b3a
L6b3c
	bne L6b02	; 6b3c
L6b3e
	inc L6af2	; 6b3e
L6b41
	lda #$00	; 6b41
L6b43
	sta L6af0	; 6b43
L6b46
	sta L6af1	; 6b46
L6b49
	sta L6aee	; 6b49
L6b4c
	sta L6aef	; 6b4c
L6b4f
	rts 	; 6b4f
L6b50
	lda #$f0	; 6b50
L6b52
	sta $20	; 6b52
L6b54
	lda #$1a	; 6b54
L6b56
	sta $21	; 6b56
L6b58
	rts 	; 6b58
	!if * > $6c00 { !error "too long before $6c00: ", * }
	!fill $6c00-*,0
