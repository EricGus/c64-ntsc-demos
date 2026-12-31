; Edge of Disgrace, part 0D ($BC00-$BF7F): interrupts around the face. NTSC: the two black lines end 3-5 cycles later
!cpu 6510
!to "p0d.bin",plain
* = $bc00
!binary "p0d.org"
* = $bd3a
 !byte $11
* = $bdc2
 !byte $09
* = $be0f
 !byte $11
* = $be4e
 !byte $09
