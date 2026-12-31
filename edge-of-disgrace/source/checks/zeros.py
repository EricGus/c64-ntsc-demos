"""zeros.py FILE ORG [MIN] : runs of one value (possible free room)"""
import sys
u=open(sys.argv[1],'rb').read(); o=int(sys.argv[2],16); m=int(sys.argv[3]) if len(sys.argv)>3 else 14; i=0
while i<len(u):
    j=i
    while j<len(u) and u[j]==u[i]: j+=1
    if j-i>=m: print('%04x-%04x %02x (%d)'%(o+i,o+j-1,u[i],j-i),end=' | ')
    i=j
print()
