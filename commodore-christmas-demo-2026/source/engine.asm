; ---------------------------------------------------------------------------
; Load-counting patch engine for the parts after the snowflakes. The loader's
; three entries ($02D5 load packed, $0232 load raw, $02CF unpack) go through
; wrappers; after each call returns, the counter goes up and the table
; entries for that count are applied, in order:
;   idx, lo, hi, n, n bytes       write the n bytes (n 1..127) at hi/lo
;   idx, lo, hi, $80+n, n bytes   check them; on a mismatch the rest of idx
;                                 is skipped (writes off, until the e_next call)
;   idx, lo, hi, 0                continue the table at hi/lo
; Entries are sorted by idx; the table ends with an idx that never comes.
; Both pieces sit in music driver bytes the driver never touches after its
; init at boot (VICE memory maps of the whole PAL demo, in 22 windows).
; ---------------------------------------------------------------------------
ENG  = $0c06          ; music init code: $0C06-$0C8E (play starts at $0C8F)
                      ; (counter, flags and the table reader are with the wrappers)
WRAP = $10ce          ; unused music data: $10CE-$1129
!pseudopc ENG {
eng     php
        pha
        txa
        pha
        tya
        pha
        inc e_cnt
        lda #0
        sta e_bad
e_next    ldy #0
        jsr e_rd
        cmp e_cnt
        bne e_done
        iny
        jsr e_rd
        sta e_ad+1
        sta e_cm+1
        iny
        jsr e_rd
        sta e_ad+2
        sta e_cm+2
        iny
        jsr e_rd
        beq e_jump
        tax
        and #$7f
        sta e_num
        txa
        and #$80
        sta e_chk
        ldx #0
-       iny
        jsr e_rd
        bit e_chk
        bmi e_cm
        bit e_bad
        bmi +
e_ad      sta $ffff,x
        bpl +                           ; (N clear from "bit e_bad")
e_cm      cmp $ffff,x
        beq +
        sec
        ror e_bad                         ; mismatch: no more writes for this call
+       inx
        cpx e_num
        bne -
        iny                             ; e_next entry: tp += y+1
        tya
        clc
        adc e_rd+1
        sta e_rd+1
        bcc e_next
        inc e_rd+2
        bcs e_next
e_jump    lda e_ad+1
        sta e_rd+1
        lda e_ad+2
        sta e_rd+2
        bne e_next
e_done    pla
        tay
        pla
        tax
        pla
        plp
        rts
eng_e
}
wrap_stg
!pseudopc WRAP {
w2d5    lda #$ef
        jsr $021a
        jsr $02da
        jmp eng
w232    lda #$ef
        jsr $021a
        jsr $0237
        jmp eng
w2cf    lda #$92
        ldx #$60
        jsr $02de
        jmp eng
e_rd      lda TABLE0,y                    ; the table pointer is this operand
        rts
e_cnt     !byte 0
e_bad     !byte 0
e_num     !byte 0
e_chk     !byte 0
!source "helpers.asm"
wrap_e
}
