import sys; sys.path.insert(0,__import__('os').path.dirname(__import__('os').path.abspath(__file__))); from ortak import *
import numpy as np, bmesh, random
from mathutils.bvhtree import BVHTree
random.seed(3); PI=math.pi
def yukle():
    bpy.ops.wm.open_mainfile(filepath=S+'/1_bagli.blend'); g=bpy.data.objects['govde']; r=bpy.data.objects['Rig']; r.animation_data.action=None
    for p in r.pose.bones: p.matrix_basis=Matrix()
    bpy.context.view_layer.update(); g.data.materials.clear(); return g,r
def dokulu(ad,klasor,renk,metal,olcek,puruz=1.0,normal=1.0):
    m=mat(ad,renk,metal,.5); nt=m.node_tree; b=nt.nodes['Principled BSDF']; d=S+'/tex/%s/%s_1K-JPG_'%(klasor,klasor)
    uv=nt.nodes.new('ShaderNodeUVMap'); mp=nt.nodes.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value=(olcek,)*3; nt.links.new(uv.outputs[0],mp.inputs[0])
    def im(dosya,ren):
        t=nt.nodes.new('ShaderNodeTexImage'); t.image=bpy.data.images.load(d+dosya,check_existing=True); t.image.colorspace_settings.name='sRGB' if ren else 'Non-Color'; nt.links.new(mp.outputs[0],t.inputs[0]); return t
    c=im('Color.jpg',1); mx=nt.nodes.new('ShaderNodeMix'); mx.data_type='RGBA'; mx.blend_type='MULTIPLY'; mx.inputs[0].default_value=1; nt.links.new(c.outputs[0],mx.inputs[6]); mx.inputs[7].default_value=(*renk,1); nt.links.new(mx.outputs[2],b.inputs['Base Color'])
    p=im('Roughness.jpg',0); mm=nt.nodes.new('ShaderNodeMath'); mm.operation='MULTIPLY'; mm.inputs[1].default_value=puruz; nt.links.new(p.outputs[0],mm.inputs[0]); nt.links.new(mm.outputs[0],b.inputs['Roughness'])
    n=im('NormalGL.jpg',0); nm=nt.nodes.new('ShaderNodeNormalMap'); nm.inputs[0].default_value=normal; nt.links.new(n.outputs[0],nm.inputs[1]); nt.links.new(nm.outputs[0],b.inputs['Normal']); return m
def malzemeler():
    return {'zirh':dokulu('m_zirh','Metal046A',(2.9,3.0,3.15),1.0,2.2,.95,.7),'koyu':dokulu('m_koyu','Chainmail004',(.55,.58,.6),.9,9.0),'yesil':dokulu('m_yesil','Fabric061',(.024,.128,.047),0,5.0,1.0,1.0),
     'deri':dokulu('m_deri','Leather037',(.8,.62,.5),0,3.0,.9),'altin':dokulu('m_altin','Metal048A',(1.0,.78,.42),1.0,2.0,1.0),'goz':mat('m_goz',(.9,.92,.9),0,.12),'iris':mat('m_iris',(.03,.26,.10),0,.1),'ten':mat('m_ten',(.55,.36,.27),0,.55),'siyah':mat('m_siyah',(.012,.014,.013),0,.7)}
class Orgu:
    """tepe, yuz, uv, agirlik ve malzeme toplayici"""
    def __init__(s): s.v=[]; s.f=[]; s.uv=[]; s.w=[]; s.m=[]
    def ekle(s,V,F,UV,W,m):
        V=[Vector(x) for x in V]; c=sum(V,Vector())/len(V); t=0.0   # yuzler disa baksin
        for q in F:
            m_=sum((V[i] for i in q),Vector())/len(q); n_=Vector()
            for a_ in range(1,len(q)-1): n_+=(V[q[a_]]-V[q[0]]).cross(V[q[a_+1]]-V[q[0]])
            t+=n_.dot(m_-c)
        if t<0: F=[tuple(reversed(q)) for q in F]
        k=len(s.v); s.v+= [tuple(x) for x in V]; s.f+=[tuple(i+k for i in q) for q in F]; s.uv+=UV; s.w+=W if isinstance(W,list) else [W]*len(V); s.m+=[m]*len(F)
    def nesne(s,ad,r,M,aci=38,uvk=None):
        me=bpy.data.meshes.new(ad); me.from_pydata(s.v,[],s.f); ms=sorted(set(s.m))
        for q in ms: me.materials.append(M[q])
        me.polygons.foreach_set('material_index',[ms.index(q) for q in s.m]); me.polygons.foreach_set('use_smooth',[True]*len(s.f))
        l=me.uv_layers.new(name='UVMap')
        for p in me.polygons:
            for li,vi in zip(p.loop_indices,p.vertices): l.data[li].uv=s.uv[vi]
        o=bpy.data.objects.new(ad,me); bpy.context.scene.collection.objects.link(o)
        for b in sorted({k for w in s.w for k in w}): o.vertex_groups.new(name=b)
        for i,w in enumerate(s.w):
            for b,x in w.items(): o.vertex_groups[b].add([i],x,'REPLACE')
        me.set_sharp_from_angle(angle=math.radians(aci)); o.parent=r; q=o.modifiers.new('a','ARMATURE'); q.object=r; me.validate(); me.update(); return o
