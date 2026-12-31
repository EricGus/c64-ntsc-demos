; Edge of Disgrace, side 1b, scene 2, plasma (part 05, $1500-$3FFF)
 !to "p05.bin", plain
 * = $1500
 !bin "p05.org"
cnt = $9f3d
!source "plasma.inc"
; The line code at $1A46 is made at the start, 60 bytes for two lines, 100 times. NTSC needs 4 cycles more for two lines (62 bytes).
; Room for it: the calculation behind it (38 columns, 51+15 bytes each) is replaced by a shorter one, see calc
* = $1594
 jsr calc
* = $15da
 sta xcalc
cols = $3400                   ; 38 x 19 bytes
chars = $3700                  ; 38 x 9 bytes
* = $16d6                      ; makes the calculation (was: the old one)
 lda #<cols
 sta $10
 lda #>cols
 sta $11
g1 ldy #18
- lda tc,y
 sta ($10),y
 dey
 bpl -
 ldx #3                        ; the four table columns: +4
- ldy tcx,x
 lda tc,y
 clc
 adc #4
 sta tc,y
 dex
 bpl -
 ldx #1                        ; the two places in the second part: +9
- ldy tcy,x
 lda tc,y
 clc
 adc #9
 sta tc,y
 bcc +
 lda tc+1,y
 adc #0
 sta tc+1,y
+ dex
 bpl -
 clc
 lda $10
 adc #19
 sta $10
 bcc +
 inc $11
+ dec gcnt+1
gcnt lda #38
 bne g1
 lda #<chars
 sta $10
 lda #>chars
 sta $11
 ldx #38
g2 ldy #8
- lda tt,y
 sta ($10),y
 dey
 bpl -
 lda $10
 clc
 adc #9
 sta $10
 bcc +
 inc $11
+ dex
 bne g2
 jmp $178c
!if * > $178c { !error "gen" }
* = $189e
tc sec
 lda $a700,x
 adc $ad00,y
 sta chars+1
 lda $a900,x
 adc $af00,y
 sta chars+4
tt lda $3e00
 adc $3f00
 sta ($10),y
 iny
tcx !byte 2,5,11,14
tcy !byte 8,17
!if * > $18de { !error "template" }
* = $193d                      ; was: tables for the 2nd to 4th column. Now: the packed steps of X and Y, see calc
 ldx #0
b0 lda bsrc,x
 sta $11
 lda bdst,x
 sta $1b
 lda #0
 sta $10
 sta $1a
b1 ldy #0
 lda ($10),y
 and #1
 beq +
 lda #W3
+ sta bsum+1
- lda ($10),y                  ; next minus this: -1, 0 or 1
 eor #$ff
 sec
 iny
 adc ($10),y
 beq +
 bmi bneg
 lda bw-1,y
 bne +                         ; always
bneg lda bm-1,y
+ clc
bsum adc #0
 sta bsum+1
 cpy #3
 bne -
 ldy #0
 sta ($1a),y
 inc $10
 inc $1a
 bne b1
 inc $11
 inc $1b
 lda $1b
 and #1                        ; two pages each
 beq b1
 inx
 cpx #2
 bne b0
 rts
bsrc !byte $a7,$ad
bdst !byte $a9,$af
bw !byte W0,W1,W2
bm !byte <-W0,<-W1,<-W2
!if * > $1a00 { !error "pack" }
* = $17a7
 !byte 61
 lda $18de,y
* = $17b7
 !byte $2e
* = $17be
 !byte $06
* = $17c5
 !byte $0a
* = $17dd
 !byte $15
* = $17e3
 !byte $33
* = $17ea
 !byte $19
* = $17ee
 !byte $37
* = $17f4
 !byte $18
* = $17fa
 !byte $36
* = $180d
 !byte $20
* = $180f
 !byte $0e
* = $181d
 !byte $1e
* = $181f
 !byte $1b
* = $182d
 !byte $3e
* = $18de
 nop
 nop
* = $1a00
 jmp top
* = $1a26
 nop
 nop
 nop
* = $1a35
 nop
 nop
 tsx
 stx xsp+1
* = $1a46+6200
xsp ldx #0
 txs
 lda #0
 sta $d012
 lda #<$1a00
 sta $fffe
 ldx #D1
- dex
 bne -
 !fill D2, $ea
 lda $d018
 and #$0f
 sta $d018
 lda #$3d
 sta $dd02
 lda #$78
 sta $d011
 ldx #$0f
- dex
 bne -
 !fill D3, $ea
 lda #$fc
 sta $d015
 lda #0
 sta $d018
 lda #$10
 sta $d011
 inc $d019
 lda $dc0d
 cli
 lda cnt
 beq +
 jsr $9000
 jsr $3c7e
xcalc jsr calc
 jmp ++
+ jsr $9000                    ; one frame in six without music: the plasma stands still too, as on PAL's 50 frames
++ pla
 tay
 pla
 tax
 pla
 sta $01
 pla
 rti
top pha
 lda $01
 pha
 lda #$35
 sta $01
c0 lda #6
 sta $d020
 sta $d021
 sta $d027
 sta $d028
 sta $d029
 sta $d02a
c1 lda #6
 sta $d022
c2 lda #6
 sta $d023
 lda #$ff
 sta $d015
 lda #<$1a03
 sta $fffe
 lda $15f8
 sta $d012
 inc $d019
 lda $dc0d
 pla
 sta $01
 pla
 rti
calc clc
 lda $1c
s0 adc #$ff
 and #$7f
 sta $1c
 clc
 lda $1d
s1 adc #1
 cmp #$b0
s2 bcc +
+ bcc +
 sbc #$b0
+ sta $1d
 clc
 lda $1e
s3 adc #1
 and #$7f
 sta $1e
 clc
 lda $1f
s4 adc #1
 cmp #$b0
s5 bcc +
+ bcc +
 sbc #$b0
+ sta $1f
 clc
p1 lda #0
s6 adc #$fe
 sta p1+1
 tax
 clc
p2 lda #0
s7 adc #1
 cmp #$e0
 bcc +
 sbc #$e0
+ sta p2+1
 tay
; One character has four columns, each showing a sum of two table values. The original makes all four sums and looks up four numbers (100
; cycles). Neighbors differ by a few steps only, so here: one sum for the first column (picks $3E00) and one sum of packed steps (PX+PY) that
; names all three steps at once (picks $3F00). 42 cycles, and the same result for every position (pltab2.py checks that)
!if * > cols { !error "calc" }
 jmp cols
* = cols+38*19
tail ldy #0
 lda $0e
 inc $0e
 and #$1f
 asl
 asl
 cmp #$40
 bcc +
 adc #$3f
+ ora #$40
 sty $10
 sta $11
 clc
 dec $01
 ldy #1
 jmp chars
!if * > chars { !error "tail" }
* = chars+38*9
 inc $01
 rts
!if * > $3900 { !error "calc" }
* = $3f00
 !bin "plasma.tab"             ; its last byte must be 0: $3FFF shows in the opened border while the boxes run
; the color and speed routines write into the code above
* = $3cea
 !word c0+1
* = $3cf0
 !word c1+1
* = $3cf6
 !word c2+1
* = $3d49
 !word c0+1
* = $3d4c
 !word c1+1
* = $3d4f
 !word c2+1
* = $3d69
 !word s0+1
* = $3d6f
 !word s1+1
* = $3d75
 !word s3+1
* = $3d7b
 !word s4+1
* = $3d81
 !word s6+1
* = $3d87
 !word s7+1
