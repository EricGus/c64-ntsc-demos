import re,sys,collections
pend=None; c=collections.Counter(); first={}; 
for l in open('w/vn.log',errors='replace'):
    m=re.match(r'#\d+ .*?\s(\d+)/\$\w+,\s*(\d+)/',l)
    if m: pend=(int(m[1]),int(m[2])); continue
    m=re.match(r'\.C:(\w{4}).*\$D011.*?(\d+)\s*$',l)
    if m and pend and int(m[2])>628000000:
        ln,cy=pend; fr=(int(m[2])-(ln*65+cy))//17095
        if ln>=248 and fr not in first: first[fr]=(ln,cy,m[1]); 
for f,(ln,cy,a) in first.items(): c[(ln,a,cy//10*10)]+=1
for k,v in sorted(c.items()): print(k,v)
