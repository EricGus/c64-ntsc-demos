import build,re
for n in(1,2):
    for i in range(len(build.FILES[n])):
        s,o=build.raw(n,i)
        for m in re.finditer(rb'[\xa9\xa2\xa0]\xff\x8d\x12\xd0|\xa2\xff\x8e\x12\xd0|\xa0\xff\x8c\x12\xd0',o):
            k=m.start(); w=o[max(0,k-30):k+40]
            v=re.search(rb'([\xa9\xa2\xa0])(.)[\x8d\x8e\x8c]\xfe\xff',w,re.S); print(n,i,'%04x'%(s+k),'fffe=%s'%(v[2].hex() if v else '?'),o[max(0,k-12):k+12].hex(' '))
