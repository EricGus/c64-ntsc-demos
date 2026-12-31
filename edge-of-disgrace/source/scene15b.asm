; Edge of Disgrace, part 37 ($6200-$6DBF): face in three sizes
; The largest one is 64 rows of 4 lines on PAL. Here: rows 3 to 60, lines 32 to 262 and 0
!cpu 6510
!to "p37.bin",plain
CNT=$8c29
ROWS=58
SKIP=3
!ifdef G0 { } else { G0=0 }
* = $6200
!binary "p37.org"
* = $6690                       ; free
fade lda CNT                    ; no color step when the player leaves out a call
 cmp #5
 beq +
 jmp $6aa5
+ rts
state lda $668e
 cmp #3
 bne +
 ldx #$53                       ; the medium face's black end is 5 frames shorter: that time is needed below
 stx $6ac2
+ cmp #6
 beq +
 jmp $6a5e
+ lda #4                        ; idle, while the sprites are made again without the first rows
 sta $668e
 lda #SKIP*16
 sta $6d2c
 lda #ROWS
 sta $6da5
 jsr $6d10
 ldx #14                        ; rows 58-62 are not shown: a sprite that has begun runs to its end
 lda #0
- sta $7430,x
 sta $7470,x
 sta $74b0,x
 sta $74f0,x
 sta $7530,x
 sta $7570,x
 dex
 bpl -
 lda #$58
 sta $6ac2
 lda #6
 sta $668e
 jmp $6a9b
!if * > $6700 { !error "37a" }
* = $6732
 jsr fade
* = $6738
 jsr state
* = $69f6
 !byte $1f                      ; 8 lines lower
* = $6a09
 !byte $1f
* = $68f5
 !byte $1f,$73,$c7,$1b
* = $6831
row cpx #$14
 bne +
+ bne +
 iny
+ cpx #$29
 bne +
+ bne +
 iny
+ cpx #$3e
 bne +
+ bne +
 iny
+ inc $d017
 dec $d017
 lda $d011
 eor #4
 sta $d011
 lda $d012
 cmp #$f8
 lda #0
 rol
 asl
 asl
 asl
 eor $d011
 sta $d011
 nop
 nop                            ; +2
 inc $d017
 dec $d017
 lda $68f5,y
 sta $d001
 sta $d003
 sta $d005
 sta $d007
 sta $d009
 sta $d00b
 jsr $665e                      ; 12 cycles
 pha
 pla
 bit $00
 nop                            ; 24 instead of 20
 clc
 lda $68f9,y
 sta $7ff8
 adc #1
 sta $7ff9
 adc #1
 sta $7ffa
 adc #1
 sta $7ffb
 adc #1
 sta $7ffc
 adc #1
 sta $7ffd
 inc $d017
 dec $d017
 inx
 cpx #ROWS
 bcs +
 nop                            ; +2
 jmp row
+
!if * > $68b9 { !error "37b" }
!fill $68b9-*,$ea
* = $68b9                       ; the end is at line 1: sprites off, next interrupt at line 4
 lda #0
 sta $fffe
 sta $d015
 sta $d017
 lda #4
 sta $d012
 lda #$18
 sta $d011
 inc $d019
!if * > $68d1 { !error "37c" }
