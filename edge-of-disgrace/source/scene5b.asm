; Edge of Disgrace, part 0E ($0A00-$3FFF): the cloth. NTSC, 65 cycles.
; The original draws the next picture between two windows. NTSC has too little time there, so there are two display
; buffers (128 lines of code each) and two sets of drawing code; drawing runs behind the interrupts, across frames.
; The drawing code goes 16 lines above the window, which replaces the original's second, downward version.
!cpu 6510
!to "p0e.bin",plain
!src "scene4w.inc"
* = $0a00
!binary "p0e.org"
!ifndef H1 { H1=37 }
!ifndef H2 { H2=43 }
!ifndef T1 { T1=32 }
D0=$0e5a                ; display buffer 0
W0=$1e9e                ; drawing code 0
AL=144*12+1             ; size of the first drawing pass
BL=144*15+4             ; second
D1=W0+AL+BL
DL=128*16+21
C0=D0+DL                ; clears buffer 0
C1=D1+DL
NEW=C1+385
W1=$a800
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
 ldy #3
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
 ldy #3
 lda #$8c
 sta ($06),y
 rts
}
* = $0a2b
 lda #<irq
* = $0a30
 lda #>irq
; --- generator
* = $0a92
gen lda #<W0
 ldx #>W0
 jsr setp
 lda #<(D0+1)
 ldx #>(D0+1)
 ldy #$a0
 jsr passa
 lda #<(D0+3)
 ldx #>(D0+3)
 ldy #$a4
 jsr passb
 lda #<W1
 ldx #>W1
 jsr setp
 lda #<(D1+1)
 ldx #>(D1+1)
 ldy #$a2
 jsr passa
 lda #<(D1+3)
 ldx #>(D1+3)
 ldy #$a6
 jsr passb
 lda #<D0
 ldx #>D0
 jsr buf
 lda #<D1
 ldx #>D1
 jsr buf
 ldx #$40               ; textures: lines 0-15, back, and again
- txa
 bpl +
 eor #$ff
+ and #$0f
 sta $02,x              ; two higher than in the original: read with ,X
 inx
 cpx #$c0
 bcc -
 ldx #0
- txa
 asl
 bcc +
 eor #$ff
+ cmp #$7f
 bcc +
 lda #$7f
+ asl
 and #$f0
 sta $3b00,x
 inx
 bne -
 rts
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
 adc #16
 sta $06
 lda $07
 sta ($04),y
 adc #0
 sta $07
pn lda plen+1
 clc
 adc $04
 sta $04
 bcc +
 inc $05
+ inx
 bne pl
pe inx
 bne pl
 ldy plen+1
 cpy #12
 beq +
 ldy #4
 !byte $2c
+ ldy #1
 tya
 pha
 lda #$60
- dey
 sta ($04),y
 bne -
 pla
 clc
 adc $04
 sta $04
 bcc +
 inc $05
+ rts
ta !byte $8e,0,0,$65,$14,$90,5,$e5,$15,$e8,$b0,$fb
tb !byte $bc,0,$3b,$8c,0,0,$65,$16,$90,8,$e5,$17,$e8,$b0,$fb
!if (ta>>8) != ((tb+14)>>8) { !error "templates" }
!if * > $0cbd { !error "generator ",* }
* = $0d9e
buf sta $04             ; one display buffer: 128 lines, end, clearing code
 stx $05
 sta $06
 stx $07
 ldx #0
bl ldy #15
- lda tl,y
 sta ($04),y
 dey
 bpl -
 txa                    ; $D018-Y, Y is still the $D011 value of the line before
 clc
 adc #2
 and #7
 ora #$18
 eor #$ff
 sec
 adc #$18
 ldy #5
 sta ($04),y
 iny
 lda #$cf
 adc #0
 sta ($04),y
 txa
 clc
 adc #3
 and #7
 ora #$18
 ldy #9
 sta ($04),y
 jsr add16
 inx
 bpl bl
 jmp buf2
add16 clc
 lda $04
 adc #16
 sta $04
 bcc +
 inc $05