def izgara(n,m,kapali):
    F=[]
    for i in range(n-1):
        for j in range(m if kapali else m-1): F.append((i*(m+1 if kapali else m)+j,i*(m+1 if kapali else m)+j+1,(i+1)*(m+1 if kapali else m)+j+1,(i+1)*(m+1 if kapali else m)+j))
    return F
def yumusat(R,ks,kf):
    for _ in range(kf): R=(np.roll(R,1,1)+2*R+np.roll(R,-1,1))/4
    for _ in range(ks):
        Q=np.vstack([R[:1],R,R[-1:]]); R=(Q[:-2]+2*Q[1:-1]+Q[2:])/4
    return R
class Kemik:
    def __init__(s,r,ad,agac): b=r.data.bones[ad]; s.ad=ad; s.M=b.matrix_local.copy(); s.o=s.M.translation; s.y=s.M.to_3x3()@Vector((0,1,0)); s.L=b.length; s.agac=agac
    def cerceve(s,on):  # on: phi=0 yonu
        on=Vector(on); x=(on-s.y*on.dot(s.y)).normalized(); z=x.cross(s.y); return x,z
    def olc(s,sl,n,on,ust=.12,ks=2,kf=2,orta=None):
        x,z=s.cerceve(on); R=np.zeros((len(sl),n))
        for i,t in enumerate(sl):
            p=s.o+s.y*(t*s.L)+(orta(t) if orta else Vector())
            for j in range(n):
                f=2*PI*j/n; d=x*math.cos(f)+z*math.sin(f); h=s.agac.ray_cast(p,d,ust); R[i,j]=h[3] if h[0] else np.nan
        for i in range(len(sl)):
            a=R[i]; k=np.isnan(a); o_=np.nanmedian(a) if (~k).any() else .04; R[i]=np.minimum(np.where(k,o_,a),o_*(1.18 if ust<.03 else 1.6))
        return yumusat(R,ks,kf)
def boru(O,K,prof,on,n=28,m='zirh',ust=.12,W=None,sekil=None,ks=3,kf=2,orta=None,ref=24):
    """prof: [(oran, kabarti)] sirayla; vucudun kesitini izleyen plaka"""
    s0,s1=min(p[0] for p in prof),max(p[0] for p in prof); sl=np.linspace(s0,s1,ref); R=K.olc(sl,n,on,ust,ks,kf,orta); x,z=K.cerceve(on); V=[];UV=[]
    ort=float(np.mean(R)); bv=0; once=None
    for (t,o) in prof:
        q=(t-s0)/(s1-s0+1e-9)*(ref-1); i=min(int(q),ref-2); a=q-i; rr=R[i]*(1-a)+R[i+1]*a
        if once is not None: bv+=math.hypot((t-once[0])*K.L,o-once[1])
        once=(t,o)
        for j in range(n+1):
            f=2*PI*j/n; k=o+(sekil(t,f) if sekil else 0); d=x*math.cos(f)+z*math.sin(f); V.append(K.o+K.y*(t*K.L)+(orta(t) if orta else Vector())+d*(rr[j%n]+k)); UV.append((f*ort,bv))
    O.ekle(V,izgara(len(prof),n,True),UV,W or {K.ad:1.0},m)
