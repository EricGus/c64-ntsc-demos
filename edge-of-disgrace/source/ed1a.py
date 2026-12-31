import ed5a
PART='u1a.bin'; BASE=0xa000; NAME='b8b'; ZPR=(0,0); ZP={}; SLIDE={}
CODE=[(0xc000,0xc079),(0xc121,0xc5ac),(0xc5b3,0xc5e3),(0xc608,0xc6f5),(0xc6f9,0xc722)]
DATA=[(0xa000,0xc000),(0xc079,0xc100),(0xc5ac,0xc5b3),(0xc5e3,0xc608),(0xc6f5,0xc6f9),(0xc72e,0xcf00)]
HEAD='''; b8b.asm : part 1A of side 1b, NTSC version (made by mksrc.py from ed1a.py)
; rope that comes down from the top, then the two columns beside the dot figures
	!cpu 6510
	!to "p1a.bin",plain
	*=$a000
START=28		; rope starts here (PAL: line 5, which NTSC shows at the bottom of the screen)
'''
ED={
 # rope: 65 cycles per line
 0xc13d:('=',0xc13f,'ldx #5'), 0xc144:('=',0xc145,'bit $ea'),
 # frame without music: no motion
 0xc184:('=',0xc196,'lda $9f3d\n\tcmp #1\n\tphp\n\tlda $04\n\tadc #0\n\tand #$7f\n\tsta $04\n\tplp\n\tlda $06\n\tadc #0\n\tand #$7f\n\tsta $06'),
 0xc5b3:('<','lda $9f3d\n\tbeq Lc5d4'),
 0xc5be:('=',0xc5c0,'eor #$ff\n\tclc\n\tadc #START-5\n\tbcc +\n\tlda #$ff\n+'),
 0xc4d0:('=',0xc4d4,'ldy #0\n\tldx #$21'), 0xc523:('=',0xc527,'ldy #0\n\tldx #$21'),
 0xc60b:('=',0xc60e,'lda $9f3d\n\tbeq +\n\tinc Lc607\n+'),
 0xc700:('=',0xc703,'lda $9f3d\n\tbeq +\n\tinc Lc6f5\n+'),
 # block at the upper left: one sprite is enough, and Y=7 would show at the bottom of the screen
 # the block at the lower right runs on past the end of the frame: sprites 4 and 5 keep their size
 0xc1ca:('=',0xc1d7,'lda #2\n\tsta $d015\n\tlda #$33\n\tsta $d01d\n\tlda #$30\n\tsta $d017'),
 0xc21e:('=',0xc220,'lda #$fd'),
 0xc226:('=',0xc233,'lda #2\n\tsta $d015\n\tlda #$33\n\tsta $d01d\n\tlda #$30\n\tsta $d017'),
 0xc24f:('=',0xc252,'jsr Lc6f9'),
 0xc275:('<','lda #2\n\tsta $d01d\n\tlda #0\n\tsta $d017'),
 # interrupts below line 262 don't exist
 0xc55f:('=',0xc576,'cmp #$ad'), 0xc576:('=',0xc57d,'bcs Lc58d\n\tclc\n\tadc #$7a\n\tcmp #6\n\tbcs Lc58d'),
}
NEW='''
low	lda Lc6f8			; third group, row at line 263-273: NTSC lines 0-10 of the next frame
	sec
	sbc #$b5
	bcc +
	cmp #11
	bcs +
	adc #2
	sta $d00d
	sta $d00f
	lda #$24
	sta $8ffe
	lda #$25
	sta $8fff
	lda #$c2
	sta $d015
+	rts
pre	pha				; line 0: sprites that run on past the end of the frame keep their registers until line 24
	txa
	pha
	tya
	pha
	lda $01
	pha
	lda #$35
	sta $01
	lda #0
	sta $d015
	jsr low
	lda #24
	sta $d012
	lda #6
	sta $fffe
	inc $d019
	lda $dc0d
	pla
	sta $01
	pla
	tay
	pla
	tax
	pla
	rti
'''
at=ed5a.at
T='\n'.join('\tjmp Lc%03x'%x for x in (0x121,0x1a2,0x20a,0x269,0x2f1,0x36e,0x3d4,0x41c,0x47f,0x4e9,0x53c))+'\n\tjmp pre'
ORDER=[(0xa000,0xc000),(0xc000,0xc079),'Lc079\n\t!byte $b0,START,$c8,START',(0xc07d,0xc089),'\t!byte $fc,$08,START',(0xc08c,0xc0a8),at(0xc100),T,(0xc121,0xc5ac),'Lc5ac\n\t!byte $00,$03,$21\nLc5af\n\t!byte START,0,0\nLc5b2\n\t!byte 0',(0xc5b3,0xc5e3),(0xc5e3,0xc608),(0xc608,0xc6f5),(0xc6f5,0xc6f9),(0xc6f9,0xc722),NEW,at(0xc800),(0xc800,0xcf00)]
