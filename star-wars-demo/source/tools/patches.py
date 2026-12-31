import re,build
P={
 (1,1):[ (0xAD17,'ad11d0186902','ad12d0186904'),   # scroll follows the beam instead of counting
         (0xACAB,'a97d','a981') ],                 # sample timer: same pitch at the NTSC clock
}
def add(n,i,*p): P.setdefault((n,i),[]).extend(p)
# shared music IRQ ($0202) at line 255 hides all of NTSC's lines 256-262: move it to 208
PAT=re.compile(rb'\xa9\x02\x8d\xfe\xff\xa9\x02\x8d\xff\xff\xa9(\xff)\x8d\x12\xd0')
for n in(1,2):
    for i in range(len(build.FILES[n])):
        s,o=build.raw(n,i)
        for m in PAT.finditer(o): add(n,i,(s+m.start(1),'ff','d0'))
# same trap with the parts' own once-per-frame IRQ
add(1,20,(0x7019,'ff','d0'))
add(1,21,(0x7AB2,'ff','d0'))
add(1,23,(0xE028,'ff','d0'))
add(1,25,(0x20E7,'ff','d0'),(0x2193,'ff','d0'))
add(1,34,(0x202F,'ff','d0'),(0x220D,'ff','d0'),(0x22B5,'ff','d0'))
# "wait for line 256+, then for line 0": use $D012 bit 7 for both, once per frame and never hidden by an IRQ
W=re.compile(rb'[\xad\x2c](\x11)\xd0\x10\xfb[\xad\x2c](\x11)\xd0\x30\xfb')
SKIP={(1,1),(1,13)}
for n in(1,2):
    for i in range(len(build.FILES[n])):
        if (n,i) in SKIP: continue
        s,o=build.raw(n,i)
        for m in W.finditer(o): add(n,i,(s+m.start(1),'11','12'),(s+m.start(2),'11','12'))
# light beams + Falcon: IRQ chain used lines 269 and 292 for sprite rows in the borders
add(1,17,(0x2B4D,'a99b','a91b'),(0x2B65,'a90d','a908'),      # 269 -> line 8 of the next frame
  (0x2B9C,'a90f','a91d'),                                    # row at 271 is never visible: go straight to the top row
  (0x2BC0,'a924','a90e'),(0x2BC5,'a99b8d11d0','58eaeaeaea'), # 292 -> line 14, may interrupt the color job
  (0x2BF1,'a908','a91d'),
  (0x20AE,'ee0002d003ee01024c030c00','58ee0002d003ee01024c030c')) # music with IRQs on, so line 28 is on time
# during the 11-step color fades ($0F<>0) skip drawing the beams: NTSC lacks ~30 lines for both
add(1,17,(0x3113,'adee2af010a602201a22a602e8e040d002a2008602',
  'adee2af010'            # LDA $2AEE / BEQ $3128
  'a50fd00c'              # LDA $0F / BNE $3128
  'a702186901293f8502'    # LAX $02 / CLC / ADC #1 / AND #$3F / STA $02
  '201a22'))              # draw step X

# disk 2: the gray wipe's position table goes to line 311: rescale to 262
s_,o_=build.raw(2,1); L_=o_[0x3900-s_:0x3980-s_]; H_=o_[0x3980-s_:0x3A00-s_]
V_=[max(18,round((l+(256 if h&128 else 0))*256/311)) for l,h in zip(L_,H_)]   # not below 18: the color reset is on line 14
add(2,1,(0x3900,L_,bytes(v&255 for v in V_)),(0x3980,H_,bytes((h&127)|(128 if v>255 else 0) for h,v in zip(H_,V_))))

# disk 2 cantina: a frame that scrolls the whole picture has no time left for a background
# animation step on NTSC. The speed clamp at $5860 is never reached (script: +10/-12): reuse it.
add(2,3,(0x5860,'a538c90f1005c9f1300660a90f853860a9f1853860',
  '60'                              # clamp: nothing to do
  'a5468d6c58'                      # $5861 remember the frame number of this big scroll step
  '4c0b5b'
  'a546c900d0036868604c035f'),      # $5869 same frame? then skip the animation step
 (0x590e,'200b5b','206158'),(0x5e31,'20035f','206958'))
