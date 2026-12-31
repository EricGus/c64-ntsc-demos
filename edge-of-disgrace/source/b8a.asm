; b8a.asm : part 17 of side 1b, NTSC version (made by mksrc.py from ed17.py)
; box that shakes and empties, then falls out of the picture
	!cpu 6510
	!to "p17.bin",plain
	*=$1000
FIRST=$10			; first interrupt while falling: NTSC shows lines 0-12 at the bottom of the screen
LAST=6				; lines 256-261 are usable, stored as 0-5
!ifndef S1 { S1=1 }
!ifndef S2 { S2=1 }
L1000
	jmp L1006	; 1000
L1003
	jmp L1070	; 1003
L1006
	lda #$00	; 1006
L1008
	sta $10	; 1008
L100a
	sta $3fff	; 100a
L100d
	lda #$02	; 100d
L100f
	sta $11	; 100f
L1011
	ldx #$3e	; 1011
L1013
	lda #$55	; 1013
L1015
	sta $0f00,x	; 1015
L1018
	lda #$ff	; 1018
L101a
	sta $0f40,x	; 101a
L101d
	dex 	; 101d
L101e
	bpl L1013	; 101e
L1020
	ldx #$05	; 1020
L1022
	lda L1078,x	; 1022
L1025
	sta $0ffa,x	; 1025
L1028
	dex 	; 1028
L1029
	bpl L1022	; 1029
L102b
	ldx #$00	; 102b
L102d
	txa 	; 102d
L102e
	clc 	; 102e
L102f
	adc #$06	; 102f
L1031
	and #$07	; 1031
L1033
	ora #$08	; 1033
L1035
	cpx #$f9	; 1035
L1037
	bcc L103b	; 1037
L1039
	and #$07	; 1039
L103b
	sta $0e00,x	; 103b
L103e
	inx 	; 103e
L103f
	bne L102d	; 103f
L1041
	bit $d011	; 1041
L1044
	bpl L1041	; 1044
L1046
	bit $d011	; 1046
L1049
	bmi L1046	; 1049
L104b
	sei 	; 104b
L104c
	lda #$3c	; 104c
L104e
	sta $dd02	; 104e
L1051
	lda #$0f	; 1051
L1053
	sta $fffe	; 1053
L1056
	lda #$11	; 1056
L1058
	sta $ffff	; 1058
L105b
	ldx #$2e	; 105b
L105d
	lda L107e,x	; 105d
L1060
	sta $d000,x	; 1060
L1063
	dex 	; 1063
L1064
	bpl L105d	; 1064
L1066
	lda #$7f	; 1066
L1068
	sta $dc0d	; 1068
L106b
	lda $dc0d	; 106b
L106e
	cli 	; 106e
L106f
	rts 	; 106f
L1070
	lda #$07	; 1070
L1072
	cmp L1307	; 1072
L1075
	bne L1072	; 1075
L1077
	rts 	; 1077
L1078
	!byte $3c,$3c,$3c,$3c,$3d,$3d
L107e
	!byte $00,$00,$00,$00,$d8,$28,$68,$28,$e8,$28,$58,$28,$ea,$28,$56,$28,$fc,$1f,$32,$00,$00,$fc,$c8,$00,$30,$01,$01,$00,$fc,$fc,$00,$00,$0d,$0d,$00,$00,$00,$0d,$00,$00,$00,$00,$00,$00,$00,$00,$00

	!if * > $1100 { !error "too long before $1100: ", * }
	!fill $1100-*,0
L1100
	jmp L1201	; 1100
L1103
	jmp L1243	; 1103
L1106
	jmp L1279	; 1106
L1109
	jmp L12dc	; 1109
L110c
	jmp L12ac	; 110c
L110f
	pha 	; 110f
L1110
	lda $01	; 1110
L1112
	pha 	; 1112
L1113
	lda #$35	; 1113
L1115
	sta $01	; 1115
L1117
	lda #$31	; 1117
L1119
	sta $fffe	; 1119
L111c
	inc $d012	; 111c
