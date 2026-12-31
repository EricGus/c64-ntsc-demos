; Edge of Disgrace, part 19 ($1400-$79FF): plasma in the "Booze" picture. NTSC:
; 65-cycle lines for the 12 color rows; in every frame two other rows pause, so a step fits into the shorter frame
!cpu 6510
!to "p19.bin",plain
still=$9f3d
state=$208f
CUT=8
* = $1400
!binary "p19.org"
* = $143b                  ; line timer
 !byte $40
* = $144e
 ldy #5
- lda $d012                ; 65 cycles
 ldx #8
-- dex
 bne --
 nop
 nop
 nop
 nop
 cmp $d012
 beq +
+ dey
 bpl -
!if * != $1464 { !error "sync" }
* = $1894                  ; new row counter
 lda #0
 sta row+1
* = $1835
 jmp rows
* = $1905                  ; first row: two cycles more
 jsr $17ba
 lda ($00,x)
* = $17bb                  ; row interrupt, seven cycles more
rows sta $e5
 stx $e6
 sec
 lda #$36
 sbc $dc04
 and #7
 sta sl+1
sl bpl sl+2
 !byte $a9,$a9,$a9,$a9,$a9,$a9,$a5,$ea
 nop
 nop
 lda $ea
row ldx #0
 lda $18c5,x
 sta fn+1
 inx
 stx row+1
 lda $18b8,x
 sta $d012
fn jsr $18d1
 cpx #12
 bne +
 lda #0
 sta $fffe
+ inc $d019
 lda $e5
 ldx $e6
 rti
!if * > $1800 { !error "rows" }
* = $1815                  ; frame interrupt after the last row
 jsr $17ba                 ; keeps the change to the bitmap in the border
 lda #$30
 sta $d018
 lda #$3b
 sta $d011
 cli
 jsr $9000
 jsr update
 jmp $182f
* = $1517                  ; code maker: a NOP in front of every half row, where an RTS can stop it
 lda #$24
* = $152b
 ldy #3
 lda half,y
* = $153a
 ldy #3
* = $153f
 lda #4
* = $16e4                  ; same for the code that sets a new plasma
 lda #$24
* = $16fb
 lda #4
* = $1727                  ; column offset minus shift
 jsr column
 nop
 nop
 nop
 nop
 nop
* = $177e                  ; row index plus shift
 jmp index
* = $20c4
 jmp begin
* = $20cd
 jsr sweep
* = $2121
 jmp sweep
* = $5600                  ; free up to $567f
half !byte $ea,$bc,0,$4a
update lda state
 beq new
 cmp #1
 beq done                  ; new plasma being worked out
 jsr rest
 lda still
 cmp #5
 beq +
 jmp $2092
new dec last               ; before a new plasma: one more frame, so that all rows are empty
 bpl ++
 lda #1
 sta last
 jmp $2092
++ jsr rest
+ jmp sweep                 ; also when the clock of the scene stands still, like the music
done rts
last !byte 0
index jsr number
 lda shifts,y
 sta i1+1
 lda $24
 sta i2+1
 lda $25
 sta i3+1
 lda $05
 sta i4+2
 lda #0
 sta i4+1
 ldx $06
 ldy $08
- clc
 lda $4a00,x
 adc $4a00,y
 clc
i1 adc #0
i4 sta $5200
 txa
 clc
i2 adc #0
 tax
 tya
 clc
i3 adc #0
 tay
 inc i4+1
 bne -
 jmp $179e
!if * > $5680 { !error "update" }
; In every frame one of the rows 0-5 and one of the rows 6-11 pause. A pausing row only gets back the
; colors of its upper half, which the lower half has overwritten on the screen. Rows up to the pausing one are at
; `step`, the rows behind it at step+1. The code of all rows runs through until an RTS stops it.
* = $66d0                  ; screen rows that are never shown, free up to $67f7
rest ldy pause              ; choose the pausing rows and give them their colors
 lda #$ea                  ; rows of the last frame: complete again
 jsr mark
 iny
 cpy #6
 bcc +
 ldy #0                    ; all rows are at the same step now
 beq ++
+ inc step
++ sty pause
 lda #$60
 sta $3354                 ; always stop between rows 5 and 6
 jsr mark
 lda c0lo,y
 sta r1+1
 lda c0hi,y
 sta r1+2
 lda c6lo,y
 sta r2+1
 lda c6hi,y
 sta r2+2
 lda a0lo,y
 sta s1+1
 lda a0hi,y
 sta s1+2
 lda a6lo,y
 sta s2+1
 lda a6hi,y
 sta s2+2
 ldx step
