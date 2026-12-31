import sys
from rd import ev; import collections
lo=float(sys.argv[2]); n=sys.argv[1]
e=ev('q/%s.log'%n,lo); print(n,len(e),e[-1][:4]); i=[k for k,x in enumerate(e) if x[3] in(0xf13,0xf0e)]; print(len(i),'kernels')
if len(i)<3: print([(round(x[0]/1e6,3),x[1],x[2],'%x'%x[3]) for x in e[-20:]]); raise SystemExit
print('slide values',collections.Counter(x[5][:2] if 0 else x[5][:3] for x in e if x[3] in(0xf13,0xf0e)), 'after slide',collections.Counter(x[2] for x in e if x[3] in(0xf1d,0xf19)))
a=e[i[-3]:i[-2]]; f=lambda x:(x[1],x[2],'%x'%x[3],x[4][9:].strip())
print([f(x) for x in a[:28]]); print('END',[f(x) for x in a if x[3]>0xff0][:12])
