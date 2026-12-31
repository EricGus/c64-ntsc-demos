; Edge of Disgrace, side 1a, part 03 (shrinking box, then the zoomer with the hand), NTSC version.
!cpu 6510
!to "p03.bin", plain
* = $0900
!bin "p03.org"
!ifndef CR { CR=32 }    ; picture lines given up, a multiple of 8. the centers below are for 32
!ifndef PA { PA=38 }    ; delays before the line syncs and before the first line
!ifndef KA { KA=8 }
!ifndef PB { PB=46 }
!ifndef KB { KB=41 }
!ifndef LL { LL=43 }
cnt=$9f3d
s20=$88
PAR=$5100               ; the parity table, moved from $5400
SB=$5200                ; second copy of the routine at $32F8, writes the other pattern row (made by init2)
s28=$90                 ; directly behind s20
h28=$84
busy=$92
ready=$93
slice=$95               ; > 0: the time left in this frame belongs to the loader
due=$94                 ; steps to be calculated
!macro op .a,.v { * = .a
 !byte .v }
; wait .n cycles (2 or more), X destroyed when longer than 11
!macro wait .n {
 !if .n>12 { ldx #(.n-3)/5
.l dex
 bne .l
 !if (.l>>8) != (*>>8) { !error "delay loop crosses a page ",.l }
 +w (.n-1)-5*((.n-3)/5) } else { +w .n } }
!macro w .n { !if .n=0 { } else { !if .n&1 { bit $ea
 !fill (.n-3)/2,$ea } else { !fill .n/2,$ea } } }

* = $09b7
 jsr init
; ---------------------------------------------------------------- box
* = $0b81               ; line generator: two instructions get a zp,X address, 1 cycle more each
 jsr gen
 nop
+op $0b9b,$bd-CR
+op $0b4e,<GEN
+op $0b52,>GEN
+op $0bbe,$b5
+op $0bc2,$95
* = $0f34
 +wait 26
 lda #$f0
 sta $d015              ; early enough for the sprites that start on the next line
 +wait PA-26
 lda $d012
 cmp $d012
 beq +
+ +wait 30+KA
 lda #8
m1 stx $d016
 nop
 stx $d021
 sta $d016
 +wait 40
m2 stx $d016
 sta $d016,x
 jmp box2
!if * > $0fdc { !error "box ",* }
!fill $0fdc-*,0
* = $0fdc
irqe lda #0
 sta $fffe
 lda #$fa
 sta $d012
 inc $d019
 lda $dc0d
 cli
 jsr $0ffc
 lda $e3
 sta $01
 ldx $e2
 lda $e1
 ldy $e0
 rti
+op $0a5b,$38           ; first frame of the box, sprites 4-7: Y
+op $0a5d,$38
+op $0a5f,$38
+op $0a61,$38
+op $0a64,$37           ; and its first interrupt
+op $1011,$ff           ; negative X: no gap of 8 pixels between $1ff and 0
* = $1039
 sta m1+1
 sta m2+1
 sta m3+1
 sta m4+1
 sta m5+1
 sta m6+1
 sta m7+1
 sta m8+1
* = $1066
 jsr boxh
 nop
 nop
 nop
* = $1076
 lda #$80
 sta $d011
 lda #<$0f03
 sta $fffe
 lda #2                 ; was line 304
 sta $d012
; ---------------------------------------------------------------- zoomer
* = $112c
d18 lda #$43            ; $43 or $53: which of the two pattern rows is read on line 48
 sta $d018
 +wait PB-6
 lda $d012
 cmp $d012
 beq +
+ +wait KB-6
 lda #$43               ; sprite pointers for the frame are only in the first of the two screens
 sta $d018
 lda $29
 asl
 and #3
 ora #$a0
 clc
 adc $5700
 ldy #0
 sty $5700
 ldx $5600
 stx $d017
 ldx #$1b
 stx $d011
