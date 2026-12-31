; Edge of Disgrace, part 0F ($A800-$B5FF): the block turns to the lower half of the face. NTSC, 65 cycles
!cpu 6510
!to "p0f.bin",plain
* = $a800
!binary "p0f.org"
* = $aa0e
 jsr step
 jsr $9000
 jmp $aa17
!if * != $aa17 { !error "step ",* }
* = $aa19
 jmp lab8c
* = $aa4c
!src "scene6a_code.asm"
!if * > $abb6 { !error "splitter ",* }
* = $a903
step lda $9f3d          ; last music call skipped: no movement
 cmp #5
 beq +
 jsr $ad35
 jmp $abdf
+ rts
