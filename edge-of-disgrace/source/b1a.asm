; Edge of Disgrace, side 1b, scene 1: video streamed from disk, zoomed (part 02, $3800-$493F)
 !to "p02.bin", plain
 * = $3800
 !bin "p02.org"
cnt = $9f3d            ; the music's skip counter: 0 = the next call is left out
; frame handler: zoom step and music. In the frame without a music call the zoom stands still too
* = $380d
 jsr step
 jsr $9000
 bit $ea
 nop
; row interrupt (copied to $20-$76). Its second write to $D011 must come after the VIC has claimed the line, or the row is lost.
; NTSC lines are 2 cycles longer, so it came too early in a third of the cases: a NOP in front, the rest moves up by one (a spare byte follows)
* = $38cd
 sta $72
 stx $74
* = $38f5
 nop
 !byte $e9,$07,$90,$06,$6d,$11,$d0,$8d,$11,$d0,$8a,$65,$28,$85,$28,$c9,$d5,$90,$0a,$a2,$9f,$8e,$fe,$ff,$a2,$38,$8e,$ff,$ff,$8d,$12,$d0,$ee,$19,$d0,$ad,$0d,$dc,$c6,$01,$a9,$00,$a2,$00,$40 ; $38f5-$3921 as it was
; first interrupt: line 272 doesn't exist. Line 5 of the next frame, still before the first row of the picture
* = $39b6
 !byte $1b,$05
; the stream has its own copy of the loader's byte transfer: same change as in the loader (see mkboot.py)
* = $4156               ; runs before every picture, also before the one entrance that doesn't pass $4193: X = 8 here too
 lda #0
 sta $41d0
 sta $41f0
 sta $41f1
 lda #7
 sta $41d1
 lda #$f0
 sta $41ee
 lda #$18
 sta $41ef
 ldx #8
 rts
!if * != $4173 { !error "init" }
* = $4193               ; X must be 8 on entry now (it was loaded in the loop)
 ldy #0
 sty $dd00
 sty $41c1
 ldx #8
* = $419e
 !byte $24,$00
* = $41a9
 !byte $08
* = $41b4
 !byte $28
* = $41c2
 !byte $9d,$c6,$41
* = $41d2
 !byte $90,$ca
* = $4400               ; 128 unused bytes
; The disk is slower here (more interrupts per second, so the drive misses more turns) and the zoom would stop dead at the end of a
; picture. So when the steps left don't cover the blocks left ($41ef), every other step is left out: it slows down a little instead
step lda cnt
 beq still
 lda $41ef
 beq go
 asl
 adc #32
 cmp $3d80
 bcc go
 dec slow
 bne go
 lda #2
 sta slow
 bne still
go lda $3d80
 sta last
 jsr $3d81
 jmp $3df1
still ldx last          ; the row values are used up in every frame and must be set again, with the step on screen
 jmp $3d84
last !byte $7f
slow !byte 2
!if * > $4480 { !error "step" }
