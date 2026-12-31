# mksphere.py patches.json sphere.json : assemble sphere.asm, add its hooks to the table (in patches.json)
import sys,json,subprocess,re
P=json.load(open(sys.argv[1])); D=['-DSPLIT=0x9922','-DTAIL=0xe713','-DNINS=204']
subprocess.run(['acme','-f','plain','-o','sphere.bin','-l','sphere.lbl']+D+['sphere.asm'],check=True)
fix=int(re.search(r'\bfix\s*=\s*\$(\w+)',open('sphere.lbl').read())[1],16)
P['entries']+=[[55,'w','e018',f'{fix&255:02x} {fix>>8:02x}'],  # first wait -> relocator, then the wait
 [55,'w','e162','ea ea'],[55,'w','e168','24'],   # wait for line 304 -> line 36
 [55,'w','e0e2','ea ea'],                         # wait for lines 256+ under the music IRQ: not needed
 [55,'w','e1a3','40'],                            # line timer
 [55,'w','e1b0','a5 c3 48 68'],                   # line sync loop: 2 cycles more
 [55,'w','e509','04'],                            # at most 4 text rows step per frame, not 10
 [55,'w','e510','38'],                            # speed of the last row (see sphere.asm)
 [55,'w','e807','20']]                            # stable IRQ delay to match
P['resident']['55']='2800'; P['resident_file']['55']=50    # in memory the part overwrites later
json.dump(P,open(sys.argv[1],'w'),indent=1); json.dump([[50,'2600',open('sphere.bin','rb').read().hex()]],open(sys.argv[2],'w'))
