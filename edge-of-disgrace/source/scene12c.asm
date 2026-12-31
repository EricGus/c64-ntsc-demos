; Edge of Disgrace, part 2F ($BD00-$BF7F): the band that closes scene 12
!cpu 6510
!to "p2f.bin",plain
* = $bd00
!binary "p2f.org"
; lower edge: PAL lines up to 295; line 259 is the last one here from which the next frame's line 0 is still reached
; and the edges start where the lower scroller of this version ends
* = $bd00
!binary "p2f.tab"
* = $bf07
 !byte $8a
* = $bf0b
 !byte $e2
* = $be5b
 !byte $17                      ; the black lines: two lines of 65 cycles
* = $be91
 !byte $17
* = $be9c
 jsr step
 nop
 nop
 nop
* = $bf6a
step lda $9f3d                  ; the band waits when the player leaves out a call
 cmp #5
 beq +
 jsr $bec1
 jmp $bed7
+
 rts
!if * > $bf80 { !error "2F" }
