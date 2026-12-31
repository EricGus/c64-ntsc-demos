; b9e.asm : part 1E of side 1b (small stars), changes for NTSC
	!cpu 6510
	!to "p1e.bin",plain
	*=$ae00
	!binary "p1e.org"
	*=$ae73				; interrupt at line 249
	jmp frame
	*=$afc0				; free
frame	jsr $9000
	lda $9f3d			; the frame without music: no motion
	cmp #5
	beq +
	jsr $ae98
+
-	lda $d012			; any line after the lower border (the original waits for
	cmp #$f0			; line 256 and up, only 7 lines on NTSC)
	bcs -
	jmp $ae7e
	!if * > $b000 { !error "long" }
