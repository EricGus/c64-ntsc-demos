import build,sys,subprocess,os
n,i=int(sys.argv[1]),int(sys.argv[2]); s,o=build.raw(n,i); m=bytearray(65536); m[s:s+len(o)]=o; open('w/f%d_%d.bin'%(n,i),'wb').write(m)
subprocess.run(['python3','-I',os.path.expanduser('~/.claude/skills/c64-ntsc-fix/scripts/dis.py'),'w/f%d_%d.bin'%(n,i)]+sys.argv[3:])
