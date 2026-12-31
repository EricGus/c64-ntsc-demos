import re,sys,collections
for n in sys.argv[1:]:
    hz=985248 if n[:3]=="pal" else 1022727
    T=[int(re.search(r'(\d+)\s*$',l)[1]) for l in open(f'w/hw/smp_{n}.log',errors='replace') if l.startswith('.C:0080')]
    b=[];
    for t in T:
        if not b or t-b[-1][-1]>hz//4: b.append([])
        b[-1].append(t)
    for x in b:
        if len(x)>50: d=collections.Counter(q-p for p,q in zip(x,x[1:])); print(n,'%.1f-%.1f s'%(x[0]/hz,x[-1]/hz),len(x),'samples, mean cycles %.1f, rate %.0f Hz'%((x[-1]-x[0])/(len(x)-1),hz*(len(x)-1)/(x[-1]-x[0])),d.most_common(4))