# $5C03 and $5BA1 keep their loop counters in their own code: entered twice they run 256 rounds.
# On NTSC that can happen, so a second entry returns at once.
add(2,3,(0x514D,'20035c','2033c1'),(0x56FD,'20035c','2033c1'),
 (0xC133,'00'*9,'ad045cd0034c035c60'),
 (0x510F,'20a15b','202fa1'),
 (0xA12F,'00'*14,'a900d009ee30a120a15bce30a160'))
# disk 2 plasmas (Cloud City 2/10, tunnel plasma 2/12): everything hangs on CIA timers counted in 63-cycle lines.
# Timers: 8 lines $01F7->$0207, 1 line $3E->$40, 21 lines $052A->$0554. Raster sync: +2 cycles per stage.
add(2,10,(0x2822,'a2f7a001','a208a002'),(0x282C,'a23e','a240'),(0x287A,'a22a','a254'),
 (0x283D,'a00988d0fdd100e8','a00a88d0fdc900e8'),
 (0x284C,'a00988d0fdc100e8','a00a88d0fdc560e8'),
 (0x285B,'a00a88d0fdeae8ec12d0d000','a00a88d0fdc100ec12d0f000'))
add(2,12,(0x64F5,'a2f7a001','a207a002'),(0x64FF,'a23e','a240'),
 (0x6510,'a00988d0fdd100e8','a00a88d0fdc900e8'),
 (0x651F,'a00988d0fdeaeaeae8','a00988d0fdc100eae8'),
 (0x652F,'a00a88d0fdeae8ec12d0d000','a00a88d0fdc100ec12d0f000'))
# 263 lines aren't a multiple of 8, so the 8-line timer would drift. From line 254 to line 54 there are 63 lines:
# run 7 periods of 9 lines there (latch $0248), then 8 lines again ($0207). Only the low byte changes.
# helper: STA $D012 / BMI (line $F9: 8-line periods) / LDA #$48 / BIT.. / LDA #$07 / STA timer latch low / RTS
add(2,10,(0x298B,'a9318d12d08d19d0','a9318d19d020d02c'),(0x2966,'8d12d0','20d02c'),
 (0x2CD0,'00'*14,'8d12d03003a9482ca9078d06dd60'),
 (0x2900,'eaea','0000'),                      # filler before the handler, never run (saves a byte packed)
 (0x2867,'4868ea','ad0000'),                    # phase +2 cycles: -5 here, +7 from seven first periods of $0208
 (0x286F,'205a28205a2824ea','20a52020a520d500'), # and the jitter timer likewise (+7)
 (0x2836,'a203','a202'))       # first timer start one line earlier: 261 instead of 262
add(2,12,(0x6620,'8d12d0','20b065'),(0x6605,'8d12d0','20b065'),
 (0x65B0,'00'*14,'8d12d03003a9482ca9078d04dd60'))
