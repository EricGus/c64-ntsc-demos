; the wide phase of the box, $0900: assembled into the image of part 07, which is loaded one scene earlier
!cpu 6510
!to "p07x.bin",plain
!src "scene4w.inc"
!ifndef WA { WA=13 }
!ifndef WF { WF=36 }
!ifndef WB { WB=16 }
* = $0900
 txs
 sta $e1
 sty $e0
 lda #$f0
 sta $d015
 lda $d012
 sta $d009
 sta $d00b
 sta $d00d
 sta $d00f
 +waitx WA
 cmp $d012
 beq *+2
bc
 sec
 lda $8e50
 sbc #3
 sta $8e50
 lda #$30
 sta $d018
 lda #8
 sta $d011
 +waitx WB
b1 stx $d016
 nop
 stx $d021
 sta $d016
 +waitx 40
b2 stx $d016
 sta $d016
 +waitx 42
 ldy $8dd8
b3 stx $d016
 nop
 sty $d021
 sta $d016
 nop
 nop
 ldy $8e50
lw +waitx 26
 dec $d017
b4 stx $d016
 sta $d016,x
 nop
 nop                    ; $D017 must not be written in cycle 15 (sprite crunch)
 dey
 stx $d017
 bne lw
!if (lw>>8) != (*>>8) { !error "loop crosses a page" }
 +waitx 31
 lda #8
b5 stx $d016
 nop
 stx $d021
 sta $d016
 +waitx 40
b6 stx $d016
 sta $d016
 +waitx WF
 ldy #0
 sty $d018
 ldy $8dd7
b7 stx $d016
 nop
 sty $d021
 sta $d016
 jmp $8afd
!if * > $0a00 { !error "wide box ",* }
 !fill $0a00-*,0
