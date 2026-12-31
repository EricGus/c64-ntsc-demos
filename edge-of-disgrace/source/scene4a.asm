; Edge of Disgrace, part 08 ($8A00-$8FFF): the box between the two plasmas. NTSC, 65 cycles.
; Its wide phase (sprites in the side borders) runs at $0900, see scene4c.asm
!cpu 6510
!to "p08.bin",plain
* = $8a00
!binary "p08.org"
!ifndef C0 { C0=10 }    ; bottom line = 255 - top + C0 - frame*3/16: slides from the height of scene 3 to that of scene 4
* = $8a44
 jmp $0900
* = $8b4a
 !byte $0f              ; color change after the visible part of the line
* = $8cf3
 jsr step
 lda $8ee0,x
 sta $8e4e
 jsr bottom
 eor #$ff
 !fill 4,$ea
!if * != $8d05 { !error "bottom ",* }
* = $8ebc
step lda $9f3d          ; no movement after a skipped music call
 cmp #5
 beq +
 cpx #$7f
 beq +
 inc $8cf2
+ rts
bottom sta $8e4f         ; A=top
 txa                    ; frame/8 + frame/16: from the height of scene 3 to 8 lines less than before
 lsr
 lsr
 lsr
 sta bt+1
 lsr
bt adc #0
 sbc #C0-1              ; (C=0)
 clc
 adc $8e4f
 rts                    ; the caller inverts it
!if * > $8ee0 { !error "box tail ",* }
