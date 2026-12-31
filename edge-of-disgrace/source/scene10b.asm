; Edge of Disgrace, part 20 ($0A00-$11B6): two portraits, color memory rewritten twice per text row.
; NTSC: 65 cycles per line; the rows that are still black aren't drawn, which frees their time for loading;
; one step of the wipe for every music call; what doesn't fit into the border is done in the next frame
!cpu 6510
!ifndef VAR { !to "p20.bin",plain }
N = $1c0                        ; the generated code moves up by this much
G = $11b7+N                     ; display code, 324 bytes per text row
skipped = $9f3d                 ; 5: the last music call was left out
tune = $9f33                    ; high byte of the current tune
glo = $e600
ghi = glo+24
rlo = ghi+24
rhi = rlo+50
rof = rhi+50
state = $1074
hold = $1075
off = $11b6
bcol = $11b5
!ifndef xTW { xTW = 38 }
!ifndef xD1 { xD1 = 5 }
!ifndef xD2 { xD2 = 3 }
!ifndef xD3 { xD3 = 20 }
!ifndef xD4 { xD4 = 63 }
!ifndef xTMR { xTMR = $55 }
!ifndef xHOLD { xHOLD = $f0 }
!ifndef xLATE { xLATE = 23 }
* = $0a00
!binary "p20.org"
!fill N,0
!macro w .n {                   ; .n cycles, keeps all registers
 !if .n & 1 { bit $02
  !fill (.n-3)/2,$ea } else { !fill .n/2,$ea } }

; ---- the generator: moved code, longer padding, only the 34 visible columns
* = $0a7f
 !word tables
* = $0b4f
 !byte <G
* = $0b53
 !byte >G
* = $0b73
 !byte <($315c+N)
* = $0b77
 !byte >($315c+N)
* = $0b84
 sta $457a+N,x
* = $0b89
 sta $45ac+N,x
* = $0c99
 sta $457b+N,x
* = $0c9e
 sta $45ad+N,x
* = $0c0c
 jsr pad9
 !fill 6,$ea
* = $0d21
 jsr pad12
 !fill 6,$ea
* = $0df6
 !byte 3
* = $0e29
 !byte $25

; ---- interrupts
* = $0f36
 jmp second
topirq pha                         ; line 48, only when the first rows aren't drawn: background black
 inc $01
 +w xTW
 lda #0
 sta $d021
 lda #<$0f09
 sta $fffe
tline lda #0
 sta $d012
 inc $d019
 lda $dc0d
 dec $01
 pla
 rti
* = $0fcc
 !byte $15                      ; black line at the bottom ends in the side border
* = $0ffb
 jmp line0
* = $1028
 !fill 9,$ea                    ; colors are set after the color memory, in the blanking
* = $1060
 jmp colors

* = $1076
second txs
 ldx kcur
 bne far
 ldx #$81
 stx $dd0d
 ldx $dd0d
 ldx #<$0f03
 stx $fffe
 ldx #$fa
 stx $d012
 ldx $dc0d
 +w xD1
 ldx $d012                      ; a late interrupt is caught by the sprite fetch here
 cpx $d012
 beq *+2
 ldx #$19
 stx $dd0e
 +w xD2
sw ldx G                        ; JSR while there's a picture
 jmp common
far ldx #<$0f03                 ; no sprites here: the end of the line decides
 stx $fffe
 ldx #$fa
 stx $d012
 ldx $dc0d
 +w xD3
 ldx $d012
 cpx $d012
 beq *+2
 +w xD4
fjmp jsr G
common ldx #$3b
 stx $d011
 inc $d019
 sty $e0
 sta $e1
 cli
 jsr $9f20                      ; music
- lda $d012                     ; without music this is over before the timer interrupt of line 48,
 and #$fe                       ; which needs the I/O area
 cmp #$2e
 beq -
 lda $d012
 cmp #$30
 beq -
 jsr step
 lda $ff                        ; the tune changes twice
 ldy $fe
 cmp #$30
 bne +
 cpy #$a0
 bne +
 lda #$e0
 sta tune
+ cmp #$34
 bne +
 cpy #$c0
 bne +
 lda #$90
 sta tune
+
 lda $e3
 sta $01
 ldy $e0
 lda $e1
 ldx $e2
 rti
line0 lda #xTMR
 sta $dd04
 lda #0
 sta $dd05
 lda kreq
 sta kcur
 beq +
 txa
 pha
 lda $01                        ; the loader runs with the ROM on, the tables are below it
 pha
 lda #$35
 sta $01
 ldx kcur
 lda glo-1,x
 sta fjmp+1
 lda ghi-1,x
 sta fjmp+2
 pla
 sta $01
 txa
 asl
 asl
 asl
 adc #$2d
 sta tline+1
 pla
 tax
 lda #<topirq
 sta $fffe
 lda #48
 bne ++