+ rts
!if * > $0e00 { !error "buf ",* }
* = $0e00
dummy !byte 0
tl lda $c0,x
 ora #$ff
!byte $99,0,0
 asl
 ldy #0
 sty $d011
 sax $dd00
te lda #$31
 sta $d018
 sta $dd00
 lda #0
 sta $d020
 ldy #$7b
 sty $d011
 jmp tail
!if *-te != 21 { !error "end ",*-te }
!if * > D0 { !error "head ",* }
* = $182a
 nop
 nop
 nop
* = $1830
 rts
* = $1dd3
dj jmp draw0
draw0 +draw $a000,$a400
!if * > W0 { !error "draw0 ",* }
!if NEW > $3769 { !error "new ",NEW }
* = $3769
irq pha                 ; line 103
 txa
 pha
 tya
 pha
 lda #<irq2
 sta $fffe
 lda #>irq2
 sta $ffff
 inc $d012
 inc $d019
 tsx
 cli
 !fill 20,$ea
- jmp -
irq2 txs
 +waitx H1
 lda #$7b
 ldx #0
 nop
 sta $d011              ; right of the picture: earlier it would blank the end of the line above
 stx $d020
 lda $d918
 sta $d92a
 sta $d92b
 sta $d92c
 sta $d92d
 sta $d92e
 sta $d933
 sta $d934
 +waitx H2
 ldx #2
 ldy #$1a
 lda cur                ; same time for both buffers
 bne +
 lda $00
 jmp D0
+ nop
 jmp D1
tail lda #8
 sta $d92a
 lda #$0c
 sta $d92b
 sta $d92c
 sta $d92d
 lda #9
 sta $d92e
 sta $d933
 sta $d934
 +waitx T1
 lda #$3b
 sta $d011
 lda #2
 sta $d021
 sta $d020
 lda #$3d
 sta $d011
 lda #$3b
 sta $d011
 lda #<irq
 sta $fffe
 lda #>irq
 sta $ffff
 lda $0a75
 sta $d012
 inc $d019
 lda $dc0d
 jsr $9000
 lda $9f3d              ; music call skipped: no step in this frame
 cmp #5
 beq +
 jsr $1860
 inc due
+ lda busy
 bne out                ; the interrupted drawing goes on
 inc busy
 cli
work lda due
 beq idle
 jsr update
 jmp work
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
 lda $182e
 cmp #$56
 beq catch
 dec $1f
 cmp #$8c
 bne catch
 dec $1f
 jmp catch
+ lda cur
 bne +
 lda #<draw1            ; draw into buffer 1
 ldx #>draw1
 sta dj+1
 stx dj+2
 lda #$ff
 jsr C1
 jsr $182d
 lda #1
 sta cur
 rts
+ lda #<draw0
 ldx #>draw0
 sta dj+1
 stx dj+2
 lda #$ff
 jsr C0
 jsr $182d
 lda #0
 sta cur
 rts
draw1 +draw $a200,$a600
buf2 ldy #20
- lda te,y
 sta ($04),y
 dey
 bpl -
 clc
 lda $04
 adc #21
 sta $04
 bcc +
 inc $05
+ clc
 lda $06
 adc #3
 sta $06
 bcc +
 inc $07
+ ldx #127
- ldy #0
 lda #$8d
 sta ($04),y
 iny
 lda $06
 sta ($04),y
 clc
 adc #16
 sta $06
 iny
 lda $07
 sta ($04),y
 adc #0
 sta $07
 clc
 lda $04
 adc #3
 sta $04
 bcc +
 inc $05
+ dex
 bpl -
 ldy #0
 lda #$60
 sta ($04),y
 lda $06
 cmp #<(D1+2048+3)
 bne +
 lda $07
 cmp #>(D1+2048+3)
 bne +
 lda #$20               ; both buffers are there: first line of each calls $1848
 sta D0+10
 sta D1+10
 lda #$48
 sta D0+11
 sta D1+11
 lda #$18
 sta D0+12
 sta D1+12
+ rts
due !byte 0
busy !byte 0
cur !byte 0
!if * > $3b00 { !error "end ",* }
