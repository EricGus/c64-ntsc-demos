#!/usr/bin/env python3
"""build.py ORIGINAL.prg OUT.prg : builds the NTSC version of Robot Brothers. Needs acme."""
import sys, subprocess, hashlib, os
here = os.path.dirname(os.path.abspath(__file__)); src, out = sys.argv[1:3]
d = bytearray(open(src, 'rb').read())
if hashlib.sha1(d).hexdigest() != 'b46749f67a11a629afbd1c4881ac553bebe97c93': sys.exit('not the known original')
subprocess.run(['acme', '-f', 'plain', '-o', here+'/fix.bin', '-l', here+'/fix.sym', here+'/fix.asm'], check=True)
S = {l.split()[0]: int(l.split('$')[1].split()[0], 16) for l in open(here+'/fix.sym') if '$' in l}
w = lambda n: [S[n] & 255, S[n] >> 8]
P = [ # address, old bytes, new bytes (in the unpacked program)
 (0x0818, [0x0e,0x19,0xd0], [0x20]+w('tick')),
 (0x0926, [0xa5,0x42,0xf0,0x27], [0x4c]+w('sprites')+[0xea]),
 (0x092a, [0xa9,0x4e], [0xa9,66]),                      # speech bytes per frame: 132 samples
 (0x0951, [0xa5,0x41,0xf0,0x07], [0x4c]+w('after')+[0xea]),
 (0x09ae, [0x20,0x80,0x70], [0xea]*3),                  # sprites are set earlier now
 (0x3f53, [0x8d,0xaf,0x09,0x8c,0xb0,0x09], [0x8d]+w('spcall')+[0x8c]+[(S['spcall']+1)&255, (S['spcall']+1)>>8]),  # the demo swaps this call's target for a while
 (0x0e48, [0xa9,0x64], [0xa9,88]),                      # speech bytes in advance
 (0x71d4, [0xa5,0x37,0x4a,0xb0,0x09], [0x4c]+w('scroll')+[0xea,0xea]),
 (0x410a, [0x7d], [0x81]),                              # sample timer: two lines
 (0x4114, [0x30], [0x31]),                              # and its first line
 (0x5073, [0x5b,0x35,0x30], [108,63,57]),               # length of the three phrases in frames
]
LO, HI, N = 0x1511, 0x1563, 82                          # note table: scaled at start, times 0.9634
code = open(here+'/fix.bin', 'rb').read()
part2, part1 = code[:S['partend']-0xfc0], code[0x3f90-0xfc0:]     # acme writes one block from the lowest address
P.append((0x3f8f, [0]*(len(part1)+1), [0]+list(part1))); P.append((0xfc0, [0]*len(part2), list(part2)))
if '--no-music' not in sys.argv: P.append((LO, None, 'notes'))
# payload: runs at $0400 after unpacking
un = open(here+'/unpacked.bin', 'rb').read()            # 64K right after unpacking, to check old bytes and to scale notes
blob = bytearray()
for a, old, new in P:
    if new == 'notes':
        v = [un[LO+i] | un[HI+i] << 8 for i in range(N)]; v = [round(x * 985248 / 1022727) for x in v]; new = [x & 255 for x in v] + [x >> 8 for x in v]
    else: assert list(un[a:a+len(old)]) == old, (hex(a), un[a:a+len(old)].hex())
    blob += bytes([len(new), a & 255, a >> 8]) + bytes(new)
blob += b'\0'
asm = here+'/apply.asm'
open(here+'/blob.bin', 'wb').write(blob)
open(asm, 'w').write('''; copied to $0400 by the changed end of the depacker's start, runs when everything is unpacked
	* = $bd12
	ldx #0
-	lda pay,x
	sta $0400,x
	lda pay+$100,x
	sta $0500,x
	inx
	bne -
	jmp $0200		; the original depacker
pay	!pseudopc $0400 {
w0	lda $d012		; the last raster line's low byte: $37 on PAL, $05/$06 on NTSC
w1	cmp $d012
	beq w1
	bmi w0
	cmp #$20
	bcs done		; PAL: everything stays as it is
	lda #<blob
	sta $fb
	lda #>blob
	sta $fc
next	ldy #0
	lda ($fb),y
	beq done
	tax
	iny
	lda ($fb),y
	sta to+1
	iny
	lda ($fb),y
	sta to+2
	lda #3
	jsr add
	ldy #0
-	lda ($fb),y
to	sta $ffff,y
	iny
	dex
	bne -
	tya
	jsr add
	jmp next
add	clc
	adc $fb
	sta $fb
	bcc +
	inc $fc
+	rts
done	jmp $4008
blob	!bin "%s/blob.bin"
	!if * > $0600 { !error "payload too long" }
	}
''' % here)
subprocess.run(['acme', '-f', 'plain', '-o', here+'/apply.bin', asm], check=True)
assert len(d) == 0xbd12-0x801+2 and d[-3:] == b'\x4c\x08\x40'
d[-3:] = b'\x4c\x00\x04'                                # end of depacker
o = 0xb33e-0x801+2; assert d[o:o+3] == b'\x4c\x00\x02'; d[o:o+3] = b'\x4c\x12\xbd'
d += open(here+'/apply.bin', 'rb').read(); open(out, 'wb').write(d); print(len(d), hashlib.sha1(d).hexdigest())
