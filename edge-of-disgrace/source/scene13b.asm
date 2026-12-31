; Edge of Disgrace, part 32 ($8000-$8E9F): ornamental frame, side borders open on every line
!cpu 6510
!to "p32.bin",plain
* = $8000
!binary "p32.org"
* = $8a15                       ; no CIA interrupt is in use here: two cycles more, so that the second interrupt hits the NOPs
 nop
 nop
 nop
; upper and lower edge: K cycles more before the raster compare (the sprite fetch starts one cycle earlier before the line's end)
!ifdef K { } else { K=1 }
!macro ys .y,.x {
 lda #.y
 ldx #.x
 !if K>3 { sta $d009-.x,x } else { sta $d009 }
 !if K>2 { sta $d00b-.x,x } else { sta $d00b }
 !if K>1 { sta $d00d-.x,x } else { sta $d00d }
 !if K>0 { sta $d00f-.x,x } else { sta $d00f }
}
* = $8a2b
 +ys $2f,$0b
* = $8a8d
 +ys $e9,$0f
* = $8a52                       ; one cycle more after it: 12 instead of 11, X is 8
 cmp ($f8,x)
 cmp ($f8,x)
* = $8abd                       ; 6 instead of 5
 nop
 nop
 nop
* = $8aee
 !word pro
* = $8af3
 !word pro
* = $8afa
 !word pro
* = $8b03
 !word lp
* = $8b08
 !word pro
* = $8b0f
 !word pro
* = $8ac6                       ; the tiles wait when the player leaves out a call ($8B42 is a counter in the code: do not touch)
 jsr wait
* = $89a0
wait lda $9f3d
 cmp #5
 beq +
 jmp $8b41
+ rts
; the loop of $8B11 for lines of 65 cycles
pro stx $d016
 sta $d006,x
 nop
lp stx $d016
 sta $d016
 lda $d012
 cmp #$fa
 lda $d011
 bcc +
+ bcc +
 and #$77
+ sta $d011
 lda #$18
 nop
 nop
 nop
 dey
 bne +
 rts
+ nop
 nop
 nop
 nop
 nop
 jmp lp
!if * > $8a00 { !error "32" }
* = $8973
 !byte $e8                      ; the sprite in the left border ends at X=0: the line is 16 pixels longer, 8 of them countable
* = $8a78
 !byte $11                      ; $D011 after the window for the character fetch, as on PAL