!macro ln .i {
 sta $d018
 adc $5700+.i
 sty $5700+.i
 sty $d017
 and #$b3
 +wait 16
 ldx $5600+.i
 stx $d017 }
 +ln 1
 ldx #$1c
 stx $d011
 +ln 2
 ldx #$1e
 stx $d011
 +ln 3
 ldx #0
 stx $d021
 +ln 4
 ldx #$1f
 stx $d011
 sta $d018
 adc $5705
 sty $5705
 sty $d017
 and #$b3
 tax
 nop
 lda $28
 adc+2 $20
 sta $28
bgc ldy #3
 lda $5605
 sta $d017
 lda #$18
 sta $d011
 stx $d018
 sty $d021
 ldy #0
 nop
 nop
 nop
 sty $d017
 lda $d018
 adc $5706
 sty $5706
 and #$b3
GEN=*                   ; the generated lines start here (was $1219)
* = GEN+34*($bd-CR)
tl=$c3-CR
!macro tn .i,.n {
 sta $d018
 !fill .n,$ea
 sty $d017
 adc $5700+.i
 sty $5700+.i
 and #$b3
 ora #7 }
 ldx $5600+tl
 stx $d017
 ldx #$1e
 stx $d011
 +tn tl+1,7
 ldx $5601+tl
 stx $d017
 ldx #$1f
 stx $d011
 sta $d018
 sty $d021
 !fill 5,$ea
 sty $d017
 adc $5702+tl
 sty $5702+tl
 and #$b3
 ora #7
 ldx $5602+tl
 stx $d017
 ldx #$18
 stx $d011
 +tn tl+3,7
 ldx $5603+tl
 stx $d017
 ldx #6
 stx $d021
 sta $d018
 !fill 7,$ea
 sty $d017
 nop
 nop
 sty $5700+tl+4
 nop
 nop
 sty $d015
 lda #$43
 sta $d018
 lda #$10
 sta $d011
 lda #0
 sta $fffe
 lda #10                ; was line 308
 sta $d012
 inc $d019
 lda $dc0d
frame lda $e1
 pha
 lda $e0
 pha
 lda $e2
 pha
 cli
 jsr $9000
 lda cnt
 cmp #5
 beq still
 jsr $2be2              ; the hand, and the script
 inc due
back lda busy
 bne hold
 lda ready
 beq hold
 jsr present
hold lda h28
 sta $28
 lda h28+1
 sta $29
again lda busy
 bne out
 lda slice
 bne outs
 lda due
 beq out
 jsr late
 bcc out
 inc busy
 jsr calc
 dec busy
 jsr late
 bcc out
 jsr present
 jmp hold
outs dec slice
out pla
 tax
 pla
 tay
 pla
 rti
; no music call this time: same picture again, but the line steps are used up and must be set anew
still jsr $387d
tk lda #1               ; once in six frames, until part 6 is loaded and the star is ready
 sta slice
 lda $2be7              ; $34 or $37: which of the two routines is in use
 lsr
 bcs +
 lda $34e7
 jsr $34ee
 beq back              ; (both routines end with A=0)
+ ldx $3740
 jsr $3747
 beq back
late lda $d012          ; C=0: too close to the picture
 sec                    ; (from 47 on the interrupt has the CPU until the picture ends)
 sbc #LL
 cmp #4
 rts
; the calculation takes its own steps: one per music call, and it may be one step ahead
calc dec due
 jsr $2c17
 jsr reqx
 jsr reqy
 lda due
 cmp #3                 ; too far behind: leave a picture out
 bcs calc
 jsr $2c65
 jsr $2d38
 jsr $2d81
 jsr stage
 inc ready
 rts
reqx clc
 lda $2d80
stx1 adc #1
 cmp #$e0
 bcc +
 sbc #$e0
+ sta $2d80
 rts
reqy inc $2d37
 rts
loaded ldx #2            ; a double share for preparing the star, then nothing
 stx tk+1
 jsr $0d47
 lda #0
 sta tk+1
 rts
init lda #6             ; text rows below the picture: blue on blue
 ldx #0
- sta $d828,x
 sta $d900,x
 sta $da00,x
 dex
 bne -
 stx busy
 stx ready
 stx slice
 inx
 stx due
 jsr $0c65
 jsr init2
 lda #5                 ; fixed cells at both ends of the second row
 sta $5400
 lda #$0a
 sta $5427
 rts
gen ldy #7
 sta ($04),y
 eor #$ff
 sec
 adc #$28
 ldy #$0f
 sta ($04),y
 ldy #$13
 sta ($04),y
 rts
boxh lda $8f40,x
 sec
 sbc #CR
 sta boxn+1
 rts
box2 +wait 40
 ldy #3
m3 stx $d016
 nop
 sty $d021
 sta $d016
 ldy #$0e
bs +wait 38
m4 stx $d016
 sta $d016,x
 nop
 dey
 bne bs
!if (bs>>8) != (*>>8) { !error "box loop crosses a page: one cycle more per line" }
 +wait 10
boxn ldy #$b8-CR            ; first frame: same place as the checkerboard, see build.py
bl +wait 19
 nop
 dec $d017
m5 stx $d016
 sta $d016
 nop
 nop
 nop
 nop
 inc $d017
 dey
 bne bl
!if (bl>>8) != (*>>8) { !error "box loop crosses a page: one cycle more per line" }
 +wait 26
 nop
m6 stx $d016
 nop
 stx $d021
 sta $d016
 +wait 40
m7 stx $d016
 sta $d016
 +wait 38
 stx $d015
 ldy $1098
m8 stx $d016
 nop
 sty $d021
 sty $d020
 sta $d016
 jmp irqe
!if * > $2bd9 { !error "code ",* }
z=*
!fill $2bd9-z,0        ; old code no longer used: cleared so that the part packs smaller
* = $2c3a
!fill $2c65-*,0
* = $2bd9
!fill 9,0
* = $0a3c               ; called when part 6 is loaded and the hand is gone
 jsr loaded
* = $3db5               ; end of the scene: all the time left goes to the main program (A=$AD)
 sta+2 slice
* = $2bee
 rts
+op $2c37,$60
+op $2d6a,$2c
* = $2d3b               ; 80 lines from the top edge to the center, not 96: 5*16 instead of 3*32
 asl
 sta s20+8
 lda #0
 rol
 asl s20+8
 rol
 sta s20+9
 lda $2c13
 adc s20+8
 sta s20+8
 lda #0
 adc s20+9
 asl s20+8
 rol
 asl s20+8
 rol
 asl s20+8
 rol
 asl s20+8
 rol
!if * != $2d5d { !error "center ",* }
+op $352e,$5f-CR/2      ; the same for the hand
+op $3786,$60-CR/2
* = $2dc3
 ldx $2d80
 jmp $2dd3
!fill $2dd3-*,0
+op $32f5,$60
* = $3c52
 sta bgc+1
* = $3dab
 sta bgc+1
* = $3c67
 sta stx1+1
* = $3cb6
 sta stx1+1
* = $3c8a
 sta reqy
* = $3cbb
 sta reqy

* = $4000               ; not part of part 3: build.py puts these 128 bytes behind part 4
!pseudopc $8f80 {
stage lda $19           ; work out the row that isn't on screen
 lsr
 lda d18+1
 and #$10
 bne +
 jmp SB
+ jmp $32f8
present ldx #9
- lda s20,x
 sta $20,x              ; $20-$29
 dex
 bpl -
 lda $28
 sta h28
 lda $29
 sta h28+1
 lda d18+1
 eor #$10
 sta d18+1
 inx
 stx ready
 rts
init2 ldx #0
- lda $5400,x           ; parity table: makes room for the second screen row
 sta PAR,x
 lda $32f8,x
 sta SB,x
 lda $33f8,x
 sta SB+$100,x
 inx
 bne -
 stx 4                  ; $3300 = $32F8+8: high byte of the table address
 lda #>$3300
 sta 5
 lda #<(SB+8)
 sta 6
 lda #>(SB+8)
 sta 7
 lda #38
 sta 8
-- lda #>PAR
 ldy #0
 sta (4),y
 sta (6),y
 lda #$54
 ldy #3
 sta (6),y
 ldx #2
- lda 4,x
 clc
 adc #13
 sta 4,x
 bcc +
 inc 5,x
+ dex
 dex
 bpl -
 dec 8
 bne --
 rts
!if * > $9000 { !error "part 4 ",*-$9000 }
!fill $9000-*,0
}
