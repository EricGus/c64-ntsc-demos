; Edge of Disgrace, part 11 ($0A00-$3FFF): the tube with the plasma on it. NTSC, 65 cycles.
; Like the cloth (scene5b.asm): two display buffers of 128 lines, two sets of drawing code, drawing behind the interrupts.
; The first passes of both sets lie at $E800, which is free while the tube is on screen.
!cpu 6510
!to "p11.bin",plain
!src "scene4w.inc"
* = $0a00
!binary "p11.org"
 !fill $4000-*,0
!ifndef H1 { H1=41 }
!ifndef H2 { H2=29 }
!ifndef T1 { T1=37 }
L=17                    ; bytes of code per line
D0=$0fa0                ; display buffer 0, then its clearing code
DL=128*L+21
C0=D0+DL
AL=144*12+1             ; size of a first drawing pass
BL=144*15+1             ; second
A0=$e800
W0=$1f9c
TUNE=$2000
TUNE2=$2810
W1=W0+BL
A1=A0+AL
D1=W1+BL
C1=D1+DL
NEW=C1+385
PL=$4000-($3d86-$3a74)  ; plasma rows
!macro draw .ta,.tb {
 lda $24
 sbc $25
 bcs .p
 eor #$ff
 adc #1
 sta $21
 lda $24
 jmp .q
.p sta $21
 lda $24
 eor #$ff
.q sta $13
 ldx $22
 lda .ta,x
 sta .j1+1
 lda .ta+$100,x
 sta .j1+2
 lda .tb,x
 sta .j2+1
 lda .tb+$100,x
 sta .j2+2
 ldx $23
 lda .ta,x
 sta $04
 lda .ta+$100,x
 sta $05
 lda .tb,x
 sta $06
 lda .tb+$100,x
 sta $07
 ldy #0
 lda #$60
 sta ($04),y
 sta ($06),y
 lda $20
 sta $15
 eor #$ff
 ldx #$40
 clc
.j1 jsr $ffff
 lda $21
 sta $16
 lda $20
 sta $17
 lsr
 eor #$ff
 ldx $13
 clc
.j2 jsr $ffff
 ldy #0
 lda #$8e
 sta ($04),y
 lda #$bc
 sta ($06),y
 rts
}
!macro first .d {
 lda .d+1
 sta $d021
 lda .d+L+1
 sta $d022
 lda .d+2*L+1
 sta $d023
 jmp .d
}
* = $0a06
 sta $9f33              ; which tune: the high byte in the wrapper that leaves out one call in six
 rts
!if * > $0a0a { !error "tune ",* }
; --- generator
* = $0a00
 jmp start
* = $0a85
gen lda #<A0
 ldx #>A0
 jsr setp
 lda #<(D0+10)
 ldx #>(D0+10)
 ldy #$a6
 jsr passa
 lda #<W0
 ldx #>W0
 jsr setp
 lda #<(D0+1)
 ldx #>(D0+1)
 ldy #$aa
 jsr passb
 lda #<D0
 ldx #>D0
 jsr buf
 lda #<(PL+17)
 ldx #>(PL+17)
 jsr setp
 ldx #0                 ; plasma: 64 sums, each used for two rows of the texture
- ldy #11
-- lda tp,y
 sta ($04),y
 dey
 bpl --
 txa
 clc
 adc #$40
 ldy #9
 sta ($04),y
 eor #$ff
 ldy #11
 sta ($04),y
 lda #12
 jsr adda
 inx
 cpx #$40
 bcc -
 ldy #0
 lda #$60
 sta ($04),y
 rts
gen1 lda #<A1
 ldx #>A1
 jsr setp
 lda #<(D1+10)
 ldx #>(D1+10)
 ldy #$a8
 jsr passa
 lda #<W1
 ldx #>W1
 jsr setp
 lda #<(D1+1)
 ldx #>(D1+1)
 ldy #$ac
 jsr passb
 lda #<D1
 ldx #>D1
 jmp buf
adda clc
 adc $04
 sta $04
 bcc +
 inc $05
+ rts
setp sta $04
 stx $05
 rts
passa sta $06
 stx $07
 sty pt+2
 iny
 sty pt2+2
 lda #12
 ldx #<ta
 jmp pass
passb sta $06
 stx $07
 sty pt+2
 iny
 sty pt2+2
 lda #15
 ldx #<tb
pass sta plen+1
 stx ptm+1
 cmp #12
 beq +
 lda #4                 ; place of the target address
 !byte $2c
