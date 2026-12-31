; NTSC fix for "State of the AI" (single-file PRG, packed with Exomizer).
; Build: acme -f cbm -o state_of_the_ai_NTSC.prg ntscfix.asm
;
; The packed original stays as it is, apart from two jumps:
;   $0818  unpacker start  -> install (copies the patcher to $0400, then carries on)
;   $4D0B  unpacker's exit -> $0400   (was JMP $0810, the start of the demo)
; The patcher then edits the unpacked demo, but only if the machine has fewer than 312 lines.
!cpu 6510
PATCH = $0400                   ; screen memory: display is off, the demo clears it later

*=$0801
        !bin "original.prg",,2
end_original
!if end_original != $4d3b { !error "unexpected original file" }

install ldx #0
-       lda patcher_src,x
        sta PATCH,x
        lda patcher_src+$100,x
        sta PATCH+$100,x
        inx
        bne -
        inc $01                 ; the two instructions replaced at $0818
        tsx
        jmp $081b

patcher_src
!pseudopc PATCH {
        sei
-       bit $d011               ; find the last raster line: $37 PAL, $06/$05 NTSC
        bpl -
last    lda $d012
-       cmp $d012
        beq -
        bmi last
        cmp #$20
        bcs run                 ; PAL: change nothing
        ldx #late_len-1         ; main loop: when it may swap buffers itself
-       lda late,x
        sta $0b1c,x
        dex
        bpl -
        ldx #sched_len-1        ; frame IRQ: when to change the border colour
-       lda sched,x
        sta $1ab3,x
        dex
        bpl -
        ldx #order_len-1        ; frame IRQ: picture first, music last
-       lda order,x
        sta $0180,x
        dex
        bpl -
        lda #$4c
        sta $0c92
        lda #<$0180
        sta $0c93
        lda #>$0180
        sta $0c94
        lda #$20                ; JSR colour, and NOPs over the rest
        sta $1741
        lda #<colour
        sta $1742
        lda #>colour
        sta $1743
        lda #$ea
        ldx #4
-       sta $1744,x
        dex
        bpl -
        lda #$30                ; colour update loop, same question: BPL -> BMI, line $2C -> $10
        sta $176f
        lda #$10
        sta $1775
        ldx #notes_len-1        ; note table: same notes with the NTSC clock (0.96335 x)
-       lda notes,x
        sta $18eb,x
        dex
        cpx #$ff
        bne -
        ldx #drum_len-1         ; the kick drum's sweep bypasses the note table
-       lda drum,x
        sta $0c95,x             ; free: the line 251 IRQ now leaves at $0C92
        dex
        bpl -
        ldx #hook_len-1
-       lda hook,x
        sta $14d4,x
        dex
        bpl -
run     jmp $0810

drum                            ; A = high byte of a frequency (3-13; 238 and 255 are noise)
!pseudopc $0c95 {
        sta $18b4
        clc
        sbc #0                  ; frequency - 9.4 x high byte = 0.963 x frequency
        sta $d401,y
        lda $18b4
        asl
        asl
        asl
        adc $18b4
        eor #$ff
        rts                     ; A = low byte
}
drum_len = * - drum
!if drum_len > $0cad-$0c95 { !error "drum: too long ", drum_len }
hook
!pseudopc $14d4 {
        jsr $0c95
        sta $d400,y
        jmp $14fe
}
hook_len = * - hook

notes                           ; low bytes, then high bytes
        !byte $0c,$1c,$2e,$3f,$52,$66,$7c,$92,$aa,$c3,$de,$fb,$19,$38,$5a,$7e
        !byte $a4,$cc,$f7,$23,$54,$87,$bc,$f4,$31,$71,$b4,$fc,$48,$99,$ed,$48
        !byte $a7,$0c,$78,$ea,$62,$e2,$68,$f8,$90,$30,$db,$90,$4e,$19,$f0,$d3
        !byte $c4,$c3,$d2,$f0,$1f,$61,$b5,$1e,$9d,$32,$df,$a6,$87,$86,$a3,$e0
        !byte $3f,$c2,$6b,$3d,$3a,$64,$be,$4c,$0f,$0c,$46,$bf,$7d,$83,$d6,$7a
        !byte $73,$c8,$7c,$97,$1f,$18,$8b,$7f,$fa,$07,$ac,$f4,$e7,$8f,$f9,$9d
        !byte $01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$01,$02,$02,$02,$02
        !byte $02,$02,$02,$03,$03,$03,$03,$03,$04,$04,$04,$04,$05,$05,$05,$06
        !byte $06,$07,$07,$07,$08,$08,$09,$09,$0a,$0b,$0b,$0c,$0d,$0e,$0e,$0f
        !byte $10,$11,$12,$13,$15,$16,$17,$19,$1a,$1c,$1d,$1f,$21,$23,$25,$27
        !byte $2a,$2c,$2f,$32,$35,$38,$3b,$3f,$43,$47,$4b,$4f,$54,$59,$5e,$64
        !byte $6a,$70,$77,$7e,$86,$8e,$96,$9f,$a8,$b3,$bd,$c8,$d4,$e1,$ee,$f6
notes_len = * - notes

; $0B1C, after LDA $D011
late
!pseudopc $0b1c {
        bmi swap                ; 256-262: swap, the line 16 IRQ does the border
        lda $d012
        cmp #$fc
        bcs swap                ; 252-255: same
        cmp #$0d
        bcc swap                ; 0-12: same
        cmp #$10
        bcc $0b44               ; 13-15: too close to that IRQ, wait
        cmp #$1a
        bcs $0b44               ; 26-251: picture is on screen, wait
        nop                     ; 16-25: swap and set the border at once
        nop
        nop
        nop
        nop
        jsr $0ba2
        lda $0b
        sta $d020
        jmp $0b44
swap
}
late_len = * - late
!if late_len != $0b41-$0b1c { !error "late: wrong size ", late_len }

; $1AB3, after LDA $D011. Bit 7 of $D011 is never set any more, so it needn't be cleared here.
sched
!pseudopc $1ab3 {
        bmi +                   ; 256-262: schedule it
        lda $d012
        cmp #$10
        bcc +                   ; 0-15: same
        cmp #$fb
        bcc $1ad4               ; 16-250: too late for that, set the border now
+       lda #$10                ; 251-255: schedule too. Line 16 (was 300) is blanked on NTSC
        sta $d012
        nop
        nop
        nop
        nop
}
sched_len = * - sched
!if sched_len != $1ac9-$1ab3 { !error "sched: wrong size ", sched_len }

; Body of the line 251 IRQ (called from $0C92), in the unused lower part of the stack page: the
; demo's own code ends at $017F and the stack stays above $01E0.
; The music used to come first and can take 40 lines. With NTSC's short blanking the swap and the
; border change then ended up in the visible top border. Now the picture comes first and the music
; last, with interrupts on so the line 16 IRQ can cut in. Beat flags reach the picture one frame
; later. Exception: a swap that also recolours the screen takes 150 lines; there the music stays
; first, so that it keeps its beat.
order
!pseudopc $0180 {
        dec skip                ; NTSC has 60 frames a second, the demo counts on 50: sit out every
        bpl +                   ; sixth one. Music, beat, dance and titles all hang on this
        lda #5                  ; routine, so they slow down together and stay in step.
        sta skip
        jsr $1ab0               ; only the border color: the main loop may swap pictures by itself
        jmp $0cad
+       lda $0bf5
        cmp $0bf6
        beq +
        jsr $1095               ; music
        jsr picture
        jmp $0cad
+       jsr picture
        cli
        jsr $1095
        jmp $0cad
picture jsr $42c1               ; beat flash
        jsr $cf39               ; title text
        inc $cd                 ; frame counter
        lda $fd
        beq +                   ; no new picture ready
        lda $cd
        cmp #$02
        bcc +                   ; less than 2 frames since the last swap
        jsr $0ba2
+       jmp $1ab0               ; border colour
; Called from $1741, the start of the colour update. The original picks the beat-flash colour only
; after the update, in the middle of the screen (on PAL too): one frame in two colours. Pick it
; first; the later call then changes nothing.
colour  sta $0b                 ; the three instructions replaced at $1741
        sta $d021
        stx $1783
        jmp $4341
skip    !byte 5                 ; must stay out of the code's path
}
order_len = * - order
!if order_len > $50 { !error "order: too long ", order_len }
}
patcher_len = * - patcher_src
!if patcher_len > 512 { !error "patcher too long" }

*=$0818
        jmp install
*=$4d0c
        !word PATCH
