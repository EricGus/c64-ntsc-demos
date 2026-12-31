; Edge of Disgrace, part 09 ($0A00-$3FFF): full-width plasma with the logo below. NTSC, 65 cycles, R lines instead of 198
!cpu 6510
!to "p09.bin",plain
!src "scene4w.inc"
* = $0a00
!binary "p09.org"
!ifndef R { R=144 }
!ifndef LATE { LATE=228 }
!ifndef WG { WG=92 }
!ifndef WH { WH=3 }
!ifndef WI { WI=2 }
!ifndef WJ { WJ=2 }
!ifndef WK { WK=44 }
S=35                    ; bytes of code per line
YS=0                    ; vertical scroll below the picture: only four bad lines are left (216-240)
* = $0a5a
 jmp init2
* = $0d2e
 ldy #S-1
 lda line,y
* = $0d6c
 adc #S
* = $0d76
 !byte R
* = $0d99
 !byte S
* = $0da2
 !byte R
* = $1022
 !byte R+49             ; black line below the picture (scene fades)
* = $1040
 sty $e4                ; own places for the registers: when the plasma fades out, the last calculation is still
 sta $e5                ; running when this interrupt comes, and the original uses $E0-$E2 for both
 stx $e6
* = $1048
 sta $e7
* = $105e
 !byte <jh
* = $1063
 !byte $f9
* = $106f
 !byte $11              ; color change after the visible part of the line
* = $1075
 !byte $08
* = $1082
 !word color
* = $1087
 lda $e7
* = $108b
 ldy $e4
 lda $e5
 ldx $e6
* = $1095
 sty $e0
 sta $e1
 stx $e2
 lda #<frame
 sta $fffe
 inc $d012
 inc $d019
 lda $dc0d
 tsx
 cli
 !fill 12,$ea
- jmp -
jh jmp h250             ; page $10: vector
frame txs
 lda #$70
 sta $d008
 lda #$58
 sta $d00a
 lda #0
 sta $d00c
 lda #$e8               ; a line is 8 pixels longer than on PAL
 sta $d00e
 lda #$b0
 sta $d010
c25 lda #8
 sta $d025
 sta $d022
 +w WH
 lda $00
 lda $d012
 cmp $d012
 beq *+2
chk +waitx WG
 clc                    ; both for the first line
 ldy #$18
 lda $1034
 sta $d023
 sta $d02b
 sta $d02c
 ldx #$78
 stx $d011
 ldx #0
 stx $d020
 sta $d02d
 sta $d02e
c21 lda #0
 sta $d021
 jmp first
!if frame > $10ff { !error "frame ",* }
!if * > $1127 { !error "head ",* }
 !fill $1127-*,$ea
* = $1127+S*R
 lda #$e4               ; below: sprite pointers and blank characters (ROM) from bank 2
 sta $d018
 lda #0
 sta $d015
 +w 6
 lda #$3e
 ldx #$78+((R+52)&7)    ; black line
 dec $d017
 asl $d016
 sta $dd02
 nop
 stx $d011
 sty $d016
 inc $d017
 lda #$20
 sta $d008
 lda #$38
 sta $d00a
 lda #$50
 sta $d00c
 lda #$68
 sta $d00e
 lda #0
 sta $d010
 sta $d025
 lda #1
 sta $d026
 +waitx WK
 lda #$18+YS
 sta $d011
 lda #2
 sta $d020
 sta $d021
 lda #<jh
 sta $fffe
 lda #$f9
 sta $d012
 inc $d019
 lda $dc0d
 cli
 lda $9f3d              ; last music call skipped: no movement in this frame, time for the loader
 cmp #5
 beq still
 jsr $3b52
 jsr $9000
 clc
 lda $20
m20 adc #$fe
 and #$7f
 sta $20
 clc
 lda $21
m21 adc #1
 cmp #$b0
 bcc +
 sbc #$b0
+ sta $21
 clc
 lda $22
m22 adc #$fd
 sta $22
 clc
 lda $23
m23 adc #1
 cmp #$e0
 bcc +
 sbc #$e0
+ sta $23
 lda $d011              ; too late for a new picture: keep the last one
 bmi skip
 lda $d012
 cmp #LATE
 bcs skip
 ldx $22
 ldy $23
 clc
calc jmp $2bfe          ; all columns: real monitors show more than VICE's normal window
still jsr $9000
skip jmp $3b0b
color lda $9f3d
 cmp #5
 beq +
 jmp $3b52
+ rts
h250 pha                ; line 249. The picture ends earlier than on PAL: open the lower border here, and set up
 lda $01                ; the next picture at once (the original does that in line 0, $3B12)
 pha
 lda #$35
 sta $01
 lda $d011
 and #$77
 sta $d011
 inc $d019
 lda $3b4d
 beq +
 lda #$f0
 sta $d015
 lda $d800
 and #7
 sta $d026
 lda #$95
 sta $fffe
 lda #$2c
 bne ++
+ lda #0
 sta $fffe
 lda #$2f
++ sta $d012
 lda $dc0d
 pla
 sta $01
 pla
 rti
first lda #$3d
 sta $dd02
 jmp $1127
line ldx $20
 lda $b100,x
 ldx $21
 adc $ae00,x
 tax
 lda $b700,x
 ldx #0
 dec $d017
 asl $d016
 sta $d018
 nop
 stx $d011
 sty $d016
 inc $d017
!if *-line != S { !error "line ",*-line }
init2 lda $20                ; leftovers of scene 3: bring them into range before the first picture, a page
 and #$7f               ; crossing would cost a cycle in the lines
 sta $20
 lda $21
 cmp #$b0
 bcc +
 sbc #$b0
 sta $21
+ lda #0
 sta $bfff
 lda #$20
 sta $1081
 ldx #0                 ; text rows below the picture
- sta $bae8,x
 inx
 bne -
 lda #2                 ; they start 320 characters earlier than with 152 lines, inside tables that are in use:
- sta $d828,x           ; same color as the background instead
 sta $d900,x
 sta $da00,x
 inx
 bne -
 lda #$4c               ; the last group of sprite data also fills the last 8 pixels
 sta $3abd
 lda #<last
 sta $3abe
 lda #>last
 sta $3abf
 rts
!macro tw .i {
 lda $b300+.i*$11,x
 ora $b400+.i*$11,y
 sta $47ca+.i*$800
 sta $47cb+.i*$800
 eor #$ff
 sta $67ca+.i*$800
 sta $67cb+.i*$800
}
last ldy $68            ; as the original at $3ABD, but every byte twice: PAL never shows the last 8 pixels, NTSC does
 lda $b600,y
 ldy $69
 ora $b500,y
 tay
 ldx $6a
 lda $b600,x
 ldx $6b
 ora $b500,x
 tax
 +tw 0
 +tw 1
 +tw 2
 +tw 3
 jmp $3b0b
!if * > $2bf9 { !error "tail ",* }
* = $3b3f
 !byte $2c              ; one line earlier: the check for the exact cycle needs a line without sprite fetches
* = $3b7c
 sta c21+1
* = $3b82
 sta c25+1
* = $3bcb
 sta c21+1
* = $3bd1
 sta c25+1
* = $3bfe
 sta m20+1
* = $3c04
 sta m21+1
* = $3c0a
 sta m22+1
* = $3c10
 sta m23+1
