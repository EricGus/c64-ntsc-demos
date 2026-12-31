; Edge of Disgrace, part 36 ($F300-$F8BF, grown to $F8FF): opening and closing bars, and the frame before the eye
; PAL opens the bars down to line 299. Here the frame begins at line 14: the lower bar runs through line 262 and on to line 11.
!cpu 6510
!to "p36.bin",plain
CNT=$8c29                       ; counter of the tune at $8000: 5 = this call was left out
UPP=18
* = $f300
!binary "p36.org"
; 14 lines before the first one that is shown
* = $f59f                       ; lower bar reached: next frame starts at line 14
 ldx #0
 lda #14
 stx $d011
 sta $d012
 inc $d019
 nop
* = $f5b7
 !byte $16                      ; black lines: two lines of 65 cycles
* = $f57b
 !byte $16
* = $f5fc
 !byte $12
* = $f64d
 !byte $13
* = $f55f                       ; bit 8 of the lower bar's line
 lda bit8
 nop
 sta $d011
* = $f5c5
 jsr step1
* = $f518
 jsr step2
* = $f6ab
 !byte UPP
* = $f6af
 !byte UPP
* = $f6b2
 jmp lower
* = $f77d
 jmp black
* = $f7c4                       ; wait for a line NTSC has long enough
- lda $d012
 cmp #$e0
 bcc -
 nop
 nop
 nop
* = $f7e9                       ; the music call that the change from scene 14 would lose
 jsr $8000
* = $f7f8
 !byte UPP
* = $f7fb
 jmp full
* = $f850
- lda $d012
 cmp #$20
 bcs -
 nop
 nop
 nop
; frame around the eye: lines of 65 cycles
* = $f441
 nop
 nop
 nop
* = $f45e
 cmp ($00,x)
* = $f478
 sta $d015,x                    ; X = 0: one cycle more
* = $f48b
 cmp ($00,x)                    ; X = 0: three more
* = $f4a8
 pha
 pla
 bit $00
* = $f4be                       ; INC $D017 must come after cycle 15, or the sprites end: two cycles later
 nop
- sec
 lda $d011
 sbc #7
 ora #$18
 sta $d011
 pha
 pla
 nop
 dec $d017
 inc $d016
 dec $d016
 nop
 inc $d017
 dey
 bne -
!if * != $f4dd { !error "f4dd" }
* = $f731                       ; the outer sprite of the left bar 8 pixels to the right: closes the gap where X wraps (512 positions, not 504)
 !byte $e8
* = $f73a
 !byte $28
* = $f8a5
bit8 !byte 0
lower lda $f380,x
 clc
 adc #$fa
 ldy #0
 bcc lo
 cmp #7
 bcc hi                         ; lines 256-262
 sbc #7                         ; 263 and more: the next frame's line 0 and up
 cmp #11
 bcc lo
 lda #11
lo sta $11
 sty bit8
 rts
hi ldy #$80
 bne lo
step1 lda CNT
 cmp #5
 beq +
 jmp $f668
+ rts
step2 lda CNT
 cmp #5
 beq +
 jmp $f709
+ rts
black lda #0
 sta $d011
 sta $d015
 lda #14
 sta $d012
 jmp $f788
full sta $d012
 lda #11
 sta $11
 lda #0
 sta bit8
 jmp $f802
!if * > $f900 { !error "36" }
!fill $f900-*,0
