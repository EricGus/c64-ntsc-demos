; ---------------------------------------------------------------------------
; Greetings sphere on NTSC. Its picture is one straight run of code at
; $8000-$9999 that opens the side borders on 201 lines, counted for 63-cycle
; lines. This routine (called once, before the part sets itself up) adds a NOP
; before every STX $D016, i.e. 2 cycles a line (the write before it stays at
; cycle 56 of the line, where it opens the border), and then corrects the addresses
; through which the part writes into that code.
; It lives in memory that the part fills later on ($25C8-$34C7), and is only
; called on NTSC. Scratch: $4C00-$68FF, which the part clears afterwards.
; The longer code ends in the free bytes at TAIL.
; ---------------------------------------------------------------------------
!cpu 6510
SRC=$c3
DST=$c5
N=$c7
P=$c3
Q=$c5
T=$c8
INSLO=$6700
INSHI=$6800
TMP=$4c00
* = $2600
fix     ldx #N-SRC
-       lda ini,x
        sta SRC,x
        dex
        bpl -
        ldx #2                          ; 3 NOPs at the start, for the lines before the
-       lda #<$8000                     ; first STX $D016
        sta INSLO,x
        lda #>$8000
        sta INSHI,x
        lda #$ea
        jsr put
        dex
        bpl -
loop    ldy #0
        lda (SRC),y
        cmp #$8e
        bne copy
        iny
        lda (SRC),y
        cmp #$16
        bne copy
        iny
        lda (SRC),y
        cmp #$d0
        bne copy
        ldx N                           ; STX $D016: note the place, add a NOP
        lda SRC
        sta INSLO,x
        lda SRC+1
        sta INSHI,x
        inc N
        lda #$ea
        jsr put
copy    ldy #0
        lda (SRC),y
        jsr put
next    inc SRC
        bne +
        inc SRC+1
+       lda SRC+1
        cmp #>SPLIT
        bne loop
        lda SRC
        cmp #<SPLIT
        beq split
        cmp #<$999a                     ; same page as the split
        bne loop
        beq back
split   lda #$4c                        ; NOPX $00 (3 cycles) becomes JMP TAIL (3 cycles)
        jsr put
        lda #<TAIL
        jsr put
        lda #>TAIL
        jsr put
        lda #<TAIL
        sta DST
        lda #>TAIL
        sta DST+1
        inc SRC
        jmp next

back    ldx #$1a                        ; $4C00-$65FF -> $8000-$99FF
        ldy #0
cb      lda TMP,y
        sta $8000,y
        iny
        bne cb
        inc cb+2
        inc cb+5
        dex
        bne cb

        ; A row step costs about 2100 cycles, and an NTSC frame has room for 1.3 of
        ; them, not PAL's 3.0: scroll at 7/16 of the speed (CLC / ADC #speed in the
        ; code above), and halve the scroll lengths so the part takes as long as before
        ldy #0
        sty P
        lda #$80
        sta P+1
spd     ldy #0
        lda (P),y
        cmp #$49                        ; EOR #$E0 / STA $D004: the sprite at the left
        bne ++                          ; edge goes 8 pixels right, as X runs to $1FF
        iny                             ; on NTSC, not $1F7
        lda (P),y
        cmp #$e0
        bne +
        lda #$e8
        sta (P),y
        bne +
++      cmp #$18
        bne +
        iny
        lda (P),y
        cmp #$69
        bne +
        ldy #8                          ; CLC / ADC #lo / STA zp / LDA zp / ADC #hi
        lda (P),y                       ; hi is 0 or 1
        lsr
        lda #0
        sta (P),y
        ldy #2
        lda (P),y
        ror
        sta T                           ; speed / 2
        lsr
        lsr
        lsr
        sta T+1
        lda T
        sec
        sbc T+1                         ; - speed / 16
        sta (P),y
+       inc P
        bne spd
        inc P+1
        lda P+1
        cmp #$9a
        bne spd
        ldx #24
-       lsr $f02b,x
        ror $f012,x
        dex
        bpl -

        lda #<$eb8d                     ; ten tables of 25 addresses, low and high bytes
        sta P
        lda #<($eb8d+25)
        sta Q
        lda #>$eb8d
        sta P+1
        sta Q+1
        lda #10
        sta N
tab     ldx #0
        ldy #0
-       jsr adj
        iny
        cpy #25
        bne -
        ldx #P
        lda #50
        jsr add
        ldx #Q
        lda #50
        jsr add
        dec N
        bne tab

        lda #<$ed9c                     ; and the STAs at $ED9B-$EFAC (groups end with RTS)
        sta P
        lda #<$ed9d
        sta Q
        lda #>$ed9c
        sta P+1
        sta Q+1
        ldx #0
code    ldy #0
        jsr adj
        stx N
        ldy #2                          ; next opcode: RTS = one byte further
        lda #3
        pha
        lda (P),y
        cmp #$60
        bne +
        pla
        lda #4
        pha
+       pla
        pha
        ldx #P
        jsr add
        pla
        ldx #Q
        jsr add
        ldx N
        lda P+1
        cmp #>$efad
        bne code
        lda P
        cmp #<$efad
        bcc code
        jmp $e15f                       ; the call this one replaces

adj     lda (P),y                       ; address + number of NOPs in front of it; X keeps
        sta T                           ; the count, as the addresses come in rising order
        lda (Q),y
        sta T+1
-       cpx #NINS
        beq +
        lda T
        cmp INSLO,x
        lda T+1
        sbc INSHI,x
        bcc +
        inx
        bne -
+       clc
        txa
        adc T
        sta (P),y
        lda T+1
        adc #0
        sta (Q),y
        rts

add     clc
        adc 0,x
        sta 0,x
        bcc +
        inc 1,x
+       rts

put     ldy #0
        sta (DST),y
        inc DST
        bne +
        inc DST+1
+       rts

ini     !word $8000, TMP
        !byte 3
end
!if end > $34c7 { !error "too long" }