+ lda #<$0f09
 sta $fffe
 lda #$2d
++ sta $d012
 inc $d019
 lda $dc0d
 dec $01
 pla
 rti
colors lda bcol
 sta $d020
 sta $d021
 sta $d026
 pla
 tay
 pla
 tax
 rts

end1
* = $11b7
step dec $01
 jsr step2
 inc $01
r rts
step2 ldx state
 beq r
 lda skipped                    ; every music call makes one step due
 cmp #5
 beq loop
 inc due
loop lda cnt                    ; rest of the last step first
 beq +
 jsr units
 lda cnt
 bne r
+ lda due
 beq r
 dec due
 jsr act
 jmp loop
act ldx state
 dex
 bne +
 lda #$20                       ; 1: display on
 sta sw
 lda #24
 sta kreq
 inc state
 rts
+ dex
 bne +
 lda pos                        ; 2: wipe in
 inc pos
 cmp #$d4
 bne draw
 stx hold                       ; X=0
 inc state
 bne draw
+ dex
 bne +
 lda hold                       ; 3: the picture stands; takes all steps that are due at once
 sec
 adc due
 sta hold
 stx due                        ; X=0
 cmp #xHOLD
 bcc r
 inc state
 rts
+ dex
 bne +
 dec pos                        ; 4: wipe out
 lda pos
 bne draw
 inc state
 bne draw
+ lda #$ae                      ; 5: display off
 sta sw
 dex
 stx kreq                       ; X=0
 stx due
 lda kcur                       ; the main program goes on when the interrupt is back at line 46: its setup starts
 bne ++                         ; another long interrupt, which leaves no time for a music call begun at line 248
 dex
 stx off
++ rts
draw tay                        ; prepares one step at position A: up to four half rows
 and #3
 sta ph
 tya
 lsr
 lsr
 eor #$ff
 clc
 adc #50
 sta hh
 tya                            ; first row to draw, 8 steps ahead
 clc
 adc #7
 lsr
 lsr
 eor #$ff
 clc
 adc #50
 bpl +
 lda #0
+ lsr
 sta kreq
 lda #4
 sta cnt
 rts
units lda kreq                  ; draws them as long as there's time before the picture
 cmp kcur
 bcc +
 lda kcur
+ asl
 asl
 asl
 adc #xLATE
 sta late+1
unit inc $01
 lda $d012
 dec $01
 cmp #240
 bcs +
late cmp #0
 bcs done
+ ldx hh
 cpx #50
 bcs +
 lda ph
 sta u1+1
 ora #$80
 sta $05
 lda #0
 sta $04
 lda $457a+N,x
 sta u2+1
 lda $45ac+N,x
 sta u2+2
 lda rlo,x
 sta u3+1
 lda rhi,x
 sta u3+2
 ldy rof,x
u1 ldx #0
u2 jsr u2                       ; colors of the half row
 tya
 tax
u3 jsr u3                       ; its 34 characters
+ inc hh
 lda ph
 clc
 adc #4
 sta ph
 dec cnt
 bne unit
done rts
pad9 ldy #8
 !byte $2c
pad12 ldy #11
 cpy #8
 bne +
- lda t9,y
 sta ($04),y
 dey
 bpl -
 rts
+
- lda t12,y
 sta ($04),y
 dey
 bpl -
 rts
t9 !byte $c1,$f2,$c1,$f2,$c1,$f2,$c1,$f2,$ea                 ; CMP ($F2,X), X=$0F: 6 cycles in 2 bytes
t12 !byte $c1,$f2,$c1,$f2,$c1,$f2,$c1,$f2,$ea,$ea,$ea,$ea
pos !byte 0
kreq !byte 0
kcur !byte 0
due !byte 0
hh !byte 0
ph !byte 0
cnt !byte 0
tables ldx #0                   ; start of each text row's display code
 ldy #>(G+324)
 lda #<(G+324)
- sta glo,x
 pha
 tya
 sta ghi,x
 pla
 clc
 adc #<324
 bcc +
 iny
+ iny
 inx
 cpx #24
 bne -
 ldx #0                         ; half row -> routine at $D000 (8 of them) and offset in it
 ldy #0
-- lda #0
- sta rof,x
 sta rof+1,x
 pha
 lda $0e69,y
 sta rlo,x
 lda $0e6d,y
 sta rlo+1,x
 lda $0e71,y
 sta rhi,x
 lda $0e75,y
 sta rhi+1,x
 pla
 inx
 inx
 cpx #50
 bcs +
 adc #40
 cmp #240
 bne -
 cpy #3                         ; the last group has seven rows
 beq -
 iny
 bne --
+ jmp $0b4e
endcode

