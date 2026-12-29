import struct,sys,glob
OPS={0x01:('bkpt',''),0x02:('nop',''),0x03:('throw',''),0x04:('getsuper','m'),0x05:('setsuper','m'),0x06:('dxns','s'),0x07:('dxnslate',''),0x08:('kill','u'),0x09:('label',''),0x0c:('ifnlt','j'),0x0d:('ifnle','j'),0x0e:('ifngt','j'),0x0f:('ifnge','j'),0x10:('jump','j'),0x11:('iftrue','j'),0x12:('iffalse','j'),0x13:('ifeq','j'),0x14:('ifne','j'),0x15:('iflt','j'),0x16:('ifle','j'),0x17:('ifgt','j'),0x18:('ifge','j'),0x19:('ifstricteq','j'),0x1a:('ifstrictne','j'),0x1b:('lookupswitch','L'),0x1c:('pushwith',''),0x1d:('popscope',''),0x1e:('nextname',''),0x1f:('hasnext',''),0x20:('pushnull',''),0x21:('pushundefined',''),0x23:('nextvalue',''),0x24:('pushbyte','b'),0x25:('pushshort','u'),0x26:('pushtrue',''),0x27:('pushfalse',''),0x28:('pushnan',''),0x29:('pop',''),0x2a:('dup',''),0x2b:('swap',''),0x2c:('pushstring','s'),0x2d:('pushint','i'),0x2e:('pushuint','U'),0x2f:('pushdouble','d'),0x30:('pushscope',''),0x31:('pushnamespace','n'),0x32:('hasnext2','uu'),0x40:('newfunction','u'),0x41:('call','u'),0x42:('construct','u'),0x43:('callmethod','uu'),0x44:('callstatic','uu'),0x45:('callsuper','mu'),0x46:('callproperty','mu'),0x47:('returnvoid',''),0x48:('returnvalue',''),0x49:('constructsuper','u'),0x4a:('constructprop','mu'),0x4c:('callproplex','mu'),0x4e:('callsupervoid','mu'),0x4f:('callpropvoid','mu'),0x53:('applytype','u'),0x55:('newobject','u'),0x56:('newarray','u'),0x57:('newactivation',''),0x58:('newclass','u'),0x59:('getdescendants','m'),0x5a:('newcatch','u'),0x5d:('findpropstrict','m'),0x5e:('findproperty','m'),0x5f:('finddef','m'),0x60:('getlex','m'),0x61:('setproperty','m'),0x62:('getlocal','u'),0x63:('setlocal','u'),0x64:('getglobalscope',''),0x65:('getscopeobject','B'),0x66:('getproperty','m'),0x68:('initproperty','m'),0x6a:('deleteproperty','m'),0x6c:('getslot','u'),0x6d:('setslot','u'),0x70:('convert_s',''),0x71:('esc_xelem',''),0x72:('esc_xattr',''),0x73:('convert_i',''),0x74:('convert_u',''),0x75:('convert_d',''),0x76:('convert_b',''),0x77:('convert_o',''),0x78:('checkfilter',''),0x80:('coerce','m'),0x82:('coerce_a',''),0x85:('coerce_s',''),0x86:('astype','m'),0x87:('astypelate',''),0x90:('negate',''),0x91:('increment',''),0x92:('inclocal','u'),0x93:('decrement',''),0x94:('declocal','u'),0x95:('typeof',''),0x96:('not',''),0x97:('bitnot',''),0xa0:('add',''),0xa1:('subtract',''),0xa2:('multiply',''),0xa3:('divide',''),0xa4:('modulo',''),0xa5:('lshift',''),0xa6:('rshift',''),0xa7:('urshift',''),0xa8:('bitand',''),0xa9:('bitor',''),0xaa:('bitxor',''),0xab:('equals',''),0xac:('strictequals',''),0xad:('lessthan',''),0xae:('lessequals',''),0xaf:('greaterthan',''),0xb0:('greaterequals',''),0xb1:('instanceof',''),0xb2:('istype','m'),0xb3:('istypelate',''),0xb4:('in',''),0xc0:('increment_i',''),0xc1:('decrement_i',''),0xc2:('inclocal_i','u'),0xc3:('declocal_i','u'),0xc4:('negate_i',''),0xc5:('add_i',''),0xc6:('subtract_i',''),0xc7:('multiply_i',''),0xef:('debug','BuBu'),0xf0:('debugline','u'),0xf1:('debugfile','s')}
for i in range(4): OPS[0xd0+i]=('getlocal_%d'%i,''); OPS[0xd4+i]=('setlocal_%d'%i,'')
class R:
    def __init__(s,b,p=0): s.b=b;s.p=p
    def u(s):
        r=0
        for k in range(5):
            c=s.b[s.p]; s.p+=1; r|=(c&127)<<(7*k)
            if c<128: break
        return r&0xffffffff
    def u8(s): s.p+=1; return s.b[s.p-1]
