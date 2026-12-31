; logocopy.asm : replaces $2824-$2889 in the drifting-logo part (see logo.py), same length.
; Copies the visible part of the logo (7 rows) to the screen. The inner loop uses absolute,Y addressing with its
; operands written by the code: 14 instead of 16 cycles for a character, about 500 in a full copy. An NTSC frame
; needs that. The space comes from tests and CLC/SEC the original didn't need.
!cpu 6502
* = $2824
        sec
        lda #$28
        sbc $35                 ; columns to the right of the logo's left edge
        bmi .out
        beq .out
        cmp #$28
        bcc +
        lda #$28
+       clc
        sbc $36                 ; count - 1
        bmi .out
        sta $37
        ldx $2c
        dex
        stx $38                 ; first screen row
        lda #0
        sta $35
.row    lda $38
        cmp #$19                ; also catches rows above the screen
        bcs .next
        tax
        lda $2b
        sbc #0                  ; carry is clear: minus 1
        bpl +
        lda #0
+       clc
        adc $06d0,x
        sta .to+1
        lda $06e9,x
        adc #0
        sta .to+2
        ldx $35
        lda $2d26,x
        adc $36                 ; carry is clear
        sta .from+1
        lda $2d2d,x
        adc #0
        sta .from+2
        ldy $37
.from   lda $ffff,y
.to     sta $ffff,y
        dey
        bpl .from
.next   inc $38
        inc $35
        lda $35
        cmp #7
        bne .row
.out    rts
        !fill $288a-*, $ea
