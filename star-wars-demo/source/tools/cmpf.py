import re,subprocess,sys,os
def T(f,a):
    return [int(l.split()[-1]) for l in open(f,errors='replace') if l.startswith('.C:'+a)]
p=T('w/vp.log','9fb6'); n=T('w/vn.log','9fb6'); print('first frame',p[0],n[0],len(p),len(n))
import pickle; pickle.dump((p,n),open('w/frames.pkl','wb'))
