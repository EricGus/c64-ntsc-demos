"""cutlog.py LOG CLOCK : keeps only the events from CLOCK on"""
import sys
f,t=sys.argv[1],int(sys.argv[2]); L=open(f,errors='replace').read(); n=len(L)
# clock is the last number of each .C: line and grows: bisect
lo,hi=0,n
while hi-lo>2000:
    m=(lo+hi)//2; i=L.find('.C:',m); j=L.find('\n',i)
    if i<0 or i>=hi: hi=m; continue
    if int(L[i:j].split()[-1])<t: lo=m
    else: hi=m
i=L.rfind('\n#',0,lo)+1; open(f,'w').write(L[i:])
