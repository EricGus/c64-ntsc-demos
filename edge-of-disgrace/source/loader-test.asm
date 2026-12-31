!to "t.prg", cbm
* = $0801
!byte $0b,$08,0,0,$9e,$33,$33,$32,$38,0,0,0      ; SYS 3328
* = $0900
!bin "b09.bin",$400,$900
* = $0d00
 sei
 ldx #e-n
- lda src,x
 sta $0120,x
 dex
 bpl -
 lda #$ea
 sta $0bc8
 sta $0bc9
 lda #$4c
 sta $0bca
 lda #<n
 sta $0bcb
 lda #>n
 sta $0bcc
 cli
 jmp $0900
src
!pseudopc $0120 {
n ldx #8
 lda $dd00
 stx $dd00
 lsr
 lsr
 iny
 !fill D,$ea
 ldx #0
 eor $dd00
 stx $dd00
 lsr
 lsr
 nop
 !fill D,$ea
 ldx #8
 eor $dd00
 stx $dd00
 lsr
 lsr
 !fill D,$ea
 cpy $03eb
 sta m+1
 lda #$c0
 and $dd00
 sta $dd00
m ora #0
 jmp $03f9
e
}
