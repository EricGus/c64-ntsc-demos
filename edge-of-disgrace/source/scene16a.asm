; Edge of Disgrace, part 38 ($0A00-$61FF): the face, rotating and zooming over the whole screen
; PAL shows 33 rows of 8 lines (lines 20-283). An NTSC frame has room for 27 (lines 36-251): 13 passes of 16 lines instead of 16.
!cpu 6510
!to "p38.bin",plain
CNT=$8c29
!ifdef TC { } else { TC=$b3 }
!ifdef T0 { } else { T0=2736 }
* = $0a00
!binary "p38.gen"
* = $0a51                       ; synchronization at line 252, so that all is set before the first sprite's line (28); no wait for bit 8 of the line
 !fill 7,$ea
 lda #<T0
 sta $dc04
 lda #>T0
 sta $dc05
* = $0a78
 !byte $c6                      ; 17095 cycles per frame
* = $0a7d
 !byte $42
* = $0ab9
 !byte 252
* = $0adb
 jsr w22                        ; 65 cycles per line
 nop
 nop
!macro y .a,.v { * = .a
 !byte .v }
 +y $0ae7,$f8                   ; left border sprite 8 pixels to the right (512 positions, not 504)
 +y $0ae8,$23                   ; sprites 16 lines lower
 +y $0aea,$22
 +y $0aec,$21
 +y $0aee,$20
 +y $0af0,$1f
 +y $0af2,$1e
 +y $0af4,$1d
 +y $0af6,$1c
* = $0c94                       ; free
w22 ldx #3
- dex
 bne -
 nop
 nop
 nop
 rts
; start row: PAL starts 16 rows above the center, here 13: add three times the row step
adj ldx #3
- clc
 lda $18
 adc $1a
 sta $18
 bcc +
 inc $19
+ dex
 bne -
 lda $19
 and #$3f
 sta $19
 lda CNT                        ; no movement when the music call was left out
 cmp #5
 rts
hka jsr adj
 beq +
 jmp $103a
hkb jsr adj
 beq +
 jmp $10bc
+ jmp $1580                     ; only the first row again
hkm dec CNT                     ; the recorded music: one frame in six is left out
 bpl +
 lda #5
 sta CNT
 rts
+ jmp $2503
down sty $e5                    ; Y = 0
 sty $e6
 sty $e7
 lda CNT
 cmp #5
 beq +
 lda $1c
 bne ++
 dec $1d
++ dec $1c
+ rts
!if * > $0d00 { !error "38a" }
* = $0d03
 !byte TC
* = $0d1a
 !byte 12                       ; 13 passes
* = $0f15                       ; the nine lines after the loop, for 65 cycles; X = $FF
!macro d { stx $d017
 inc $d016
 stx $d016
 inc $d017 }
!macro sx .a { !byte $95,.a+1 }
 +d
 ldy $10bb
 lda $2000,y
 sta $1a
 sta $0dfd
 sta $0ef2
 lsr
 +sx $12
 asl
 +d
 +sx $10
 lda #0
 rol
 +sx $11
 !byte $b5,$11                  ; lda $10
 adc $12
 sta $10
 lda $11
 adc #0
 +d
 asl $10
 rol
 asl $10
 rol
 asl $10
 rol
 nop
 nop
 nop
 +d
 asl $10
 rol
 sta $11
 lda $1a
 sta $18
 lda #0
 asl $18
 rol
 nop
 +d
 asl $18
 rol
 asl $18
 rol
 asl $18
 rol
 sta $19
 bit $00
 +d
 ldy $10b9
 sec
 lda $1e00,y
 sbc $10
 sta $10
 lda $1f00,y
 sbc $11
 +sx $11
 +d
 ldy #3                         ; line 250: opens the lower border (on PAL a pass of the loop does it)
 sty $d011
 ldy $10ba
 sec
 lda $1ea0,y
 sbc $18
 +sx $18
 lda $1fa0,y
 +d
 sbc $19
 and #$3f
 sta $19
 ldy #0
 sty $e0
 sty $e1
 sty $e2
 sty $e3
 sty $e4
 lda #$80
 sta $d018
 inc $d016
 stx $d016
 sty $e8
 sty $e9
 sty $ea
 sty $eb
tend
!if * > $100a { !error "38b" }
!fill $100a-*,$ea
* = $1026
 jsr down
 nop
 nop
 nop
 nop
 nop
* = $1032
 !word hka
* = $1081
 !byte <hkb
* = $1086
 !byte >hkb
* = $108b
 !byte <hkm
* = $1090
 !byte >hkm
* = $1700                       ; $D011 for every pass
 !fill 16,$0b
