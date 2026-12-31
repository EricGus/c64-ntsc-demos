import pickle,sys
L=pickle.load(open('w/tn.pkl','rb')); c0=L[0][0]; want=set(int(x) for x in sys.argv[1:]); cur=None
for x in L:
    if x[0]-c0>17095: break
    if x[1] in want:
        if x[1]!=cur: print('\n%d:'%x[1],end=' '); cur=x[1]
        print('%d|%04x %s'%(x[2],x[3],x[5].replace(' ','')),end='  ')
print()