+ lda #1
 sta pofs+1
 ldx #2                 ; line 0 of the window uses the first of the three shading tables
 stx $08
 ldx #0
pl lda $04
pt sta $a000,x
 lda $05
pt2 sta $a100,x
 cpx #$90
 bcs pe                 ; below the window: end of the code
plen ldy #12
 dey
ptm lda ta,y
 sta ($04),y
 dey
 bpl ptm
 lda plen+1
 cmp #12
 beq +
 ldy #2
 lda $08
 adc #$ad               ; carry is set
 sta ($04),y
+ inc $08
 lda $08
 cmp #3
 bcc +
 lda #0
 sta $08
+
pofs ldy #1
 cpx #$10
 bcs +
 lda #<dummy            ; above the window: write nowhere
 sta ($04),y
 iny
 lda #>dummy
 sta ($04),y
 bne pn
+ lda $06
 sta ($04),y
 iny
 clc
 adc #L
 sta $06
 lda $07
 sta ($04),y
 adc #0
 sta $07
pn lda plen+1
 jsr adda
 inx
 bne pl
pe inx
 bne pl
 ldy #0
 lda #$60
 sta ($04),y
 rts
ta !byte $8e,0,0,$65,$14,$90,5,$e5,$15,$e8,$b0,$fb
tb !byte $bc,0,$ae,$8c,0,0,$65,$16,$90,5,$e5,$17,$e8,$b0,$fb
!if (ta>>8) != ((tb+14)>>8) { !error "templates" }
tp !byte $bd,0,$a0,$79,0,$a0,$29,$0e,$85,0,$85,0
; Two tunes travel unpacked in this part (they were parts 13 and 14), because the drawing leaves too little time
; for loading. $C000-$CFFF and $E000 are on screen until the tube takes over, and $9000 is free when the interim tune
; has started; so the second set of drawing code is made after the tunes have moved.
!macro pages .s,.d,.n {
 ldx #0
.l lda .s,x
.m sta .d,x
 inx
 bne .l
 inc .l+2
 inc .m+2
 lda .l+2
 cmp #>(.s+.n*$100)
 bne .l
}
start +pages TUNE,$b100,6
 jsr $0a0a
 +pages $b100,$c000,6
 +pages TUNE2,$c600,10
 +pages TUNE2+$a00,$e000,6
 jsr gen1
 lda #0
 sta due
 sta busy               ; from now on the drawing may start
 rts
tune2
- lda $9f33
 cmp #$c0
 bne -
 +pages $c600,$9000,10
 +pages $e000,$9a00,5
 ldx #$11
- lda $e500,x
 sta $9f00,x
 dex
 bpl -
 rts
sw ldx $ff               ; music time $15B0: interim tune, $18C8: next tune
 lda $fe
 cpx #$15
 bne +
 cmp #$b0
 bne ++
 lda #$c0
 sta $9f33
+ cpx #$18
 bne ++
 cmp #$c8
 bne ++
 lda #$90
 sta $9f33
++ jmp $9f20
!if * > $0d08 { !error "generator ",* }
* = $0e77
 !byte <(PL+17)
* = $0e7b
 !byte >(PL+17)
* = $0f00
irq pha                 ; line 55
 txa
 pha
 tya
 pha
 lda #<irq2
 sta $fffe
 inc $d012
 inc $d019
 tsx
 cli
 !fill 20,$ea
- jmp -
irq2 txs
 +waitx H1
 lda #$7b
 sta $d011
 ldx #0
 stx $d020
 lda $d828
 sta $d836
 sta $d839
 sta $d83f
 sta $d841
 sta $d845
 lda #$3d
 sta $dd02
 +waitx H2
 ldy #$3e
 lda cur                ; same time for both buffers; the first two lines show these colors, too
 bne +
 lda $00
 +first D0
+ nop
 +first D1
!if (irq>>8) != (irq2>>8) { !error "irq2 ",irq2 }
!if * > D0 { !error "head ",* }
* = C0+385
!if * > $19d2 { !error "clear ",* }
* = $19c6
dcal jsr $1be4          ; drawing: patched by the script at $1A02, $1A3F, $1AC1
 rts
mopc !byte $2c
!if * > $19d2 { !error "dcal ",* }
* = $1a08
 !word mopc
* = $1a18                ; each color set stays 18 steps shorter, to be back with the music at the end
 !byte 18
* = $1a48
 !word mopc
* = $1ac7
 !word mopc
* = $1aaf
 !word PL+4
* = $1ab5
 !word PL+12
