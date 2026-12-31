; Edge of Disgrace, part 06 ($A000-$ACFF): the window closes and opens again behind the star. NTSC, 65 cycles
!cpu 6510
!to "p06.bin",plain
* = $a000
!binary "p06.org"
!macro w .n { !if .n=0 { } else { !if .n&1 { bit $ea
 !fill (.n-3)/2,$ea } else { !fill .n/2,$ea } } }
!macro same .a { !if (.a>>8) != (*>>8) { !error "timing loop crosses a page ",.a } }
* = $a010
 lda #$d7               ; window bottom at the start: 32 lines higher than on PAL
* = $a014
 jsr open
 nop
 nop
* = $a04d
 jmp leave
* = $a0a7
open inc $92            ; scene 2 starts no more calculations: time for this
oq lda $d012            ; the picture of scene 2 ends earlier than on PAL, so its borders close: open them
 cmp #$e0
 bcc oq
 cmp #$f0
 bcs oq
 lda #$18
 sta $d011
ow lda $d012
 cmp #$f9
 bne ow
 lda #$10
 sta $d011
ot bit $d011
 bpl ot
 rts
height lda $a700,x      ; size of the star: full width, height * 13/16
 sta $7e
 lsr
 lsr
 lsr
 sta $7f
 lsr
 clc
 adc $7f
 eor #$ff
 sec
 adc $7e
 rts
!if * > $a100 { !error "part 06 head ",* }
* = $a100
 jmp h250
 jmp $a232
* = $a12d
 txs
 sty $e0
 sta $e1
 lda #0
 sta $fffe              ; next: h250
 inc $d019
 ldx #5
d0 dex
 bne d0
 +same d0
 nop                    ; +2
 lda $d012
 cmp $d012
 beq +
+ ldy #3
d1 dey
 bne d1
 +same d1
 ldx $00
 ldx $d012
l1 ldy #3               ; lines with the window's side bars only
d2 dey
 bne d2
 +same d2
 nop
 nop                    ; +2
 lda $a800,x
 sta $d017
 lda $a900,x
 sta $d021
 ldy #2
d3 dey
 bne d3
 +same d3
 sty $d017
 inx
c1 cpx #$30
 bcc l1
 +same l1
l2 lda $22              ; lines with the star: a sprite row is shown again or not
 adc $23
 bcc l3
b3
 sbc $24
 sta $22
 +w 7                   ; +2
 lda $a800,x
 sta $d017
 lda $a900,x
 sta $d021
 sty $d017
 inx
c2 cpx #$f8
 bcc l2
 +same l2
 jmp l4
l3 sta $22
!if (b3>>8) != (l3>>8) { !error "branch to l3 crosses a page" }
 +w 7                   ; +2
 lda $a800,x
 ora #$7c
 sta $d017
 lda $a900,x
 sta $d021
 sty $d017
 inx
c3 cpx #$f8
 bcc l2
 +same l2
 bit $ea
l4 ldy #3
d4 dey
 bne d4
 +same d4
 nop
 nop                    ; +2
 lda $a800,x
 sta $d017
 lda $a900,x
 sta $d021
 ldy #2
d5 dey
 bne d5
 +same d5
 sty $d017
 inx
c4 cpx #$f8
 bcc l4
 +same l4
 ldx #4                 ; up to the end of the line
d9 dex
 bne d9
 +same d9
 lda $d027
 sta $d021,x            ; x is 0: one cycle more, for the frame's corner
 lda #$f9
 sta $d012
 lda $dc0d
 cli                    ; the rest may be interrupted by h250 and the top interrupt
 jsr $9000
 lda $9f3d
 cmp #5                 ; one frame in six: no music call, no movement
 beq +
 jsr $a262
 jsr $a4af
 jsr $a44a
+ lda $e3
 sta $01
 ldy $e0
 ldx $e2
 lda $e1
 rti
!if * > $a232 { !error "part 06 loops ",* }
!fill $a232-*,0
; top interrupt, line 16 (hidden lines)
 pha
 lda $01
 pha
 lda #$35
 sta $01
 lda #$7f
 sta $d015
!if * != $a23f { !error "top ",* }
* = $a257
 jmp top2
 !fill 7,0
* = $a28c
 jsr height
* = $a295
 !byte $50              ; star center, 16 lines higher
* = $a2ab
 sta c1+1
* = $a2c4
 lda c1+1
* = $a2c9
 sta c2+1
 sta c3+1
* = $a2d7
 sta c4+1
* = $a2e7
 lda $7e
* = $a581
h250 pha                ; keeps the upper and lower border open
 lda $01
 pha
 lda #$35
 sta $01
 lda #0
 sta $d011
 lda #$03
 sta $fffe
 lda #$10
 sta $d012
 bne ack
top2 lda #8
 sta $d011
ack inc $d019
 lda $dc0d
 pla
 sta $01
 pla
 rti
leave lda $d011         ; hand over to the plasma only after line 250, or the border closes for one frame
 and #8
 bne leave
- lda $d012
 cmp #$fa
 bcs -
 lda $a27f
 rts
!if * > $a600 { !error "part 06 tail ",* }
