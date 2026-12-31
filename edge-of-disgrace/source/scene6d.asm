; Edge of Disgrace, part 15 ($B100-$BBFF): the block turns away from the face. NTSC, 65 cycles
!cpu 6510
!to "p15.bin",plain
* = $b100
!binary "p15.org"
* = $b20e
 jsr step
 jsr $9000
 jmp $b217
!if * != $b217 { !error "step ",* }
* = $b219
 jmp lb38c
* = $b24c
!src "scene6d_code.asm"
!if * > $b3b6 { !error "splitter ",* }
* = $b1d7
step lda $9f3d
 cmp #5
 beq +
 jsr $b527
 jmp $b3df
+ rts