L111f
	inc $d019	; 111f
L1122
	cli 	; 1122
L1123
	nop 	; 1123
L1124
	nop 	; 1124
L1125
	nop 	; 1125
L1126
	nop 	; 1126
L1127
	nop 	; 1127
L1128
	nop 	; 1128
L1129
	nop 	; 1129
L112a
	nop 	; 112a
L112b
	inc $d020	; 112b
L112e
	jmp L112e	; 112e
L1131
	pla 	; 1131
L1132
	pla 	; 1132
L1133
	pla 	; 1133
L1134
	txa 	; 1134
L1135
	pha 	; 1135
L1136
	tya 	; 1136
L1137
	pha 	; 1137
L1138
	ldx #$01	; 1138
L113a
	dex 	; 113a
L113b
	bne L113a	; 113b
	!fill S1,234
L113d
	nop 	; 113d
L113e
	nop 	; 113e
L113f
	lda $d012	; 113f
L1142
	cmp $d012	; 1142
L1145
	beq L1147	; 1145
L1147
	ldx #$03	; 1147
L1149
	dex 	; 1149
L114a
	bne L1149	; 114a
L114c
	nop
	nop
	bit $ea
L114f
	ldx $d012	; 114f
L1152
	ldy #$02	; 1152
L1154
	lda $10	; 1154
L1156
	dec $d017	; 1156
L1159
	dec $d016	; 1159
L115c
	nop	; 115c
	sta $d021
L115f
	sta $d026	; 115f
L1162
	inc $d016	; 1162
L1165
	sta $d017	; 1165
L1168
	inx 	; 1168
L1169
	lda $0e00,x	; 1169
L116c
	sta $d011	; 116c
L116f
	dey 	; 116f
L1170
	bne L1154	; 1170
L1172
	ldy #$c2	; 1172
L1174
	lda #$07	; 1174
L1176
	dec $d017	; 1176
L1179
	dec $d016	; 1179
L117c
	nop	; 117c
	sta $d021
L117f
	inc $d016	; 117f
L1182
	inc $d017	; 1182
L1185
	inx 	; 1185
L1186
	lda $0e00,x	; 1186
L1189
	sta $d011	; 1189
L118c
	lda $10	; 118c
L118e
	dey 	; 118e
L118f
	bne L1174	; 118f
L1191
	ldy $11	; 1191
L1193
	dec $d017	; 1193
L1196
	dec $d016	; 1196
L1199
	nop	; 1199
	sta $d021
L119c
	inc $d016	; 119c
L119f
	inc $d017	; 119f
L11a2
	inx 	; 11a2
L11a3
	lda $0e00,x	; 11a3
L11a6
	sta $d011	; 11a6
L11a9
	lda $10	; 11a9
L11ab
	dey 	; 11ab
L11ac
	beq L11b1	; 11ac
L11ae
	jmp L1193	; 11ae
L11b1
	lda #$0d	; 11b1
L11b3
	dec $d017	; 11b3
L11b6
	dec $d016	; 11b6
L11b9
	nop	; 11b9
	sta $d021
L11bc
	sta $d026	; 11bc
L11bf
	inc $d016	; 11bf
L11c2
	inc $d017	; 11c2
L11c5
	inx 	; 11c5
L11c6
	lda $0e00,x	; 11c6
L11c9
	sta $d011	; 11c9
L11cc
	ldy #$06	; 11cc
L11ce
	dey 	; 11ce
L11cf
	bne L11ce	; 11cf
L11d1
	nop	; 11d1
	nop 
L11d2
	cpx #$fc	; 11d2
L11d4
	bmi L11c5	; 11d4
L11d6
	jsr step	; 11d6
L11d9
	jsr $9000	; 11d9
L11dc
	lda L1307	; 11dc
L11df
	cmp #$02	; 11df
L11e1
	beq L11ed	; 11e1
L11e3
	lda #$0f	; 11e3
L11e5
	sta $d011	; 11e5
L11e8
	lda #$0f	; 11e8
L11ea
	jmp L11ef	; 11ea
