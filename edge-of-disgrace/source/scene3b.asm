; Edge of Disgrace, part 07 ($0A00-$3BFF): plasma with the star. NTSC, 65 cycles, 166 lines instead of 198
!cpu 6510
!to "p07.bin",plain
* = $0a00
!binary "p07.org"
!ifndef TA { TA=14 }    ; delays: before the first $D011, over the bad line, before and in the black end lines
!ifndef TB { TB=3 }
!ifndef TJ { TJ=8 }
!ifndef TC { TC=36 }
!ifndef TD { TD=100 }
!ifndef SN { SN=1 }     ; star lines: 1 = the extra NOP before $D011
CR=32
ROWS=$c6-CR
!macro same .a { !if (.a>>8) != (*>>8) { !error "timing loop crosses a page ",.a } }
!macro w .n { !if .n=0 { } else { !if .n&1 { bit $ea
 !fill (.n-3)/2,$ea } else { !fill .n/2,$ea } } }
!macro waitx .n { !if .n>12 { ldx #(.n-3)/5
.l dex
 bne .l
 +same .l
 +w (.n-1)-5*((.n-3)/5) } else { +w .n } }
* = $0a16
 jsr safe
* = $0d44
 !byte $1f              ; JMP target in the star lines
* = $0d68
 !byte ROWS
* = $0dae
 !byte ROWS
* = $0e6e+$0d           ; star line: two unused bytes removed, one NOP (+2 cycles) added
 !byte $90,$09, $ed,$64,$00, $85,$62, $4c,0,0, $ea
 !byte $85,$62, $a9,$ff, $8d,$17,$d0, $ea
!if * != $0e6e+$20 { !error "star line ",* }
* = $0eac
 inc $7f                ; +2 in all other lines
* = $1026
 bit $27eb              ; the star's calculation is done behind the picture now
* = $1046
 !byte <start
* = $1062
 jmp h250
!ifndef PAD { PAD=0 }
!fill PAD,$ea
start txs
 jsr $29e3              ; just an RTS: 12 cycles
 nop
 nop
 lda #$f8-CR
 sta $d001
 sta $d003
 +waitx TA
 lda #$79
 sta $d011
 +waitx TJ
 lda $d012              ; compared again when line 49 ends (a bad line, and the sprites' cycles):
 cmp $d012              ; takes out the last cycle of jitter
 beq *+2
 lda #0                 ; two bytes, two cycles
px ldx #0
py ldy #0
 lda #$3f
 sta $dd02
 clc
!if * > $1097 { !error "top ",* }
!fill $1097-*,$ea         ; at most a few; counted in TB
* = $1097+17*ROWS
 +waitx TC
 lda #$75               ; black line, and no bad line
 sta $d011
 lda #$f5               ; below: blank characters from the ROM
 sta $d018
 lda #$3c
 sta $dd02
 +waitx TD
 lda #$18
 sta $d011
 lda #$62
 sta $fffe
 lda #$f9
 sta $d012
 inc $d019
 lda $dc0d
 cli
 jsr $9000
 lda $9f3d
 cmp #5                 ; one frame in six: no music call, no movement
 bne +
 jmp $27e5
+ clc
 lda px+1
sx adc #$fe
 and #$7f
 sta px+1
 clc
 lda py+1
sy adc #$01
 cmp #$b0
 bcc +
 sbc #$b0
+ sta py+1
 clc
 lda $1dbf
 adc $1dc1
 sta $1dbf
 clc
 lda $1dc7
 adc $1dc9
 cmp #$ba
 bcc +
 sbc #$ba
+ sta $1dc7
 jsr $29df
 jsr $27eb
 jsr $2a09
 bit $d011              ; too late to finish before the next picture (happens in a few
 bmi +                  ; color changes): keep the plasma of the last frame
 lda $d012
 cmp #252
 bcs +
 jmp $1e0e
+ jmp $27e5
h250 pha                ; keeps the upper and lower border open
 lda #$11
 sta $d011
 lda #0
 sta $fffe
 lda #$10
 sta $d012
 inc $d019
 lda $dc0d
 pla
 rti
height lda $3300,x      ; size of the star: full width, height * 13/16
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
blank jsr $0a60
 lda #$24               ; NOP NOP -> BIT zp: the first line runs one cycle later than all others (the
 sta $1097+17           ; frame's corner needs it), the second line takes that cycle back
 ldx #$77               ; three text rows below the picture
 lda #$20
- sta $3f48,x
 dex
 bpl -
 rts
!src "starq.asm"
!if * > $1dbd { !error "border ",* }
* = $1dbd
 !byte 0,0,0,0,$ff,0,0,0,0,0,0,0,$02
 !fill $1e0e-*,0
* = $27fe
 jsr height
* = $287d
 ldx $7e                ; width of the star: table instead of a division
 lda qd-QLO,x
 sta $5d
 lda qe-QLO,x
 sta $5e
 cpx #$54
 php
 jmp $28a6
safe lda #<spare        ; the first frame removes "the last star" before one was ever drawn: let its two
 ldx #>spare            ; pointers show to spare bytes, not to whatever scene 2 left in them
 sta $68
 sta $6a
 stx $69
 stx $6b
 jmp blank
spare !fill 3,0
!if * > $28a6 { !error "safe ",* }
 !fill $28a6-*,0
* = $2809
 !byte $50
* = $2845
 !byte $50
* = $2acd
 sta sx+1
* = $2ad3
 sta sy+1
