; Edge of Disgrace, part 33 ($0800-$30DC): solid shapes; the picture is moved sideways with a late character fetch
!cpu 6510
!to "p33.bin",plain
!ifdef SB { } else { SB=$40 }
* = $0800
!binary "p33.org"
* = $0f9b
 !byte $40                      ; timer: 65 cycles per line
* = $0fba                       ; 8 cycles instead of 6: one line per pass (X is 0)
 cmp ($00,x)
 nop
* = $1614
 !byte SB
* = $1630
 !byte 5                         ; five cycles more: the late character fetch at the same cycle as on PAL
* = $16fb
 !byte $16                      ; lower black line: two lines of 65 cycles
* = $1679
 jsr fade
* = $1741
 jsr busy
* = $1551                       ; free ($1A7D is a buffer)
busy lda $9f3d                  ; no movement when the player leaves out a call
 cmp #5
 beq +
 lda $1766
 rts
+ lda #1
 rts
fade lda $9f3d
 cmp #5
 beq +
 dec $1809
 rts
+ dec $1637                     ; the sideways position stays, too
 lda #0
 rts
