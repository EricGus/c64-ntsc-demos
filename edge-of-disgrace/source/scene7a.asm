; Edge of Disgrace, part 16 ($4B00-$7F3F): face in profile, flying squares. NTSC:
; the opening's lower edge moves over line 262 into lines 0-12, no movement when the music call is skipped
!cpu 6510
!to "p16.bin",plain
still=$9f3d
* = $4b00
!binary "p16.org"
* = $4b5a                  ; first interrupt line
 !byte 16
* = $4d1e                  ; frame interrupt, now on line 16
 jsr count
 nop
 nop
 nop
* = $4d35                  ; upper edge not above line 19
 cmp #19
 bcs $4d3b
 lda #19
* = $4d9a
 !byte $02
* = $4da6
 !byte $16
* = $4dca                  ; lower edge
 jsr edge
 jmp $4ddd
* = $4dfa
 !byte 16
* = $4e13
 !byte $17
* = $4e71
 jsr squares
* = $4cc3                  ; free up to $4cff
count ldx $4c49
 lda still
 cmp #5
 beq +
 inc $4c49
+ rts
edge sec
 lda #<298
 sbc $4cc2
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
squares lda still
 cmp #5
 beq +
 jmp $4e7f
+ rts
!if * > $4d00 { !error "free space" }
