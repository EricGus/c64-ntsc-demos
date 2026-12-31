; Edge of Disgrace, part 2D ($0A00-$3FFF): logo and zooming scroller
; Each line of the scroller costs a whole line of processor time and the calculation about 9,700 cycles more. PAL's largest
; size (128 lines) leaves no room in an NTSC frame, so the height is scaled (16-84 lines); the width zooms as on PAL.
!cpu 6510
!to "p2d.bin",plain
!source "sync65.asm"
!ifdef K { } else { K = $23 }
!ifdef W { } else { W = 8 }
* = $0a00
!binary "p2d.org"
* = $0a6b
 !word boot                     ; was JSR $0E00, which boot goes on to
* = $0acf
 !word sync
* = $0b57
 !byte $e8                      ; sprite left of 0: 512 positions here, 504 on PAL
* = $0cf8
 lda zoom,x                     ; height: a table of its own
 sta $0a
 lda zoom+$80,x
; --- interrupt for the scroller's lines: was at $0F00. Every line takes two cycles more.
* = $0efb
kern pha
 lda 1
 pha
 lda #$35
 sta 1
 sec
 lda #K
 sbc $dc04
 and #7
 sta .sl+1
.sl bpl .sl2
.sl2 !byte $a9,$a9,$a9,$a9,$a9,$a9,$a5,$ea
 nop
 txa
 pha
 tya
 pha
 tsx
 stx .sp+1
 ldx #0
 txs
 lda #$ff
 sta $fffe
 sta $ffff
 lda $3ffe
 sta $3fff
 pha
 pla
 nop
 lda $d011
 ora #$70
 nop                            ; +2
 stx $d020
 sta $d011
 stx $d021
 lda #$f8
 sta $d018
 ldx #3
- dex
 bne -
 cmp ($e8,x)                    ; 6 cycles, was three NOPs
 lda $d011
 and #$17
 tax
 asl $d016
 nop                            ; +2
 lsr $d016
 asl $07                        ; 5 cycles, was LDA $00, NOP
 lda #$3d
 sta $dd02
 ldy #$18
; Y=$18: the indexed stores take one cycle more than the direct ones. One of the two extra cycles per line comes before
; the write that opens the side border, the other one after it: the sprite fetches start one cycle earlier than on PAL.
.a lda #0
 sta $d017
 lda #$f0
 sta $cfff,y                    ; $D017, +1
 pla
 beq .c
 asl $07                        ; 5 cycles, was NOP, BIT $00
 asl $d016
 sta $d000,y                    ; $D018, +1
 stx $d011
 sty $d016
 lda #$17
 !byte $cb,$ff
 pla
 beq .a
 bmi .d
 sbc #0
 sta $07
 nop
 bpl .b
.b lda #0
 sta $d017
 lda #$f8
 sta $cfff,y                    ; $D017, +1
 asl $d016
 sta $cffe,y                    ; $D016, +1
 stx $d011
 nop
 nop
 lda #$17
 !byte $cb,$ff
 !byte $ad,$07,$00
 beq .a
 dec $07
 nop
 nop
 bpl .b
.c nop
 lda #$3f
 asl $d016
 sta $dcea,y                    ; $DD02, +1
 stx $d011
 sty $d016
 lda #$17
 !byte $cb,$ff
 pla
 beq .a
 sbc #0
 sta $07
 nop
 nop
 bpl .b
.d and #$7f
 beq .e
 sbc #0
 sta $07
 lda #0
 sta $d017
 lda #$f8
 sta $cfff,y                    ; $D017, +1
 asl $d016
 sta $cffe,y                    ; $D016, +1
 stx $d011
 nop
 nop
 lda #$17
 !byte $cb,$ff
 nop
 !byte $ad,$07,$00
 bpl .d
.e lda #0
 sta $d017
 lda #$17
 !byte $cb,$9a
 asl $07                        ; +1
 lda #$3c
 asl $d016
 sta $dcea,y                    ; $DD02, +1
 stx $d011
 sty $d016
.sp ldx #0
 txs
 lda $d012
 adc #5                         ; C=1 from ASL $D016
 sta $d012
 lda #$d9
 sta $fffe
 lda #$10
 sta $ffff
 inc $d019
 lda $dc0d
 ldx #W
- dex
 bne -
 stx $3fff
 lda #4
 sta $d021
 lda $d011
 and #$1f
 ldx #4
 bit $ea
 stx $d020
 sta $d011
!if .e > $0fff { !error "page" }
!if .a < $0f00 { !error "page" }
!if * > $1052 { !error "kernel ", * }
!fill $1052-*,$ea
 cli
* = $106a
 jmp sched
* = $111b
 lda cphase                     ; the size the picture was calculated for
* = $1074
 nop                            ; was JSR $111B
 nop
 nop
* = $1085
 jmp fin                        ; was STA $1486
* = $10ba
 !byte <kern
* = $10bf
 !byte >kern
* = $14e9                       ; free
boot ldx #0                     ; $2F00: the original table, not needed any more
- lda src,x
 sta $2f00,x
 inx
 bne -
 jmp $0e00
!if * > $1500 { !error "boot" }
zoom !binary "zoom12.bin"       ; $1500-$1EFF is filled with tables later
src
!pseudopc $2f00 {
; one step per music call: when the player leaves out a call, the scroller waits too
; The display counts down the position ($111A) while it is used, so $111B has to set it in every frame.
sched lda $9f3d
 cmp #5
 beq .wait
 lda busy
 bne .late                      ; the last calculation is still running: go on with it, make up for the step later
.step inc busy
 lda $1486
 sta cphase
 jsr $13e2
 jsr $111b                      ; position and height first: they have to be ready by line $6B, the picture itself not
 jmp $106d
.late inc debt
 bne .same
.wait lda busy
 bne .same
 lda debt
 beq .same
 dec debt
 jmp .step
.same jsr $111b
 jmp $1088
fin sta $1486
 dec busy
 jmp $1088
busy !byte 0
debt !byte 0
cphase !byte $89
sync +sync65 $fb
!if * > $3000 { !error "2F00" }
}
