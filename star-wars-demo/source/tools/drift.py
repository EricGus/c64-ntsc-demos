import pickle,collections
L=pickle.load(open('w/tn.pkl','rb')); c0=L[0][0]; h=collections.defaultdict(list)
for x in L:
    if x[0]-c0>17095: break
    t=x[5].replace(' ','')
    if 0x833d<=x[3]<0xa000 and ('STX$D016' in t or 'SAX' in t): h[(t[:3],x[2])].append(x[1])
for k,v in sorted(h.items(),key=lambda q:-len(q[1])): print(k,len(v),v[:30])
