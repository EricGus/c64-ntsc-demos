# mkglobe.py patches_base.json patches.json globe.json FIRST TBV : assemble globe.asm, add its hooks to the table
import sys,json,subprocess,re
P=json.load(open(sys.argv[1])); F,T=sys.argv[4:6]
subprocess.run(['acme','-f','plain','-o','globe.bin','-l','globe.lbl',f'-DFIRST={F}',f'-DTBV={T}','globe.asm'],check=True)
L={m[0]:int(m[1],16) for m in re.findall(r'(\w+)\s*=\s*\$(\w+)',open('globe.lbl').read())}
w=lambda a: f'{a&255:02x} {a>>8:02x}'
P['entries']+=[[47,'w','4110','4c '+w(L['sync'])],  # end of the line-46 double IRQ -> restart the timers
 [47,'w','40df','a5'],[47,'w','40e8','ea ea'],       # its stable delay: 2 cycles more for 65-cycle lines
 [47,'w','4959',w(L['cia1'])+' 8d '+w(L['cia2'])],   # new-CIA adjustment goes to the new timer start
 [47,'w','4069','20 '+w(L['update'])],               # frame update through the overrun guard
 [47,'w','404b','18'],                              # the frame picks up its buffer at line 24, not 0:
                                                      # with the closing wipe on, the flip comes at line 5
 [47,'w','49f7','db a0 41']]                         # first IRQ: the music one ($41DB), not $4B00, which would
                                                      # let the row NMIs in before the timers are lined up
json.dump(P,open(sys.argv[2],'w'),indent=1); json.dump([[44,'4a40',open('globe.bin','rb').read().hex()]],open(sys.argv[3],'w'))
