import sys,struct; sys.path.insert(0,'.')
from abcdis import OPS,R,ABC
def enc(v):
    v&=0xffffffff; o=b''
    while True:
        c=v&127; v>>=7
        if v: o+=bytes([c|128])
        else: return o+bytes([c])
CODE={v[0]:k for k,v in OPS.items()}
class Ed:
    """Edita un bloque ABC: agrega textos/nombres y reescribe metodos."""
    def __init__(s,b):
        open('e.abc','wb').write(b); s.A=ABC('e.abc'); s.b=b; s.ns=[]; s.nm=[]; s.bod={}; s.ren={}
        r=R(b,s.A.base+4)
        for _ in range(2):
            n=r.u(); [r.u() for _ in range(max(0,n-1))]
        n=r.u(); r.p+=8*max(0,n-1); s.sp0=r.p; n=r.u(); s.raw=[b'']
        for _ in range(n-1): l=r.u(); s.raw.append(b[r.p:r.p+l]); r.p+=l
        s.sp1=r.p
        n=r.u(); [(r.u8(),r.u()) for _ in range(max(0,n-1))]
        n=r.u(); 
        for k in range(1,n): [r.u() for _ in range(r.u())]
        s.mp0=r.p; s.mn=r.u(); s.mp1=r.p; s.ent=[b'']
        for k in range(1,s.mn):
            q=r.p; t=r.u8()
            if t in(7,13,9,14): r.u(); r.u()
            elif t in(15,16,27,28): r.u()
            elif t==29: r.u(); [r.u() for _ in range(r.u())]
            s.ent.append(b[q:r.p])
        s.mp2=r.p
    def str(s,x):
        x=x.encode()
        if x in s.raw: return s.raw.index(x)
        s.raw.append(x); return len(s.raw)-1
    def name(s,x,like):
        """indice de una propiedad; si no existe, copia el espacio de nombres de 'like'"""
        c=[i for i,m in enumerate(s.A.m) if m[0]==x and i and s.ent[i][0]==s.ent[like][0] and s.nskey(i)==s.nskey(like)]
        if c: return c[0]
        e=s.ent[like]; r=R(e,1); 
        if e[0]==7: ns=r.u(); n=b'\x07'+enc(ns)+enc(s.str(x))
        elif e[0]==9: r.u(); n=b'\x09'+enc(s.str(x))+e[r.p:]
        else: raise Exception(e[0])
        s.ent.append(n); s.A.m.append((x,)); return len(s.ent)-1
    def nskey(s,i):
        e=s.ent[i]; r=R(e,1)
        if e[0]==7: return r.u()
        if e[0]==9: r.u(); return e[r.p:]
    def m(s,n): return [k for k in s.A.body if str(s.A.tr.get(k))==n][0]
    def ins(s,n):
        mi=s.m(n); h,lp,cp,cl=s.A.body[mi]; r=R(s.b,cp); o=[]
        while r.p<cp+cl:
            a=r.p-cp; op=r.u8(); ar=[]
            for c in OPS[op][1]:
                if c in'uUsimdn': ar.append(r.u())
                elif c in'bB': ar.append(r.u8())
                elif c=='j': x=int.from_bytes(s.b[r.p:r.p+3],'little',signed=True); r.p+=3; ar.append(('@',r.p-cp+x))
                else: raise Exception('switch')
            o.append((a,op,ar))
        r.p=cp+cl; assert r.u()==0,'excepciones'
        return o
    def put(s,n,lst,stack=0,loc=0):
        """lst: tuplas (etiqueta|None, op, args); saltos ('@',etiqueta)"""
        mi=s.m(n); h,lp,cp,cl=s.A.body[mi]; out=b''; lab={}; fx=[]
        for l,op,ar in lst:
            if l is not None: lab[l]=len(out)
            if op is None: continue
            op=CODE[op] if isinstance(op,str) else op; out+=bytes([op])
            f=OPS[op][1]; assert len(f)==len(ar),(op,ar)
            for c,v in zip(f,ar):
                if c=='j': fx.append((len(out),v[1])); out+=b'\0\0\0'
                elif c in'bB': out+=bytes([v&255])
                else: out+=enc(v)
        for p,l in fx: out=out[:p]+(lab[l]-p-3).to_bytes(3,'little',signed=True)+out[p+3:]
        hl=len(b''.join(map(enc,h))); assert s.b[lp-hl:lp]==b''.join(map(enc,h))
        nh=(h[0]+stack,h[1]+loc,h[2],h[3])
        s.bod[mi]=(lp-hl,cp+cl,b''.join(map(enc,nh))+enc(len(out))+out)
    def rep(s,f): s.raw=[f(x) for x in s.raw]
    def build(s):
        b=s.b; o=b[:s.sp0]+enc(len(s.raw))+b''.join(enc(len(x))+x for x in s.raw[1:])+b[s.sp1:s.mp0]+enc(len(s.ent))+b''.join(s.ent[1:]); p=s.mp2
        for a,e,n in sorted(s.bod.values()): o+=b[p:a]+n; p=e
        return o+b[p:]
