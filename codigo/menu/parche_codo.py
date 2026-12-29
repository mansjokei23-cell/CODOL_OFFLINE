import sys,struct; sys.path.insert(0,'.')
from abcdis import *
SRC='codo.gfx'; d=open(SRC,'rb').read(); off=25818926
A=ABC('abc/ui_4667781.abc'); assert d[off:off+len(A.b)]==A.b
nm=[x[0] for x in A.m]
def enc(v):
    o=b''
    while True:
        c=v&127; v>>=7
        if v: o+=bytes([c|128])
        else: return o+bytes([c])
def dec_ids(meth):   # nombre -> indice exacto usado ya en este archivo
    r={}
    for mi in A.body:
        h,lp,cp,cl=A.body[mi]; q=R(A.b,cp)
        while q.p<cp+cl:
            op=q.u8(); n,f=OPS[op]
            for c in f:
                if c=='m': k=q.u(); r.setdefault((n,A.m[k][0]),{}); r[(n,A.m[k][0])][k]=r[(n,A.m[k][0])].get(k,0)+1
                elif c in 'usiUdn': q.u()
                elif c in 'Bb': q.u8()
                elif c=='j': q.p+=3
                elif c=='L':
                    q.p+=3
                    for _ in range(q.u()+1): q.p+=3
    return r
IDS=dec_ids(None)
EX={'map':477,'listDifficulty':73}
def M(op,n):
    if op=='setproperty' and n=='map': return 371
    if n in EX: return EX[n]
    if n=='indexOf': return [i for i,x in enumerate(A.m) if x[0]=='indexOf'][0]
    if n=='name': return 273
    c=IDS.get((op,n)) or {k:v for (o,x),z in IDS.items() if x==n for k,v in z.items()}
    assert c,(op,n); return max(c,key=c.get)
NUEVAS=['crash_tropical','CRASH_TROPICAL','坠机之地','Zona del accidente']
B=[(0xd0,),(0x30,)]
def m(op,n,*a): 
    code={v[0]:k for k,v in OPS.items()}[op]; B.append((code,M(op,n))+a)
def o(*x): B.append(x)
def const(cls,p): m('findpropstrict',cls); m('getproperty',cls); m('getproperty',p)
def para(*p):
    o(0xd1); m('getproperty','myPara')
    for x in p: m('getproperty',x)
m('findpropstrict','QuickMatchFilterObj'); m('constructprop','QuickMatchFilterObj',0); m('coerce','QuickMatchFilterObj'); o(0xd6)
o(0xd2); const('RoomMatchType','COOP'); m('setproperty','type')
o(0xd2); para('map','id'); m('setproperty','map')
o(0xd2); const('QuickMatchFilterObj','MODE_HERO_OPS'); m('setproperty','mode')
# el indice de [] se toma del codigo original
mi=[k for k in A.body if A.tr.get(k)=='MatchController.onQuickMatchCoopHandle'][0]
o(0xd2); o(0xd0); para('map'); m('callproperty','listDifficulty',1); para('leagueIndex'); B.append((0x66,0x1c9 if False else None)); m('setproperty','league')
for p in('minPlayer','maxPlayer'): o(0xd2); para('map',p); m('setproperty',p)
# (id + '|' + name) contiene el nombre de la mision, en cualquiera de sus formas
para('map','id'); para('map','name'); o(0xa0); o(0x85); o(0xd7)
for i,x in enumerate(NUEVAS):
    o(0xd3); o(0x2c,len(A.s)+i); m('callproperty','indexOf',1); o(0x24,0); B.append(('J',0x18,'S'))   # ifge
B.append(('J',0x10,'L')); B.append(('T','S'))
o(0xd0); o(0x25,258); m('callproperty','getPlayListObj',1); o(0x2a); B.append(('J',0x11,'K')); o(0x29); o(0xd0); o(0x25,228); m('callproperty','getPlayListObj',1); B.append(('T','K')); m('coerce','PlayListObj'); o(0x63,4)
o(0xd2); const('RoomMatchType','MP'); m('setproperty','type')
o(0xd2); const('QuickMatchFilterObj','MODE_PLAYLIST'); m('setproperty','mode')
o(0xd2); o(0x2c,A.s.index('',1)); m('setproperty','map')
for a,b in(('league','leagueID'),('playListID','id'),('minPlayer','minPartySize'),('maxPlayer','maxPartySize')): o(0xd2); o(0x62,4); m('getproperty',b); m('setproperty',a)
B.append(('T','L'))
o(0xd0); o(0xd2); m('callproperty','startQuickMatch',1); o(0x29); o(0x47)
# getproperty [] original
h,lp,cp,cl=A.body[mi]; q=R(A.b,cp); br=None
while q.p<cp+cl:
    op=q.u8(); n,f=OPS[op]
    for c in f:
        if c in'us': v=q.u()
        elif c=='B': q.u8()
        elif c=='m':
            v=q.u()
            if n=='getproperty' and A.m[v][0]=='[]' : br=v
assert br
B=[(0x66,br) if x==(0x66,None) else x for x in B]
out=b'';lab={};fix=[]
for x in B:
    if x[0]=='T': lab[x[1]]=len(out); out+=b'\x09' if False else b''
    elif x[0]=='J': out+=bytes([x[1]]); fix.append((len(out),x[2])); out+=b'\0\0\0'
    else:
        f=OPS[x[0]][1]; out+=bytes([x[0]])
        for c,v in zip(f,x[1:]): out+=bytes([v]) if c in'bB' else enc(v)
for p,l in fix: out=out[:p]+(lab[l]-p-3).to_bytes(3,'little',signed=True)+out[p+3:]
print('codigo',len(out),'antes',cl)
hdrp=lp-len(b''.join(enc(v) for v in h)); assert A.b[hdrp:lp]==b''.join(map(enc,h))
nh=b''.join(map(enc,(max(h[0],5),5,h[2],h[3])))
nb=A.b[:hdrp]+nh+enc(len(out))+out+A.b[cp+cl:]
# tabla de textos: agrega los nuevos al final
r=R(nb,A.base+4)
for _ in range(2):
    n=r.u(); [r.u() for _ in range(max(0,n-1))]
n=r.u(); r.p+=8*max(0,n-1); p0=r.p; n=r.u(); p1=r.p; assert n==len(A.s)
for _ in range(n-1): l=r.u(); r.p+=l
nb=nb[:p0]+enc(n+len(NUEVAS))+nb[p1:r.p]+b''.join(enc(len(x.encode()))+x.encode() for x in NUEVAS)+nb[r.p:]
# etiqueta larga: los 4 bytes de longitud estan justo antes
assert struct.unpack_from('<I',d,off-4)[0]==len(A.b) and struct.unpack_from('<H',d,off-6)[0]==(82<<6|63)
nd=d[:off-4]+struct.pack('<I',len(nb))+nb+d[off+len(A.b):]
nd=nd[:4]+struct.pack('<I',len(nd))+nd[8:]
print(len(d),len(nd),struct.unpack_from('<I',d,4)[0]==len(d))
open('campana_codo.gfx','wb').write(nd); open('abc/n2.bin','wb').write(nb)