def lam(a,b,o1=.005,o2=.011,kal=.0025,ic=.002):
    """tek plaka: ustu iceride, alti disari acilir, kenari kalin"""
    return [(a,ic),(a+(b-a)*.06,o1),(a+(b-a)*.35,o1+(o2-o1)*.25),(a+(b-a)*.7,o1+(o2-o1)*.62),(b-(b-a)*.05,o2),(b,o2),(b+(b-a)*.02,o2-kal*.5),(b+(b-a)*.015,ic)]
def percin(O,p,n,r,W,m='zirh'):
    n=Vector(n).normalized(); a=n.orthogonal().normalized(); b=n.cross(a); V=[p+n*r*.75]; UV=[(0,0)]; F=[]; k=8
    for h,q in ((.5,.62),(0,1.0)):
        for j in range(k): f=2*PI*j/k; V.append(p+n*r*.75*h+(a*math.cos(f)+b*math.sin(f))*r*q); UV.append((math.cos(f)*r,math.sin(f)*r))
    for j in range(k): F.append((0,1+j,1+(j+1)%k)); F.append((1+j,1+k+j,1+k+(j+1)%k,1+(j+1)%k))
    O.ekle(V,F,UV,W,m)
def kubbe(O,p,eks,r,W,m='zirh',n=20,kat=7,bas=.0,son=.5,dis=None):
    """elipsoid parca: dirsek, diz, toka"""
    ax,ay,az=[Vector(e).normalized() for e in eks]; V=[];UV=[]
    for i in range(kat):
        t=(bas+(son-bas)*i/(kat-1))*PI
        for j in range(n+1): f=2*PI*j/n; q=dis(t,f) if dis else 1.0; V.append(p+ax*(math.cos(t)*r[0])+(ay*math.cos(f)*r[1]+az*math.sin(f)*r[2])*math.sin(t)*q); UV.append((f*r[1],t*r[0]))
    O.ekle(V,izgara(kat,n,True),UV,W,m)
