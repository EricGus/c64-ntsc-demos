import re,sys
def ev(f):
    h=None
    for l in open(f,errors='replace'):
        if l.startswith('#'): h=l; continue
        if h and l.startswith('.C:'):
            r=re.search(r' X:(\w\w)',l); yield l[3:7],int(r[1],16),int(l.split()[-1]); h=None
for f in sys.argv[1:]:
    hz=985248 if f.startswith('bp') else 1022727; E=list(ev(f+'.log')); sh=[c/hz for p,X,c in E if p=='4153']; runs=[]
    for p,X,c in E:
        if p in('3e06','3e03','3e00') and X==0:
            t=c/hz
            if runs and t-runs[-1][1]<.1: runs[-1][1]=t
            else: runs.append([t,t])
    g=[b-a for a,b in zip(sh,sh[1:])]; print(f,'gaps',[round(x,2) for x in g],'still ms',[round(1000*(b-a)) for a,b in runs],'total',round(sum(g[:9]),2))
