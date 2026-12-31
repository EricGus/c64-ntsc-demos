; Edge of Disgrace, part 1F ($F600-$FCFF): lines drawn with sprites, before and after the two portraits.
; NTSC: music first, and no movement or color step when the music call was skipped
!cpu 6510
!to "p1f.bin",plain
* = $f600
!binary "p1f.org"
* = $f67e                       ; the second appearance uses another routine
 sta m1+1
 sta m2+1
 lda #$fa
 sta m1+2
 sta m2+2
* = $f78e
 jmp move
* = $f897
 jmp fade
* = $fcc4                       ; $FCC3 is the last byte of the color table: FF = lines finished
move jsr $9000
 lda $9f3d
 cmp #5
 beq +
m1 jsr $f9c5
m2 jsr $f9c5
+ jmp $f797
fade jsr $9000
 lda $9f3d
 cmp #5
 beq +
 jsr $facc
+ jmp $f797
e1
!if e1 > $fd00 { !error "too long" }
