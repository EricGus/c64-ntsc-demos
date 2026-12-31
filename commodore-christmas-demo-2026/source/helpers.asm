; ---- helpers for the table's hooks (live here for the whole demo) ----------
!fill H1-*, 0
h1                                      ; plasma ending, row list builder (at
        lda $4d                         ; $FF40 "lda $4c / sta $64,x"): a row at
        beq +                           ; line 256+2 or below does not exist on
        lda $4c                         ; NTSC (lines end at 262), so end the
        cmp #$02                        ; list there: drop the return address and
        bcc +                           ; go to the list's end code ($FF62, which
        pla                             ; adds the border and frame entries)
        pla
        jmp $ff62
+       lda $4c
        sta $64,x
        rts
!fill H2-*, 0
h2                                      ; bar IRQ clamp, called as "lda <line> /
        pha                             ; jsr h2" in place of "lda <line> / sta
h2hi    lda $17                         ; $d012": a bar past line 256+4 gets its
        beq +                           ; IRQ at 256+4 (lines end at 262 on NTSC
        pla                             ; and the next IRQ, at line 0, must still
        cmp #$05                        ; come in this frame). h2hi+1 is the bar's
        bcc ++                          ; high flag (zero page), $17 for the
        lda #$04                        ; transition, set by the table for others
++      sta $d012
        rts
+       pla
        sta $d012
        rts
