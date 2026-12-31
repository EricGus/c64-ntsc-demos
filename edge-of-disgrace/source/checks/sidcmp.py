import re,math
def calls(f):
    C={};cur=None;hi={}
    reg=[0]*0x20
    for a,p,A,l,c,t in re.findall(r'(\w{4})@(\w{4}) A(\w\w) (\d+):(\d+) \((\d+)\)',open(f).read()):
        if a=='00fe':
            if cur is not None: C[cur]=tuple(reg)+(T,)
            cur=(cur or 0)+1; T=int(t)
        else: reg[int(a,16)&31]=int(A,16)
    return C
P=calls('q/sidp');N=calls('q/sidn')
def seq(C): return [C[k] for k in sorted(C)]
p,n=seq(P),seq(N)
def cmpr(lo,hi):
  sc=lambda o:sum(p[i][4]==n[i+o][4] and p[i][11]==n[i+o][11] and p[i][18]==n[i+o][18] for i in range(lo,hi) if 0<=i+o<len(n))
  best=max(range(-60,60),key=sc); R=[];w=0;tot=0
  for i in range(lo,hi):
    j=i+best
    if 0<=j<len(n):
        tot+=1; w+=any(p[i][r]!=n[j][r] for r in(4,11,18))
        for v in (0,7,14):
            a=p[i][v]|p[i][v+1]<<8;b=n[j][v]|n[j][v+1]<<8
            if a>40 and b: R.append(1200*math.log2(b/a*1022727/985248))
  R.sort(); print('calls',lo,hi,'offset',best,'waveform differs',w,'of',tot,'cents median %.2f, 1..99%% %.1f..%.1f'%(R[len(R)//2],R[len(R)//100],R[len(R)*99//100]))
for a in range(0,len(p)-99,100): cmpr(a,a+100)
f=lambda s,h:(len(s)-1)/((s[-1][-1]-s[0][-1])*1000/h); print('calls a second PAL %.2f NTSC %.2f'%(f(p,985248),f(n,1022727)))
