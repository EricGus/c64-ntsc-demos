; Edge of Disgrace, part 0B ($8000-$8CFF): the turning block. NTSC, 65 cycles
!cpu 6510
!to "p0b.bin",plain
* = $8000
!binary "p0b.org"
* = $816c
 jsr step
 jsr $9000
 jmp $8175
!if * != $8175 { !error "step ",* }
* = $8177
 jmp l82ea              ; the code behind the bands moved
* = $81aa
!src "scene5a_code.asm"
!if * > $8314 { !error "splitter ",* }
* = $84b5
step lda $9f3d          ; last music call skipped: no movement
 cmp #5
 beq +
 jsr $848d
 jmp $833d
+ rts
