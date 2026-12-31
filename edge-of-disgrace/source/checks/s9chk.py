import re,collections
for m in('ntsc','newntsc'):
    L=open(f'q/st{m}.log',errors='replace').read().split('\n'); c=collections.defaultdict(collections.Counter); fr=[]
    for i,l in enumerate(L):
        k=re.search(r'\(Trace\s+exec (\w+)\)\s+(\d+)/\$\w+,\s+(\d+)/',l)
        if not k: continue
        t=int(L[i+1].split()[-1]) if L[i+1].split() else 0
        if t<221.2e6: continue
        a=k[1]
        if a=='127a': fr.append(t)
        if a=='b800': c[a]['n']+=1
        if re.search('D011|D020',L[i+1]): c[a][(int(k[3])+3)%65 if 'D020' in L[i+1] else int(k[3])]+=1
    d=[b-a for a,b in zip(fr,fr[1:]) if b-a<1e6]; print(m,'outline frames',len(d),'longest',max(d),{a:dict(c[a]) for a in sorted(c)})
