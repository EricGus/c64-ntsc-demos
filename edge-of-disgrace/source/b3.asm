; Edge of Disgrace, side 1b, scene 3, tiled "Booze" picture that zooms and scrolls (part 08, $0900-$3B1F)
 !to "p08.bin", plain
 * = $0900
 !bin "p08.org"
; The start routine $0D0B is needed only once, before $3800-$3FFF is cleared: its first and last third move behind the part and make room
; for new code. Limit: $3B80, sprites
init !bin "p08init.bin",37
 jsr $0d30
 !bin "p08init.bin",37,106
!if * > $3b80 { !error "init" }
cnt = $9f3d                    ; the music's skip counter: 0 = this frame has no music call; nothing moves then
* = $09d8                      ; behind the picture: draw first, music last (was the other way round). The drawing must be done when the next
 jsr pre                       ; picture starts, the music may run into it
 jsr $0f17
 jsr draw
 jsr $9000
* = $0a0d
 jsr zero
* = $0a3e                      ; timer value that belongs to the earliest interrupt
 !byte K3
* = $0a5e
 !byte K3
* = $0a87
 !byte K3
* = $0b3a                      ; was line 0: already over when the music ends late, and a whole frame with its music call was lost
 !byte 14
* = $0b50                      ; was: wait for line 256. NTSC hides it behind the box's interrupt for good. Now: until the next music call
 lda cnt
- cmp cnt
 beq -
 nop
 nop
* = $0b64
 jsr init
* = $0b6a
 lda cnt
- cmp cnt
 beq -
 nop
 nop
* = $0b92
 lda #18                       ; behind the interrupt on line 14
- cmp $d012
 bne -
 nop
 nop
 nop
* = $0c81                      ; start with the lower interrupt, so that no music call is lost
 lda #0
 sta $d015
 lda #$f9
 sta $d012
 lda #<$0909
 sta $fffe
 sta $ffff                     ; $09 as well
* = $0ca6
 !byte $40                     ; timer: one line of 65 cycles
* = $0caf
 lda #$10
- cmp $d012
 bne -
 ldy #5
 nop
-- lda $d012
 ldx #8
- dex
 bne -
 nop
 nop
 nop
 nop
 cmp $d012
 beq +
+ dey
 bpl --
 lda #$11
 sta $dc0e
 rts
!if * > $0cdc { !error "timer" }
* = $0d0b
pre lda cnt
 sta still
 beq +
 jmp $0df9
draw lda still
 beq +
 jmp $0fe2
+ rts
still !byte 1
!if * > $0d30 { !error "0d30" }
* = $0d75
 rts
zero jsr $0f90
 lda still
 bne +
 pla
 pla
 jmp $0a2b
+ rts
!if * > $0d9a { !error "0d9a" }
* = $0e3f
 !word $09db
* = $0e42
 !word $09de
