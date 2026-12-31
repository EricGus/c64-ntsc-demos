import json
o=json.load(open('opt11.json')); b=open('q/m11b.bin','rb').read()
with open('scene11_delays.asm','w') as f:
    f.write('; delays of the 16 floor routines, found by opt11m.py/opt11g.py; old value in the comment\n')
    for a,v in sorted((int(a,16),v) for a,v in o.items()):
        if v!=b[a]: f.write('* = $%04x+O\n !byte $%02x   ; $%02x\n'%(a,v,b[a]))
