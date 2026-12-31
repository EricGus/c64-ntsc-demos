"""musictest.py : test disks for the cantina tune (disk 2). A = pitch corrected; B = pitch and speed corrected.
Pitch: the SID runs at 1022727 Hz on NTSC instead of 985248, so notes and slides are scaled by 985248/1022727.
Speed: the player skips every sixth call: 59.83 * 5/6 = 49.86 calls a second (PAL 50.12)."""
import copy,build,patches
R=985248/1022727
def table(f,lo,hi,n):
    s,o=build.raw(2,f); L=bytes(o[lo-s:lo-s+n]); H=bytes(o[hi-s:hi-s+n]); v=[round((a|b<<8)*R) for a,b in zip(L,H)]
    return [(lo,L,bytes(x&255 for x in v)),(hi,H,bytes(x>>8 for x in v))]
A=copy.deepcopy(patches.P)
A.setdefault((2,0),[]).extend(table(0,0x12EC,0x134C,96)+table(0,0x15D7,0x15E7,15))      # cantina tune
def vib(f,a,n):                      # pairs: speed, depth
    s,o=build.raw(2,f); v=bytes(o[a-s:a-s+2*n]); return [(a,v,bytes(round(x*R) if k&1 else x for k,x in enumerate(v)))]
A[(2,0)].extend(vib(0,0x15B7,16))
A.setdefault((2,1),[]).extend(table(1,0x3631,0x3691,96))                                # jingle before it
B=copy.deepcopy(A)
B[(2,0)].append((0x0C94,'20e60cad900c8d15d4ad910c8d16d4ad920c8d17d4ad930c8d18d4',
  'ce9f0c1007a9058d9f0c6005'    # DEC count / BPL play / LDA #5 / STA count / RTS / count (never run into)
  '20e60c'                      # play: JSR $0CE6
  'a203bd900c9d15d4ca10f7ea'))  # the four filter and volume writes as a loop: makes the room
if __name__=='__main__':
    build.build('out/mA',A); build.build('out/mB',B)