* = $1ab7
 inc gn                 ; the long preparation runs behind the interrupts
 jmp $1ac0
* = $1ea5
 sec
dj jmp draw0
draw0 +draw $a600,$aa00
draw1 +draw $a800,$ac00
dummy !byte 0
!if * > W0 { !error "draw ",* }
* = TUNE
!binary "p13.bin"
!if * > TUNE2 { !error "tune" }
* = TUNE2
!binary "p14.bin"
!if NEW > $3b00 { !error "new ",NEW }
* = NEW
tail lda #$07
 sta $d836
 lda #$0f
 sta $d839
 sta $d83f
 lda #1
 sta $d841
 lda #8
 sta $d845
 +waitx T1
 lda #$3b
 sta $d011
 lda #$0b
 sta $d021
 sta $d020
 lda #$3d
 sta $d011
 lda #$3b
 sta $d011
 lda #<irq
 sta $fffe
 lda $0a68
 sta $d012
 inc $d019
 lda $dc0d
 jsr sw
 lda $9f3d              ; music call skipped: no step in this frame
 cmp #5
 beq +
 jsr $19e2
 lda mopc
 cmp #$20
 bne ++
 jsr PL
++ inc due
+ lda busy
 bne out                ; the interrupted drawing goes on
 inc busy
 cli
work lda due
 beq wgen
 jsr update
 jmp work
wgen lda gn
 beq idle
 jsr $0d19
 lda #0
 sta gn
 sta due
 inc $19df
 inc $19e0
 bne work
idle sta busy
out pla
 tay
 pla
 tax
 pla
 rti
update ldx due
 lda #0
 sta due
catch dex                ; steps that got no picture of their own
 beq +
 inc $1e
 lda dcal+1
 cmp #$45
 bne catch
 dec $1f
 dec $1f
 jmp catch
+ lda $19de
 ora #$f0
 ldx cur
 bne +
 ldx #<draw1            ; draw into buffer 1
 ldy #>draw1
 stx dj+1
 sty dj+2
 jsr C1
 jsr dcal
 lda #1
 sta cur
 rts
+ ldx #<draw0
 ldy #>draw0
 stx dj+1
 sty dj+2
 jsr C0
 jsr dcal
 lda #0
 sta cur
 rts
tl lda #$f2             ; one line
 ldx #0
 !byte $99,$e3,$cf      ; STA $D021-$3E,Y ($D022, $D023)
 and #$f0
 ora $40
 stx $d011
 !byte $99,$da,$cf      ; STA $D018-$3E,Y
!if *-tl != L { !error "line ",*-tl }
te lda #$31
 sta $d018
 sty $dd02
 lda #0
 sta $d020
 ldx #$7b
 stx $d011
 jmp tail
!if *-te != 21 { !error "end ",*-te }
buf sta $04             ; one display buffer: 128 lines, end, clearing code
 stx $05
 sta $06
 stx $07
 lda #0
 sta $08
 tax
bl ldy #L-1
- lda tl,y
 sta ($04),y
 dey
 bpl -
 txa
 clc
 adc #3
 and #7
 ora #$18
 ldy #3
 sta ($04),y
 clc
 lda $08
 adc #$e3
 ldy #5
 sta ($04),y
 inc $08
 lda $08
 cmp #3
 bcc +
 lda #0
 sta $08
+ lda #L
 jsr adda
 inx
 bpl bl
 ldy #20
- lda te,y
 sta ($04),y
 dey
 bpl -
 ldy #11                ; first line: $19D2 sets the border color, too
 lda #$20
 sta ($06),y
 iny
 lda #$d2
 sta ($06),y
 iny
 lda #$19
 sta ($06),y
 lda #21
 jsr adda
 inc $06                ; the color of each line
 ldx #127
- ldy #0
 lda #$8d
 sta ($04),y
 iny
 lda $06
 sta ($04),y
 clc
 adc #L
 sta $06
 iny
 lda $07
 sta ($04),y
 adc #0
 sta $07
 lda #3
 jsr adda
 dex
 bpl -
 ldy #0
 lda #$60
 sta ($04),y
 rts
due !byte 0
busy !byte 1
cur !byte 0
gn !byte 0
!if * > PL { !error "end ",* }
* = PL
 clc
 lda $1c
 adc #2
 sta $1c
 tax
 clc
 lda $1d
 adc #$fd
 sta $1d
 tay
 clc
!if *-PL != 17 { !error "pl ",*-PL }
 !fill $4000-*,0
