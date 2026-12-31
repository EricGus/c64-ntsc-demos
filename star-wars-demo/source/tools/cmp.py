import pickle,sys
def show(f,per,want):
    L=pickle.load(open(f,'rb')); c0=L[0][0]; cur=None; out=''
    for x in L:
        if x[0]-c0>per: break
        if x[1] in want:
            if x[1]!=cur: out+='\n%d: '%x[1]; cur=x[1]
            out+='%d|%04x %s  '%(x[2],x[3],x[5].replace(' ',''))
    print(out)
w=set(map(int,sys.argv[1:])); print('PAL'); show('w/tp.pkl',19656,w); print('NTSC'); show('w/tn.pkl',17095,w)
