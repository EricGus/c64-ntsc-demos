import sys,collections
f=sys.argv[1]; s=open('mg.py').read(); s=s[:s.index('i,j=')]; sys.argv=['x',f,'0']; exec(s)
C=collections.Counter(); n=0
for c in N:
    if c[0]<160.5e6 or c[0]>184e6: continue
    n+=1
    for a,b in zip(c[4],c[4][1:]):
        if b[0]-a[0]>300: C[(a[1],b[1],(b[0]-a[0])//100)]+=1
print(f,n,'split writes',C.most_common(6))
