; Edge of Disgrace, part 31 ($0A00-$33FF): textures in an odd window
!cpu 6510
!to "p31.bin",plain
!ifdef SB { } else { SB=$3d }
* = $0a00
!binary "p31.org"
* = $0a93
 !byte $40                      ; timer: 65 cycles per line
* = $0ab1
 !byte $c1,$00,$ea              ; 8 cycles instead of 6: one line per pass
* = $10ed                       ; free
line lda $9f3d                  ; the script of the scene waits when the player leaves out a call
 cmp #5
 beq +
 jmp $11c1
+ rts
hand jsr $0a92                 ; the music call that the change from scene 12 would lose
 jmp $9f20
* = $0a21
 !word hand
* = $113c
 !byte $0c                      ; black lines: two lines of 65 cycles
* = $1185
 !byte SB
* = $11a6
!ifdef DL { } else { DL=$05 }
 !byte DL
* = $11b7
 !word line
