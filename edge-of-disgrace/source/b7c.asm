; b7c.asm : part 16 of side 1b (full-screen plotter), changes for NTSC over the original code
	!cpu 6510
	!to "p16.bin",plain
	*=$1e00
	!binary "p16.org"
music=$1fa4			; jsr $9000, or jsr $1800 in the middle of the scene

	*=$1f8b			; interrupt at line 248, after the acknowledge
	jmp frame

	*=$1eb0			; free in the original (start-up table ends at $1eaf)
frame	cli
	lda $9f3d		; 0: this frame has no music call. No drawing either: motion
	bne +			; stays with the music, and the loader gets the time
	lda #5
	sta $9f3d
	jmp $1fcc
+	lda switched		; position $2940 reached or passed: on with the player at $1800, the
	bne +			; next tune is loaded to $9000 (the original waits for exactly $2940)
	lda $fe
	cmp #$40
	lda $ff
	sbc #$29
	bcc +
	inc switched
	lda #$18
	sta music+2
+	lda music+2		; this player has no counter of its own
	cmp #$18
	bne +
	dec $9f3d
+	lda toggle
	eor #1
	sta toggle
	jmp $1f93
toggle	!byte 0
switched !byte 0
	!if * > $1f00 { !error "too long" }