# 2/12 starts with the KERNAL switched on and waits for line $FD: the music IRQ before it must stay at $FF
P[(2,10)]=[p for p in P[(2,10)] if p[0]!=0x2174]
# 2/12: start on line 14 (= 6 mod 8, like 54) and only there: lines 0-6 and 256-262 look alike in $D012. +2 cycles phase.
add(2,12,(0x6509,'a203','a20b'),(0x653B,'48684868','20be65ea'),(0x65BE,'0000','ea60'))
# 2/15 vortex: bank/screen switch after the music + calculation (line 5 at the latest) instead of line 0
add(2,15,(0x3F46,'00','14'))
# 2/18 white/black wipe: edges run 33..145 / 259..147 (PAL 4..153 / 304..155), music IRQ on 262 instead of 308
_s,_o=build.raw(2,18); _t=list(_o[0x138:0x138+43]); _n=[4]*13+[3]*10+[2]*10+[1]*10   # long runs: must fit one sector
add(2,18,(0xFD02,'34','06'),(0xFE1D,'34','06'),(0xFDE4,'30','03'),(0xFDAC,'04','21'),(0xFE38,bytes(_t).hex(),bytes(_n).hex()))
# 2/26 credits: 15-entry sprite multiplexer over 312 lines -> 12 entries / 11 text rows, window 37..247, all IRQ lines < 256
def _cred():
    s,o=build.raw(2,26); g=lambda a,n: bytes(o[a-s:a-s+n]); p=[]
    def r(a,old,new):
        assert g(a,len(old))==bytes(old),(hex(a),g(a,len(old)).hex()); p.append((a,bytes(old),bytes(new)))
    Y=[0xccfc+22*i for i in range(14)]
    a=0xC3D3; ent=0
    while ent<12:
        def ld(src):                       # find next LDA abs,X at a
            return g(a,3)
        # line
        op=g(a,3); assert op[0]==0xBD
        L=op[1]|op[2]<<8
        if ent>0: assert L==Y[ent-1]+1; n=L+22; r(a,op,(0xBD,n&255,n>>8))
        a+=6
        # bit 8 of the line
        if g(a,1)[0]==0xBD: r(a,g(a,3),(0xA9,0,0xEA)); a+=6
        else: a+=5
        op=g(a,3); assert op[0]==0xBD; L=op[1]|op[2]<<8; assert L==Y[ent]
        if ent<11: n=L+22; r(a,op,(0xBD,n&255,n>>8))
        a+=6; a+=6; a+=1; ent+=1            # pointer load + INY
    r(0xCE31,g(0xCE31,21),[max(1,18-x) for x in range(21)])
    for x in(0xC192,0xC2D1): r(x,[0x0E],[0x0B])
    for x in(0xC24F,0xC38B): r(x,[0x0F],[0x0C])
    for x in(0xC8FC,0xC93C,0xC974): r(x,[0x80],[0x00])     # D011 bit 7 must stay 0
    for x in(0xC5E3,0xC5F8): r(x,(0xAD,0xCD,0xCC),(0xAD,0xCA,0xCC))
    return p
