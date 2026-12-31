; Edge of Disgrace, side 1a, part 02 (checkerboard zoomer), NTSC version.
; What changes: 65 cycle lines, 180 lines instead of 196, all 52 columns as on PAL (real monitors show
; more than VICE's normal window), and the slow calculation runs behind the interrupts instead of having to end before the picture starts.
!cpu 6510
!to "p02.bin", plain
* = $a000
!bin "p02.org"
cnt=$9f3d
s20=$78                 ; the calculation's own copy of $20-$27
cf8=$80                 ; holds $f8: 3 cycles to load instead of 2
s28=$76
h28=$74
!macro op .a,.v { * = .a
 !byte .v }

VS=8                    ; the pattern starts 8 lines lower, so that the borders above and below are as on PAL. multiples of 8 only
+op $a093,$32           ; first interrupt: mid
+op $a04b,<jmid
+op $a3a7,$17           ; lines 48-54 must not fetch a text row: vertical scroll 7 there, 0 from mid on
+op $a08a,$32+VS        ; sprites 4-7: Y
+op $a08c,$32+VS
+op $a08e,$33+VS
+op $a090,$33+VS
* = $a015
 jsr setup               ; tables first, then our code moves over the table maker, then the 52 columns are generated
 jsr $a0b3
 jsr $a6e6
 jsr calc
 jsr present
* = $a28d
kernel ldx #2
- dex
 bne -
!ifndef KD { KD=2 }
!if KD&1 { lda $ea
 !fill (KD-3)/2,$ea } else { !fill KD/2,$ea }
 ldy #$e8
 ldx #$0d
 lda $29
 lsr
 bcs +
+ bcc k2
k1 nop
k1b nop
 lda cf8
 sta $d017
 lda $36
 sta $d016              ; opens the side border: starts on cycle 52
 sta $d018-$e8,y        ; 5 cycles
 stx $d011              ; write on cycle 64, the last one of the line. the sprite fetches then hold the CPU until cycle 11
 sty $d016              ; y=$e8: like $08 here. must come before the first character starts
 stx $d017
 lda $30,x
 tax
 lda $28
 adc $18,x              ; (carry set after a change of square: 1/256 line, doesn't show)
 sta $28
 bcc k1
 jmp k2b
k2 nop
k2b nop
 lda cf8
 sta $d017
 lda $37
 sta $d016              ; opens the side border: starts on cycle 52
 sta $d018-$e8,y        ; 5 cycles
 stx $d011              ; write on cycle 64, the last one of the line. the sprite fetches then hold the CPU until cycle 11
 sty $d016              ; y=$e8: like $08 here. must come before the first character starts
 stx $d017
 lda $30,x
 tax
 lda $28
 adc $18,x              ; (carry set after a change of square: 1/256 line, doesn't show)
 sta $28
 bcc k2
 jmp k1b
!if * > $a300 { !error "kernel" }
+op $a32a,<(TL)
+op $a32f,>(TL)
!ifndef SX { SX=$e8 }
+op $a08f,SX           ; left border sprite: negative X counts from 512 here, not from 504
+op $a350,$b5           ; + 1 cycle: the side border opens on this line too
* = $a36b
 jmp nmi2
* = $a37b
!ifndef ED { ED=2 }
fr ldx #$08
- dex
 bne -
!if ED&1 { lda $ea
 !fill (ED-3)/2,$ea } else { !fill ED/2,$ea }
 ldx #$18
 lda $a0b2
 stx $d011
 sta $d020
 sta $d021
 jmp frame
jmid=*
 jmp mid
flag = $a395
!if * > flag { !error "flag" }
* = flag
 !byte $20,0,0,$20,0,0,$20
* = $a3bd
 pha
 lda $a0b2
 sta $d020
 sta $d021
 lda #$60
 sta $d018
 lda #$3d
 sta $dd02
 lda #<jmid
 sta $fffe
 lda $a093
 sta $d012
 inc $d019
 lda $dc0d
 pla
 rti
!if * > $a400 { !error "irq0" }
* = $a421
!ifndef PD { PD=11 }
!if PD&1 { lda $ea
 !fill (PD-3)/2,$ea } else { !fill PD/2,$ea }
 lda $d012
 cmp $d012
 beq +
+ jmp kernel
* = $a432               ; old kernel, not used any more
mid pha
 lda #$10
 sta $d011
 lda #$2f+VS
 sta $d012
 lda #0
 sta $fffe
 inc $d019
 lda $dc0d
 pla
 rti
!if * > $a489 { !error "mid" }
+op $a712,$60           ; the step table is worked out by calc, not here
+op $a727,$60
+op $a740,$60
+op $a752,$60
* = $a85a
 !byte $2c              ; the counters move in frame, once per music call
* = $a8b8
 !byte 0
* = $af42                ; only here until setup has run: the generated code overwrites it
setup jsr $a1db
 ldx #0
- lda src,x
 sta $a1db,x
 inx
 cpx #srcend-src
 bne -
 lda #$60              ; the calculation ends here. the second half (tables to the picture) is started by present
 sta $afc1
 rts
src
!pseudopc $a1db {
frame lda $e1
 pha
 lda $e0
 pha
 lda $e2
 pha
 cli
 jsr $9000
 lda cnt
 cmp #5
 beq hold0              ; every sixth frame stands still, like the music
 jsr $a489
 lda flag
 bmi hold0
 jsr $a6e6
 inc $a827
 ldx $a870
 inx
 cpx #$e0
 bcc +
 ldx #0
+ stx $a870
 lda #0
 sta same
hold0 lda busy
 bne hold
 lda ready
 beq hold
 jsr present
hold lda h28
 sta $28
 lda h28+1
 sta $29
 !ifndef LL { LL=31+VS }
again lda busy
 ora same
 bne out
 inc busy
 jsr calc
 dec busy
 lda ready              ; finished with enough time left before the picture starts: show it now and go on with the next one
 beq out
 lda $d012
 cmp #LL
 bcc +
 cmp #230+VS
 bcc out
+ jsr present
 jmp hold
out pla
 tax
 pla
 tay
 pla
 rti
calc2 jsr $a828
 inc ready
 rts
busy !byte 0
ready !byte 0
same !byte 1
calc inc same
 lda #$f8
 sta cf8
 jsr $a755
 jsr $a871
 jmp calc2
present lda #0
 sta ready
 ldx #7
- lda s20,x
 sta $20,x
 dex
 bpl -
 lda s28
 jmp pres2
!if * > $a28d { !error "calc ",* }
}
srcend
!if * > $b2a9 { !error "src" }
* = $a39c               ; old end of the interrupt, not used any more
pres2 sta h28
 lda s28+1
 sta h28+1
 jmp $9f18              ; free bytes in the music part: LDA $19, LSR, JMP $AFC4
!if * > $a3a5 { !error "pres2" }
* = $a3e4
nmi2 lda #0
 sta $d017
 lda #$3c               ; blank screen in bank 0 below the picture: two bad lines fall there now
 sta $dd02
 lda #$88
 sta $d018
 lda #$a5
 sta $fffe
 lda #$fa
 sta $d012
 jmp $9f12              ; free bytes in the music part: LDA $DD0D, JMP $A37B
!if * > $a400 { !error "nmi2" }
!if fr != $a37b { !error "fr" }
