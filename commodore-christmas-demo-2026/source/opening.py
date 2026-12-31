# opening.py ORIGINAL.d64 opening.json : the short tune over the first Commodore logo (files 0 and 1), as blocks for static.py
#  Pitch: note table of the player at $8000 (high bytes $8713, low bytes $877B) scaled by 985248/1022727. The vibrato
#    depth comes from the same table, so it follows.
#  Speed: one interrupt drives the tune and the scene's clock ($4060). Every sixth one now does neither: 49.86 a second.
import sys,json,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__))); from bflib import *
D=open(sys.argv[1],'rb').read(); st=stream(D); F=files(D); R=985248/1022727; blk=[]
la,ln,pos=F[0]; r=unpack_file(st[pos:pos+ln],la); d,b=r[0],r[1]; N=104; hi,lo=0x8713-d,0x877b-d
v=[b[hi+i]<<8|b[lo+i] for i in range(N)]; w=[round(x*R) for x in v]
blk.append([0,'8713',bytes(x>>8 for x in w).hex()]); blk.append([0,'877b',bytes(x&255 for x in w).hex()])
la,ln,pos=F[1]; r=unpack_file(st[pos:pos+ln],la); d,b=r[0],r[1]
assert b[0x4318-d:0x431b-d]==bytes.fromhex('4e19d0') and not any(b[0x434e-d:0x4362-d])
blk.append([1,'4318','204e43'])                        # JSR gate instead of LSR $D019
blk.append([1,'434e','4e19d0 ce6143 d00a a906 8d6143 6868 4c4543 60 06'])
# gate: LSR $D019; DEC count; BNE play; LDA #6; STA count; PLA; PLA; JMP $4345 (leave); play RTS; count
json.dump(blk,open(sys.argv[2],'w')); print('opening tune:',sum(x>0 for x in v),'notes')
