; Edge of Disgrace, side 1b, scene 2, closing box with bars (part 07, $8000-$8DFF)
 !to "p07.bin", plain
 * = $8000
 !bin "p07.org"
cnt = $9f3d
* = $8125
 nop
 nop
 nop
 nop
 nop
 nop
* = $8132                      ; 2 cycles more before the first color
 jsr wait18
 nop
 nop
* = $8149
 jmp loop
lines = $814c                  ; its operand is written from outside
* = $8180                      ; 4 cycles more after the box: two lines pass here
 ldx #$0b
* = $8185
 ldx #0
* = $81a2                      ; box at the bottom: is line 249 reached already? (was: exactly 250, missed on NTSC, and its interrupt lost)
 cmp #$f9
 !byte $90
* = $81ba
 jsr bars
* = $8204
 jsr fade
* = $823b
 jsr state
 nop
 nop
 nop
* = $8270
 !word pos+1
* = $82bc                      ; sprites left of the edge, as in the opening box
 sbc #$ff
* = $82c8
 sbc #$ff
* = $82ee
 !word col+1
* = $8497
loop !fill D0, $ea
 ldx lines
- inc $d017
 dec $d017
 lda $e8
 adc $e9
 sta $e8
 lda pos+1
 adc #0
 sta pos+1
pos ldy $8500
col lda $8700,y
 nop
 sta $d021
 dex
 bne -
 ldx #6
- dex
 bne -
 nop
 nop
 jmp $8172
wait18 nop
 rts
bars lda cnt                   ; no music call this time: nothing moves
 beq +
 jmp $82f3
fade lda cnt
 beq +
 inc $81f1
+ rts
state ldy $8237
 ldx $8238
 lda cnt
 bne +
 pla
 pla
 jmp $8266
+ rts
!if * > $8500 { !error "8500" }
