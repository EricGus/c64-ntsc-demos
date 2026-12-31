; Edge of Disgrace, part 17 ($8000-$8BFF): black outline that draws itself. NTSC:
; 65-cycle lines; each movement is calculated one step ahead, behind the interrupts
!cpu 6510
!to "p17.bin",plain
music=$9000
still=$9f3d                ; 5: this music call was skipped
state=$0f
erase=$8565
sline=$8294                ; interrupt line, sprite line and length of the picture
move=$8429
oldp=$8164                 ; once-only setup code lies here: lines as last drawn, 5 x 5 bytes
oldt=oldp+25               ; upper and lower end of the uprights
oldb=oldp+30
due=oldp+35                ; steps the music is ahead
ready=oldp+36              ; the next step is calculated
done=oldp+37               ; last step is on screen
* = $8000
!binary "p17.org"
* = $8720
!fill $8c00-$8720,0

* = $8018                  ; wait until the last step is drawn
 lda done
 beq $8018
 rts
fin sta $d010
 jsr move
 inc ready
 rts
!if * > $802a { !error "fin" }

* = $8035                  ; was: switch the calls in the interrupt on
 lda #0
 sta done
 sta due
 sta ready
* = $80c3
 jmp fin

* = $8233                  ; start of the line loop, one pass more here and 2 cycles more below
 ldx #9
- dex
 bne -
 lda $d012
 cmp $d012
 beq +
+ ldx #14
- dex
 bne -
 lda #0
!if * != $8247 { !error "sync" }   ; ldx #first line, written by sline

* = $8249                  ; 12 cycles as before; the pair changes nothing. No scratch byte:
 inc $8867,x               ; the loop may interrupt the drawing
 nop
 lda $00
!if * != $824f { !error "loop1" }
* = $825b                  ; 11 cycles instead of 9
 dec $8867,x
 nop
 nop
!if * != $8260 { !error "loop" }

* = $826a
 lda #$3b                  ; at once: the text rows below go on as usual
 sta $d011
 jsr music
 jmp tail
fresh !byte 0              ; a picture went by while the step was still being calculated
!if * > $8279 { !error "after the picture" }
* = $80d1                  ; unused sprite positions: rest of leave
leave2 pla
 tay
 pla
 tax
 pla
 rti
back=$8279

* = $82f0                  ; the picture ends right after its last line, not on a full row; all white below
 adc #3
 ora #1                    ; odd: else $d011 would be written in the first line of a text row (extra fetch)
 sta $8267
 rts

; erase what was drawn, not what is next
* = $856f
 !word oldt
* = $8575
 !word oldb
* = $8585
 !word oldp
* = $858a
 !word oldp+5
* = $858f
 !word oldp+10
* = $8594
 !word oldp+15
* = $8599
 !word oldp+20

* = $85a5                  ; erasing goes on into drawing
 nop
 ldx #4                  ; draw, and remember
dr stx $0e
 lda $830e,x
 sta $14
 sta oldp,x
 lda $8313,x
 sta $10
 sta oldp+5,x
 lda $8318,x
 sta $11
 sta oldp+10,x
 lda $831d,x
 sta $12
 sta oldp+15,x
 lda $8322,x
 sta $13
 sta oldp+20,x
 jsr $8619
 ldx $0e
 dex
 bpl dr
 jmp draw2
out ldx $d001             ; no step: same interrupt line again (it was raised by one)
 dex
 dex
 stx $d012
 jmp back
!if * > $85e8 { !error "draw" }

* = $8ab2
tail lda still
 cmp #5
 beq +
 inc due
+ lda due
 beq +
 lda done
 bne +
 lda ready
 bne go
 inc fresh
+ jmp out
go lda #$04               ; the rest runs behind the next interrupts
 sta $fffe
 inc $d019
 lda $dc0d
 lda $e1
 pha
 lda $e2
 pha
 lda $e0
 pha
 lda $e3
 pha
 cli
 jmp step
late lda fresh             ; a picture went by meanwhile: do its step now
 beq +
 lda $d012                 ; but only if it can end before the next picture:
 adc #4                    ; between line 200 and 252 (carry: one line more or less)
 cmp #200
 bcc +
 jmp step
+ jmp leave
!if * > $8b00 { !error "tail" }

* = $8bb8
draw2 ldx #4
- lda $8304,x
 sta $10
 lda $8309,x
 sta $11
 lda $82fa,x
 sta $14
 sta oldt,x
 lda $82ff,x
 sta $15
 sta oldb,x
 jsr $85e8
 dex
 bpl -
 jmp sline
step lsr ready             ; 0
 lsr fresh                 ; 0
 dec due
 jsr erase                 ; erase, draw, interrupt line
 ldx state
 inx
 bne +
 inc done
+ jsr move                 ; next step
 inc ready
 jmp late
leave pla                  ; end of an interrupt that calculated a step
 sta $01
 jmp leave2
!if * > $8c00 { !error "step" }
