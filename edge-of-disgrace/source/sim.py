import sys
def sim(I,hz,first=30,jit=3):
    """I: C64 cycles write->next read per step (I1..I4); read->write is 4. Returns the worst lateness (us) of the drive's answer, over all start phases"""
    us=1e6/hz; prep=[9,9,9,4, 9,9,9,7, 9,8,9,10]          # drive cycles between its write and its next BIT (even: ASL ORA LDX; odd: the varying part)
    seq=[]; odd=[8,4,8,6,8,10]                            # CPY/BEQ/LDA, LDA, CPY/BEQ/LDA, DEY/LDA, CPY/BEQ/LDA, LDA/LDX
    worst=-9; where=None
    for ph in range(70):
        t=ph/10.; edge=0.0; w=t-20; k=0; r=0
        for n in range(4000):
            p=9 if n%2==0 else odd[(n//2)%6]
            s=w+p+4                                       # time of the first sample
            while s<edge+.3: s+=7
            w=s+2+4
            r=edge+I[n%4]*us
            late=w+.5-r
            if late>worst: worst=late; where=(n%4+1,(n//2)%6)
            edge=r+4*us
    return round(worst,2),where
P=985248;N=1022727
if __name__=='__main__':
    print('orig PAL',sim([14,14,16,16],P),'orig NTSC',sim([14,14,16,16],N))
    for a,b,c,ok in ((2,1,2,0),(2,2,1,1),(2,2,0,1),(1,1,2,0),(2,2,2,1),(1,2,2,1),(1,2,0,0),(2,1,0,0),(2,0,2,0),(0,2,2,0)):
        print((a,b,c),'works' if ok else 'fails',sim([12+2*a,12+2*b,18+2*c,22],N))
    print('mine',sim([15,16,17,17],N))
