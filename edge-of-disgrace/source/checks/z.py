from rd import ev
import collections,sys
for n in sys.argv[1:]:
    e=ev('q/%s.log'%n); a=[x for x in e if x[3]==0xaae]; f=[x for x in e if x[3]==0xd00]; print(n,'cli',a[0][:3] if a else None,'first irq',f[0][:3] if f else None,len(f)); print(collections.Counter((x[1],x[2]) for x in f).most_common(4)); 
    r=[x for x in e if x[3]==0x1037]; print('rti',collections.Counter(x[1] for x in r).most_common(6))
    if len(f)<15: continue
    t=f[len(f)//2][0]; print('D016 INC',collections.Counter(x[2] for x in e if 'INC $D016' in x[4] and x[0]>t).most_common(5)); print('D017 STX',collections.Counter(x[2] for x in e if 'STX $D017' in x[4] and x[0]>t).most_common(5)); w=[x for x in e if t<=x[0]<t+17000 and 'D011' in x[4]]; print('D011',[(x[1],x[2],x[5][:2]) for x in w]); w=[x for x in e if t<=x[0]<t+17000 and 'D018' in x[4]]; print('D018',[(x[1],x[2],x[5][:2]) for x in w][:4],[(x[1],x[2],x[5][:2]) for x in w][-3:])
