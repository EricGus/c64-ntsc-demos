; Edge of Disgrace, side 1b, scene 4, part 09 ($F000): the box before and after the picture, and shared new code at $F742
 !to "p09.bin", plain
 * = $f000
 !bin "p09.org"
cnt = $9f3d                    ; the music's skip counter: 0 = this frame has no music call; nothing moves then
* = $f27b                      ; start: was: wait for line 256, then write the VIC registers before line 0. On NTSC that ends behind line 0; the
 jsr wait                      ; border, left open by the scene before, then closed at line 251 and the box never showed
 lda #$a0
 sta $fffe
 lda #0
 sta $ffff
 sta $f734                     ; no interrupt list yet: don't leave out the first frame
 ldx #$2e
- lda $f2aa,x
 sta $d000,x
 dex
 bpl -
 lda #$7f
 sta $dc0d
 lda $dc0d
 lda #$3f
 sta $dd02
 jmp go
!if * > $f2aa { !error "f2aa" }
* = $f3b0                      ; black edge lines: delays for lines of 65 cycles
 !byte $0f
* = $f3f1
 !byte $0c
* = $f40a
 !byte $0b
* = $f428
 !byte $10
* = $f492
 jmp fz
* = $f742
wait lda cnt                   ; until behind the next music call
- cmp cnt
 beq -
 sei
 rts
go lda $d012                   ; let the first interrupt come at once instead of a frame later
 clc
 adc #2
 sta $d012
 cli
 rts
fz lda #0                      ; the box: in frames without music only repeat the last interrupt list
 sta $bf
 lda cnt
 beq +
- jmp $f496
+ lda $f734
 beq -
 lda $f491
 cmp #1
 beq lgx
 cmp #5
 bcs lgx
 jmp $f4b5
adv lda cnt                    ; the picture: next step, Z clear when nothing is to be turned
 beq +
 ldx $0e
 inx
 txa
 and #$0f
 sta $0e
 rts
+ lda #1
lgx rts
logo lda cnt
 beq lgx
 jmp $0eba
tail lda #$f8                  ; behind the logo (moved from $0A9F for room)
 sta $d012
 lda #<$0089
 sta $fffe
 inc $d019
 lda $dc0d
 cli
 lda $0e                       ; step 15 moves the color RAM one frame before the buffers change. If the next frame stands still
 cmp #$0f                      ; (counter 1 here), leave it to that frame, or the colors run one frame ahead of the picture.
 lda #0                        ; So: leave out the call at counter 0, in step 15 at counter 1
 rol
 cmp cnt
 beq tx
 jmp $0ab0                     ; the call and the exit stay below the ROMs: the routine leaves $01 at $36
tx jmp $0ab3
; tune change at music position $16: only when tune 0C is unpacked completely (the wrapper's first byte is written last)
sw lda $ed2a
 cmp #$ce
 bne +
 lda #$e8
 sta $0ae4
+
d14 nop
d12 rts
!if * > $f7c0 { !error "f7c0" }
* = $f7c0
