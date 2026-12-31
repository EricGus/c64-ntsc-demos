; Edge of Disgrace, side 1b, scene 2, plasma (part 05, $1500-$3FFF)
 !to "p05.bin", plain
 * = $1500
 !bin "p05.org"
cnt = $9f3d
; The line code at $1A46 is made at the start, 60 bytes for two lines, 100 times. NTSC needs 4 cycles more for two lines (62 bytes).
; Room for it: the calculation behind it (38 columns, 51+15 bytes each) is replaced by a shorter one, see calc
* = $1594
 jsr calc
* = $15da
 sta xcalc
cols = $3400                   ; 39 x 20 bytes
chars = $3750                  ; 38 x 9 bytes
* = $16d6                      ; makes the calculation (was: the old one)
 lda #<cols
 sta $10
 lda #>cols
 sta $11
 ldx #39
g1 ldy #19
- lda tc,y
 sta ($10),y
 dey
 bpl -
 ldy #9                        ; first pair of addresses: table columns, +4
 clc
 lda tc+2
 adc #4
 sta tc+2
 lda tc+5
 adc #4
 sta tc+5
 tya                           ; +9: operand of LDA $3E00
 adc tc+8
 sta tc+8
 bcc +
 inc tc+9
+ tya                          ; +9: operand of ADC $3F00
 clc
 adc tc+18
 sta tc+18
 bcc +
 inc tc+19
+ clc                          ; +20: operand of SBC $3900 in the next column
 lda tc+11
 adc #20
 sta tc+11
 bcc +
 inc tc+12
+ clc
 lda $10
 adc #20
 sta $10
 bcc +
 inc $11
+ dex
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
tc clc
 lda $a700,x
 adc $ad00,y
 sta chars+1
 sta cols+20+15
 sec
 sbc $3900
 sta chars-9+4
tt lda $3e00
 adc $3f00
 sta ($10),y
 iny
!if * > $18de { !error "template" }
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
; One character has four columns. The original added two table values for each of them and looked up four numbers. Here: one sum per
; character (picks $3E00) and the difference to the next one (picks TD), which are right for about 95% of the pixels; the others are at
; the edges of the bands and off by one. 2000 cycles instead of 4000: NTSC has 3800 for everything behind the picture
!if * > cols { !error "calc" }
 jmp cols
* = cols+39*20
 jmp tail                      ; the last column writes behind itself, so 18 bytes stay free here
* = cols+39*20+20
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
!if * > chars-9 { !error "tail" }
* = chars+38*9
 !byte $24,0                   ; the operand gets overwritten
 inc $01
 rts
!if * > $3900 { !error "calc" }
* = $3900
 !bin "plasma.tab", 256        ; R: v - 16 - 32 * (v & 7)
* = $3f00
 !bin "plasma.tab", 256, 256   ; TD: 32 * (v & 7) + 16 + difference -> what to add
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
