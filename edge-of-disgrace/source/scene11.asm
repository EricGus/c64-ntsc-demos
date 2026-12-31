; Edge of Disgrace, part 25 ($A000-$CFBF, copied to $1800-$47BF): checkerboard floor
!cpu 6510
!to "p25.bin",plain
O = $a000-$1800
* = $a000
!binary "p25.org"
* = $1837+O
 lda ($fc),y                    ; 5 cycles instead of 3: compares at the end of a 65-cycle line
* = $182b+O
 nop                            ; was INC $D020: two cycles more per line until the second interrupt
 nop
 nop
* = $1843+O
 sta $d018,x                    ; X=0: one cycle more, for the interrupt three lines later (3*65+1 = 28*7, the wait loops' step)
; the delays and the display code are set by floor11.py, which runs after this file
; --- music: the tune at $9000 calls the NTSC player itself; when that leaves out a call, the movement waits too.
;     The drawing routines change colors and sprites on the way down, so the calculation that sets them up runs every frame.
LINE = $90                      ; first interrupt, was $8D: the frame is 49 lines shorter, the calculation needs the time
* = $191c+O
 !byte LINE
* = $185d+O
!pseudopc $185d {
 ldx #$f8                       ; sprite pointers $F8-$FF, here in the time until line $FB (was: at the end)
- txa
 sta $8700,x
 inx
 bne -
- lda $d012
 cmp #$fb
 bne -
 lda #$10
 sta $d018
 lda #$3e
 sta $dd02
 lda #$5b
 sta $d011
 jsr mus
 beq +                          ; no music this frame: no movement
 jsr $19a4
 jsr $1973
+ jsr calc
 beq skp                        ; nor any progress
prog jsr $20f2
 jsr $203c
 inc $8e
 bne skp
 inc $8f
skp lda #$94
 jsr $2924
 nop
 clc
 lda #LINE
 sta $d012
 lda #$0b
 sta $fffe
 inc $d019                      ; (a second read of $DC0D left out: timer interrupts are off)
 !if * != $18ac { !error "frame handler: ",* }
}
* = $1974+O                      ; $1973 is a switch (NOP or RTS) and stays
!pseudopc $1974 {
 lda #0
 sta $1807
 sta $1808
 dec $1809
 bpl +
 lda #$0f
 sta $1809
 dec $180a
 bne +
 lda #$0b
 sta $180a
+ rts
calc
 jsr $19e2
chk lda $9f3d                   ; 5 = music call left out
 cmp #5
 rts
 !if * > $19a4 { !error "movement: ",* }
}
* = $19cf+O                      ; room of the other movement's last three instructions
!pseudopc $19cf {
 jmp $19d8
mus jsr $9000
 jmp chk
 !if * != $19d8 { !error "music: ",* }
}
; --- colors of the seven rows: 1725 cycles in the original, half of that here
* = $2003+O
!pseudopc $2003 {
 ldx $180a
 ldy #0
 clc
 jsr rowset
 ldy $1808
 ldx #$100-11
-
rows
 !for .j,7 { !set .i=.j-1
 lda $5700,y
 sta+1 (.i*$10+$10+11) & $ff,x  ; wraps inside the zero page
 }
 iny
 inx
 bne -
 sec                            ; the sprite positions subtract without SEC
 rts
 !if * > $203c { !error "rows: ",* }
}
* = $43e8+O                      ; 16 bytes behind the screen
!pseudopc $43e8 {
rowset
- lda $290f,x                   ; start of this row's colors
 sta rows+1,y
 inx
 tya
 adc #5                         ; carry is clear: CLC before the call, then CPY
 tay
 cpy #7*5
 bne -
 rts
 !if * > $43f8 { !error "rowset: ",* }
}
; --- fade: eleven columns, half of them in one step, half in the next (was: all in every second step)
* = $20fc+O
!pseudopc $20fc {
tog lda #0
 eor #1
 sta tog+1
 tay
fsw nop                         ; switch, RTS when the fade is done
fcol ldx #0
 tya
 beq half2
 !for .j,5 { !set .i=.j-1
 lda $a700+.i*22,x
 jsr $21f7
 sta $5700+.i*22,x
 }
 rts
half2
 !for .j,6 { !set .i=.j+4
 lda $a700+.i*22,x
 jsr $21f7
 sta $5700+.i*22,x
 }
 nop
 !if * != $216f { !error "fade: ",* }
}
* = $217e+O
 inc fcol+1
 lda fcol+1
* = $218a+O
 sta fsw
* = $219e+O
 sta fcol+1
* = $21b5+O
 sta fsw
; --- the three copy loops count up to 0
* = $1bdf+O
 !byte $e2
* = $1be4+O
 !word $420d-$e2
* = $1bea+O
 !word $4235-$e2
* = $1bf0+O
 !word $425d-$e2
* = $1bf6+O
 !word $4285-$e2
* = $1bfc+O
 !word $42ad-$e2
* = $1c02+O
 !word $42d5-$e2
* = $1c08+O
 !word $46fd-$e2
* = $1c0e+O
 !word $4725-$e2
* = $1c14+O
 !word $474d-$e2
* = $1c1a+O
 !word $4775-$e2
* = $1c20+O
 !word $479d-$e2
* = $1c26+O
 !word $43c5-$e2
* = $1c2a+O
 !byte $d0,$b4,$ea,$ea
* = $1c36+O
 !byte $e2
* = $1c3b+O
 !word $820d-$e2
* = $1c41+O
 !word $8235-$e2
* = $1c47+O
 !word $825d-$e2
* = $1c4d+O
 !word $8285-$e2
* = $1c53+O
 !word $82ad-$e2
* = $1c59+O
 !word $82d5-$e2
* = $1c5f+O
 !word $86fd-$e2
* = $1c65+O
 !word $8725-$e2
* = $1c6b+O
 !word $874d-$e2
* = $1c71+O
 !word $8775-$e2
* = $1c77+O
 !word $879d-$e2
* = $1c7d+O
 !word $83c5-$e2
* = $1c81+O
 !byte $d0,$b4,$ea,$ea
* = $1c89+O
 !byte $e2
* = $1c8e+O
 !word $c20d-$e2
* = $1c94+O
 !word $c235-$e2
* = $1c9a+O
 !word $c25d-$e2
* = $1ca0+O
 !word $c285-$e2
* = $1ca6+O
 !word $c2ad-$e2
* = $1cac+O
 !word $c2d5-$e2
* = $1cb2+O
 !word $c6fd-$e2
* = $1cb8+O
 !word $c725-$e2
* = $1cbe+O
 !word $c74d-$e2
* = $1cc4+O
 !word $c775-$e2
* = $1cca+O
 !word $c79d-$e2
* = $1cd0+O
 !word $c3c5-$e2
* = $1cd4+O
 !byte $d0,$b4,$ea,$ea
; --- first row's colors: 37 cycles less (the variants in floor11.py need them)
* = $1cdb+O
 ldx $180a
 lda $290e,x
 clc
 adc $1808
 tax                            ; the color table is 242 bytes long, no page is crossed
 lda $5700,x
 sta $d02c
 lda $5701,x
 sta $d022
 lda $5702,x
 sta $d027
 lda $5703,x
 sta $d02e
 sta $d023
 lda $5704,x
 sta $d028
 lda $5705,x
 sta $d021
 lda $5706,x
 sta $d029
 lda $5707,x
 sta $d024
 lda $5708,x
 sta $d02a
 lda $5709,x
 sta $d02d
 lda $570a,x
 sta $d02b
 !byte $ea,$ea,$ea          ; floor11.py puts a JMP here
