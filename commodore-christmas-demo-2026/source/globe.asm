; globe.asm : NTSC frame lock for the ornament globe, in unused bytes of the part's own file.
; PAL's 312 lines are 39 rows of 8, so its row NMI (CIA2 timer A, 8 lines) stays on the same
; lines by itself. NTSC's 263 lines are not a multiple of 8: restart both timers once a frame,
; from the end of the line-46 double IRQ, which runs on a fixed cycle.
        !cpu 6510
*= $4a40
sync    lsr $d019               ; (the three lines this hook replaces: ack, cli, jmp $406c)
        lda #<FIRST             ; first row NMI: line 54
        sta $dd04
        lda #>FIRST
        sta $dd05
        lda #TBV                ; phase of the per-line timer read by the jitter slide
        sta $dc06
        lda #$11
cia1    cmp #$db                ; 2 cycles, or 3 on a new CIA (patched by the init, as at $49D3)
        sta $dd0e
cia2    cmp $db,x               ; 4 cycles, or 3 on a new CIA
        sta $dc0f
        lda #<(8*65-1)          ; from then on: every 8 lines / every line
        sta $dd04
        lda #>(8*65-1)
        sta $dd05
        lda #65-1
        sta $dc06
        cli
        jmp $406c
; The part runs its frame update from the line-250 IRQ. NTSC frames are 13% shorter: with the
; closing wipe on top it can still be running when the next one is due. Skip that one then.
update  lda busy
        bne +
        inc busy
        jsr $9fb8
        dec busy
+       rts
busy    !byte 0
end
!if end>$4a81 { !error "globe.asm too long" }