add(2,26,*_cred())
# 2/26: if the last row's IRQ runs into lines 244-250, it opens the bottom border itself (the main loop would be too late)
_h='ad12d0c9f4900cad12d0c9f890f9a9008d11d04c'
add(2,26,(0xC040,'00'*21+'00',_h+'47c2'),(0xC060,'00'*21+'00',_h+'83c3'),(0xC22D,'4c47c2','4c40c0'),(0xC369,'4c83c3','4c60c0'))
add(2,26,(0xC169,'04','03'),(0xC2A8,'04','03'))   # and one line earlier in general
add(2,26,(0xC843,'a9008d11d0a200','a21b8e11d0aaea'))   # display on while clearing: line 51 must re-open the border before the scroller starts
# 1/15 storm troopers: open side borders with per-line $D016 wobble, unrolled code $8000-$A37C for lines 13-287.
# NTSC: same code, same addresses, +2 cycles per line; runs on lines 34-257 only (the rest is needed for logic + music).
def _troop():
    s,o=build.raw(1,15); b=bytes(o); g=lambda a,n: b[a-s:a-s+n]; p={}
    def r(a,old,new):
        old=bytes.fromhex(old); new=bytes.fromhex(new); assert g(a,len(old))==old,(hex(a),g(a,len(old)).hex()); assert len(old)==len(new)
        for i in range(len(old)): assert a+i not in p or p[a+i]==new[i]; p[a+i]=new[i]
    PZ,K1,K2,ZZ=0x5A,0x5C,0x5D,0x5E              # pointers to $D016 at PZ+$10 and PZ+$70, constants $30/$2F, scratch
    def find(pat,lo=0x8300,hi=0xA37D):
        pat=bytes.fromhex(pat); a=lo; out=[]
        while True:
            i=b.find(pat,a-s,hi-s)
            if i<0: return out
            out.append(i+s); a=i+s+1
    after=set()                                   # lines whose +2 comes from a NOP in front of them
    for a in find('9d06d08e16d08d16d0'):          # badlines: STX $D016 -> SAX (PZ,X) + NOP
        r(a,'9d06d08e16d08d16d0','9d06d083%02x8d16d0ea'%PZ); after.add(a+9)
    # line 47/48: hardware scroll, $D011 write must stay on its cycle: 20 instead of 19 skippable CLCs: one CLC always runs, so carry is clear
    r(0x8521,'8e16d08d16d0d00018','83%02x8d16d0d0001818'%PZ)
    r(0xB8DD,'8d25858c26858e2485','8d24858c25858e2385'); r(0xB8BE,'8d2885','8d2785')
    # line 49/50 (X=$70 on 49): Y is reloaded with a constant, CLC not needed (see above); LDY $B1,X = 4 cycles
    r(0x8542,'a4218e16d08d16d0a210b1169d00d0b118188d08d069308d06d0692f','b4b183%02x8d16d0a024a210b1169d00d0b1188d08d065%02x8d06d065%02x'%(PZ,K1,K2)); after.add(0x854A)
    r(0x9DEE,'24ea24ea24ea','eaeaeaea24ea')                    # line 248
    r(0x9E9B,'eaea','06%02x'%ZZ); r(0x9EA3,'24ea','eaea')      # line 253
    std='188d08d069308d06d0692f8d02d069728d04d0'
    for a in find(std):
        if a-8 in after or a-9 in after: continue  # INY (or LDY#/LDX#), LDA (),Y, STA $D000,X, LDA (),Y come before the CLC
        r(a,std,'188d08d065%02x8d06d065%02x8d02d069728d04d0'%(K1,K2))
    for a in find('ea8e16d08d16d0'):              # row changes: NOP, STX $D016 -> AND #$FF, SAX (PZ,X)
        if a==0x8336: r(a,'ea8e16d08d16d0','eaeaeaea205080')   # row 1 is only set up on line 33
        elif a-34 in after: pass                  # line after a badline: already has its +2
        else: r(a,'ea8e16d08d16d0','29ff83%02x8d16d0'%PZ)
    for a in find('ea8e16d09d06d0'): r(a,'ea8e16d0','29ff83%02x'%PZ)   # row change right before a badline
    r(0x8030,g(0x8030,3).hex(),'4c6080')   # ($802F is written by the logic)
    r(0x8050,g(0x8050,3).hex(),'24ea60')
    c='a930 85%02x a92f 85%02x a916 85%02x 85%02x a9d0 85%02x 85%02x 24ea a010 88 d0fd 4c1483'%(K1,K2,PZ+0x10,PZ+0x70,PZ+0x11,PZ+0x71)
    c=c.replace(' ',''); r(0x8060,g(0x8060,len(c)//2).hex(),c)
    END=0x9F45; r(END,g(END,3).hex(),'4c6ca3'); r(0xA374,'8d','60')
    for lo,hi in((0x8060+len(c)//2,0x8314),(0x9F48,0xA36C)):      # lines no longer used: clear (keeps the packed size down)
        for a in range(lo,hi):
            if 0xA00E<=a<0xA044: continue           # row 12: its operands still feed the row shifting
            p.pop(a,None); p[a]=0
    for lo,hi in((0x2529,0x2568),(0xAD63,0xADCD),(0xADF9,0xAE06)):  # dead leftovers of an unused text routine: make room
        for a in range(lo,hi): p[a]=0
    r(0x20A6,'a990','24ea'); r(0x20AB,'a990','24ea'); r(0x20B9,'c90a','c91d')
    r(0x2314,'a902','a915')                      # IRQ line = $25+21 = 28 ($25 itself also positions the sprites)
    r(0xAC2D,'8a4a4aa8','06%02x06%02x'%(ZZ,ZZ))   # fall-in loop: 65 cycles
    out=[]; ks=sorted(p); i=0
    while i<len(ks):
        j=i
        while j+1<len(ks) and ks[j+1]==ks[j]+1: j+=1
        a=ks[i]; n=ks[j]-a+1; out.append((a,g(a,n),bytes(p[k] for k in ks[i:j+1]))); i=j+1
    return out
add(1,15,*_troop())
# 1/18 stars: the calculation in IRQ $40C1 is interruptible and can take longer than an NTSC frame -> started inside itself -> crash.
# Lock flag $5E: 1 = free. (It is 0 when the part starts: the trooper scene shifts it out with ASL every frame.)
add(1,18,(0x4009,'a9188d16d0a9038d00dda9188d18d0','a9188d16d08d18d0a9038d00dde65e'),
         (0x40D7,'a9408dffff4e19d058','4e19d0465e900558ea'),          # LSR $5E / BCC skip / CLI (high byte of $FFFE/F is always $40)
         (0x641C,'a000a960910260','a9608101e65e60'))                 # STA ($01,X) with X=1 = STA ($02),0 / INC $5E
# 1/32 briefing room with tunnel: same bank/screen mix-up as in 2/15
add(1,32,(0x3F46,'00','14'))
# 1/24 silhouettes (7-sprite multiplexer): $D018 must be written after the sprite fetches of the row's last line. NTSC lines are 2 cycles
# longer, so the IRQ often got there before them -> stray lines. +2 cycles: the LDY abs,X here is dead (Y is overwritten) -> 3 NOPs.
add(1,24,(0x806A,'bc218f','eaeaea'),(0x82D6,'8d6b80','24eaea'))
# same multiplexer, same +2 cycles: LDA ($C0,X) + NOP (A is reloaded right after; the LDY is needed here for $D021)
for _f in (9,19):
    _s,_o=build.raw(2,_f); _i=bytes(_o).find(bytes.fromhex('eaeaea18a9'),0x8060-_s)+_s
    add(2,_f,(_i,'eaeaea18a9','a1c0ea18a9'))
# 2/13 X-wings: work ends on line 5-26, the next IRQ was line 1 -> every other frame lost. Go straight to the $2569 step on line 14
# (the line 1 step only switched the sprites off so that Y=2 did not match twice; on NTSC that row is still being drawn then).
# Set the IRQ up before the music and allow it during the music ($D011 is already $1B here).
add(2,13,(0x2E90,'20030ca91b8d11d0a9018d12d0a9418dfeffa9258dffff4e19d0',
                 'a90e8d12d0a9698dfeffa9258dffff4e19d05820030ceaeaeaea'))
# 1/33 fades inside the music IRQ: wait for line 256+ only; the first half of the wait (line >= 128) cost a whole frame when already there
add(1,33,(0x3409,'10fb','eaea'),(0x982D,'10fb','eaea'))
# 1/33 Leia record, "REBEL REBEL": logic + music end as late as line 10, the next IRQ was line 0 -> sprites only every other frame
add(1,33,(0x3866,'00','10'),(0x33BB,'00','10'))   # second one: fade before the picture
add(2,8,(0x8084,'eaeae8a9ec','a1c0e8a9ec'))              # Falcon over the city: 4th copy of the same multiplexer, LDA ($C0,X) = +2 cycles
add(2,13,(0x24F9,'8d902e','8da32e'),(0x2511,'8d902e','8da32e'))   # music on/off switches this JSR's opcode; it moved from $2E90 to $2EA3

# silhouette multiplexer (4 copies): "sprites off" after the last row can come after line 262, i.e. in the next frame when the sprites
# are already on again -> picture without mask for a frame. Not needed on NTSC (no line 256+Y for any Y used): BIT instead of STA.
for _k,_a in (((1,24),0x82E5),((2,8),0x82C7),((2,9),0x82E3),((2,19),0x82D4)): add(*_k,(_a,'8d15d0','2c15d0'))
# 1/16 trooper exit wipe: music with IRQs on, so the line 0 step sets the sprites at Y=8 in time; NTSC has X=$1F8-$1FF, don't skip them
add(1,16,(0x8AB,'4e19d0a20acad0fdad11d009088d11d0201d02','a20acad0fdad11d009088d11d058201d02eaea'),
         (0xAAA,'c9f8901b','4cc506ea'))
# 2/1 gray wipe: back to black on line 14, not on line 0 (NTSC still shows lines 0-11 at the bottom)
add(2,1,(0x265C,'a900','a90e'),(0x26BA,'a900','a90e'),(0x287E,'a900','a90e'))
# 1/16 exit wipe: rows were Y=8,50,92,134,176,218,(260): the last one still runs at line 8 on NTSC -> lines 40-50 uncovered.
# Six rows from line 28 to line 16 of the next frame; the 11 lines left over (17-27) are not visible.
add(1,16,(0x91A,'a908','a91b'),(0x92A,'08325c86b0da04','1b456f99c3ed1b'))

# ---- faults found on a real Ultimate 64 ----
# TIE fighter: this part never sets $D010 and relies on what the part before left there ($00 on PAL, $E0 on NTSC)
add(1,18,(0x3F8E,'8d20d0','8d10d0'))
# Intro: NTSC scrolls 20% faster, so a load may still be running when its picture is needed. The original then showed
# whatever was in memory and lost the next request, which put every later strip in the wrong place. Now requests are
# counted down (DEC $13), and the scroll and texts pause before the step that needs a picture still being loaded.
#   BC20: step frame? next strip starts a new half ($A0BF = 1 or 11)? loads left ($8237 < 10)? one open ($13)?
#         then hold = $13 and return, else hold = 0 and JMP $8CAA      BC47: unless hold: JSR $8CBF, JMP $A5F8
add(1,1,(0x822F,'a9008513','c613eaea'),
        (0x8C88,'20aa8c','2020bc'),(0x8C9E,'20bf8c20f8a5','2047bceaeaea'),
        (0xBC20,'00'*0x34,'a510290fd016aebfa0e001f004e00bd00bad3782c90ab004a513d002a9008d53bcd0034caa8c60'
                          'ad53bcd00620bf8c4cf8a56000'))
# Cantina: sideways scroll by a badline started mid-line (VSP). Every cycle of error moves the picture 8 pixels.
# The code keeps in step with the beam by counting 63-cycle lines: 2 cycles more per line, same size.
add(2,5,(0x1F48,'eaeaea24ea','c1c1c5eaea'),          # before the CPY $D012 that removes the last cycle of jitter
        (0x1F69,'eaeaeaeaeaea','c1c1eaea34ea'),      # to the first $D011 write
        (0x1F79,'eaea','c1c1'),(0x1F9A,'eaea','c1c1'),  # both one-line loops
        (0x1FC3,'eaea','c1c1'))                      # to the write that places the picture
# Yoda: the one-time setup clears $D010 after the last sprite step of a frame on PAL. On NTSC it runs a little later, in the
# next frame, whose sprite steps then set $D010 again: four of Yoda's six sprites were off screen. Clear it while he is off.
add(2,3,(0x569A,'4cfd56','4cf008'))
add(2,2,(0x08F0,'00'*6,'8d10d04cfd56'))
# Lamp animation $5E0C: not finished when the next frame starts it again (46 times on NTSC, never on PAL). The second run
# changes the first one's row count and pointer, which then draws over the background. Skip the second run.
add(2,3,(0x5F00,'4c0c5e','4ce108'))
add(2,2,(0x08E1,'00'*15,'adf608d009eef608200c5ecef60860'))
# Fine scroll: $26 is ready before the frame ends on PAL, but only at lines 1-15 on NTSC, after $C112 wrote it to $D016 on line 1.
# It then lagged one frame behind the column and the picture jumped 8 pixels for a frame at every column change.
# Write it again on line 46, in padding of the same length (36 cycles).
add(2,5,(0x1F54,'c1'*12,'20f708'+'2c0000'+'c5ea'+'c1c1'+'eaea'))
add(2,2,(0x08F7,'00'*6,'a5268d1600d060'.replace('1600d0','16d0')))
# Silhouettes in front of the cantina: positions $1E0-$1FF (left of the picture) went through a table that subtracts 8, as PAL
# wraps at 504. NTSC wraps at 512, so they jumped 8 pixels when crossing the left edge. Keep the plain value.
add(2,3,(0x5B85,'c0e09006','60e09006'))
# New column: colors first, then the picture data. The other way around the VSP interrupt cut in between, and the colors came on
# lines 99-131, with the beam already in the picture (PAL: 10-26). The picture copy is faster than the beam, so it may come last.
add(2,3,(0x5994,'a630bd3809186960851dbd380979a8c0851bbd1009851c851aa9348501205c5aa9358501a435b9acc0851ba940851db9b0c0851fa9d88521a900851a851c851e85204cd959',
              'b9acc0851ba940851db9b0c0851fa9d88521a900851a851c851e852020d959a435a630bd3809186960851dbd380979a8c0851bbd1009851c851ac601205c5ae60160eaeaea'))