def zirh(g,r,M):
    bm=bmesh.new(); bm.from_mesh(g.data); A=BVHTree.FromBMesh(bm); O=Orgu(); B=r.data.bones
    for t,s in (('L',1),('R',-1)):
        dis=Vector((0,0,1)); arka=Vector((0,1,0))
        ua=Kemik(r,'DEF-upper_arm.'+t,A); fa=Kemik(r,'DEF-forearm.'+t,A); ha=Kemik(r,'DEF-hand.'+t,A); th=Kemik(r,'DEF-thigh.'+t,A); sh=Kemik(r,'DEF-shin.'+t,A)
        # omuz lamlari ve ust kol
        for i in range(4): boru(O,ua,lam(-.02+i*.135,.15+i*.135,.012,.022-i*.0015),dis,n=30,ust=.085,ks=6,kf=5)
        for i in range(3): boru(O,ua,lam(.53+i*.115,.67+i*.115,.007,.013),dis,n=28,ust=.08,ks=4,kf=3)
        # dirseklik
        W={'DEF-forearm.'+t:.5,'DEF-upper_arm.'+t:.5}
        kubbe(O,fa.o+Vector((0,.004,0)),(arka,Vector((s,0,0)),Vector((0,0,1))),(.062,.062,.062),W,kat=9,son=.56)
        kubbe(O,fa.o+Vector((0,.012,.052)),(Vector((0,.15,1)),Vector((1,0,0)),Vector((0,1,0))),(.016,.038,.038),W,kat=6)
        kubbe(O,fa.o+Vector((0,.014,.066)),(Vector((0,.15,1)),Vector((1,0,0)),Vector((0,1,0))),(.009,.014,.014),W,kat=5,m='altin')
        # on kol: uzun plaka, sirtinda kaburga, bilekte acilan manset
        kab=lambda t_,f: .0045*math.exp(-((f if f<PI else f-2*PI)/.16)**2)
        boru(O,fa,lam(.1,.6,.007,.012),dis,n=32,sekil=kab,ks=3)
        boru(O,fa,[(1.0,.004),(.97,.0065),(.9,.0085),(.82,.0125),(.72,.0185),(.62,.0255),(.555,.0305),(.545,.031),(.54,.0295),(.548,.026),(.62,.02)],dis,n=32,sekil=kab,ks=4)
        x,z=fa.cerceve(dis)
        for j in range(8):
            f=2*PI*(j+.5)/8; d=x*math.cos(f)+z*math.sin(f); h=A.ray_cast(fa.o+fa.y*fa.L*.585,d,.1)
            if h[0]: percin(O,h[0]+d*.0285,d,.0042,{fa.ad:1})
        # parmak plakalari
        for n_ in ('f_index','f_middle','f_ring','f_pinky','thumb'):
            for k in (1,2,3):
                b=Kemik(r,'DEF-%s.0%d.%s'%(n_,k,t),A); a0=.12 if k==1 else .02
                boru(O,b,lam(a0,.56,.0016,.0034,.0010,.0004),dis,n=12,ust=.018,ks=1,kf=2,ref=8); boru(O,b,lam(.5,1.0 if k<3 else .86,.0014,.0030,.0010,.0004),dis,n=12,ust=.018,ks=1,kf=2,ref=8)
                if k<3: kubbe(O,b.o+b.y*b.L+dis*.0055,(dis,b.y,b.y.cross(dis)),(.0055,.0085,.0085),{b.ad:.5,'DEF-%s.0%d.%s'%(n_,k+1,t):.5},n=10,kat=4)
        # el sirti: bilekten eklemlere uc lam
        on=Vector((0,-1,0))
        # bacak: uyluk, diz, kaval, bilek
        for i in range(3): boru(O,th,lam(.42+i*.155,.6+i*.155,.009,.016),on,n=34,ust=.13,ks=4,kf=4)
        W={'DEF-shin.'+t:.5,'DEF-thigh.'+t:.5}
        kubbe(O,sh.o+Vector((0,-.018,.0)),(on,Vector((1,0,0)),Vector((0,0,1))),(.066,.064,.078),W,n=24,kat=9,son=.55,dis=lambda t_,f: 1+.05*math.cos(2*f))
        kubbe(O,sh.o+Vector((s*.058,-.004,.0)),(Vector((s,-.2,0)),Vector((0,1,0)),Vector((0,0,1))),(.018,.044,.05),W,n=18,kat=6)
        percin(O,sh.o+Vector((s*.0755,-.0075,0)),(s,-.2,0),.012,W,'altin')
        sirt=lambda t_,f: .010*math.exp(-((f if f<PI else f-2*PI)/.13)**2)
        boru(O,sh,lam(.13,.86,.009,.014),on,n=36,sekil=sirt,ks=4,kf=3)
        for i in range(2): boru(O,sh,lam(.82+i*.075,.92+i*.075,.009,.014),on,n=30,ks=4,kf=4)
        boru(O,sh,[(.18,.012),(.10,.018),(.04,.0245),(.02,.026),(.018,.024),(.03,.02)],on,n=32,ks=4,kf=4)
        # cizme: ayagi saran genis lamlar, ucu kapali
        ayak=[v.co for v in g.data.vertices if v.co.z<.1 and v.co.x*s>0]
        def bicim(y):
            en,son=min(c.y for c in ayak),max(c.y for c in ayak); y_=max(min(y,son-.03),en+.035); k=.012
            while True:
                D=[c for c in ayak if abs(c.y-y_)<k]
                if len(D)>7: break
                k+=.006
            q=[c.x for c in D]; lo,hi=min(q),max(q); zz=max(c.z for c in D) if y_<-.03 else .085; return (lo+hi)/2,(hi-lo)/2,zz
        ys_=np.linspace(-.32,.11,44); Bc=np.array([bicim(y) for y in ys_])
        for _ in range(5): Bc=(np.vstack([Bc[:1],Bc[:-1]])+2*Bc+np.vstack([Bc[1:],Bc[-1:]]))/4
        def kes(y,ek):
            cx,w,h=[np.interp(y,ys_,Bc[:,k]) for k in range(3)]; uc=max(0,1-max(0,(-y-.19)/.118)**2.8)**.5; tp=max(0,1-max(0,(y-.045)/.062)**2.4)**.5; k=max(uc*tp,.03); a=(w*1.04+ek)*k; b=(h*.96+ek)*max(uc**.7*tp**.5,.03); q=[]
            for j in range(25):
                f=2*PI*j/24; x_,z_=math.sin(f),math.cos(f); q.append(Vector((cx+a*math.copysign(abs(x_)**.8,x_),y,max(.012+(b if z_>0 else .02)*math.copysign(abs(z_)**.9,z_),-.004))))
            return q
        def cizme(L,W_,kapak=False):
            V=[];UV=[]
            for y,e in L: V+=kes(y,e); UV+=[(2*PI*j/24*.045,y) for j in range(25)]
            F=izgara(len(L),24,True)
            if kapak: F.append(tuple(range(len(V)-25,len(V)-1)))
            O.ekle(V,F,UV,W_,'zirh')
        F_={'DEF-foot.'+t:1.0}; T_={'DEF-toe.'+t:1.0}
        cizme([(.106,.004),(.1,.007),(.085,.009),(.05,.010),(.01,.011),(-.02,.012),(-.022,.010),(-.018,.006)],F_)
        for i in range(3): y=-.012-i*.034; cizme([(y,.006),(y-.004,.009),(y-.022,.0115),(y-.042,.0135),(y-.0425,.011),(y-.038,.007)],F_)
        cizme([(-.1,.007),(-.108,.010),(-.14,.012),(-.17,.0125),(-.2,.012),(-.23,.011),(-.26,.010),(-.28,.009),(-.293,.008),(-.301,.007),(-.306,.006)],T_,True)
    bm.free(); return O.nesne('zirh',r,M,aci=34)