r1 jsr $f400
r2 jmp $f400
sweep ldx step              ; all other rows
 lda pause
 beq +
 jsr $2125                 ; rows 0 to pause-1
+ inx
 lda pause
 cmp #5
 beq +
s1 jsr $2125               ; up to row 5
+ dex
 lda pause
 beq +
 jsr $3355                 ; rows 6 to 5+pause
+ inx
 lda pause
 cmp #5
 beq +
s2 jsr $2125               ; up to row 11
+ rts
mark pha
 lda b0lo,y
 sta m1+1
 lda b0hi,y
 sta m1+2
 lda b6lo,y
 sta m2+1
 lda b6hi,y
 sta m2+2
 pla
m1 sta $2125
m2 sta $2125
 rts
pause !byte 0
step !byte 0
!if * > $67f8 { !error "rest" }
* = $6ed0                  ; the same in the other screen, up to $6ff7
colors jsr $16d6           ; new plasma; then collect the code for the colors of the upper halves
 lda #<$2125
 sta $04
 lda #>$2125
 sta $05
 lda #<$f400
 sta $06
 lda #>$f400
 sta $07
 ldx #0
-- lda wide,x
 sta $08
 ldy #2                    ; ldy table,x
- lda ($04),y
 sta ($06),y
 dey
 bpl -
 lda #3
 jsr both
- clc                       ; second half of each cell: lda color / sta color ram
 lda $04
 adc #6
 sta $04
 bcc +
 inc $05
+ ldy #5
--- lda ($04),y
 sta ($06),y
 dey
 bpl ---
 lda #6
 jsr both
 dec $08
 bne -
 lda #$60
 ldy #0
 sta ($06),y
 inc $06
 bne +
 inc $07
+ inx
 cpx #12
 bcs +
 lda rowlo,x
 sta $04
 lda rowhi,x
 sta $05
 bne --
+ rts
both pha
 clc
 adc $04
 sta $04
 bcc +
 inc $05
+ pla
 clc
 adc $06
 sta $06
 bcc +
 inc $07
+ rts
wide !byte 32,32,32,32,32,32,22,24,24,24,16,16
rowlo !byte $25,$2d,$35,$3d,$45,$4d,$55,$6d,$b5,$fd,$45,$cd
rowhi !byte $21,$24,$27,$2a,$2d,$30,$33,$35,$37,$39,$3c,$3d
a0lo !byte $2d,$35,$3d,$45,$4d,$55
a0hi !byte $24,$27,$2a,$2d,$30,$33
a6lo !byte $6d,$b5,$fd,$45,$cd,$55
a6hi !byte $35,$37,$39,$3c,$3d,$3f
b0lo !byte $24,$2c,$34,$3c,$44,$4c
b0hi !byte $21,$24,$27,$2a,$2d,$30
b6lo !byte $54,$6c,$b4,$fc,$44,$cc
b6hi !byte $33,$35,$37,$39,$3c,$3d
c0lo !byte $00,$c4,$88,$4c,$10,$d4
c0hi !byte $f4,$f4,$f5,$f6,$f7,$f7
c6lo !byte $98,$20,$b4,$48,$dc,$40
c6hi !byte $f8,$f9,$f9,$fa,$fa,$fb
!if * > $6ff8 { !error "colors" }
* = $20b2
 jsr colors
* = $3f58                  ; free up to $3fff
shifts                     ; by gen8.py: added to the row index, taken off the column offsets. The picture stays
                           ; the same, but far fewer reads cross a page, which costs a cycle each
!src "scene8s.inc"
begin lda #3                ; the new plasma starts; CUT steps less, because working it out takes longer
 sta state
 lda #CUT
 sta $2090
 lda $2091                 ; 8, 16, 24, 32
 lsr
 lsr
 lsr
 tax
 lda first-1,x
 sta step
 rts
first !byte $1d,$7d,$dd,$3d  ; as on PAL, where the counter also runs while a plasma is worked out
column pha
 jsr number
 pla
 sec
 sbc shifts,y
 ldy #1
 sta ($04),y
 ldy #7
 sta ($04),y
 rts
number lda $2091             ; number of the half row in the table: 0, 8, 16, 24 stand for plasma 0-3
 asl
 adc $2091
 adc $0c
 tay
 rts
!if * > $4000 { !error "shifts" }
