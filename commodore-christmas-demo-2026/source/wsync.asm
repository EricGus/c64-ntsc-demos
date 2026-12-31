!cpu 6510
* = $2020
	; timer IRQs are already off ($2083)
	; the caller has just waited for line 256 ($2130)
-	lda $d011
	bmi -
	ldx $d012
	inx
-	cpx $d012
	bne -
	ldy #10
-	dey
	bne -
	nop
	inx
	cpx $d012
	nop
	beq +
	nop
	bit $24
+	ldy #9
-	dey
	bne -
	nop
	nop
	nop
	inx
	cpx $d012
	nop
	beq +
	bit $24
+	ldy #10
-	dey
	bne -
	nop
	inx
	cpx $d012
	bne +
+	ldx #$13
-	dex
	bne -
	nop
	lda #$40
	sta $dc04
	sty $dc05
	lda #$11
	sta $dc0e
	rts
!if * > $207f { !error "too long" }
