#!/usr/bin/env python3
"""build.py ORIGINAL.prg OUT.prg : needs acme"""
import sys,hashlib,subprocess,os
here=os.path.dirname(os.path.abspath(__file__)); src,out=map(os.path.abspath,sys.argv[1:3])
b=bytearray(open(src,'rb').read())
assert hashlib.sha1(b).hexdigest()=='fa60778d413566174b6a5d94ea528ede17e60bb6','not the expected original'
assert not os.path.exists(out) or not os.path.samefile(src,out),'choose another output name'
subprocess.run(['acme','ntscfix.asm'],cwd=here,check=True)
fix=open(os.path.join(here,'ntscfix.bin'),'rb').read()
at=lambda a:a-0x0801+2
def put(a,old,new):
    old,new=bytes.fromhex(old),bytes.fromhex(new); assert b[at(a):at(a)+len(old)]==old and len(old)==len(new),hex(a); b[at(a):at(a)+len(old)]=new
assert 0x0801+len(b)-2==0x2cdb
put(0x0811,'a9388501','4cdb2cea')          # start: copy the patcher first
put(0x0922,'4c1008','4c3403')              # end of unpacking: run it
open(out,'wb').write(b+fix); print(len(fix),'bytes added,',hashlib.sha1(b+fix).hexdigest())
