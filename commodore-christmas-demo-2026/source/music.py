# music.py ORIGINAL.d64 music.json : the tune (file 4) for NTSC, as blocks for static.py
#  Pitch: the SID is clocked 3.8% faster on NTSC, 64.6 cents sharp. All frequencies in the player's
#    tables are scaled by 985248/1022727: note table, slide steps and slide targets, and the
#    vibrato depths given as plain numbers (those relative to the note, bit 7 of $15C4, scale by themselves).
#  Speed: 60 calls a second instead of 50. Every sixth call does nothing: 49.86 calls a second.
# After this the demo no longer plays right on PAL; that is what the original is for.
import sys,json,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from bflib import *
D=open(sys.argv[1],'rb').read(); st=stream(D); la,ln,pos=files(D)[4]; r=unpack_file(st[pos:pos+ln],la); d,b=r[0],r[1]
R=985248/1022727; g=lambda a:b[a-d]; out={}
def pair(lo,hi,signed=False):
    v=g(lo)|g(hi)<<8
    if signed and v&0x8000: v-=65536
    n=round(v*R) or v; out[lo]=n&255; out[hi]=n>>8&255
for i in range(8,96): pair(0x1d93+i,0x1e13+i)      # notes 8-86 and 95 are used; the bytes of 96 and up hold patches
for i in range(1,20): pair(0x1564+i,0x1550+i)      # slide steps (odd) and target frequencies (even)
pair(0x1564+20,0x1550+20) if 0x1564+20<0x1579 else None
for y in range(15,40,3): pair(0x146d+y,0x146e+y,True)   # frequency sweeps: count, step
for i in range(15):                                 # vibrato depth per instrument
    if not g(0x15c4+i)&0x80 and g(0x160f+i): out[0x160f+i]=round(g(0x160f+i)*R)
def put(a,h):
    for i,x in enumerate(bytes.fromhex(h)): out[a+i]=x
put(0x146d,'ce8711 1006 a905 8d8711 60 4c8f0c')   # DEC count; BPL play; LDA #5; STA count; RTS; play JMP $0C8F
put(0x1187,'05')
put(0x1fb0,'6d'); put(0x1fb5,'14')                  # the init now points $0C03 at $146D
blk=[]
for a in sorted(out):
    if blk and blk[-1][0]+len(blk[-1][1])==a: blk[-1][1].append(out[a])
    else: blk.append([a,bytearray([out[a]])])
json.dump([[4,f'{a:04x}',bytes(x).hex()] for a,x in blk],open(sys.argv[2],'w')); print('music:',len(out),'bytes in',len(blk),'blocks')
