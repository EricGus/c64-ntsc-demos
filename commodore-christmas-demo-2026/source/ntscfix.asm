; ---------------------------------------------------------------------------
; NTSC fix boot file for "Commodore Christmas Demo 2026"
; Replaces the Exomizer-packed boot file with the unpacked original ($0810-$1A0C)
; plus an NTSC detector. On PAL nothing is changed. On 65-cycle NTSC (6567R8)
; a patch block is installed in the unused low stack page and the loader entry
; ($02D5) is hooked so the slide-in part ($A000) gets patched before it starts.
; ---------------------------------------------------------------------------
!cpu 6510
!to "ntscfix.prg", cbm

CONST    = $14        ; jitter constant for the $0024 IRQ (orig $24), tuned in VICE
!ifndef CONST3 { CONST3 = $15 }        ; jitter constant for part 3's $A900 IRQ (orig $13)
NINS3    = 252        ; bytes the part 3 relocator inserts (227 points)
BUSY     = $f9        ; free zero-page byte during part 2: work-in-progress flag
PTR      = $fc        ; 2 zero-page bytes, used (and cleared again) during part 2 init

* = $0801
        !word basend, 2026
        !byte $9e
        !text "2061"
        !byte 0
basend  !word 0
* = $080d
        jmp init

* = $0810
        !binary "orig_0810.bin"         ; original demo stub, byte for byte

; ---------------------------------------------------------------------------
init    sei
        ldx #$ff
        txs
        cld
        lda #$37
        sta $01
-       lda $d012                       ; standard PAL/NTSC check: A = low byte
--      cmp $d012                       ; of the last raster line
        beq --
        bmi -
        cmp #$06                        ; $37 PAL, $06 NTSC 6567R8, $05 old NTSC
        bne go
        ldx #blob_end-blob_src
-       lda blob_src-1,x
        sta $0102-1,x
        dex
        bne -
        ldx #0                          ; one-shot block: copy 2 pages to $0900-$0AFF
-       lda blob2_src,x                 ; (verified unused from boot until part 2)
        sta $0900,x
        lda blob2_src+$100,x
        sta $0a00,x
        inx
        bne -
        ldx #0                          ; $CC80-$CF7F: part 3 relocator (free from
-       lda blob3_src,x                 ; boot until it runs, end of part 3's init)
        sta $cc80,x
        lda blob3_src+$100,x
        sta $cd80,x
        lda blob3_src+$200,x
        sta $ce80,x
        inx
        bne -
        ldx #0                          ; $1FBA: part 3 IRQ guard (staged). Copied
-       lda blob4_src,x                 ; upwards: once the boot file runs past
        sta $1fba,x                     ; $1FBA, source and target overlap with
        inx                             ; the target lower
        cpx #blob4_end-blob4_src
        bne -
        lda #$34                        ; parts 7+: load-counting patch engine
        sta $01                         ; and its first table, staged at STG in
        ldx #0                          ; the RAM under I/O: unchanged on NTSC
-       lda blob5_src,x                 ; from boot until part 3's end, where
        sta STG,x                       ; the relocator runs install (through
        lda blob5_src+$100,x            ; stgcall) at 60.5M cycles
        sta STG+$100,x
        lda blob5_src+$200,x
        sta STG+$200,x
        inx
        bne -
        lda #$37
        sta $01
        lda #$4c                        ; loader source byte for $02D5 lives at
        sta $12b6+$d5                   ; $12B6+$D5 (copied to $0200-$02FF later)
        lda #<hook
        sta $12b6+$d6
        lda #>hook
        sta $12b6+$d7
go      lda #0
        tax
        tay
        jmp $0810