L11ed
	lda #$00	; 11ed
L11ef
	sta $fffe	; 11ef
L11f2
	inc $d019	; 11f2
L11f5
	lda $dc0d	; 11f5
L11f8
	pla 	; 11f8
L11f9
	tay 	; 11f9
L11fa
	pla 	; 11fa
L11fb
	tax 	; 11fb
L11fc
	pla 	; 11fc
L11fd
	sta $01	; 11fd
L11ff
	pla 	; 11ff
L1200
	rti 	; 1200
L1201
	pha 	; 1201
L1202
	txa 	; 1202
L1203
	pha 	; 1203
L1204
	lda $01	; 1204
L1206
	pha 	; 1206
L1207
	lda #$35	; 1207
L1209
	sta $01	; 1209
L120b
	lda #$08	; 120b
L120d
	sta $d011	; 120d
L1210
	lda #$00	; 1210
L1212
	sta $d020	; 1212
L1215
	sta $d021	; 1215
L1218
	jsr L13f5	; 1218
L121b
	ldx L152b	; 121b
L121e
	inc L152b	; 121e
L1221
	lda L1531,x	; 1221
L1224
	sta $d012	; 1224
L1227
	lda L152c,x	; 1227
L122a
	sta $fffe	; 122a
L122d
	inc $d019	; 122d
L1230
	lda $dc0d	; 1230
L1233
	cli 	; 1233
L1234
	sty L123a+1	; 1234
L1237
	jsr $9000	; 1237
L123a
	ldy #$00	; 123a
L123c
	pla 	; 123c
L123d
	sta $01	; 123d
L123f
	pla 	; 123f
L1240
	tax 	; 1240
L1241
	pla 	; 1241
L1242
	rti 	; 1242
L1243
	pha 	; 1243
L1244
	txa 	; 1244
L1245
	pha 	; 1245
L1246
	lda $01	; 1246
L1248
	pha 	; 1248
L1249
	lda #$35	; 1249
L124b
	sta $01	; 124b
L124d
	ldx L152b	; 124d
L1250
	inc L152b	; 1250
L1253
	lda L152c,x	; 1253
L1256
	sta $fffe	; 1256
L1259
	lda L1531,x	; 1259
L125c
	sta $d012	; 125c
L125f
	lda #$0d	; 125f
L1261
	sta $d020	; 1261
L1264
	sta $d021	; 1264
L1267
	lda L1531,x
	jsr hib
	ora #8
L1269
	sta $d011	; 1269
L126c
	inc $d019	; 126c
L126f
	lda $dc0d	; 126f
L1272
	pla 	; 1272
L1273
	sta $01	; 1273
L1275
	pla 	; 1275
L1276
	tax 	; 1276
L1277
	pla 	; 1277
L1278
	rti 	; 1278
L1279
	pha 	; 1279
L127a
	txa 	; 127a
L127b
	pha 	; 127b
L127c
	lda $01	; 127c
L127e
	pha 	; 127e
L127f
	lda #$35	; 127f
L1281
	sta $01	; 1281
L1283
	inc $d019	; 1283
L1286
	lda $dc0d	; 1286
L1289
	ldx L152b	; 1289
L128c
	inc L152b	; 128c
L128f
	lda L152c,x	; 128f
L1292
	sta $fffe	; 1292
L1295
	lda #0
	sta $d021
	lda L1531,x
	sta $d012
	jsr hib
	ora #8
L12a2
	sta $d011	; 12a2
L12a5
	pla 	; 12a5
L12a6
	sta $01	; 12a6
L12a8
	pla 	; 12a8
L12a9
	tax 	; 12a9
L12aa
	pla 	; 12aa
L12ab
	rti 	; 12ab
L12ac
	pha 	; 12ac
L12ad
	txa 	; 12ad
L12ae
	pha 	; 12ae
L12af
	lda $01	; 12af
L12b1
	pha 	; 12b1
L12b2
	lda #$35	; 12b2
L12b4
	sta $01	; 12b4
