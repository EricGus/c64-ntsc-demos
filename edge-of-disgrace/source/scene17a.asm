; Edge of Disgrace, part 39 ($3000-$6BFF): the eye with the message FLIP DISK
; PAL: FLIP in the upper border (line 21), DISK in the lower one (line 264). NTSC has neither line on the screen:
; both words side by side in the lower border, lines 253-262 and 0-10, sharing the dot between them.
!cpu 6510
!to "p39.bin",plain
CNT=$8c29
* = $3000
!binary "p39.org"
* = $3120                       ; free
blink lda CNT                   ; no step when the music call was left out
 cmp #5
 beq +
 dec $3346
 rts
+ lda $3346
 rts
fill lda CNT
 cmp #5
 beq +
 jmp $3392
+ rts
!if * > $3200 { !error "39a" }
* = $3208
 jsr blink
* = $3221
 !byte $ff
* = $32c5                       ; line 251: what the first sprite line needs comes first
 lda #252
 sta $d001
 sta $d003
 sta $d005
 sta $d007
 sta $d009
 sta $d00b
 sta $d00d
 sta $d00f
 lda $3347
 sta $d015
 lda #$70
 sta $d018
 lda #0
 sta $d010
 sta $d017
 sta $d012
 lda #$5a
 sta $d000
 lda #$72
 sta $d002
 lda #$8a
 sta $d004
 lda #$a2
 sta $d006
 lda #$b6
 sta $d008
 lda #$ce
 sta $d00a
 lda #$e6
 sta $d00c
 lda #$fe
 sta $d00e
 lda #$d8
 sta $d016
D = $3328-*
!if D < 0 { !error "39b" }
!fill D,$ea
* = $3339
 !word fill