; ---------------------------------------------------------------------------
blob_src
!pseudopc $0102 {
; ---- resident during part 2: $0102-$0117 -----------------------------------
irqentry                                ; IRQ handler at $0024 now starts "jmp irqentry"
        pha                             ; (was: pha / lda #$06)
        lda $01                         ; may be $20 (I/O off) if the frame's
        pha                             ; work overran on NTSC
        lda #$25
        sta $01
        lda #$06
        jmp $0027                       ; continue original handler at "sta $d021"
epilogue                                ; replaces PLA/TAY/PLA/TAX/PLA/RTI at $9713
        pla
        tay
        pla
        tax
        pla
        sta $01
        pla
        rti
        !fill $011f-*, $00              ; $0118-$011E: leave alone (gets used)
; ---- $011F-$01BF -----------------------------------------------------------
delay50                                 ; stable point -> +50 cycles -> jmp $9200
        ldx #8                          ; IRQ now comes one line earlier ($30, 65 cycles)
-       dex                             ; and the entry code costs 15 cycles more than
        bne -                           ; on PAL: 65-15 = 50 = jmp(3)+41+6+jmp(3)
        nop                             ; (X is free here: saved at $0046, set at $9200)
        nop
        nop
        jmp $9200
genfix                                  ; replaces part 2's "jsr $a32d" (routine generator)
        jsr $a32d                       ; generate the 41 per-line routines (now from $9AC0,
        lda $43c8+$26                   ; on PAL column $27's routine is an exact copy of
        sta $43c8+$27                   ; column $26's; on NTSC it would come out 1 cycle
        lda $44c8+$26                   ; short, so make column $27 use column $26's routine
        sta $44c8+$27
                                        ; each 1 byte / 2 cycles longer than on PAL)
                                        ; then point the speedcode's initial "jsr $9f58"
                                        ; (PTR is still $0000 from the patcher)
        lda #$93                        ; (PAL address of the idle routine) at the idle
        sta PTR+1                       ; routine's new address, kept by the generator
gr      ldy #$0c                        ; in its address table at $43F0/$44F0
gj      lda (PTR),y
        cmp #$58
        bne gn
        iny
        lda (PTR),y
        dey
        cmp #$9f
        bne gn
        lda $43f0
        sta (PTR),y
        iny
        lda $44f0
        sta (PTR),y
        dey
gn      iny
        iny
        iny
        iny
        cpy #$28
        bne gj
        lda PTR
        clc
        adc #$28
        sta PTR
        bcc +
        inc PTR+1
+       cmp #$e8
        bne gr
        lda PTR+1
        cmp #$96
        bne gr
        lda #0
        sta PTR
        sta PTR+1
        rts

delay1x                                 ; generator helper: delay of X+2 cycles
        txa
        clc
        adc #2
        jmp $a408

guard                                   ; replaces "lda #$20 / sta $01 / jsr $974b /
        bit $d011                       ;  lda #$25 / sta $01" at $9703
        bmi set                         ; first make sure bitmap mode is back on before
        lda $d012                       ; the work starts: on NTSC the work can run into
        cmp #$f0                        ; the next frame, and the original only writes
        bcc noset                       ; $d011=$3a after it. Normally we get here around
-       lda $d012                       ; line $fa: wait for line $fb (the original's
        cmp #$fb                        ; $1a is meant for the lines up to there). When we
        bcc -                           ; get here elsewhere (end of part 2: no speedcode)
set     lda #$3a                        ; leave $d011 alone, as the original does: waiting
        sta $d011                       ; there would run into the next line-$30 IRQ
noset   sei
        lda BUSY
        bne skip
        inc BUSY
        cli
        lda #$20
        sta $01
        jsr $974b
        pla                             ; restore and return directly; $01 comes back
        tay                             ; from the stack. busy stays set until the RTI,
        pla                             ; so a line-$30 IRQ that lands in these last
        tax                             ; cycles skips the work instead of starting
        pla                             ; it again one level deeper (that nesting
        sta $01                         ; repeated every frame at the end of part 2
        pla                             ; and ran the stack into this code)
        dec BUSY
        rti
skip    cli
        jmp $970e

blob_end_pc
}
blob_end

blob2_src
!pseudopc $0900 {
hook                                    ; loader entry $02D5 (was lda #$ef / jsr $021a)
        lda $4250                       ; part 1 in memory? ("jmp $a000" at $4250)
        cmp #$4c
        bne +
        lda $4251
        ora $4252
        cmp #$a0
        bne +
        lda #<patcher
        sta $4251
        lda #>patcher
        sta $4252
+       lda #$ef
        jsr $021a
        jmp $02da

patcher                                 ; runs once, instead of part 1's jmp $a000
        ldx #(nchecks-1)*4              ; sanity check: every byte we change must hold
-       ldy chk_lo,x                    ; the value we expect, else patch nothing
        lda chk_hi,x
        sta PTR+1
        lda #0
        sta PTR
        lda chk_val,x
        cmp (PTR),y
        bne done
        dex
        dex
        dex
        dex
        bpl -
        ldx #(nchecks-1)*4              ; apply: same list, new values
-       ldy chk_lo,x
        lda chk_hi,x
        sta PTR+1
        lda new_val,x
        sta (PTR),y
        dex
        dex
        dex
        dex
        bpl -
        lda #$00                        ; speedcode $9300-$96E7: 25 rows of $28 bytes
        sta PTR
        lda #$93
        sta PTR+1
row     ldy #$26                        ; row end "nop $00" (3) -> "lda ($16),y" (5)
        lda (PTR),y
        cmp #$44
        bne +
        lda #$b1
        sta (PTR),y
        iny
        lda #$16
        sta (PTR),y
+       lda PTR
        clc
        adc #$28
        sta PTR
        bcc +
        inc PTR+1
+       cmp #$e8
        bne row
        lda PTR+1
        cmp #$96
        bne row
        lda #0
        sta PTR
        sta PTR+1
        sta BUSY
done    jmp $a000

; address, original value, NTSC value
!macro p .a, .o, .n { !byte <.a, >.a, .o, .n }
patches
        +p $aa23, $3e, $40              ; stable-raster CIA timer: 63 -> 65 cycle lines
        +p $aa59, $48, $4c              ; IRQ handler (zp $0024, copy source $aa59):
        +p $aa5a, $a9, <irqentry        ;  "pha / lda #$06" -> "jmp irqentry"
        +p $aa5b, $06, >irqentry
        +p $aa9b, $31, $30              ; IRQ raster line $31 -> $30 (zp copy source)
        +p $9877, $31, $30              ; same, second place
        +p $aa60, $24, CONST            ; jitter constant
        +p $aa80, $00, <delay50         ; zp "jmp $9200" after the jitter slide -> delay50
        +p $aa81, $92, >delay50
        +p $a32e, $00, $c0              ; generator base $9B00 -> $9AC0 (routines grow
        +p $a332, $9b, $9a              ;  by ~42 bytes; must still end before $9F71)
        +p $a1bc, $20, $20              ; check only: "jsr $a32d" at $a1bc
        +p $a1bd, $2d, <genfix          ; -> jsr genfix
        +p $a1be, $a3, >genfix
        +p $a346, $01, $ff              ; generator: drop the column-1 "1-cycle" special case
        +p $a35c, $8a, $20              ; columns 0..$22: "txa / jsr $a408" (delay1 = X)
        +p $a35d, $20, <delay1x         ;  -> "jsr delay1x / nop" (delay1 = X+2): on NTSC
        +p $a35e, $08, >delay1x         ;  each line's routine is entered 2 cycles earlier
        +p $a35f, $a4, $ea              ;  within the line (badline gives 25, not 23 cycles)
        +p $a397, $0b, $09              ; columns $23..$27: delay1 = X-$0B -> X-$09
        +p $a39d, $1b, $1d              ; column $27 special delay1 $1B -> $1D
        +p $a389, $2c, $2e              ; idle line routine 44 -> 46 cycles
        +p $9703, $a9, $4c              ; "lda #$20 / sta $01 / jsr $974b ..." -> jmp guard
        +p $9704, $20, <guard
        +p $9705, $85, >guard
        +p $9713, $68, $4c              ; "pla/tay/pla/tax/pla/rti" -> jmp epilogue
        +p $9714, $a8, <epilogue
        +p $9715, $68, >epilogue
        +p $930c, $58, $58              ; check only: speedcode as expected
        +p $9839, $4c, $4c              ; part 2's last "jmp $a800" (start part 3)
        +p $983a, $00, <patcher3        ;  -> jmp patcher3
        +p $983b, $a8, >patcher3
patches_end
nchecks = (patches_end-patches)/4
chk_lo  = patches
chk_hi  = patches+1
chk_val = patches+2
new_val = patches+3

; ===========================================================================
; Part 3 ("$A800" intro with side-border sprites), patched when part 2 hands over
; ===========================================================================
!ifndef FRAME4 { FRAME4 = $dc }
!ifndef CONST4 { CONST4 = $44 }        ; part 4 jitter constant (orig $28)
!ifndef FILL4 { FILL4 = 0 }
!ifndef LINE5 { LINE5 = $04 }
!ifndef LINE6 { LINE6 = $02 }         ; part 6 frame IRQ: line 256+LINE6 (orig $1B = 283)
!ifndef CONST6B { CONST6B = $33 }     ; part 6 FLD routines' jitter constant (orig $32)
!ifndef CONST6 { CONST6 = $1a }       ; part 6 jitter constant (orig $19)         ; part 5 text IRQ: line 256+LINE5 (orig $2F = 303)        ; part 4 frame IRQ line (orig $FA; sprites end ~$D5)
P5B      = $0120      ; part 5/6 hooks 2-4 (stack page, over dead part 2 code)
HOLD     = P4+p4_end-p4_src ; where the relocator parks them until part 4
P4       = $c840      ; part 4 patcher, run at the end of part 3
R3       = $cc80      ; relocator runs where it is staged (see blob3)
                      ; $01EF-$01FF of it), once, at the end of part 3's init; $00FF-$0101 is a live "jmp $0303"
G3       = $a8ae      ; IRQ guard: an unused gap in part 3's own code ($A8AE-$A8FF)

patcher3                                ; runs instead of part 2's "jmp $a800"
        lda #$a9                        ; first unhook the loader entry: part 3
        sta $02d5                       ; builds speedcode over $0900 ("lda #$ef /
        lda #$ef                        ; jsr $021a" back in place)
        sta $02d6
        lda #$20
        sta $02d7
        ldx #(nchecks3-1)*4             ; check every byte we change
-       ldy p3tab,x
        lda p3tab+1,x
        sta PTR+1
        lda #0
        sta PTR
        lda p3tab+2,x
        cmp (PTR),y
        bne p3done
        dex
        dex
        dex
        dex
        bpl -
        ldx #(nchecks3-1)*4
-       ldy p3tab,x
        lda p3tab+1,x
        sta PTR+1
        lda p3tab+3,x
        sta (PTR),y
        dex
        dex
        dex
        dex
        bpl -
        ldx #g3_end-g3_src              ; IRQ guard -> $A8AE
-       lda $1fba-1,x
        sta G3-1,x
        dex
        bne -
p3done  lda #0
        sta PTR
        sta PTR+1
        jmp $a800

p3tab
        +p $a84c, $0c, $00              ; wait for line $10C (PAL only) -> line $100
        +p $aa23, $3e, $40              ; stable-raster CIA timer: 63 -> 65 cycle lines
        +p $aa30, $ea, $08              ; timer sync loop: 4 of its 9 NOPs ->
        +p $aa31, $ea, $28              ;  "php / plp / nop $00": loop 63 -> 65 cycles
        +p $aa32, $ea, $04
        +p $aa33, $ea, $00
        +p $a90f, $13, CONST3           ; jitter constant of the $A900 IRQ
        +p $c8b2, $4c, $4c              ; end of init: "jmp $a811" -> relocator
        +p $c8b3, $11, <reloc
        +p $c8b4, $a8, >reloc
        +p $a931, $a6, $4c              ; IRQ after the music: "ldx $83 / ldy $9c"
        +p $a932, $83, <g3entry         ;  -> jmp g3entry (work may be interrupted)
        +p $a933, $a4, >g3entry
        +p $a9d6, $a5, $4c              ; IRQ exit "lda $1c / sta $01 ..." -> jmp g3exit
        +p $a9d7, $1c, <g3exit
        +p $a9d8, $85, >g3exit
        +p $a8ac, $00, <P4              ; end of part 3: "jmp $2000" -> part 4 patcher
        +p $a8ad, $20, >P4
        +p $c732, $4c, $4c              ; check only: builder's template still ends
        +p $a8ae, $00, $00              ; check only: the gap for the guard is empty
        +p $a8ff, $00, $00
        +p $a926, $4c, $4c              ; check only: "jmp $aaab"
p3tab_end
nchecks3 = (p3tab_end-p3tab)/4

blob2_end_pc
        !fill $0b00-*, $00              ; rest of $0900-$0AFF stays zero, as in the original
}
blob2_end

; ---------------------------------------------------------------------------
; $CC80-$CE7F: part 3 relocator. Copied there at boot; the area stays unused
; until the relocator runs, once, at the end of part 3's init.
blob3_src
!pseudopc R3 {
; The raster code $AAAB-$C734 that part 3's init builds is timed for 63-cycle
; lines. On NTSC each of its 200 lines gets one cycle more right before its
; first $D016 write (so the write that opens the side border lands on cycle 56
; again; every line is then 65 cycles), and each badline line gets a
; "nop $00" (3 cycles) after its stall (see kind 0). The code is moved up
; (backwards copy) by the 227 bytes this takes, into the builder code, which is
; no longer needed. Self-modifying: rl+1/2 = source, putd+1/2 = destination.
; Each badline line's first $D016 write ("sta $d016,y") must be held by the
; badline right at its last read, so that it lands on cycle 56 just after the
; stall: 3 cycles in front of it ("nop $00"; "nop" in the head, where 2 more
; are already there), and one more cycle after it on the next line.
; Points, and what is done at each (P = the address the point names):
;   0 insert "nop $00" (04 00) in front of P. Also once in the head's NOPs
;     ($AAFB), for line $31, which only the IRQ times
;   1 "lda zp"/"ldx zp" in front of P -> "lda abs"/"ldx abs" (A5/A6 zz -> AD/AE zz 00)
;   2 "ldx zp / ldy #" in front of P -> "ldx abs" (A6 xx -> AE xx 00)
;   3 "nop" 3 bytes in front of P -> "nop zp" (EA -> 04 00)
;   4 insert "nop" (EA) in front of P
reloc   jsr nextins
cp      lda rl+1
        cmp nl
        bne rl
        lda rl+2
        cmp nh
        bne rl
        ldy kind                        ; source is at a line's first write
        lda kc1,y
        sta c1
        lda kc2,y
        sta c2
        lda kv,y
        sta v+1
        lda kb1,y
        sta k1+1
        lda kb2,y
        sta k2+1
        jsr nextins
rl      lda $c734
        dec c2
        bne +
        clc
v       adc #0
+       jsr putd
        dec c1
        bne nx
k1      lda #0                          ; the inserted byte(s), backwards
        jsr putd
k2      lda #0
        beq nx
        jsr putd
nx      lda rl+1
        bne +
        dec rl+2
+       dec rl+1
        lda putd+1
        cmp rl+1
        bne cp
        lda putd+2
        cmp rl+2
        bne cp
        lda c2                          ; all inserted: done once no change is due
        beq +
        bpl cp
+       ldx #p4_end-p4_src              ; part 4 patcher -> dead builder code at
-       lda p4_src-1,x                  ; $C840 (untouched until part 3 ends)
        sta P4-1,x
        dex
        bne -
        ldx #p5bc_srcend-p5bc_src       ; part 5/6 hooks 2-4 -> parked right after
-       lda p5bc_src-1,x                ; the part 4 patcher (P4 moves them on)
        sta HOLD-1,x
        dex
        bne -
        jsr stgcall                     ; parts 7+: hook the loader (engine)
        jmp $a811
stgcall php                             ; run install in the RAM under I/O
        sei
        lda $01
        pha
        lda #$34
        sta $01
        jsr install
        pla
        sta $01
        plp
        rts

putd    sta $c734+NINS3
        lda putd+1
        bne +
        dec putd+2
+       dec putd+1
        rts

nextins                                 ; next insertion point, descending
        ldx ai
        cpx #6                          ; after the 6 tail lines come the 23 rows
        bne +
        lda tk
        bmi +
        ldx tj
        lda toffk,x
        sta kind
        lda toffl,x
        clc
        adc bl
        sta nl
        lda toffh,x
        adc bh
        sta nh
        dec tj
        bpl ++
        lda #8
        sta tj
        lda bl                          ; previous row: base - $123
        sec
        sbc #$23
        sta bl
        lda bh
        sbc #$01
        sta bh
        dec tk
        rts
+       lda absk,x
        sta kind
        lda absl,x
        sta nl
        lda absh,x
        sta nh
        inc ai
++      rts

ai      !byte 0
tk      !byte 22
tj      !byte 8
bl      !byte <($ac17+22*$123)
bh      !byte >($ac17+22*$123)
nl      !byte 0
nh      !byte 0
c1      !byte 0                         ; bytes to copy before the insertion
c2      !byte 0                         ; bytes to copy up to the byte to change
kind    !byte 0
absl    !byte <$c71e,<$c6f6,<$c6ce,<$c6a6,<$c680,<$c65a          ; tail lines
        !byte <$ac17,<$ac0f,<$ac06,<$abd8,<$abb6,<$ab94,<$ab72,<$ab50,<$ab2e,<$ab1e,<$ab1a,<$ab0e,<$ab01,<$aafb,0
absh    !byte >$c71e,>$c6f6,>$c6ce,>$c6a6,>$c680,>$c65a
        !byte >$ac17,>$ac0f,>$ac06,>$abd8,>$abb6,>$ab94,>$ab72,>$ab50,>$ab2e,>$ab1e,>$ab1a,>$ab0e,>$ab01,>$aafb,0
absk    !byte 3,3,3,1,1,3
        !byte 1,0,2,3,3,3,3,3,3,3,3,4,2,0,3
toffl   !byte <$1e,<$45,<$6c,<$94,<$bc,<$e4,<$112,<$11b,<$123 ; points in a row
toffh   !byte >$1e,>$45,>$6c,>$94,>$bc,>$e4,>$112,>$11b,>$123
toffk   !byte 3,1,1,3,3,3,2,0,1
kc1     !byte 1,1,3,3,1                 ; where the insertion goes (bytes after P)
kc2     !byte 0,3,5,4,0                 ; which byte to change (0: none)
kv      !byte 0,8,8,$1a,0               ; A5->AD, A6->AE, EA->04
kb1     !byte 0,0,0,0,$ea               ; inserted: 04 00 / 00 / 00 / 00 / EA
kb2     !byte 4,0,0,0,0

; ---------------------------------------------------------------------------
; Part 4 ("PROUDLY PRESENTS", loaded at $2000-$2BFF, runs copied to $E000).
; Patched here, before it starts, in its $2000 image.
p4_src
!pseudopc P4 {
p4      ldx #p4blk_end-p4blk            ; NTSC line sync for the timer start
-       lda p4blk-1,x
        sta $20f7-1,x
        dex
        bne -
        lda #$00
        sta $2053                       ; "bit $d011 / bpl *" waits for line 256+:
        sta $20cf                       ; the loader's IRQ at line 255 covers all
                                        ; of 256-262 on NTSC. Skip both waits.
        lda #$40
        sta $2129                       ; stable-raster CIA timer: 63 -> 65 cycles
        lda #FRAME4
        sta $2145                       ; frame IRQ (music + next frame) at line
        sta $25f2                       ; $FA: on NTSC it would run into the
                                        ; sprite IRQ at line $31. Start it earlier
        lda #CONST4
        sta $250b                       ; jitter constant of the $E500 IRQ
        lda #$14
        sta $25cd                       ; side border loop: "nop $00" -> "nop $00,x"
                                        ; (+1 cycle: NTSC sprite DMA ends 1 earlier)
        ldx #p5blk_end-p5blk            ; part 5 hook 1 -> unused zero gap in
-       lda p5blk-1,x                   ; part 4's image (runs at $E700)
        sta $2700-1,x
        dex
        bne -
        ldx #p5bc_srcend-p5bc_src       ; hooks 2-4 -> stack page $0120 (dead part
-       lda HOLD-1,x                    ; 2 code; nothing writes $0120-$01C0 from
        sta P5B-1,x                     ; here to part 6. $0104-$011F is still
        dex                             ; live during part 3)
        bne -
        lda #<p5a
        sta $2625                       ; part 4 exit "jmp $2000" -> p5a
        lda #>p5a
        sta $2626
        jmp $2000

; Part 5 (C= logo -> rotating logo -> "commodore / CHRISTMAS DEMO 2026" text)
; hands over with jmp $2000 -> jmp $5400 -> jmp $2000. Each hook checks the
; next jump is the one expected, redirects it to the next hook, and goes on.
; The last one fixes the text part's raster IRQ at line 256+$2F = 303, which
; NTSC (lines 0-262) never reaches: the IRQ chain stops and so does the demo.
p5blk
!pseudopc $e700 {
p5a     lda $27cc                       ; C= logo part: "jmp $5400" at $27CC
        cmp #$4c
        bne +
        lda $27cd
        cmp #$00
        bne +
        lda $27ce
        cmp #$54
        bne +
        lda #<p5b
        sta $27cd
        lda #>p5b
        sta $27ce
+       jmp $2000
}
p5blk_end

; $E0F7-$E127: the line sync before the timer starts, 2 cycles more between
; its $D012 reads (65-cycle lines). The delay after it is dropped (the jitter
; constant takes its place).
p4blk
!pseudopc $e0f7 {
        ldy #$0a
-       dey
        bne -
        nop                             ; +2
        inx
        cpx $d012
        nop
        beq +
        nop
        bit $24
+       ldy #$09
-       dey
        bne -
        nop
        nop
        nop                             ; +2
        inx
        cpx $d012
        nop
        beq +
        bit $24
+       ldy #$0a
-       dey
        bne -
        nop                             ; +2
        inx
        cpx $d012
        bne +
+       !fill $e128-*-FILL4*2, $ea
        !fill FILL4*2, $04              ; "nop $04" (3 cycles) pairs
}
p4blk_end
}
p4_end
p5bc_src
!pseudopc P5B {
!macro p6fix .addr, .old, .new {        ; patch one byte if it is the original
        lda .addr
        cmp #.old
        bne +
        lda #.new
        sta .addr
+
}
!macro jfix .addr, .oldhi, .new {       ; "jmp $xx00"/"jsr $xx00" at .addr -> .new
        lda .addr+2
        cmp #.oldhi
        bne +
        lda .addr+1
        bne +
        lda #<.new
        sta .addr+1
        lda #>.new
        sta .addr+2
+
}
p5b     +jfix $570b, $20, p5c           ; rotating logo part: "jmp $2000" at $570B
        jmp $5400

p5c     +p6fix $221e, $2f, LINE5        ; text part: "lda #$2f / sta $d012"
        +jfix $2c01, $44, p6            ; (with $D011 bit 7 set); exit "jmp $4400"
        jmp $2000

; Part 6 (snowflakes, entry $4400): its stable IRQ at line $31 ($9880) uses
; CIA timer B set to 63 cycles at $5700, and its frame IRQ (music, frame
; counter) is at line 256+$1B = 283: set at $4603, in the code at $7076 that
; gets copied to $0576, and in the sprite IRQ chain the init generates.
p6      +p6fix $570f, $3e, $40          ; timer B latch: 63 -> 65 cycles
        lda #CONST6                     ; jitter constants (timer B) of the $9880
        sta $9889                       ; IRQ (orig $19) and of the two FLD
        lda #CONST6B                    ; routines at $9780/$9800 (orig $32).
        sta $9782                       ; Unchecked: the jump check above
        sta $9802                       ; already identified this part
        lda #$fb                        ; main loop exit at $0513 (copied from
        sta $7017                       ; $7013): "bpl $050b" -> "bpl $0513". It
                                        ; waits for a new frame, then for line
                                        ; 256+; the frame IRQ at 258 ends after
                                        ; 262 on NTSC, so wait for 256+ alone
        +p6fix $4604, $1b, LINE6        ; frame IRQ line (D011 bit 7 set)
        +p6fix $7077, $1b, LINE6        ; same, in the main loop's IRQ code
        +jfix $44ee, $57, p6b           ; init's "jsr $5700" (line sync, run after
        jmp $4400                       ; the sprite IRQ chain is generated)

p6b     +p6fix $96e3, $1b, LINE6        ; generated chain: last sprite IRQ
        jmp $5700
}
p5bc_srcend
}
blob3_end
; $1FBA-$1FFF: part 3 IRQ guard, staged (copied to $A8AE at part 3's start)
blob4_src
!pseudopc $1fba {
g3_src
!pseudopc G3 {
; The work after the raster code ($A931-$A9D5) can take longer than what is
; left of an NTSC frame. Let the next frame's IRQ interrupt it (CLI), with
; the registers it saved in zero page kept on the stack, and have that IRQ
; skip the work while the previous frame's is still running.
g3entry lda busy3
        bne g3skip
        inc busy3
        lda $16                         ; this IRQ's saved A, X, Y, $01: a nested
        pha                             ; IRQ will overwrite $16/$17/$18/$1c
        lda $17
        pha
        lda $18
        pha
        lda $1c
        pha
        cli
        ldx $83
        ldy $9c
        jmp $a935
g3skip  lda $1c
        sta $01
        lda $16
        ldx $17
        ldy $18
        rti
g3exit  pla                             ; no SEI here: a late IRQ would break the
        sta $01                         ; next frame's stable raster. An IRQ in
        pla                             ; between finds busy3 set and skips
        tay
        pla
        tax
        pla
        dec busy3
        rti
busy3   !byte 0
}
g3_end
blob4_end_pc
}
blob4_end

; ---------------------------------------------------------------------------
; Parts 7 on (plasma ending and later): a patch engine that counts loader
; calls and applies a table of byte patches after the call that brought the
; code in. Staged at STG by init, installed by the relocator at the end of
; part 3's init (load 1 is the first loader call after that). The table
; starts here and moves itself (at load 1) into small gaps of RAM that the
; demo never touches after that point (VICE memory maps, PAL, all 63 loads).
STG     = $d400
H1      = $10f6
H2      = $110a
blob5_src
!pseudopc STG {
install ldx #eng_e-eng                  ; engine core -> $0C06
-       lda core_stg-1,x
        sta ENG-1,x
        dex
        bne -
        ldx #wrap_e-WRAP                ; wrappers, counters, helpers -> $10CE
-       lda wrap_stg-1,x
        sta WRAP-1,x
        dex
        bne -
        jsr eng                         ; table entries for "load 1": move the
        lda #0                          ; table into its gaps now, while this RAM
        sta e_cnt                       ; is visible; count loads from here on
        lda #$4c                        ; loader entries -> wrappers
        sta $02d5
        sta $0232
        sta $02cf
        lda #<w2d5
        sta $02d6
        lda #>w2d5
        sta $02d7
        lda #<w232
        sta $0233
        lda #>w232
        sta $0234
        lda #<w2cf
        sta $02d0
        lda #>w2cf
        sta $02d1
        rts
core_stg
!source "engine.asm"
TABLE0
!binary "table0.bin"
blob5_end_pc
}
blob5_end
!if blob5_end-blob5_src > $300 { !error "blob5 over 3 pages" }
!if eng_e > $0c8f { !error "engine core reaches the music player at $0C8F" }
!if wrap_e > $1120 { !error "wrappers/helpers pass $111F (the table uses $1120-$1129)" }
!if blob_end_pc > $01c0 { !error "patch block overflows $01BF" }
!if blob3_end-blob3_src > $300 { !error "blob3 overflows $CF7F" }
!if p4_end-p4_src > $d1 { !error "part 4 patcher over $D1 bytes (tested size)" }
!if blob4_src < $1fba { } else { !warn "boot file reaches $1FBA (blob4 copy is upwards: ok)" }
!if P5B+p5bc_srcend-p5bc_src > $01c0 { !error "part 5/6 hooks reach $01C0" }
!if p5blk_end-p5blk > $99 { !error "part 5 hook 1 leaves the $E700 gap" }
!if blob4_end_pc > $2000 { !error "blob4 overflows $1FFF" }
!if blob2_end_pc > $0b00 { !error "one-shot block overflows $0AFF" }
