"""exact 38 columns (original: 152 single steps) against the table method; only the lowest 2 bits of the start fraction are changed"""
import random
def orig(f,T,s):
    a=f; bits=[]
    for i in range(152): a+=s; bits.append(a>>8); a&=255
    r=[]
    for n in range(38):
        c=bits[4*n:4*n+4]; r.append((T,c[0]*4+c[1]*2+c[2])); T=(T+sum(c))&255
    return r
tab=[[0]*256 for _ in range(129)]
for s in range(129):
    for a in range(s&3,256,4):
        x=a;v=0
        for k in range(3): x+=s; v=v*2+(x>>8); x&=255
        tab[s][a]=v
def new(f,T,s):
    lo=4*s&255; hi=4*s>>8; r=[]
    if s<=128:
        y=f&252|s&3; x=T
        for n in range(38):
            r.append((x,tab[s][y])); y+=lo; c=y>>8; y&=255; x+=hi+c
    else:
        q=256-s; y=(255-f)&252|q&3; x=T^255
        for n in range(38):
            r.append((255-x,7^tab[q][y])); y-=lo; c=y>=0; y&=255; x-=hi+(not c)
    return r
bad=0;N=0;same=0
for s in range(1,256):
    for f in range(0,256,5):
        q=s if s<=128 else 256-s
        g=(f&252|q&3) if s<=128 else 255-((255-f)&252|q&3)
        N+=1; bad+=orig(g,50,s)!=new(f,50,s); same+=orig(f,50,s)==new(f,50,s)
print('cases',N,'wrong against the original with the rounded start',bad,'identical even without rounding',same)
