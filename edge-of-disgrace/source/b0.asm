; Edge of Disgrace, side 1b, script (part 00): music interrupt used before scene 1
 !to "p00.bin", plain
 * = $0440
 !bin "p00.org"
* = $0452                      ; was: music, then wait for line 256 and set $D011. On NTSC that line is gone when the music took long: a whole
 lda #0                        ; frame and its music call were lost (16 in 4 seconds). Now only until the line after the lower border's
 sta $d011
 jsr $9000
- lda $d012
 cmp #$fa
 beq -
 lda #8
 sta $d011
 nop
 nop
 nop
!if * != $0469 { !error "0469" }