def el(g,r,M):
    """gercek eller: celik eldiven"""
    ad=[v.name for v in g.vertex_groups]; sec=set()
    for v in g.data.vertices:
        w=sum(q.weight for q in v.groups if any(k in ad[q.group] for k in ('hand','f_','thumb')))
        if w>.45: sec.add(v.index)
    e=g.copy(); e.data=g.data.copy(); e.name='el'; bpy.context.scene.collection.objects.link(e); bm=bmesh.new(); bm.from_mesh(e.data); bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.index not in sec],context='VERTS'); bm.normal_update()
    for v in bm.verts: v.co+=v.normal*.0012
    bm.to_mesh(e.data); bm.free(); e.data.materials.clear(); e.data.materials.append(M['zirh']); uv_kutu(e,1.0); return e
def gizle(g):
    ad=[v.name for v in g.vertex_groups]; sil=[v.index for v in g.data.vertices if sum(q.weight for q in v.groups if any(k in ad[q.group] for k in ('hand','f_','thumb')))>.75 or v.co.z<.075]
    bm=bmesh.new(); bm.from_mesh(g.data); bm.verts.ensure_lookup_table(); bmesh.ops.delete(bm,geom=[bm.verts[i] for i in sil],context='VERTS'); bm.to_mesh(g.data); bm.free()
def uv_kutu(o,k=1.0):
    me=o.data; l=me.uv_layers.get('UVMap') or me.uv_layers.new(name='UVMap'); l.active=True
    for x in [x.name for x in me.uv_layers if x.name!='UVMap']: me.uv_layers.remove(me.uv_layers[x])
    l=me.uv_layers['UVMap']
    for p in me.polygons:
        n=p.normal; a=max(range(3),key=lambda i:abs(n[i]))
        for li,vi in zip(p.loop_indices,p.vertices): c=me.vertices[vi].co; l.data[li].uv=((c.y,c.z),(c.x,c.z),(c.x,c.y))[a]
def durus(r,ad,k):
    a=bpy.data.actions.get(ad) if ad else None; r.animation_data.action=a
    if a and a.slots: r.animation_data.action_slot=a.slots[0]
    if a is None:
        for p in r.pose.bones: p.matrix_basis=Matrix()
    bpy.context.scene.frame_set(k)
if __name__=='__main__':
    g,r=yukle(); M=malzemeler(); z=zirh(g,r,M); e=el(g,r,M); gizle(g); g.data.materials.append(M['koyu']); uv_kutu(g,1.0); print('UCGEN zirh',sum(len(p.vertices)-2 for p in z.data.polygons),'el',sum(len(p.vertices)-2 for p in e.data.polygons))
    bpy.ops.wm.save_as_mainfile(filepath=S+'/2_zirh.blend')
    durus(r,'Idle_Loop',10); cek(S+'/z0.png',(1.5,-3.6,1.35),(0,0,.95),lens=62,boy=(700,1000),ornek=24); durus(r,'Spell_Simple_Shoot',8); cek(S+'/z1.png',(1.6,-2.2,1.6),(.15,-.3,1.3),lens=62,boy=(700,1000),ornek=24); durus(r,'Sitting_Idle_Loop',5); cek(S+'/z2.png',(1.7,-3.2,1.2),(0,-.1,.65),lens=62,boy=(700,1000),ornek=24)
