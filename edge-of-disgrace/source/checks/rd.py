import re
def ev(f,lo=0):
    out=[];p=None;last=None
    for l in open(f,errors='replace'):
        k=re.search(r'\)\s+(\d+)/\$\w+,\s+(\d+)/',l)
        if k: p=(int(k[1]),int(k[2])); continue
        if l.startswith('.C') and p:
            try: t=int(l.split()[-1]); a=int(l[3:7],16); g=l.split('A:')[1][:14]
            except (ValueError,IndexError): continue
            if (t,a)!=last and t>=lo: out.append((t,p[0],p[1],a,l[7:31].strip(),g))
            last=(t,a); p=None
    return out
