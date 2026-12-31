import re,sys
def sy(f,*n):
    s=open(f).read(); return [re.search(r'^\s*%s\s*=\s*\$([0-9a-f]+)'%x,s,re.M)[1].zfill(4) for x in n]
if __name__=='__main__': print(*sy(*sys.argv[1:]))
