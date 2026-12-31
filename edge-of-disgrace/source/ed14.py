import ed5a
PART='u14.bin'; BASE=0xe000; NAME='b7a'; ZPR=(0,0); ZP={}; SLIDE={}
CODE=[(0xe900,0xe959),(0xea00,0xec2b),(0xecad,0xed9c)]
DATA=[(0xe000,0xe900),(0xe959,0xe98a),(0xec2b,0xecad),(0xed9c,0xedc0)]
HEAD='''; b7a.asm : part 14 of side 1b, NTSC version (made by mksrc.py from ed14.py)
; box that shakes and falls out of the picture
	!cpu 6510
	!to "p14.bin",plain
	*=$e000
FIRST=$10			; first interrupt: NTSC shows lines 0-12 at the bottom of the screen
'''
ED={
 0xe951:('<','lda #FIRST\n\tsta $d012'),
 # line lengths: 65 cycles, two lines = 130
 0xea91:('<','nop'), 0xeaa6:('<','nop\n\tnop'),
 0xeadf:('<','nop'), 0xeaee:('<','nop\n\tnop'),
 0xeb31:('=',0xeb33,'lda c1'), 0xeb40:('=',0xeb43,'nop\n\tnop\n\tlda c2'),
 # next interrupt after the second edge: the bottom one, if the second edge has left the picture
 0xeac0:('=',0xeac2,'next\tlda #6'),
 # frame without music: no motion
 0xeb49:('=',0xeb4c,'lda $9f3d\n\tbeq nomove\nfall\tlda Lecad'), 0xeb82:('=',0xeb85,'sta fall'), 0xeb4f:('=',0xeb51,'nomove\n\tlda #FIRST'),
 # bottom edge: lines up to 262, then only the box's color
 0xece4:('=',0xecea,'jsr bottom'),
 0xed0a:('<','jsr second'),
 0xed6a:('=',0xed6d,'jsr gone'),
}
NEW='''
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
'''
at=ed5a.at
ORDER=[(0xe000,0xe900),(0xe900,0xe959),(0xe959,0xe98a),NEW,at(0xea00),(0xea00,0xec2b),(0xec2b,0xecad),(0xecad,0xed9c),(0xed9c,0xeda5),at(0xedc0)]
