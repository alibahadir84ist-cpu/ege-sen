import sys; sys.path.insert(0,__import__('os').path.dirname(__import__('os').path.abspath(__file__))); from zirh import *
YC=-.03
def agac(o):
    bm=bmesh.new(); bm.from_mesh(o.data); a=BVHTree.FromBMesh(bm); bm.free(); return a
def duz(R,n,k=None):
    for _ in range(n):
        Q=np.pad(R,1,mode='edge'); Y=(Q[1:-1,:-2]+Q[1:-1,2:]+Q[:-2,1:-1]+Q[2:,1:-1]+4*Q[1:-1,1:-1])/8; R=Y if k is None else R*(1-k)+Y*k
    return R
def maske(A,r,M):
    W={'DEF-head':1.0}; nf,nz=105,97; fs=np.radians(np.linspace(-84,84,nf)); tt=np.linspace(0,1,nz); alt=1.5535+.075*(np.abs(fs)/fs[-1])**1.8; Z=alt[None,:]+tt[:,None]*(1.802-alt)[None,:]; R=np.zeros((nz,nf))
    for i in range(nz):
        for j,f in enumerate(fs):
            z=Z[i,j]
            d=Vector((math.sin(f),-math.cos(f),0)); h=A.ray_cast(Vector((0,YC,max(z,1.566)))+d*.3,-d,.3); R[i,j]=.3-h[3] if h[0] else np.nan
    m=np.nanmedian(R); R=np.where(np.isnan(R),m,R); kaba=duz(R,60); ince=duz(R,6); X=np.sin(fs)[None,:]*kaba
    g=lambda u,s: np.exp(-(u/s)**2)
    burun=g(X,.0185)*np.clip((1.722-Z)/.03,0,1)*np.clip((Z-1.637)/.006,0,1); T=kaba*(1-burun)+(ince+.001)*burun+.0085
    T+= .0065*g(Z-(1.7055+.26*np.abs(X)),.0055)*g(X,.062)                       # catik kas
    T+= .0025*np.clip((Z-1.742)/.002,0,1)                                        # alin plakasi
    T+= .0045*g(np.abs(X)-.047,.014)*g(Z-1.668,.016)                              # elmacik
    T-= .0045*g(np.abs(X)-.034,.013)*g(Z-1.632,.018)                              # yanak cukuru
    T+= .0055*g(np.abs(X)-.026,.013)*g(Z-1.574,.012)                              # cene kosesi
    d=np.abs((np.abs(X)-.021)*.935+(Z-1.655)*.355); T-= .0017*g(d,.0027)*np.clip((1.662-Z)/.006,0,1)*np.clip((Z-1.56)/.006,0,1)  # yanak ek yeri
    T-= .0020*g(X,.0014)*np.clip((Z-1.722)/.004,0,1)                             # alin orta cizgi
    ag=np.clip(1-np.abs(X)/.044,0,1)*g(Z-1.6145,.019); T=T*(1-.6*ag)+(duz(T,30))*.6*ag
    V=[Vector((math.sin(f)*T[i,j],YC-math.cos(f)*T[i,j],Z[i,j])) for i in range(nz) for j,f in enumerate(fs)]
    me=bpy.data.meshes.new('maske'); me.from_pydata([tuple(v) for v in V],[],[tuple(reversed(q)) for q in izgara(nz,nf,False)]); me.update(); o=bpy.data.objects.new('maske',me); bpy.context.scene.collection.objects.link(o)
    bpy.context.view_layer.objects.active=o; q=o.modifiers.new('s','SOLIDIFY'); q.thickness=.0045; q.offset=-1
    def prizma(P):
        bm=bmesh.new(); a=[bm.verts.new((x,-.30,z)) for x,z in P]; b=[bm.verts.new((x,-.06,z)) for x,z in P]; n=len(P); bm.faces.new(a); bm.faces.new(list(reversed(b)))
        for i in range(n): bm.faces.new((a[i],b[i],b[(i+1)%n],a[(i+1)%n]))
        bmesh.ops.recalc_face_normals(bm,faces=bm.faces); m_=bpy.data.meshes.new('k'); bm.to_mesh(m_); bm.free(); k=bpy.data.objects.new('kesici',m_); bpy.context.scene.collection.objects.link(k); return k
    goz=[(.0160,1.6850),(.0190,1.6925),(.0300,1.6962),(.0560,1.7045),(.0590,1.6995),(.0500,1.6868),(.0400,1.6822),(.0260,1.6812)]
    ks=[prizma(goz),prizma([(-x,z) for x,z in reversed(goz)]),prizma([(-.032,1.6085),(-.029,1.6055),(.029,1.6055),(.032,1.6085),(.032,1.6215),(.029,1.6245),(-.029,1.6245),(-.032,1.6215)])]
    for i,k in enumerate(ks): b=o.modifiers.new('b%d'%i,'BOOLEAN'); b.operation='DIFFERENCE'; b.object=k; b.solver='EXACT'
    dg=bpy.context.evaluated_depsgraph_get(); son=bpy.data.meshes.new_from_object(o.evaluated_get(dg)); o.modifiers.clear(); o.data=son
    for k in ks: bpy.data.objects.remove(k)
    o.data=son; bpy.context.view_layer.objects.active=o; q=o.modifiers.new('d','DECIMATE'); q.ratio=.5; bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.ops.object.modifier_apply(modifier='d'); son=o.data
    son.materials.clear(); son.materials.append(M['zirh'])
    for p in son.polygons: p.use_smooth=True; p.material_index=0
    son.set_sharp_from_angle(angle=math.radians(42)); uv_kutu(o)
    v=o.vertex_groups.new(name='DEF-head'); v.add(list(range(len(son.vertices))),1,'REPLACE'); o.parent=r; q=o.modifiers.new('a','ARMATURE'); q.object=r
    # agiz parmakliklari, percinler, gozler
    C=agac(o); E=Orgu()
    def yuzey(x,z): 
        h=C.ray_cast(Vector((x,-.4,z)),Vector((0,1,0)),.4); return h[0],h[1]
    for x in np.linspace(-.0265,.0265,8):
        p,_=yuzey(x,1.6275); y=p.y+.0035; a=.0016; V=[Vector((x+dx,y+dy,z)) for z in (1.603,1.627) for dx,dy in ((-a,-a),(a,-a),(a,a),(-a,a))]
        E.ekle(V,[(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],[(v.x,v.z) for v in V],W,'zirh')
    p,_=yuzey(0,1.6275); V=[Vector((x,p.y+.014+abs(x)*.3,z)) for z in (1.598,1.632) for x in (-.034,0,.034)]; E.ekle(V,[(0,1,4,3),(1,2,5,4)],[(0,0)]*6,W,'siyah')
    for x,z in [(.03,1.758),(.066,1.752),(.071,1.72),(.0735,1.668),(.0685,1.625),(.057,1.592),(.03,1.5705),(.041,1.6145)]:
        for s in (1,-1):
            p,n=yuzey(x*s,z)
            if p: percin(E,p,n,.0034,W)
    for s in (1,-1):
        c=Vector((s*.0375,-.1135,1.6915)); R_=.0137; V=[];UV=[];F=[];kat=12;n=20; yon=Vector((0,-1,0))
        for i in range(kat):
            t=PI*.55*i/(kat-1)
            for j in range(n+1): f=2*PI*j/n; V.append(c+Vector((math.sin(t)*math.cos(f),-math.cos(t),math.sin(t)*math.sin(f)))*R_*(1.012 if t<.5 else 1)); UV.append((0,0))
        G=izgara(kat,n,True); 
        for i in range(kat-1): E.ekle([V[k] for k in range(i*(n+1),(i+2)*(n+1))],izgara(2,n,True),[(0,0)]*(2*(n+1)),W,'siyah' if i<2 else ('iris' if i<4 else 'goz'))
    return o,E.nesne('yuz',r,M,aci=40)
class Agirlik:
    def __init__(s,g,yasak=()):
        s.A=agac(g); s.g=g; s.ad=[v.name for v in g.vertex_groups]; s.y=yasak
    def al(s,p):
        h=s.A.find_nearest(p); d={}
        for vi in s.g.data.polygons[h[2]].vertices:
            for q in s.g.data.vertices[vi].groups:
                n=s.ad[q.group]
                if not any(k in n for k in s.y): d[n]=d.get(n,0)+q.weight
        if not d: return {'DEF-spine.003':1.0}
        t=sum(d.values()); d=dict(sorted(((k,v/t) for k,v in d.items()),key=lambda x:-x[1])[:4]); t=sum(d.values()); return {k:v/t for k,v in d.items()}
def yatay(A,z,n,ust,yc=0.0):
    q=[]
    for j in range(n):
        f=2*PI*j/n; d=Vector((math.sin(f),-math.cos(f),0)); h=A.ray_cast(Vector((0,yc,z)),d,ust); q.append(h[3] if h[0] else np.nan)
    q=np.array(q); return np.where(np.isnan(q),ust*.93,q)
def ortulu_sil(g,z):
    for o,kos in ((g,lambda c:(.60<c.z<.97) or (.97<=c.z<1.36 and abs(c.x)<.16)),(z,lambda c:.70<c.z<1.0 and abs(c.x)<.25)):
        bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.delete(bm,geom=[f for f in bm.faces if kos(f.calc_center_median())],context='FACES'); bm.to_mesh(o.data); bm.free()
def tunik(g,A,r,M):
    n=96; O=Orgu(); Wg=Agirlik(g,('forearm','hand','f_','thumb','head')); zs=np.linspace(.985,1.515,34); R=np.array([yatay(A,z,n,.215 if z<1.3 else .20) for z in zs]); R=yumusat(R,9,7)
    F_=2*PI*np.arange(n)/n; rnd=np.random.RandomState(4); kir=sum(rnd.uniform(.4,1)*np.sin(F_*k+rnd.uniform(0,6)) for k in (13,17,22,29))/2
    V=[];UV=[];W=[]
    for i,z in enumerate(zs):
        bz=math.exp(-(z-.985)/.075); k=.017+.0055*bz*kir+.0018*np.sin(F_*9+z*31)*(1-bz)
        for j in range(n+1): q=R[i,j%n]+k[j%n]; p=Vector((math.sin(F_[j%n])*q,-math.cos(F_[j%n])*q,z)); h=Wg.A.find_nearest(p); u=(p-h[0]).dot(h[1]); p=p+h[1]*max(0,.013-u) if abs(p.x)<.21 else p; V.append(p); UV.append((j/n*1.0,z)); W.append(Wg.al(p))
    X=np.array([tuple(p) for p in V]).reshape(len(zs),n+1,3); X=np.concatenate([X[:1],duz2(X[:,:-1],2,True)[1:-1] if 0 else X[1:-1],X[-1:]]); Y=duz2(X[:,:-1],2,True); X[1:-1,:-1]=Y[1:-1]; X[:,-1]=X[:,0]; V=[Vector(p) for p in X.reshape(-1,3)]
    O.ekle(V,izgara(len(zs),n,True),UV,W,'yesil')
    # etek
    bel=R[0]+.02; nz=30; V=[];UV=[];W=[]
    kv=lambda f: .55*np.sin(f*11+.6)+.35*np.sin(f*17+2.1)+.3*np.sin(f*7+4)
    for i in range(nz):
        v=i/(nz-1); z=1.02-v*.47
        for j in range(n+1):
            f=F_[j%n]; et=1/math.sqrt((math.sin(f)/.245)**2+(math.cos(f)/(.172 if math.cos(f)>0 else .20))**2); q=bel[j%n]+(et-bel[j%n])*min(1,v*1.25)**.7+(.003+.013*v)*kv(f); p=Vector((math.sin(f)*q,-math.cos(f)*q*(1.0+.05*v)+.01*v,z+.012*v*math.sin(f*3+1))); V.append(p); UV.append((j/n*1.15,z))
            sol=1/(1+math.exp(-p.x/.028)); b=.97*min(1,max(0,(v-.05)/.42))**1.0; W.append({'DEF-hips':1-b,'DEF-thigh.L':b*sol,'DEF-thigh.R':b*(1-sol)})
    O.ekle(V,izgara(nz,n,True),UV,W,'yesil')
    # kemer, toka, keseler, kilif
    def kusak(z0,z1,o,m,ek=0.0,egim=0.0):
        V=[];UV=[]; pr=[(z0,o-.006),(z0,o),(z0+(z1-z0)*.08,o+.0035),(z1-(z1-z0)*.08,o+.0035),(z1,o),(z1,o-.006)]
        for z,k in pr:
            for j in range(n+1): f=F_[j%n]; q=np.interp(0,[0],[bel[j%n]])+k; V.append(Vector((math.sin(f)*q,-math.cos(f)*q,z+egim*math.sin(f)))); UV.append((j/n*1.1,z))
        O.ekle(V,izgara(len(pr),n,True),UV,{'DEF-hips':.55,'DEF-spine.001':.45},m)
    kusak(.985,1.045,.010,'deri');
    Wb={'DEF-hips':.55,'DEF-spine.001':.45}; y0=-(bel[0]+.0135)
    kubbe(O,Vector((0,y0,1.015)),((0,-1,0),(1,0,0),(0,0,1)),(.010,.046,.040),Wb,'altin',n=32,kat=7); kubbe(O,Vector((0,y0-.008,1.015)),((0,-1,0),(1,0,0),(0,0,1)),(.007,.027,.023),Wb,'zirh',n=28,kat=6)
    for f in (-.62,-.4,.4,.62,1.1,-1.1): 
        q=np.interp(f%(2*PI),F_,bel)+.0135; d=Vector((math.sin(f),-math.cos(f),0)); percin(O,d*q+Vector((0,0,1.015)),d,.0075,Wb,'altin')
    def kutu(c,ax,boy,Wk,m,yuv=.18):
        ax=Vector(ax).normalized(); yan=Vector((0,0,1)).cross(ax).normalized(); V=[];UV=[]; n_=16; prof=[(0,.93),(.15,1),(.85,1),(1,.9),(1.02,.6)]
        for t,k in prof:
            for j in range(n_+1): f=2*PI*j/n_; a=math.copysign(abs(math.cos(f))**yuv,math.cos(f)); b=math.copysign(abs(math.sin(f))**yuv,math.sin(f)); V.append(c+ax*boy[0]*t+yan*a*boy[1]*k*.5+Vector((0,0,1))*b*boy[2]*k*.5); UV.append((f*.03,t*boy[0]))
        F=izgara(len(prof),n_,True); F.append(tuple(range(len(V)-n_-1,len(V)-1))); O.ekle(V,F,UV,Wk,m)
    for f in (-1.02,-1.42): q=np.interp(f%(2*PI),F_,bel)+.014; d=(math.sin(f),-math.cos(f),0); kutu(Vector(d)*q+Vector((0,0,.955)),d,(.034,.062,.075),Wb,'deri'); percin(O,Vector(d)*(q+.0345)+Vector((0,0,.965)),d,.006,Wb,'altin')
    # tabanca kilifi, sag kalca
    f=1.45; q=np.interp(f,F_,bel)+.045; d=Vector((math.sin(f),-math.cos(f),0)); Wt={'DEF-thigh.L':.55,'DEF-hips':.45}; kutu(d*q+Vector((0,.0,.85)),d,(.036,.075,.18),Wt,'deri',.35); kutu(d*(q+.004)+Vector((0,-.012,.965)),d,(.026,.032,.085),Wt,'zirh',.5)
    return O.nesne('tunik',r,M,aci=50),bel
def poz_ters(r,W,P):
    """o anki durusta duran noktalari dinlenme durusuna geri tasir"""
    K={b.name:np.array(b.matrix@r.data.bones[b.name].matrix_local.inverted()) for b in r.pose.bones}; Q=[]
    for w,p in zip(W,P): m=sum(K[k]*x for k,x in w.items()); Q.append(Vector((np.linalg.inv(m)@np.array([*p,1]))[:3]))
    return Q
def kopya(l,ad):
    """pozdaki nesneleri tek carpisma govdesinde toplar"""
    dg=bpy.context.evaluated_depsgraph_get(); bm=bmesh.new()
    for o in l: me=bpy.data.meshes.new_from_object(o.evaluated_get(dg)); me.transform(o.matrix_world); bm.from_mesh(me); bpy.data.meshes.remove(me)
    me=bpy.data.meshes.new(ad); bm.to_mesh(me); bm.free(); o=bpy.data.objects.new(ad,me); bpy.context.scene.collection.objects.link(o); return o
KS,KD=5,6   # pelerin kemikleri: sutun, boy
MZ=np.arange(.02,1.62,.01)
def harita(A,fs,ust=.9,yc=.0):
    """her aci ve yukseklikte vucudun en dis yaricapi"""
    R=np.zeros((len(MZ),len(fs)))
    for i,z in enumerate(MZ):
        for j,f in enumerate(fs):
            d=Vector((math.sin(f),-math.cos(f),0)); h=A.ray_cast(Vector((0,yc,z))+d*ust,-d,ust); R[i,j]=ust-h[3] if h[0] else 0
    return R
def dokul(R,fs,r0,z0,uzun,ds,pay,egim):
    """kumas omuzdan disari kayar, bosluk buldugu an asagi duser"""
    n=int(uzun/ds)+1; P=np.zeros((n,len(fs),2))
    for j in range(len(fs)):
        rho=r0[j] if hasattr(r0,'__len__') else r0; z=z0[j] if hasattr(z0,'__len__') else z0; P[0,j]=(rho,z)
        for i in range(1,n):
            en=math.radians(90-egim(i*ds))
            for a in np.linspace(en,math.radians(-25),24):
                q,w=rho+ds*math.cos(a),z-ds*math.sin(a); k=np.interp(w,MZ,R[:,j])
                if q>=k+(pay(i*ds) if callable(pay) else pay): break
            rho,z=q,w; P[i,j]=(rho,z)
    return P
def duz2(X,n,kapali=False):
    for _ in range(n):
        Q=np.pad(X,((1,1),(0,0),(0,0)),mode='edge'); Q=np.pad(Q,((0,0),(1,1),(0,0)),mode='wrap' if kapali else 'edge'); X=(Q[1:-1,:-2]+Q[1:-1,2:]+Q[:-2,1:-1]+Q[2:,1:-1]+4*Q[1:-1,1:-1])/8
    return X
PA=1.62   # pelerinin yan kenari: aci (onden)
def pelerin(g,z,tn,r,M):
    durus(r,'Idle_Loop',1); bpy.context.view_layer.update()
    # kollar haric govde
    kol=g.copy(); kol.data=g.data.copy(); bpy.context.scene.collection.objects.link(kol); ad=[v.name for v in g.vertex_groups]; bm=bmesh.new(); bm.from_mesh(kol.data); bm.verts.ensure_lookup_table()
    sil=[bm.verts[v.index] for v in g.data.vertices if sum(q.weight for q in v.groups if any(k in ad[q.group] for k in ('arm','hand','f_','thumb')))>.6]; bmesh.ops.delete(bm,geom=sil,context='VERTS'); bm.to_mesh(kol.data); bm.free()
    C=kopya([kol,tn],'carp'); bpy.data.objects.remove(kol); A=agac(C); nu=121; T_=np.linspace(-1,1,nu); fs=np.array([math.copysign(PA+(PI-PA)*(1-abs(t)),t) if t!=0 else PI for t in T_]); fs=np.array([PI+(PI-PA)*t for t in T_])  # PA..2PI-PA
    R=harita(A,fs); R=yumusat(np.maximum(R,.0),3,6) if 0 else R
    for _ in range(4): Q=np.pad(R,1,mode='edge'); R=np.maximum(R,(Q[1:-1,:-2]+Q[1:-1,2:]+Q[:-2,1:-1]+Q[2:,1:-1])/4)
    ds=.0145; P=dokul(R,fs,.10,1.535,1.545,ds,lambda s: .006 if s<.27 else min(.028,.006+(s-.27)*.16),lambda s: 3.0 if s<.5 else 5.0); P=duz2(P,6); nv=len(P); V=[];UV=[]
    rnd=np.random.RandomState(8); fz=rnd.uniform(0,6.28,8)
    for i in range(nv):
        s=i/(nv-1); g_=np.clip((s-.19)/.45,0,1)
        for j in range(nu):
            f=fs[j]; u=(f-PI); kay=.25*math.sin(s*3+fz[0])
            a=math.sin(u*9.5+kay+fz[1]); a=math.copysign(abs(a)**.75,a); kat=(.0005+.0435*g_**1.1)*(a*.62+.5)+(.0005+.0145*g_)*(math.sin(u*17+fz[2]-kay*2)*.5+.5)+.012*g_*(math.sin(u*4.2+fz[3]+s*2)*.5+.5)
            q=P[i,j,0]+kat+.03*g_; ken=max(0,1-(1-abs(T_[j]))/.045); q+=.010*ken*g_
            V.append(Vector((math.sin(f)*q,-math.cos(f)*q,P[i,j,1]+.010*g_*math.sin(u*9.5+fz[1])*(s>.9)))); UV.append((u*.32,s*1.62*.9))
    zmin=min(v.z for v in V); V=[Vector((v.x,v.y,max(v.z,.045))) for v in V]
    # kemikler: kumasin uzerinden gecen zincirler (dinlenme durusunda)
    ters=(r.pose.bones['DEF-spine.003'].matrix@r.data.bones['DEF-spine.003'].matrix_local.inverted()).inverted(); T=[ters@v for v in V]; durus(r,None,1)
    s0=.13; bpy.context.view_layer.objects.active=r; bpy.ops.object.mode_set(mode='EDIT'); E=r.data.edit_bones
    for c in range(KS):
        j=int(round((nu-1)*c/(KS-1))); once=E['DEF-spine.003']
        for k in range(KD):
            q=lambda k_: T[int(round((s0+(1-s0)*k_/KD)*(nv-1)))*nu+j]; b=E.new('cape.%d.%d'%(c,k)); b.head=q(k); b.tail=q(k+1); b.parent=once; once=b
    bpy.ops.object.mode_set(mode='OBJECT'); W=[]
    for i in range(nv):
        s=i/(nv-1); ust=1-np.clip((s-.07)/.12,0,1); k=np.clip((s-s0)/(1-s0)*KD-.5,0,KD-1.001); k0=int(k); fk=k-k0
        for jj in range(nu):
            t=jj/(nu-1)*(KS-1); c=min(int(t),KS-2); ft=t-c; w={'DEF-spine.003':ust} if ust>.01 else {}
            for cc,a in ((c,1-ft),(c+1,ft)):
                for kk,b in ((k0,1-fk),(min(k0+1,KD-1),fk)):
                    if a*b*(1-ust)>.01: n_='cape.%d.%d'%(cc,kk); w[n_]=w.get(n_,0)+a*b*(1-ust)
            w=dict(sorted(w.items(),key=lambda x:-x[1])[:4]); s_=sum(w.values()); W.append({a:b/s_ for a,b in w.items()})
    O=Orgu(); O.ekle(T,izgara(nv,nu,False),UV,W,'yesil'); p=O.nesne('pelerin',r,M,aci=80); bpy.data.objects.remove(C); print('BILGI pelerin',nv,nu,'zmin',round(zmin,3)); return p
def kalinlastir(o,k):
    """kenari gorunen kalin kumas"""
    bpy.context.view_layer.objects.active=o; m=o.modifiers.new('s','SOLIDIFY'); m.thickness=k; m.offset=-1; o.modifiers.move(len(o.modifiers)-1,0); bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.ops.object.modifier_apply(modifier='s')
def kapuson(g,z,tn,pl,mk,r,M):
    durus(r,'Idle_Loop',1); bpy.context.view_layer.update(); C=kopya([g,z,tn],'carp'); A=agac(C); nu=97; rnd=np.random.RandomState(2); f1=rnd.uniform(0,6,8); T_=np.linspace(-1,1,nu)
    hb=r.pose.bones['DEF-head'].matrix@r.data.bones['DEF-head'].matrix_local.inverted(); X=[]
    v_=[0,.05,.12,.22,.36,.52,.68,.84,1]; nv=40
    for i in range(nv):
        v=i/(nv-1); z_=np.interp(v,v_,[1.892,1.888,1.868,1.83,1.77,1.70,1.63,1.575,1.545]); rx=np.interp(v,v_,[.003,.05,.088,.116,.131,.134,.128,.120,.120]); ra=np.interp(v,v_,[.003,.055,.10,.132,.147,.144,.130,.118,.112]); ro=np.interp(v,v_,[.003,.058,.105,.140,.166,.170,.158,.138,.122]); ac=np.interp(v,[0,.156,.179,.205,.231,.26,.31,.40,.55,.70,.85,1],[0,0,.34,.47,.56,.62,.70,.76,.78,.72,.60,.50])
        for j in range(nu):
            t=T_[j]; a=PI-abs(t)*(PI-ac); a=a if t>=0 else -a; sx,cx=math.sin(a),math.cos(a); R_=1/math.sqrt((sx/rx)**2+(cx/(ro if cx>0 else ra))**2); k=np.interp(v,[0,.2,.6,1],[0,.0015,.004,.007])*(math.sin(a*6+f1[0]+v*4)+.6*math.sin(a*11+f1[1]-v*6)); ken=.009*max(0,1-(1-abs(t))/.05)*(ac>.1)
            p=hb@Vector((sx*(R_+k+ken),-cx*(R_+k)-.012,z_)); X.append(tuple(p))
    X=np.array(X).reshape(nv,nu,3)
    # omuz ortusu: boyundan disari dokulen kisim
    son=X[-1]; fs=np.unwrap(np.arctan2(son[:,0],-son[:,1])); r0=np.hypot(son[:,0],son[:,1]); R=harita(A,fs,.7)
    for _ in range(5): Q=np.pad(R,1,mode='edge'); R=np.maximum(R,(Q[1:-1,:-2]+Q[1:-1,2:]+Q[:-2,1:-1]+Q[2:,1:-1])/4)
    ds=.0105; D=dokul(R,fs,r0,son[:,2],.30,ds,.036,lambda s: 6.0); uz_=.205+.075*np.abs(np.sin(fs))**1.5; nd=len(D); E_=D.copy()
    for j in range(nu):
        k=np.linspace(0,uz_[j]/ds,nd); E_[:,j,0]=np.interp(k,np.arange(nd),D[:,j,0]); E_[:,j,1]=np.interp(k,np.arange(nd),D[:,j,1])
    D=duz2(E_,5); D[0,:,0]=r0; D[0,:,1]=son[:,2]; Y=[]
    for i in range(1,len(D)):
        s=i/(len(D)-1); 
        for j in range(nu):
            f=fs[j]; k=(.003+.013*s)*(math.sin(f*8+f1[2]+s)+.5*math.sin(f*14+f1[3])); q=D[i,j,0]+k+.008*s; kis=1-.22*abs(math.cos(f))**2*0
            Y.append((math.sin(f)*q,-math.cos(f)*q,D[i,j,1]))
    X=np.concatenate([X,np.array(Y).reshape(-1,nu,3)]); X[3:]=duz2(X,4)[3:]; nt=len(X); W=[];UV=[]; uz=np.concatenate([[0],np.cumsum(np.linalg.norm(np.diff(X[:,nu//2],axis=0),axis=1))])
    for i in range(nt):
        q=float(np.clip((i-nv*.62)/(nv*.42),0,1)); w={'DEF-head':1-q,'DEF-spine.003':q}; w={a:b for a,b in w.items() if b>.001}
        for j in range(nu): W.append(w); UV.append((T_[j]*.42,uz[i]*1.0))
    P=[Vector(p) for p in X.reshape(-1,3)]
    T=poz_ters(r,W,P); O=Orgu(); O.ekle(T,izgara(nt,nu,False),UV,W,'yesil'); o=O.nesne('kapuson',r,M,aci=80); bm=bmesh.new(); bm.from_mesh(o.data); bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=.0006); bm.to_mesh(o.data); bm.free(); o['nu']=nu; o['nt']=nt; o['kose']=[c for s_ in (0,1) for c in tuple(T[(nv+int((nt-nv)*.42))*nu+(9 if s_==0 else nu-10)])]; kalinlastir(o,.004); bpy.data.objects.remove(C); return o
def tokalar(pl,ks,r,M):
    durus(r,None,1); A=agac(ks); O=Orgu(); W={'DEF-spine.003':1.0}; Q=[]; k_=list(ks['kose'])
    for c in (Vector(k_[:3]),Vector(k_[3:])):
        h=A.find_nearest(c); n=h[1]; n=n if n.y<0 else -n; n=(n+Vector((0,-.5,.05))).normalized(); p=h[0]+n*.006; ust=(Vector((0,0,1))-n*n.z).normalized(); yan=n.cross(ust); Q.append(p+n*.012)
        kubbe(O,p,(n,yan,ust),(.012,.038,.038),W,'altin',n=36,kat=8,son=.62); kubbe(O,p+n*.0085,(n,yan,ust),(.009,.021,.021),W,'altin',n=28,kat=6)
        for k in range(12): f=2*PI*k/12; percin(O,p+(yan*math.cos(f)+ust*math.sin(f))*.0295+n*.0055,n,.0034,W,'altin')
    C=kopya([bpy.data.objects['tunik'],ks],'c2'); B=agac(C); bpy.data.objects.remove(C)
    for sar,say in ((.03,27),(.062,31)):   # iki sira zincir
        for k in range(1,say):
            t=k/say; c=Q[0].lerp(Q[1],t); c.z-=sar*4*t*(1-t); h=B.ray_cast(Vector((c.x,-.6,c.z)),Vector((0,1,0)),1.0)
            if h[0]: c.y=h[0].y-.006
            V=[];UV=[]; y_=(Vector((0,1,.2)) if k%2 else Vector((0,.25,1))).normalized(); x=Vector((1,0,sar*4*(2*t-1)/max(.1,(Q[1]-Q[0]).length))).normalized()
            for i in range(9):
                f=2*PI*i/8; m_=c+x*math.cos(f)*.0066+y_*math.sin(f)*.0042; d=(x*math.cos(f)+y_*math.sin(f)).normalized(); e=x.cross(y_).normalized()
                for j in range(6): h_=2*PI*j/5; V.append(m_+(d*math.cos(h_)+e*math.sin(h_))*.0014); UV.append((0,0))
            O.ekle(V,izgara(9,5,True),UV,W,'altin')
    return O.nesne('tokalar',r,M,aci=45)
def hepsi():
    g,r=yukle(); M=malzemeler(); A=agac(g); z=zirh(g,r,M); e=el(g,r,M); mk,yz=maske(A,r,M); tn,bel=tunik(g,A,r,M); pl=pelerin(g,z,tn,r,M); ks=kapuson(g,z,tn,pl,mk,r,M); tk=tokalar(pl,ks,r,M); durus(r,None,1)
    gizle(g); ortulu_sil(g,z)
    for q in ('koyu','ten'): g.data.materials.append(M[q])
    for p in g.data.polygons: c=p.center; p.material_index=1 if (c.z>1.655 and c.z<1.725 and c.y<-.05) else 0
    uv_kutu(g); print('UCGEN',{o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o in bpy.data.objects if o.type=='MESH'}); return g,r,M
if __name__=='__main__':
    g,r,M=hepsi(); bpy.ops.wm.save_as_mainfile(filepath=S+'/3_kumas.blend')
    durus(r,'Idle_Loop',1); cek(S+'/k0.png',(1.3,-3.7,1.45),(0,0,.95),lens=62,boy=(700,1000),ornek=24); cek(S+'/k1.png',(.45,-1.9,1.62),(0,0,1.5),lens=88,boy=(700,1000),ornek=32); cek(S+'/k2.png',(-2.4,2.9,1.6),(0,0,.95),lens=62,boy=(700,1000),ornek=24)
