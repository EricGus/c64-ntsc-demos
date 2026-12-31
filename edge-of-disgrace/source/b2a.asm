; Edge of Disgrace, side 1b, scene 2, opening box with bars (part 04, $0A00-$14FF)
 !to "p04.bin", plain
 * = $0a00
 !bin "p04.org"
cnt = $9f3d                    ; the music's skip counter: 0 = this frame has no music call; the box stands still too
* = $0b25                      ; 65-cycle lines: the second interrupt must still come within the NOPs
 nop
 nop
 nop
 nop
 nop
 nop
* = $0b32                      ; 2 cycles more before the first color
 jsr wait18
 nop
 nop
* = $0b49
 jmp loop
lines = $0b4c                  ; its operand is written from outside
* = $0b80                      ; 4 cycles more after the box: two lines pass here
 ldx #$0b
* = $0b85
 ldx #0
* = $0ba2                      ; box at the bottom: is line 249 reached already? (was: exactly 250, missed on NTSC, and its interrupt lost)
 cmp #$f9
 !byte $90
* = $0c22
 cpx #$ff
 beq +
 jsr next
+
* = $0c33
 !word pos+1
* = $0c7f                      ; sprites left of the edge: PAL counts X to $1F7, NTSC to $1FF, so no "8 less" here
 sbc #$ff
* = $0c8b
 sbc #$ff
* = $0cb4
 !word col+1
* = $0cb7
loop !fill D0, $ea
 ldx lines
- inc $d017
 dec $d017
 lda $e8
 adc $e9
 sta $e8
 lda pos+1
 adc #1
 sta pos+1
pos ldy $0e00
col lda $0f00,y
 nop
 sta $d021
 dex
 bne -
 ldx #6
- dex
 bne -
 nop
 nop
 jmp $0b72
wait18 nop
 rts
next lda cnt
 beq +
 inc $0c1d
+ rts
!if * > $0d00 { !error "0d00" }
