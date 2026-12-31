; Edge of Disgrace, part 10 ($BC00-$BF7F): interrupts around the lower face. NTSC: black lines end 5 cycles later
!cpu 6510
!to "p10.bin",plain
* = $bc00
!binary "p10.org"
* = $bd6e
 !byte $11
* = $bdf6
 !byte $09
* = $be82
 !byte $09
