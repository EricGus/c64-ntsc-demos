"""gen16.py IN OUT : part 38, the rotating face. Pitch correction of the recorded music, and one more cycle in every line (sprite fetches end one cycle earlier, so 65 cycles need 1, not 2) of the display loop.
X is $FF there, so 'STA zp' becomes 'STA zp+1,X' and 'STA abs' becomes 'STA abs-$FF,X': one cycle more, same size, same effect."""
import sys
K=.9634
def conv(u):
    u=bytearray(u); B=0xa00; g=lambda a:u[a-B]
    for l,h in ((0x2600,0x3200),(0x2a00,0x3600),(0x2e00,0x3a00)):
        for i in range(800): v=round((g(l+i)|g(h+i)<<8)*K); u[l+i-B]=v&255; u[h+i-B]=v>>8
    L={**{o:1 for o in(0x4a,0x0a,0x2a,0x18,0x38,0x98,0xa8,0xea,0x8a,0xaa)},**{o:2 for o in(0x85,0xa5,0x65,0xe5,0x06,0x84,0xa9,0x69,0x29,0xa0,0xa2,0x30,0x90,0xb0)},**{o:3 for o in(0x8d,0x8e,0xee,0xb9,0xad,0xac,0xce,0x4c,0x0e)}}
    ZP={0x85:0x95,0xa5:0xb5,0x65:0x75,0xe5:0xf5,0x06:0x16,0x84:0x94}
    u[0xa58-B:0xaab-B]=u[0xa5b-B:0xaae-B]; u[0xaab-B:0xaae-B]=b'\x20\x00\x80'    # setup 3 bytes earlier; behind it the music call that this change of scenes would lose
    a=0x0d27; seg=[]; n=0
    def close(seg):
        nonlocal n
        c=0
        for p in seg:
            if c==1: break
            o=g(p); z=g(p+1)
            if o in ZP: u[p-B]=ZP[o]; u[p+1-B]=(z+1)&255; c+=1
            elif o==0x8d and g(p+2)in(0,0xd0) and not(g(p+2)==0xd0 and z in(0x16,0x17)):
                v=((z|g(p+2)<<8)-0xff)&0xffff; u[p-B]=0x9d; u[p+1-B]=v&255; u[p+2-B]=v>>8; c+=1
        assert c==1,(hex(seg[0]),c); n+=1
    while a<0x0f0c:                                    # one segment = the code between two side-border writes
        o=g(a)
        if o==0xee and g(a+1)==0x16 and seg: close(seg); seg=[]
        elif not(o in(0xee,0x8e)): seg.append(a)
        elif o==0xee and g(a+1)==0x17: seg=[]          # after INC $D017
        a+=L[o]
    close(seg); return u,n
if __name__=='__main__':
    u,n=conv(open(sys.argv[1],'rb').read()); open(sys.argv[2],'wb').write(u); print('lines',n)