L12b6
	inc $d019	; 12b6
L12b9
	lda $dc0d	; 12b9
L12bc
	ldx L152b	; 12bc
L12bf
	inc L152b	; 12bf
L12c2
	lda L152c,x	; 12c2
L12c5
	sta $fffe	; 12c5
L12c8
	lda L1531,x	; 12c8
L12cb
	sta $d012	; 12cb
L12ce
	jsr hib	; 12ce
L12d2
	sta $d011	; 12d2
L12d5
	pla 	; 12d5
L12d6
	sta $01	; 12d6
L12d8
	pla 	; 12d8
L12d9
	tax 	; 12d9
L12da
	pla 	; 12da
L12db
	rti 	; 12db
L12dc
	pha 	; 12dc
L12dd
	txa 	; 12dd
L12de
	pha 	; 12de
L12df
	lda $01	; 12df
L12e1
	pha 	; 12e1
L12e2
	lda #$35	; 12e2
L12e4
	sta $01	; 12e4
L12e6
	lda #FIRST
	sta $d012
	lda #0
	sta $d011
L12f0
	lda #$00	; 12f0
L12f2
	sta $fffe	; 12f2
L12f5
	inc $d019	; 12f5
L12f8
	lda $dc0d	; 12f8
L12fb
	lda #$0d	; 12fb
L12fd
	sta $d021	; 12fd
L1300
	pla 	; 1300
L1301
	sta $01	; 1301
L1303
	pla 	; 1303
L1304
	tax 	; 1304
L1305
	pla 	; 1305
L1306
	rti 	; 1306
L1307
	!byte $00
L1308
	!byte $00
L1309
	lda L1307	; 1309
L130c
	cmp #$01	; 130c
L130e
	bcc L1313	; 130e
L1310
	beq L1323	; 1310
L1312
	rts 	; 1312
L1313
	ldx L1308	; 1313
L1316
	inc L1308	; 1316
L1319
	cpx #$23	; 1319
L131b
	bcc L1320	; 131b
L131d
	inc L1307	; 131d
L1320
	jmp L1362	; 1320
L1323
	ldx #$04	; 1323
L1325
	lda #$40	; 1325
L1327
	jsr L13d5	; 1327
L132a
	cmp #$c6	; 132a
L132c
	bcc L1341	; 132c
L132e
	inc L1307	; 132e
L1331
	lda #0
	sta $d011
	lda #FIRST
	sta $d012
L133b
	lda #$00	; 133b
L133d
	sta $d015	; 133d
L1340
	rts 	; 1340
L1341
	clc 	; 1341
L1342
	adc #$02	; 1342
L1344
	sta L1152+1	; 1344
L1347
	sec 	; 1347
L1348
	lda #$c6	; 1348
L134a
	sbc L1152+1	; 134a
L134d
	sta L1172+1	; 134d
L1350
	ldx #$08	; 1350
L1352
	lda #$04	; 1352
L1354
	jsr L13d5	; 1354
L1357
	adc #$ea	; 1357
L1359
	sta $d00c	; 1359
L135c
	lda #$30	; 135c
L135e
	jsr setl	; 135e
L1361
	rts 	; 1361
L1362
	lda L14d2,x	; 1362
L1365
	clc 	; 1365
L1366
	adc #$28	; 1366
L1368
	jsr setl	; 1368
L136b
	sec 	; 136b
L136c
	lda L14f7,x	; 136c
L136f
	sbc L14d2,x	; 136f
L1372
	bcs L1376	; 1372
L1374
	lda #$00	; 1374
L1376
	clc 	; 1376
L1377
	adc #$02	; 1377
L1379
	sta L1152+1	; 1379
L137c
	sec 	; 137c
L137d
	lda #$c8	; 137d
L137f
	sbc L1152+1	; 137f
L1382
	sta L1172+1	; 1382
L1385
	sec 	; 1385
L1386
	lda L14d2,x	; 1386
L1389
	sbc L14f7,x	; 1389
L138c
	bpl L1390	; 138c
L138e
	lda #$00	; 138e
