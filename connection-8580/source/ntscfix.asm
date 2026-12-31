; NTSC fix for "Connection" (connection-8580.prg). Added behind the packed program by build.py.
; install: runs first, copies the patcher to $0334 (the unpacker leaves that alone).
; patcher: runs after unpacking. On PAL it changes nothing.
!to "ntscfix.bin", plain
hi = $161c              ; the player's note table, 96 high bytes ...
lo = $167c              ; ... and 96 low bytes. Slides and vibrato read it too.
count = $0829           ; a 6 in the start-up code that isn't needed any more
free = $0f68            ; unused memory in front of the player

* = $2cdb
install ldx #patcher_end-patcher_start-1
-       lda patcher_start,x
        sta $0334,x
        dex
        cpx #$ff
        bne -
        lda #$38        ; the two instructions replaced by the jump to here
        sta $01
        jmp $0815
patcher_start
!pseudopc $0334 {
patcher
w       lda $d012       ; highest raster line, low byte: $37 PAL, $06 or $05 NTSC
x       cmp $d012
        beq x
        bmi w
        cmp #$10
        bcs done        ; PAL
; pitch: note = note - note/32 - note/256 - note/1024 - note/2048 (x 0.9634)
        ldx #95
note    lda hi,x
        sta $ff
        lda lo,x
        sta $fe
        ldy #11
shift   lsr $ff
        ror $fe
        dey
        lda shifts,y
        beq next
        rol             ; round: the last bit shifted out is subtracted as well
        eor #1
        ror
        lda lo,x
        sbc $fe
        sta lo,x
        lda hi,x
        sbc $ff
        sta hi,x
next    tya
        bne shift
        dex
        bpl note
; the other changes: address, value
        ldx #<(list-list_end)   ; counts up to 0
poke    lda list_end-$100,x
        sta p+1
        lda list_end-$ff,x
        sta p+2
        lda list_end-$fe,x
p       sta $ffff
        inx
        inx
        inx
        bne poke
        ldx #music_end-music-1
-       lda music_src,x
        sta free,x
        dex
        bpl -
done    jmp $0810
shifts  !byte 1,1,0,1,0,0,1,0,0,0,0   ; indexed by 10-n after n+1 shifts: 11, 10, 8 and 5
list    !byte $a0,$08,$c6       ; frame timer: 17095 cycles instead of 19656
        !byte $a5,$08,$42
        !byte $d7,$08,$2c       ; no music call in the timer interrupt (JSR -> BIT)
        !byte $fd,$09,$bd       ; cloud scroll: don't write row 25 (STA -> LDA). It isn't visible and holds the
                                ; sprite pointers, which NTSC has already set for the next frame by then
        !byte $53,$09,<free     ; the interrupt at line 194 goes on to the music
        !byte $54,$09,>free
        !byte $4f,$0a,$04       ; riders and wheels: 5 frames per step instead of 4
        !byte $a7,$0a,$04
        !byte $0b,$0b,$04
        !byte $d0,$0b,$1c       ; stars: into the lines that NTSC shows
        !byte $d2,$0b,$20
        !byte $d4,$0b,$24
        !byte $d6,$0b,$22
        !byte $d8,$0b,$1d
        !byte $da,$0b,$1f
        !byte $dc,$0b,$1b
        !byte $de,$0b,$20
        ; drum hits use notes 96, 98, 100 and 101, past the table's end: their pitch is the low byte of notes 0, 2, 4, 5
        !byte $1c,$16,$01       ; note 0 stays as it was
        !byte $7c,$16,$07
        !byte $7e,$16,$26       ; was $27; notes 2, 4 and 5 are never played
        !byte $80,$16,$48       ; was $4b
        !byte $81,$16,$5c       ; was $5f
list_end
music_src
!pseudopc free {
music   dec count
        bne play
        lda #6          ; every 6th call does nothing: 49.9 calls a second
        sta count
        bne out
play    jsr $1003
out     lda #$fa        ; what the interrupt would have done: next one at line 250
        ldx #$55
        ldy #$09
        jmp $0979
music_end
}
}
patcher_end
!if patcher_end-patcher_start > $0400-$0334 { !error "patcher too long" }
