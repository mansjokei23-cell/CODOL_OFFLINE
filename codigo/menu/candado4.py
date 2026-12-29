import struct,sys; from asm import *
d=open('base.gfx','rb').read()
n=d[8]>>3; p=8+(5+4*n+7)//8+4; T=[]
while p<len(d):
    h,=struct.unpack_from('<H',d,p); t=h>>6; l=h&63; q=p+2; ln=0
    if l==63: l,=struct.unpack_from('<I',d,q); q+=4; ln=1
    T.append([p,q,l,t,None]); p=q+l
    if t==0: break
cls={}
for i,x in enumerate(T):
    if x[3]==82:
        b=d[x[1]:x[1]+x[2]]
        for c in(b'UiCppMatchSelectView',b'MatchSelectPVEPanel2',b'MatchSelectPVPPanel2',b'MatchSelectModeOption',b'WarGodProgressPanel',b'MatchSelectView',b'OnboardingChallengesCheckbox'):
            if c in b:
                open('q.abc','wb').write(b); A=ABC('q.abc')
                if A.cls and A.cls[0][0]==c.decode() and (c!=b'OnboardingChallengesCheckbox' or b'fitTextFieldByLength' in b): cls[c.decode()]=(i,b)
E_={k:Ed(v[1]) for k,v in cls.items()}; print(sorted(E_))
PRX='PROXIMAMENTE'; MSG='PROXIMAMENTE: este modo todavia no esta disponible.'
raw=lambda L:[(a,o,x) for a,o,x in L]
def at(L,a): return [i for i,x in enumerate(L) if x[0]==a][0]
def cp(L,a,b): return [(None,o,x) for q,o,x in L if a<=q<b]
# 1 lista de misiones y textos
e=E_['UiCppMatchSelectView']; N='UiCppMatchSelectView.CPP_GetHeroOpsMaps'; L=raw(e.ins(N))
lk=L[at(L,121)][2][0]; idm=e.name('id',lk); nmm=e.name('name',lk); ix=e.name('indexOf',lk)
new=[(119,'getlocal_1',[]),(None,'getproperty',[idm]),(None,'getlocal_1',[]),(None,'getproperty',[nmm]),(None,'add',[]),(None,'coerce_s',[]),(None,'setlocal',[5])]
for x in('crash_tropical','CRASH_TROPICAL','坠机之地','Zona del accidente'):
    new+=[(None,'getlocal',[5]),(None,'pushstring',[e.str(x)]),(None,'callproperty',[ix,1]),(None,'pushbyte',[0]),(None,'ifge',[('@','si')])]
new+=[(None,'getlocal_1',[]),(None,'pushtrue',[]),(None,'setproperty',[lk]),(None,'jump',[('@',137)]),('si','getlocal_1',[]),(None,'pushfalse',[]),(None,'setproperty',[lk])]
e.put(N,L[:at(L,119)]+new+L[at(L,137):],1,1)
def tx(x):
    return x.replace(b'No disponible en la version sin conexion.',b'Proximamente.').replace(b'Escuadron del fin del mundo',b'Escuadron final')
e.rep(tx)
# 2 panel cooperativo
e=E_['MatchSelectPVEPanel2']; N='MatchSelectPVEPanel2.onStartMatch'; L=raw(e.ins(N))
U=raw(e.ins('MatchSelectPVEPanel2.updateHeroOpsDisplay')); nmU=U[at(U,133)][2][0]; lk=e.name('locked',nmU)
pre=[('ini',L[at(L,13)][1],L[at(L,13)][2])]+cp(L,16,25)+[(None,'ifne',[('@',13)])]+cp(L,100,107)+[(None,'getlocal_1',[]),(None,'pushnull',[]),(None,'ifeq',[('@',13)]),(None,'getlocal_1',[]),(None,'getproperty',[lk]),(None,'iffalse',[('@',13)]),(None,'jump',[('@',48)])]
e.put(N,L[:at(L,13)]+pre+L[at(L,13):],1)
i=at(U,136); e.put('MatchSelectPVEPanel2.updateHeroOpsDisplay',U[:i]+[(None,'getlocal',[4]),(None,'getproperty',[lk]),(None,'iffalse',[('@',136)]),(None,'pushstring',[e.str(' - '+PRX)]),(None,'add',[])]+U[i:],1)
M1=b'Modo bloqueado: no esta disponible en la version sin conexion.'
for k in('MatchSelectPVEPanel2','MatchSelectPVPPanel2'):
    assert M1 in E_[k].raw; E_[k].rep(lambda x:x.replace(M1,MSG.encode()))
