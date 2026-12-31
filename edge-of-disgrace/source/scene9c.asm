; Edge of Disgrace, part 1C ($0800-$0F1F): plasma in the two windows. NTSC:
; every group of four raster lines of the display code gets eight or nine cycles more (127 instead of 122 bytes), two or
; three at the end of each line; the 320 bytes for that come from the interrupt code, which moves from $0E00 to $AE00
!cpu 6510
!to "p1c.bin",plain
* = $0800
!binary "p1c.org"
D1 = $0dc1                      ; display code, first and second picture
D2 = D1+32*127+1
!if D2+32*127 != $2d82 { !error "display code" }
* = $0800
 jsr prep
* = $0819                       ; interrupt page
 lda #>irqs
* = $0861
 sta flip+1
* = $0896                       ; start of the display code
 lda #<D1
* = $089a
 lda #>D1
* = $08a3
 lda #<D2
* = $08a7
 lda #>D2
* = $08b0
 lda #<D1
* = $08b4
 lda #>D1
* = $08c5
 lda #<D2
* = $08c9
 lda #>D2
* = $08f3
 ldy #$7e
 lda tab1,y
* = $0913
 ldy #1
* = $0917
 ldy #7
* = $091b
 ldy #12
* = $091f
 ldy #17
* = $0925
 ldy #$7e
 lda tab2,y
* = $0940
 ldy #$7e
 lda tab1,y
* = $095e
 ldy #$22
* = $097c
 ldy #$41
* = $0981
 ldy #$46
* = $0996
 lda #$7f
* = $09bd
 lda #$fe
* = $0a3a
 lda #$7f
* = $0a5a
 sbc #$e0
* = $0a5e+2
 sbc #$0f
* = $0ae5
 lda #$7f
* = $0b1c                       ; places of the operands in a group
 !byte $04,$09,$0e,$13,$18,$1d,$2f,$34,$39,$3e
 !byte $01,$07,$0c,$11,$16,$1b,$2d,$32,$37,$3c
 !byte $4a,$50,$55,$5a,$5f,$64,$69,$6e,$75,$48
tab1
 !binary "p1c.org",2,$33a
 nop
 !binary "p1c.org",$23,$33c
 nop
 !binary "p1c.org",$27,$35f
 nop
 !binary "p1c.org",$23,$386
 bit $ea
 !binary "p1c.org",$0b,$3a9
!if *-tab1 != 127 { !error "tab1" }
tab2
 !binary "p1c.org",2,$3b4
 nop
 !binary "p1c.org",$23,$3b6
 nop
 !binary "p1c.org",$27,$3d9
 nop
 !binary "p1c.org",$23,$400
 bit $ea
 !binary "p1c.org",$0b,$423
!if * > $0c58 { !error "tables" }
* = $09cf
 lda tmpl,y
* = $0a6c
 lda tmpl,y
* = $0e00
img
!pseudopc $ae00 {
irqs jmp low                    ; line 252
  jmp irq2                       ; line 48
!if * != $ae06 { !error "irqs" }
 sty $e0                        ; line 109
 sta $e1
 stx $e2
 lda #<second
 sta $fffe
 inc $d012
 inc $d019
 tsx
 cli
 !fill 9,$ea                     ; four fewer: the operands below keep their low bytes
- jmp -
second txs
 nop                            ; +2
 ldx #5
- dex
 bne -
 lda $d012
 cmp $d012
 beq +
+ lda #$a8
 sta $d004
 lda #$b0
 sta $d006
 lda #$b8
 sta $d008
 lda #$c0
 sta $d00a
 lda #$c8
 sta $d00c
 lda #$d0
 sta $d00e
 nop                            ; +4
 nop
 ldx #$0c
- dex
 bne -
 nop                            ; +2
 ldx #0                         ; one cycle less than LDX $00: the first $D017 write must come by cycle 54
 lda #$18
 sta $d018
 lda #$3f
 sta $dd02
 lda $0e
!if * != $ae68 { !error "flip" }
flip eor #0
 ora #$f7
 sta $0e
 jsr which
 ldx #$10                       ; +5
- dex
 bne -
 nop
 bit $ea                        ; +1
 lda #<irqs
 sta $fffe
 lda #$fc
 sta $d012
 inc $d019
 lda $dc0d
 cli
 lda #0
 sta $d029
 sta $d02a
 sta $d02b
 sta $d02c
 sta $d02d
 nop                            ; +2
 sta $d02e
 lda #$98
 sta $d018
 lda #$3e
 sta $d011
 lda #$3b
 nop                            ; +2
 sta $d011
 jsr $9000
 ldy $e0
 lda $e1
 ldx $e2
 rti
low pha
 lda #<(irqs+3)
 sta $fffe
 lda #$30
 sta $d012
 inc $d019
 lda $dc0d
 sec
 lda #3
- sbc #1
 bcs -
 lda #$0a
 sta $d020
 pla
 rti
irq2 pha
 lda #6
 sta $fffe
 lda #$6d
 sta $d012
 inc $d019
 lda $dc0d
 lda #$3e
 sta $dd02
 lda #$b8
 sta $d018
 nop
 nop
 nop
 nop
 lda #0
 sta $d020
 pla
 rti
!if * > $af00 { !error "irqs" }
!fill $af00-*,0
tmpl                            ; pattern of the calculation code
 !binary "p1c.org",42,$42e
start jsr $0896                 ; writes the display code, also over this file from $0DC1 on
 ldx #5
- lda jumps,x
 sta which,x
 dex
 bpl -
 lda #>irqs                     ; the main loop ($B800) changes operands in the interrupt code
 sta $b80e
 sta $b81d
 sta $b886
 lda #$9d                       ; first group only: STA $D017,X (X is 0 there), one cycle longer
 sta D1+$27
 sta D2+$27
 rts
jumps jmp D1
 jmp D2
irqe
}
prep ldx #0
- lda img,x
 sta irqs,x
 lda img+(irqe-irqs-$100),x
 sta irqs+(irqe-irqs-$100),x
 inx
 bne -
 jmp start
!if * > $0fa0 { !error "end" }
!fill $0fa0-*,0
which = $08fb                   ; low bytes as in the original: the main loop sets them
