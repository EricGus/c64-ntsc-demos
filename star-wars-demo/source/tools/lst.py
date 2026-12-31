import build,re
for n in(1,2):
    for i,f in enumerate(build.FILES[n]):
        s,o=build.raw(n,i); r=[]
        for m in re.finditer(rb'[\x8d\x8e\x8c]\x12\xd0',o):
            k=m.start(); p=o[k-2:k]; r.append('%04x:%s'%(s+k,'#%02x'%p[1] if p[0] in(0xa9,0xa2,0xa0) else '?'))
        w=['%04x'%(s+m.start()) for m in re.finditer(rb'[\xad\x2c]\x11\xd0(?:\x29\x80)?\x10[\xf0-\xfb]',o)]
        w2=['%04x'%(s+m.start()) for m in re.finditer(rb'[\xad\x2c]\x11\xd0\x30[\xf0-\xfb]',o)]
        t=['%04x'%(s+m.start()) for m in re.finditer(rb'[\x8d\x8e\x8c][\x04-\x07][\xdc\xdd]',o)]
        if r or w or t: print(n,i,'call',f['c'],'%04x'%s,'D012',r,'| BPLwait',w,'| BMI',w2,'| timer',t)
