; Edge of Disgrace, part 1E ($1000-$16FF): the outline of the windows shrinks. NTSC: 65 cycles per line,
; no movement when the music call is skipped. The frame is too short for the largest outlines, so the
; first AHEAD steps of the movement are calculated before it starts and only copied while it runs
!cpu 6510
!to "p1e.bin",plain
still=$9f3d
* = $1000
!binary "p1e.org"
!fill $1c30-$1700,0             ; tables made at run time: up to $198A and $1A00-$1BB1
AHEAD=46
buf=$2000                       ; 45 bytes per step; free by now
* = $1011                       ; one call is switched on and off instead of three
 lda #$ad
 sta $127d
 rts
* = $1058
 lda #$20
 sta $127d
 jmp $1063
* = $1076                       ; was a wait for line 256, now at the end of ahead
 jsr ahead
 nop
 nop
* = $1243
 jsr d5
 lda #0
* = $1252
 jsr d11
 lda #0
* = $126b                       ; every line: +2 cycles
 inc $e2
 dec+2 $e2
* = $127d
 jsr step
 jmp $1286
* = $1990
d5 ldx #5
 bne dl
d11 ldx #11
 bne dl
dl dex
 bne dl
 rts
step lda still
 cmp #5
 beq +
 jsr $14e4
 jsr move
 jmp $1525
+ rts
!if * > $1a00 { !error "room" }
* = $1bc0
ahead jsr save                  ; step 0
- jsr $13b6
 jsr save
 dec left
 bne -
 ldy #44                        ; back to step 0; speeds stay those of the last step
- lda buf,y
 sta $130a,y
 dey
 bpl -
- bit $d011
 bpl -
 rts
save ldy #44
- lda $130a,y
to sta buf,y
 dey
 bpl -
 clc
 lda to+1
 adc #45
 sta to+1
 bcc +
 inc to+2
+ rts
left !byte AHEAD
move lda #AHEAD
 beq live
 dec move+1
 ldy #44
from lda buf+45,y
 sta $130a,y
 dey
 bpl from
 clc
 lda from+1
 adc #45
 sta from+1
 bcc +
 inc from+2
+ rts
live jmp $13b6
!if * > $1c30 { !error "room2" }
