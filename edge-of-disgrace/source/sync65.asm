; fixed line position for a timer: the demo's own routine with two more cycles per pass
!macro sync65 .line {
 lda #$40                       ; 65 cycles per line
 sta $dc04
 lda #0
 sta $dc05
 lda #.line
- cmp $d012
 bne -
 jsr .s1
 bne +
 bit $ea
 nop
+
 jsr .s2
 bne +
 bit $ea
+
 jsr .s3
 beq +
+
 lda #$11
 sta $dc0e
 rts
.s1
 !byte $a2,$a2,$a2,$a2,$a2      ; the same bytes serve as three delays, depending on where they are entered
.s3
 !byte $a6
.s2
 nop
 ldx #7
- dex
 bne -
 nop                            ; two cycles more
 lda $d012
 cmp $d012
 rts
}
