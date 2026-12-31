import re
import ed5a
PART='u10.bin'; BASE=0xa000; NAME='b6a'; ZPR=(0,0); ZP={}; SLIDE={0xa317:8,0xa517:8}
CODE=[(0xa000,0xa0a2),(0xa0de,0xa138),(0xa200,0xa288),(0xa300,0xa457),(0xa500,0xa9a9),(0xa9af,0xaa51),(0xaa52,0xaa9c)]
DATA=[(0xa0a2,0xa0de),(0xa9a9,0xa9af),(0xaa51,0xaa52),(0xaa9c,0xaabe)]
HEAD=ed5a.HEAD.replace('b5a.asm : part 0E','b6a.asm : part 10').replace('ed5a','ed10').replace('p0e','p10').replace('$6000','$a000').replace('before the zoomer','before the "Booze" zoomer')
N1=('<','nop'); NN=lambda a:('=',a+2,'nop\n\tnop')
ED={
 # start: right after the old scene's music call, not by waiting for the picture's end
 0xa020:('=',0xa02a,'lda $9f3d\n-\tcmp $9f3d\n\tbeq -\n\tsei\n\tlda #0\n\tsta $1c'),
 0xa037:('=',0xa039,'lda #$0f'), 0xa04c:('<','lda #$f9\n\tsta $d012'),
 0xa064:('=',0xa066,'lda #$40'), 0xa096:N1,
 # sprites left of the screen: 512 instead of 504 positions per line
 0xa0ee:('=',0xa0f0,'ldy #$e0'), 0xa0f4:('=',0xa0fa,''), 0xa72f:('=',0xa731,'lda #$e8'), 0xa780:('=',0xa788,'adc #$20'),
 0xa92d:('=',0xa92f,'sbc #$30'), 0xa932:('=',0xa934,'lda #$e8'),
 # right filler sprite: two-color pattern, needs multicolor mode (PAL doesn't show that far right)
 0xa945:('=',0xa947,'lda #$71'),
 0xa990:('=',0xa992,'sbc #$30'),
 # frame without music: everything stands still
 0xa223:('=',0xa226,'jsr fade'), 0xa26f:('=',0xa275,'jsr move'),
 # full picture: starts late enough for the music to be done, ends in a line NTSC has
 0xa22f:('=',0xa232,'jsr seth'), 0xa232:('=',0xa234,'jsr getb'), 0xa257:('=',0xa259,'jsr getb'),
 # line lengths
 0xa30d:('=',0xa30f,'lda #TS'), 0xa50d:('=',0xa50f,'lda #TS'),
 0xa321:N1, 0xa34e:N1, 0xa35e:('=',0xa35f,'bit $ea'), 0xa37e:NN(0xa37e), 0xa397:('=',0xa39c,'nop\n\tnop\n\tnop\n\tnop\n\tbit $ea'), 0xa3c5:('<','nop\n\tnop'),
 0xa521:N1, 0xa546:N1, 0xa56e:N1, 0xa585:('=',0xa586,'bit $ea'), 0xa5a1:NN(0xa5a1), 0xa5a6:('=',0xa5aa,'nop\n\tnop\n\tbit $ea'), 0xa5ac:NN(0xa5ac),
 0xa5c9:('=',0xa5cb,'ldy $1c			; 0, one cycle more'), 0xa5ef:('<','nop\n\tbit $ea'),
}
NEW='''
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
'''
at=ed5a.at
ORDER=[(0xa000,0xa0a2),(0xa0a2,0xa0de),(0xa0de,0xa138),NEW,at(0xa200),(0xa200,0xa288),at(0xa300),(0xa300,0xa457),at(0xa500),(0xa500,0xa9a9),(0xa9a9,0xa9af),(0xa9af,0xaa51),(0xaa51,0xaa52),(0xaa52,0xaa9c),(0xaa9c,0xaabe),at(0xac00)]
