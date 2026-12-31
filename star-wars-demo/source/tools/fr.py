import re,sys
f,a,b=sys.argv[1],float(sys.argv[2])*1e6,float(sys.argv[3])*1e6; p=None; last=None; out=[]
for l in open(f,errors='replace'):
    m=re.match(r'#\d+ .*?(store|exec) (\w+)\)\s+(\d+)/\$\w+,\s*(\d+)/',l)
    if m: p=m; continue
    m=re.match(r'\.C:(\w{4})\s+((?:\w\w )+).*?A:(\w\w) X:(\w\w) Y:(\w\w) SP:(\w\w).*?(\d+)\s*$',l)
    if m and p and a<=int(m[7])<b:
        c=int(m[7]); fr=(c-int(p[3])*int(sys.argv[4])-int(p[4]))//int(sys.argv[5])
        op=m[2][:2]; v={'8d':m[3],'8e':m[4],'8c':m[5]}.get(op,op+'?')
        if fr!=last: print('\nF%d:'%(c//1000),end=' '); last=fr
        print('%s@%s:%s=%s'%(p[3],m[1],p[2],v) if p[1]=='store' else '%s@%s!'%(p[3],m[1]),end=' '); p=None
print()