class ABC:
    def __init__(s,f):
        b=open(f,'rb').read(); s.b=b; r=R(b); r.p=4
        s.name=b[r.p:b.index(0,r.p)].decode('latin1') if False else ''
        while b[r.p]: r.p+=1
        s.name=b[4:r.p].decode('latin1'); r.p+=1
        s.base=r.p; r.p+=4
        n=r.u(); s.i=[0]+[r.u() for _ in range(max(0,n-1))]
        s.i=[x-(1<<32) if x>>31 else x for x in s.i]
        n=r.u(); s.U=[0]+[r.u() for _ in range(max(0,n-1))]
        n=r.u(); s.d=[0]+[0]*max(0,n-1)
        for k in range(1,n): s.d[k]=struct.unpack_from('<d',b,r.p)[0]; r.p+=8
        n=r.u(); s.s=['']
        for k in range(1,n): l=r.u(); s.s.append(b[r.p:r.p+l].decode('utf8','replace')); r.p+=l
        n=r.u(); s.ns=[(0,0)]+[(r.u8(),r.u()) for _ in range(max(0,n-1))]
        n=r.u(); s.nss=[[]]
        for k in range(1,n): s.nss.append([r.u() for _ in range(r.u())])
        n=r.u(); s.m=[('',)]
        for k in range(1,n):
            t=r.u8()
            if t in(7,13): a=r.u(); s.m.append((s.s[r.u()],s.s[s.ns[a][1]]))
            elif t in(15,16): s.m.append((s.s[r.u()],))
            elif t in(17,18): s.m.append(('*late',))
            elif t in(9,14): s.m.append((s.s[r.u()],)); r.u()
            elif t in(27,28): r.u(); s.m.append(('[]',))
            elif t==29: q=r.u(); s.m.append(('generic%d'%q,)); [r.u() for _ in range(r.u())]
            else: raise Exception(t)
        s.meth=[]
        for k in range(r.u()):
            pc=r.u(); rt=r.u(); pt=[r.u() for _ in range(pc)]; nm=r.u(); fl=r.u8()
            if fl&8: 
                for _ in range(r.u()): r.u(); r.u8()
            if fl&128: [r.u() for _ in range(pc)]
            s.meth.append([s.m[rt][0],[s.m[x][0] for x in pt],s.s[nm] if nm<len(s.s) else ''])
        for k in range(r.u()):
            r.u(); c=r.u(); [r.u() for _ in range(2*c)]
        nc=r.u(); s.tr={}; s.cls=[]
        def traits(o):
            for _ in range(r.u()):
                nm=s.m[r.u()][0]; k=r.u8(); t=k&15
                if t in(0,6):
                    r.u(); ty=r.u(); v=r.u()
                    if v: 
                        vk=r.u8(); s.tr.setdefault('const',[]).append((o,nm,vk,v))
                elif t==4: r.u(); r.u()
                else: r.u(); mi=r.u(); s.tr[mi]=o+'.'+{2:'get ',3:'set '}.get(t,'')+nm
                if k&0x40: [r.u() for _ in range(r.u())]
        for k in range(nc):
            nm=s.m[r.u()][0]; sp=s.m[r.u()][0]; fl=r.u8()
            if fl&8: r.u()
            [r.u() for _ in range(r.u())]
            ii=r.u(); s.tr[ii]=nm+'.<init>'; s.cls.append((nm,sp)); traits(nm)
        for k in range(nc): ci=r.u(); s.tr[ci]=s.cls[k][0]+'.<static>'; traits(s.cls[k][0]+'$')
        for k in range(r.u()): r.u(); traits('script')
        s.body={}
        for k in range(r.u()):
            mi=r.u(); hdr=(r.u(),r.u(),r.u(),r.u()); lp=r.p; cl=r.u(); cp=r.p; r.p+=cl
            for _ in range(r.u()): [r.u() for _ in range(5)]
            traits('act'); s.body[mi]=(hdr,lp,cp,cl)
    def dis(s,mi):
        h,lp,cp,cl=s.body[mi]; r=R(s.b,cp); o=[]
        while r.p<cp+cl:
            a=r.p-cp; op=r.u8(); n,f=OPS.get(op,('?%x'%op,'')); ar=[]
            for c in f:
                if c in'uB': ar.append(r.u() if c=='u' else r.u8())
                elif c=='b': x=r.u8(); ar.append(x-256 if x>127 else x)
                elif c=='s': ar.append(repr(s.s[r.u()]))
                elif c=='i': ar.append(s.i[r.u()])
                elif c=='U': ar.append(s.U[r.u()])
                elif c=='d': ar.append(s.d[r.u()])
                elif c=='n': ar.append(r.u())
                elif c=='m': ar.append('.'.join(reversed(s.m[r.u()][:1])))
                elif c=='j': x=int.from_bytes(s.b[r.p:r.p+3],'little',signed=True); r.p+=3; ar.append('->%d'%(r.p-cp+x))
                elif c=='L':
                    x=[int.from_bytes(s.b[r.p:r.p+3],'little',signed=True)]; r.p+=3
                    for _ in range(r.u()+1): x.append(int.from_bytes(s.b[r.p:r.p+3],'little',signed=True)); r.p+=3
                    ar.append([a+y for y in x])
            if n in('debugline','debugfile','debug'): continue
            o.append((a,n,ar))
        return o
if __name__=='__main__':
    for f in sys.argv[2:]:
        A=ABC(f)
        for mi in A.body:
            nm=A.tr.get(mi,str(mi))
            if sys.argv[1] in('*',) or sys.argv[1] in nm:
                print('##',f,A.name,nm,A.meth[mi])
                for x in A.dis(mi): print('  ',x[0],x[1],*x[2])
