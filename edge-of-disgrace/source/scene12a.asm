; Edge of Disgrace, part 2C ($B300-$BF7F): the lines that build and tear down the frame
!cpu 6510
!to "p2c.bin",plain
!source "sync65.asm"
!ifdef K1 { } else { K1 = $2a }
!ifdef K2 { } else { K2 = $28 }
!ifdef N1 { } else { N1 = $0c }
!ifdef N2 { } else { N2 = $06 }
* = $b300
!binary "p2c.org"
* = $b34b
 jsr start
* = $b36e
 jmp fin                        ; was LDA $DC0D / CLI / RTS
* = $b37b                       ; in place of the demo's own routine
mv1 lda $9f3d
 cmp #5
 beq out
 jmp $b773
out rts
; the right end grows by 8 pixels once nothing is left of the figures; the sprite that drew them fills the gap this leaves
wider lda #$58
 sta $b939
 sta $b95c
 lda #$20                       ; X=288, where the black background ends
 sta $d008
 lda #$f0
 sta $b5e3
 sta $b68d
 rts
fin lda $dc0d
 lda #>out                      ; the first line 0 is over: run its interrupt now
 pha
 lda #<out
 pha
 lda #$20
 pha
 jmp $b415
!if * > $b3b9 { !error "mv1" }
* = $b482
 jsr mv1                        ; movement waits when the player leaves out a call
* = $b5bc
 jsr mv2
* = $b5f7
 !byte K1
* = $b6b6
 !byte K2
* = $b60c
 !byte N1
* = $b6c9
 !byte N2
* = $b722
 jmp pad                        ; one cycle more in each line with an open border; all eight sprites swallow the other one
* = $b5e1                       ; sprites left of 0: 512 positions here, 504 on PAL
 !byte $00
* = $b678
 !byte $00
* = $b92c                       ; the lines run on for 8 pixels at either end: NTSC shows more there
 !byte $10
* = $b94f
 !byte $10
GLIDE = 82
* = $b970                       ; free
; The scene has to take over right after the last interrupt of the previous part (line $FA, keeps the lower border open)
; and draw this very frame. PAL does it below the picture; here the lines above the picture must do.
start jsr sync
- lda $d012
 cmp #$f0
 bcc -
- lda $d012
 cmp #$f0
 bcs -
 rts
pad nop
 nop
 nop
 rts
sync +sync65 $20
mv2 lda $9f3d
 cmp #5
 beq out2
; the band of the scroller starts 18 lines lower and ends 18 lines higher than on PAL: when the lines are complete they move there
 inc .cnt
 lda .cnt
 cmp #62
 bne +
 jsr wider
 lda .cnt
+
 cmp #GLIDE
 bcc +
 cmp #GLIDE+18
 bcs +
 inc $b597                      ; sprites and interrupt of the upper line
 inc $b5ab
 inc $b5b3
 inc $b618                      ; interrupt between them, it changes the sprites
 dec $b651                      ; of the lower line
 dec $b692
+
 jmp $b928
out2 rts
.cnt !byte 0
!if * > $ba00 { !error "2C" }
