import ed5a
PART='u17.bin'; BASE=0x1000; NAME='b8a'; ZPR=(0,0); ZP={}; SLIDE={}
CODE=[(0x1000,0x1078),(0x1100,0x1307),(0x1309,0x14d2)]
DATA=[(0x1078,0x1100),(0x1307,0x1309),(0x14d2,0x1540)]
HEAD='''; b8a.asm : part 17 of side 1b, NTSC version (made by mksrc.py from ed17.py)
; box that shakes and empties, then falls out of the picture
	!cpu 6510
	!to "p17.bin",plain
	*=$1000
FIRST=$10			; first interrupt while falling: NTSC shows lines 0-12 at the bottom of the screen
LAST=6				; lines 256-261 are usable, stored as 0-5
!ifndef S1 { S1=1 }
!ifndef S2 { S2=1 }
'''
N=('<','nop')
ED={
 # sprites left of the screen: 512 instead of 504 positions per line
 0x13a7:('=',0x13a9,'adc #$90'), 0x13c4:('=',0x13c6,'adc #$e0'), 0x1357:('=',0x1359,'adc #$ea'),
 # stable start, line lengths
 0x113d:('<','!fill S1,234'), 0x114c:('=',0x114f,'nop\n\tnop\n\tbit $ea'),
 0x115c:N, 0x117c:N, 0x1199:N, 0x11b9:N, 0x11d1:N,
 # frame without music: no motion
 0x11d6:('=',0x11d9,'jsr step'),
 0x135e:('=',0x1361,'jsr setl'), 0x1368:('=',0x136b,'jsr setl'),
 0x13fc:('=',0x1401,'lda $9f3d\n\tbeq +\n\tlda #$40\n\tjsr L13d5\n+'),
 # falling: interrupt lines that NTSC has
 0x1331:('=',0x133b,'lda #0\n\tsta $d011\n\tlda #FIRST\n\tsta $d012'),
 0x12e6:('=',0x12f0,'lda #FIRST\n\tsta $d012\n\tlda #0\n\tsta $d011'),
 0x1267:('=',0x1269,'lda L1531,x\n\tjsr hib\n\tora #8'),
 0x1295:('=',0x12a2,'lda #0\n\tsta $d021\n\tlda L1531,x\n\tsta $d012\n\tjsr hib\n\tora #8'),
 0x12ce:('=',0x12d2,'jsr hib'),
 0x1421:('=',0x1424,'jsr upper'), 0x1448:('=',0x144b,'jsr upper'),
 0x1430:('=',0x1432,'cmp #LAST'), 0x1434:('=',0x1436,'lda #FIRST'),
 0x1470:('=',0x1473,'jsr inner'),
 0x148e:('=',0x1493,''),
 0x14a5:('=',0x14a7,'cmp #LAST'), 0x14a9:('=',0x14ab,'lda #FIRST'),
 0x14c0:('=',0x14c6,'bmi L14d1\n\tcmp #LAST\n\tbcc L14d1\n\tlda #FIRST'),
}
NEW='''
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
'''
REGS='''L1078
	!byte $3c,$3c,$3c,$3c,$3d,$3d
L107e
	!byte $00,$00,$00,$00,$d8,$28,$68,$28,$e8,$28,$58,$28,$ea,$28,$56,$28,$fc,$1f,$32,$00,$00,$fc,$c8,$00,$30,$01,$01,$00,$fc,$fc,$00,$00,$0d,$0d,$00,$00,$00,$0d,$00,$00,$00,$00,$00,$00,$00,$00,$00
'''
at=ed5a.at
ORDER=[(0x1000,0x1078),REGS,at(0x1100),(0x1100,0x1307),(0x1307,0x1309),(0x1309,0x14d2),(0x14d2,0x1540),NEW]
