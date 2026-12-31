# steps.py NAME T0 HZ FRAME : path steps over time since T0
import sys,collections
f,t0,hz,fr=sys.argv[1],int(sys.argv[2]),float(sys.argv[3]),int(sys.argv[4]); st=[]; fl=[]
for l in open(f+'.log'):
    if l.startswith('.C:'):
        c=int(l.split()[-1])
        if c>=t0 and l[3:7]=='145c': st.append((c-t0)/hz)
print(len(st),'steps, every 100th',[round(x,2) for x in st[::100]],'last',round(st[-1],2))
