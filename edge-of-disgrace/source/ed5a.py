PART='u0e.bin'; BASE=0x6000; NAME='b5a'; ZPR=(0,0); ZP={}; SLIDE={0x6417:8,0x6617:8}
CODE=[(0x6000,0x60a3),(0x60dd,0x6137),(0x6200,0x635a),(0x6400,0x6558),(0x6600,0x6aee),(0x6af3,0x6b59)]
DATA=[(0x60a3,0x60dd),(0x6aee,0x6af3)]
HEAD='''; b5a.asm : part 0E of Edge of Disgrace side 1b (box before the zoomer) for NTSC. Made by mksrc.py from the original code and ed5a.py
!to "p0e.bin",plain
*=$6000
!binary "p0e.org"
!ifndef TS { TS=$26 : BM=3 }
*=$6000
'''
N1=('<','nop')
NN='nn'
ED={
 # start: right after the old scene's music call, not by waiting for the picture's end
 0x6021:('=',0x602b,'lda $9f3d\n-\tcmp $9f3d\n\tbeq -\n\tsei\n\tlda #0\n\tsta $1c'),
 # first interrupt at line 249: keeps the upper and lower border open for the frame in which the scene starts
 0x6034:('=',0x6036,'lda #$0f'), 0x6049:('<','lda #$f9\n\tsta $d012'),
 # sprites left of the screen: 512 instead of 504 positions per line
 0x60ed:('=',0x60ef,'ldy #$e0'), 0x60f3:('=',0x60f9,''), 0x6830:('=',0x6832,'lda #$e8'),
 0x6a75:('=',0x6a77,'lda #$e8'),
 # full picture: the left filler sprite ends at the line. PAL's 56 = 48 + 8, because X wraps at 504 there; NTSC wraps at 512
 0x6ad5:('=',0x6ad7,'sbc #$30'),
 # (its clamp stays at the original's $e0: at $e8 the 8 columns at the far left stay empty)
 # right edge: NTSC shows more there. Sprite 6 goes as far right as sprite 4's end allows (PAL: $55).
 # (left of sprite 5 at $1e8 only an emulator shows something: the NTSC chip's picture starts at 489)
 0x6a66:('=',0x6a68,'cmp #$5d'), 0x6a6a:('=',0x6a6c,'jsr s6'), 0x6a70:('=',0x6a72,'jsr s6'),
 0x68a3:('=',0x68ab,'adc #$20'),
 0x66c9:('=',0x66cb,'ldy $1c			; 0, one cycle more'),
 0x6062:('=',0x6064,'lda #$40'),
 0x6097:N1,
 # bottom line: never below the last lines an NTSC picture has
 0x6239:('=',0x623c,'jsr seta'), 0x623c:('=',0x623e,'jsr getb'), 0x6249:('=',0x624c,'jsr seth'), 0x624c:('=',0x624e,'jsr getb'),
 # frame without music: everything stands still
 0x6289:('=',0x628c,'jsr move'),
 0x628c:('<','lda $9f3d\n\tbeq L62ac'),
 # line lengths
 0x62dd:('<','nop'), 0x634d:('<','nop'),
 0x640d:('=',0x640f,'lda #TS'), 0x660d:('=',0x660f,'lda #TS'),
 0x6421:N1, 0x644e:N1, 0x645e:('=',0x645f,'bit $ea'), 0x647e:NN, 0x6497:('=',0x649c,'nop\n\tnop\n\tnop\n\tnop\n\tbit $ea'), 0x64c7:('<','nop\n\tnop'),
 0x6621:N1, 0x6646:N1, 0x6685:('=',0x6686,'bit $ea'), 0x666e:N1, 0x66a1:NN, 0x66a6:('=',0x66aa,'nop\n\tnop\n\tbit $ea'), 0x66ac:NN, 0x66f1:('<','nop\n\tbit $ea'),
}
ED.update({a:('=',a+2,'nop\n\tnop') for a,e in ED.items() if e=='nn'})	# 3 cycles become 4
NEW='''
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
'''
at=lambda a:'\t!if * > $%04x { !error "too long before $%04x: ", * }\n\t!fill $%04x-*,0'%(a,a,a)
ORDER=[(0x6000,0x60a3),(0x60a3,0x60dd),(0x60dd,0x6137),NEW,at(0x6200),(0x6200,0x635a),at(0x6400),(0x6400,0x6558),at(0x6600),(0x6600,0x6aee),(0x6aee,0x6af3),(0x6af3,0x6b59),at(0x6c00)]