# 3 boton de modo: texto junto al candado
e=E_['MatchSelectModeOption']; N='MatchSelectModeOption.setData'; L=raw(e.ins(N))
vis=[x[2][0] for x in L if x[1]==CODE['setproperty'] and e.A.m[x[2][0]][0]=='visible'][0]; txt=L[at(L,312)][2][0]; I=raw(e.ins('MatchSelectModeOption.<init>')); wid=I[at(I,34)][2][0]
assert e.A.m[txt][0]=='text' and e.A.m[wid][0]=='width'
un=cp(L,592,596); lo=cp(L,581,585)
Ii=raw(e.ins('MatchSelectModeOption.<init>')); fs=[x[2][0] for x in Ii if x[0]==148][0]; assert e.A.m[fs][0]=='fontSize'
tw=[x[2][0] for x in L if x[0]==569][0]; assert e.A.m[tw][0]=='textWidth'
ml=[x for x in Ii if x[0] in(13,15)]; assert all(e.A.m[x[2][0]][0]=='myLabel' for x in ml); lab=[(None,x[1],x[2]) for x in ml]
aj=lab+[(None,'pushbyte',[32]),(None,'setproperty',[fs])]+lab+[(None,'getproperty',[tw]),(None,'pushshort',[332]),(None,'ifngt',[('@','cabe')])]+lab+[(None,'pushshort',[10624])]+lab+[(None,'getproperty',[tw]),(None,'divide',[]),(None,'convert_i',[]),(None,'setproperty',[fs]),('cabe','nop',[])]
e.put(N,L[:at(L,643)]+aj+lo+[(None,'getproperty',[vis]),(None,'iffalse',[('@',643)])]+un+[(None,'pushshort',[240]),(None,'setproperty',[wid])]+un+[(None,'pushstring',[e.str(PRX)]),(None,'setproperty',[txt])]+L[at(L,643):])
# 4 boton Jugar de Liga
e=E_['WarGodProgressPanel']; N='WarGodProgressPanel.onStartMatchClickHandler'; L=raw(e.ins(N))
b=cp(L,20,34); b=[(None,o,[e.str('PROXIMAMENTE: el modo Liga todavia no esta disponible.')]) if o==0x2c else (l,o,x) for l,o,x in b]
e.put(N,cp(L,0,2)+b)
# 5 pestana Liga
e=E_['MatchSelectView']; N='MatchSelectView.initStage'; L=raw(e.ins(N))
assert e.A.m[L[at(L,120)][2][0]][0]=='MATCH_SELECT_MENU_OPTION_WARGOD'
i,j=at(L,116),at(L,122); L=L[:i]+[(116,'pushstring',[e.str('LIGA - '+PRX)])]+L[j:]
wg=[x for x in L if x[0]==114][0]; ro=[x for x in L if x[0]==181][0]
blk=[(None,o,(wg[2] if q==181 else x)) for q,o,x in L if isinstance(q,int) and 176<=q<185]+[(None,'pushstring',[0 or e.str('')])]+cp(L,198,202)
i=at(L,202); L=L[:i]+blk+L[i:]; e.put(N,L)
# 6 lista de entrenamientos: margen y frases cortas
e=E_['OnboardingChallengesCheckbox']; N='OnboardingChallengesCheckbox.<static>'; L=raw(e.ins(N))
L=[(a,o,[266]) if o==0x25 and x==[285] else (a,o,x) for a,o,x in L]; assert any(x==[266] for _,_,x in L); e.put(N,L)
N='OnboardingChallengesCheckbox.setData'; L=raw(e.ins(N)); i=at(L,74); tx_=L[at(L,70)]; assert e.A.m[tx_[2][0]][0]=='text',tx_
up=[x[2][0] for x in L if x[0]==146][0]; assert e.A.m[up][0]=='toUpperCase'; rp=e.name('replace',up); lb=L[at(L,65)][2]
R_=[('enemigos apuntando con la mira','con mira'),('Elimina a ','Mata a '),(' enemigos con ',' con '),('ametralladora ligera','ametralladora'),(' de personaje',''),('Reclama la recompensa','Reclama el premio')]
blk=[(None,'getlocal_0',[]),(None,'getproperty',lb),(None,'getlocal_0',[]),(None,'getproperty',lb),(None,'getproperty',tx_[2])]
for a,b in R_: blk+=[(None,'pushstring',[e.str(a)]),(None,'pushstring',[e.str(b)]),(None,'callproperty',[rp,2])]
blk+=[(None,'setproperty',tx_[2])]; e.put(N,L[:i]+blk+L[i:],1)
for k,(i,b) in cls.items(): T[i][4]=E_[k].build()
o=d[:T[0][0]]
for a,q,l,t,nb in T:
    if nb is None: nb=d[q:q+l]; hd=d[a:q]
    else: hd=struct.pack('<HI',(t<<6)|63,len(nb))
    o+=hd+nb
# nombres internos con el nombre del usuario: mismo largo en todo el archivo
import re
o=o[:4]+struct.pack('<I',len(o))+o[8:]; open('campana4.gfx','wb').write(o); print(len(d),len(o))
