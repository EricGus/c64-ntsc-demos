; Edge of Disgrace, side 1b, scene 4, part 0A ($0800): the big picture that scrolls up, with the logo whose strip runs into the border
 !to "p0a.bin", plain
 * = $0800
 !bin "p0a.org"
!src "b4a.sym"
* = $0839
 jsr adv
 nop
 nop
 nop
 nop
 nop
 nop
* = $086d
 jsr logo
* = $0981                      ; logo, 65 cycles per line. The two new cycles stand between "strip on" (cycle 56) and "strip off" (62, now 64)
 txs
 tya
 pha
 jsr d14
 nop
 nop
 lda $d011
 and #7
 tay
 ldx $0f9c,y
 lda $0fa4,y
 sta sl+1
 lda $d012
 cmp $d012
 beq +
+
- dex
 bne -
sl beq *+2
 !byte $a9,$a9,$a9,$a5
 nop
 lda #$2a
 sta $12
 lda $d011
 clc
 adc #4
 and #7
 beq l0
 cmp #7
 bne l2
 ldx #1
 lda #<ld
 sta jj+1
 lda #>ld
 sta jj+2
 lda $0f72
 ldy #$0e
 jmp jj
l0 ldx #0
 lda #<le
 sta jj+1
 lda #>le
 sta jj+2
 jmp jj
l2 tay
 ldx #0
 lda #<la
 sta jj+1
 lda #>la
 sta jj+2
 nop
 nop
jj jsr la
 ldy #6
 jsr lb
 ldy #2
 jsr lc
 lda #$5f
 sta $d009
 sta $d00b
 sta $d00d
 sta $d00f
 clc
 ldy #0
 lda ($10),y
 adc #4
 nop
 ldy $0f72,x
 inx
 sty $d020
 ldy #$0e
 nop
 sty $d020
 ldy #0
 sta ($10),y
 adc #1
 iny
 sta ($10),y
 adc #1
 iny
 sta ($10),y
 adc #1
 iny
 sta ($10),y
 lda $0f72,x
 sta $d020
 lda #$0e
 nop
 sta $d020
 inx
 lda 0
 ldy #1
 jsr lb
 ldy #6
 jsr lb
 ldy #0
 jsr lc
 lda #$4a
 sta $d009
 sta $d00b
 sta $d00d
 sta $d00f
 clc
 ldy #0
 lda ($10),y
 adc #4
 nop
 ldy $0f72,x
 inx
 sty $d020
 ldy #$0e
 nop
 sty $d020
 ldy #0
 sta ($10),y
 adc #1
 iny
 sta ($10),y
 adc #1
 iny
 sta ($10),y
 adc #1
 iny
 sta ($10),y
 lda $0f72,x
 sta $d020
 lda #$0e
 nop
 sta $d020
 inx
 lda 0
 ldy #3
 jsr lb
 ldy #6
 jsr lb
 ldy #6
 jsr lb
 jmp tail
!if * > $0ab0 { !error "0ab0" }
* = $0aed
 jsr sw
 !fill $0af6-*,$ea
* = $0b1b
la nop
 nop
 nop
lb cpx $12
 bcs lx
 jsr d12
 nop
 nop
 nop
 nop
 lda $0f72,x
 sta $d020
 lda #$0e
 nop
 sta $d020
 inx
 dey
 bne la
le cpx $12
 bcs lx
 lda 0
 nop
 nop
 nop
 nop
 nop
 lda $0f72,x
 inx
 ldy $0f72,x
 sty lm+1
 inx
 ldy #$0e
   sta $d020
lm lda #0
 nop
 sty $d020
ld sta $d020
 nop
 nop
 sty $d020
lx rts
lf nop
 nop
 nop
lc lda 0
 jsr d12
 cpy #0
 beq +
 nop
 nop
 nop
 lda $0f72,x
 sta $d020
 lda #$0e
 nop
 sta $d020
 inx
 dey
 bpl lf
+ lda 0
 lda $0f72,x
 inx
 sta $d020
 lda #$0e
 nop
 sta $d020
 rts
!if * > $0b93 { !error "0b93" }
* = $0f9c                      ; delay per scroll position: loops, then place in the slide
 !byte 7,7,7,1,4,3,3,3
 !byte 2,2,2,N3,2,3,3,3         ; position 0 is never exact (one cycle of jitter): the later pair, 55/56, is the safe one
* = $0c51
 jsr wait
 lda #$80
 sta $fffe
 lda #0
 sta $ffff
 ldx #$2e
- lda $0c82,x
 sta $d000,x
 dex
 bpl -
 lda #$7f
 sta $dc0d
 lda $dc0d
 jmp go
!if * > $0c7b { !error "0c7b" }
