; Edge of Disgrace, part 18 ($0F00-$42FF; $3900-$42FF is copied to $EA00): opening of the "Booze" picture. NTSC:
; the lower edge moves over line 262 into lines 0-12, no movement when the music call is skipped
!cpu 6510
!to "p18.bin",plain
still=$9f3d
* = $0f00
!binary "p18.org"
o = $3900-$ea00
* = $eab3+o                 ; first interrupt line
 !byte 16
* = $ed1e+o                 ; frame interrupt, now on line 16
 jsr count
 nop
 nop
 nop
* = $ed35+o                 ; upper edge not above line 19
 cmp #19
 bcs $ed3b+o
 lda #19
* = $edc3+o                 ; two lines of 65 cycles
 !byte $17
* = $ede7+o                 ; lower edge
 jsr edge
 jmp $edfa
* = $ee17+o
 !byte 16
* = $ee30+o
 !byte $17
* = $ee8a+o                 ; music and next step of the picture
 jsr music
* = $ec0c+o                 ; free up to $ecff
!pseudopc $ec0c {
count ldx $eb92
 lda still
 cmp #5
 beq +
 inc $eb92
+ rts
edge sec
 lda #<298
 sbc $ec0b
 bcc ++                    ; line 250-255
 cmp #7
 bcs +
 sta $d012                 ; line 256-262
 lda $d011
 ora #$80
 sta $d011
 rts
+ sbc #7                   ; line 263 is line 0
 cmp #12
 bcc ++
 lda #12
++ sta $d012
 rts
music jsr $9000
 lda still
 cmp #5
 bne +
 pla                       ; no step in this frame
 pla
 jmp $ee91
+ rts
!if * > $ed00 { !error "free space" }
}