L1390
	clc 	; 1390
L1391
	adc #$02	; 1391
L1393
	sta $11	; 1393
L1395
	sec 	; 1395
L1396
	lda L1172+1	; 1396
L1399
	sbc $11	; 1399
L139b
	sta L1172+1	; 139b
L139e
	lda L14d3,x	; 139e
L13a1
	clc 	; 13a1
L13a2
	adc #$50	; 13a2
L13a4
	sta $d00a	; 13a4
L13a7
	adc #$90	; 13a7
L13a9
	sta $d008	; 13a9
L13ac
	lda L14f8,x	; 13ac
L13af
	clc 	; 13af
L13b0
	adc #$50	; 13b0
L13b2
	cmp $d00a	; 13b2
L13b5
	bcc L13ba	; 13b5
L13b7
	lda $d00a	; 13b7
L13ba
	sec 	; 13ba
L13bb
	sbc #$02	; 13bb
L13bd
	sta $d00e	; 13bd
L13c0
	lda L14f8,x	; 13c0
L13c3
	clc 	; 13c3
L13c4
	adc #$e0	; 13c4
L13c6
	cmp $d008	; 13c6
L13c9
	bcs L13ce	; 13c9
L13cb
	lda $d008	; 13cb
L13ce
	clc 	; 13ce
L13cf
	adc #$02	; 13cf
L13d1
	sta $d00c	; 13d1
L13d4
	rts 	; 13d4
L13d5
	clc 	; 13d5
L13d6
	adc L151e,x	; 13d6
L13d9
	sta L151e,x	; 13d9
L13dc
	bcc L13e1	; 13dc
L13de
	inc L151f,x	; 13de
L13e1
	clc 	; 13e1
L13e2
	lda L151c,x	; 13e2
L13e5
	adc L151e,x	; 13e5
L13e8
	sta L151c,x	; 13e8
L13eb
	lda L151d,x	; 13eb
L13ee
	adc L151f,x	; 13ee
L13f1
	sta L151d,x	; 13f1
L13f4
	rts 	; 13f4
L13f5
	lda #$00	; 13f5
L13f7
	sta L152b	; 13f7
L13fa
	ldx #$00	; 13fa
L13fc
	lda $9f3d
	beq +
	lda #$40
	jsr L13d5
+
L1401
	lda L1307	; 1401
L1404
	cmp #$03	; 1404
L1406
	bcc L141b	; 1406
L1408
	beq L1442	; 1408
L140a
	cmp #$05	; 140a
L140c
	bcc L146a	; 140c
L140e
	bne L1413	; 140e
L1410
	jmp L1497	; 1410
L1413
	cmp #$07	; 1413
L1415
	bcs L141a	; 1415
L1417
	jmp L14b7	; 1417
L141a
	rts 	; 141a
L141b
	clc 	; 141b
L141c
	lda L151d	; 141c
L141f
	adc #$04	; 141f
L1421
	jsr upper	; 1421
L1424
	adc #$2e	; 1424
L1426
	sta L1532	; 1426
L1429
	adc #$c8	; 1429
L142b
	sta L1534	; 142b
L142e
	bmi L1441	; 142e
L1430
	cmp #LAST	; 1430
L1432
	bcc L1441	; 1432
L1434
	lda #FIRST	; 1434
L1436
	sta L1534	; 1436
L1439
	lda #$00	; 1439
L143b
	sta L152f	; 143b
L143e
	inc L1307	; 143e
L1441
	rts 	; 1441
L1442
	clc 	; 1442
L1443
	lda L151d	; 1443
L1446
	adc #$04	; 1446
L1448
	jsr upper	; 1448
L144b
	adc #$2e	; 144b
L144d
	sta L1532	; 144d
L1450
	cmp #$f8	; 1450
L1452
	bcc L1469	; 1452
L1454
	sta L1533	; 1454
L1457
	lda #$f8	; 1457
L1459
	sta L1532	; 1459
L145c
	lda #$06	; 145c
L145e
	sta L152e	; 145e
