# wr.py LOG [n] : register writes of the n-th last whole frame of a trace: (line,cycle,register,value) , run-length compact
import re,sys
def frames(f):
    L=open(f,errors='replace').read().split('\n'); fr=[[]]; pl=-1
    for i,l in enumerate(L):
        k=re.search(r'\(Trace\s+exec (\w+)\)\s+(\d+)/\$\w+,\s+(\d+)/',l)
        if not k: continue
        ln,cy=int(k[2]),int(k[3]); t=L[i+1] if i+1<len(L) else ''
        clk=int(t.split()[-1]) if t.split() and t.split()[-1].isdigit() else 0
        if fr[-1] and clk-fr[-1][-1][5]>2500: fr.append([])   # pause = between interrupts
        w=re.search(r'(ST[AXY]|INC|DEC|JSR|RTI|CMP) *(\$\w+)?(,X|,Y)?.*A:(\w+) X:(\w+) Y:(\w+)',t)
        fr[-1].append((ln,cy,k[1],w and w[1],w and (w[2] or '')+(w[3] or ''),clk,w and {'STA':w[4],'STX':w[5],'STY':w[6]}.get(w[1],'')))
    return fr
if __name__=='__main__':
    fr=frames(sys.argv[1]); n=int(sys.argv[2]) if len(sys.argv)>2 else 2
    for f in fr[-n-2:-n]:
        print('--',len(f)); print(' | '.join(f'{a}/{b} {c} {o} {r}={v}' for a,b,c,o,r,_,v in f if o))
