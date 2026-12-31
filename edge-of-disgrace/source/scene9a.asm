; Edge of Disgrace, part 1A ($2000-$7F3F): the picture is wiped in. NTSC: 65 cycles per line,
; no step of the wipe when the music call is skipped
!cpu 6510
!to "p1a.bin",plain
still=$9f3d
second=$3531                    ; second interrupt of the frame, stable raster
* = $2000
!binary "p1a.org"
!macro d .n { ldx #.n           ; 5n+16 cycles with call and return
 bne dl }
* = $2dc0                       ; not $2D80-$2DBF: copied to $AD80, an empty sprite
d4 +d 4
d32 +d 32
d34 +d 34
d35 ldx #35
 bne dl
dl dex
 bne dl
 rts
w1 dex                          ; 199 cycles with LDX # and both jumps
 bne w1
 nop
 jmp second+$34+5
w2 dex                          ; 199 cycles with LDX # and both jumps
 bne w2
 nop
 jmp second+$57+5
w3 dex                          ; 199 cycles with LDX # and both jumps
 bne w3
 nop
 jmp second+$66+5
step lda still
 cmp #5
 beq +
 jmp $361f
+ rts
!if * > $2ff0 { !error "room" }
* = second+$01
 jsr d4
 lda #0
* = second+$10
 jsr d32
 lda $00
 lda #0
* = second+$23                  ; loop: 15 times eight lines
 jsr d34
 lda $00
 nop
 nop
* = second+$34
 ldx #38                        ; must be LDX #: its opcode ($A2) is the color seen in the three columns before the window
 jmp w1                         ; no JSR: its pushes would run on into sprite DMA
* = second+$48
 jsr d35
 lda $00
* = second+$57
 ldx #38                        ; must be LDX #: its opcode ($A2) is the color seen in the three columns before the window
 jmp w2                         ; no JSR: its pushes would run on into sprite DMA
* = second+$66
 ldx #38                        ; must be LDX #: its opcode ($A2) is the color seen in the three columns before the window
 jmp w3                         ; no JSR: its pushes would run on into sprite DMA
* = second+$6d
 sta $d018,x
* = second+$8f
 !word step
; main loop of the plasma (runs at $B800): the display takes more of the shorter frame, so
; 66 instead of 81 pairs of pictures per pattern keep the scene as long as its music
* = $3825
 !byte 66
* = $385f
 !byte 66-5
* = $387b
 !byte 66-1
* = $35e5                       ; border color: written outside the visible part of the line
 pha
 pla
 nop