L1461
	lda #$0c	; 1461
L1463
	sta L152d	; 1463
L1466
	inc L1307	; 1466
L1469
	rts 	; 1469
L146a
	clc 	; 146a
L146b
	lda L151d	; 146b
L146e
	adc #$32	; 146e
L1470
	jsr inner	; 1470
L1473
	adc #$d2	; 1473
L1475
	sta L1531	; 1475
L1478
	cmp #$f8	; 1478
L147a
	bcc L1496	; 147a
L147c
	sta L1532	; 147c
L147f
	lda #$f8	; 147f
L1481
	sta L1531	; 1481
L1484
	lda #$03	; 1484
L1486
	sta L152d	; 1486
L1489
	lda #$0c	; 1489
L148b
	sta L152c	; 148b
L148e
	; 148e
L1493
	inc L1307	; 1493
L1496
	rts 	; 1496
L1497
	clc 	; 1497
L1498
	lda L151d	; 1498
L149b
	adc #$04	; 149b
L149d
	sta L1532	; 149d
L14a0
	adc #$2e	; 14a0
L14a2
	sta L1533	; 14a2
L14a5
	cmp #LAST	; 14a5
L14a7
	bcc L14b6	; 14a7
L14a9
	lda #FIRST	; 14a9
L14ab
	sta L1533	; 14ab
L14ae
	lda #$00	; 14ae
L14b0
	sta L152e	; 14b0
L14b3
	inc L1307	; 14b3
L14b6
	rts 	; 14b6
L14b7
	clc 	; 14b7
L14b8
	lda L151d	; 14b8
L14bb
	adc #$04	; 14bb
L14bd
	sta L1532	; 14bd
L14c0
	bmi L14d1
	cmp #LAST
	bcc L14d1
	lda #FIRST
L14c6
	sta L1532	; 14c6
L14c9
	lda #$00	; 14c9
L14cb
	sta L152d	; 14cb
L14ce
	inc L1307	; 14ce
L14d1
	rts 	; 14d1
L14d2
	!byte $0f
L14d3
	!byte $03,$00,$05,$0e,$01,$0d,$07,$0a,$01,$0c,$08,$02,$0c,$06,$0a,$0b,$06,$04,$0b,$05,$08,$0b,$0a,$07
	!byte $0a,$06,$09,$06,$07,$09,$08,$09,$07,$09,$08,$08
L14f7
	!byte $00
L14f8
	!byte $0b,$0f,$08,$02,$0e,$01,$0b,$05,$0e,$04,$07,$0e,$02,$0c,$08,$03,$06,$0c,$04,$0b,$07,$05,$06,$0a
	!byte $06,$06,$09,$08,$09,$07,$09,$08,$09,$07,$08,$08
L151c
	!byte $00
L151d
	!byte $00
L151e
	!byte $00
L151f
	!byte $00,$00,$00,$00,$00,$00,$00,$40,$00,$04,$32,$fa
L152b
	!byte $00
L152c
	!byte $03
L152d
	!byte $06
L152e
	!byte $0c
L152f
	!byte $09,$00
L1531
	!byte $04
L1532
	!byte $32
L1533
	!byte $f8
L1534
	!byte $fa,$30,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00

savl	!byte $32
setl	sta savl
	sta $d012
	rts
step	lda $9f3d
	beq +
	jmp L1309
+	lda L1307
	cmp #2
	bcs +
	lda savl
	sta $d012
+	rts
hib	cmp #8				; bit 8 of the next line: set for 0-7
	lda #0
	ror
	eor #$80
	rts
upper	cmp #FIRST+8			; upper edge comes after the first interrupt
	bcs +
	lda #FIRST+8
+	sta L1531
	lda L151d
	clc
	adc #4
	rts
inner	sta L1533			; inner edge below the last line: leave it out
	cmp #LAST
	bcc +
	cmp #$80
	bcs +
	lda #FIRST
	sta L1533
	lda #0
	sta L152e
+	lda L151d
	clc
	adc #$32
	clc
	rts

