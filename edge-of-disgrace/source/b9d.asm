; b9d.asm : part 1D of side 1b (dot figures' screen fades out), changes for NTSC
	!cpu 6510
	!to "p1d.bin",plain
	*=$c000
	!binary "p1d.org"
	*=$c053+9			; sprites 4 and 5 as in part 1C
	!byte 29
	*=$c053+11
	!byte 29
	*=$c053+$17
	!byte $c0
	*=$c21a
	jsr fade
	*=$c28c
fade	lda $9f3d			; no music call in this frame: no step either
	beq +
	jmp $c229
+	rts
