import sys; sys.path.insert(0,__import__('os').path.dirname(__import__('os').path.abspath(__file__))); from eklem import *
from mathutils import Quaternion
import numpy as np
# --- insan govdesindeki eklemler (sol taraf, A durusu)
U=[Vector((.415,-.17,.744)),Vector((.431,-.14,.717)),Vector((.425,-.106,.714)),Vector((.422,-.06,.722))]
K=[Vector((.385,-.146,.808)),Vector((.392,-.122,.803)),Vector((.396,-.098,.804)),Vector((.398,-.073,.806))]
P={'DEF-hips':((0,.0,.845),(0,-.012,.93)),'DEF-spine.001':((0,-.012,.93),(0,-.006,1.06)),'DEF-spine.002':((0,-.006,1.06),(0,.008,1.2)),'DEF-spine.003':((0,.008,1.2),(0,.012,1.355)),
 'DEF-neck':((0,.012,1.375),(0,-.02,1.46)),'DEF-head':((0,-.02,1.46),(0,-.024,1.54)),
 'DEF-shoulder.L':((.018,-.03,1.345),(.165,.02,1.335)),'DEF-upper_arm.L':((.17,.02,1.315),(.287,-.003,1.10)),'DEF-forearm.L':((.287,-.003,1.10),(.377,-.065,.88)),'DEF-hand.L':((.377,-.065,.88),(.385,-.09,.84)),
 'DEF-thigh.L':((.085,-.005,.87),(.135,.012,.47)),'DEF-shin.L':((.135,.012,.47),(.17,.05,.10)),'DEF-foot.L':((.17,.05,.10),(.212,-.065,.018)),'DEF-toe.L':((.212,-.065,.018),(.235,-.15,.018))}
for n,u,k in zip(['index','middle','ring','pinky'],U,K):
    d=u-k
    for i,(a,b_) in enumerate([(0,.45),(.45,.74),(.74,1.0)]): P['DEF-f_%s.0%d.L'%(n,i+1)]=(tuple(k+d*a),tuple(k+d*b_))
t0,t3=Vector((.372,-.098,.852)),Vector((.366,-.174,.803))
for i,(a,b_) in enumerate([(0,.36),(.36,.68),(.68,1.0)]): P['DEF-thumb.0%d.L'%(i+1)]=(tuple(t0.lerp(t3,a)),tuple(t0.lerp(t3,b_)))
P={k:(Vector(a),Vector(b_)) for k,(a,b_) in P.items()}
for k in list(P):
    if k.endswith('.L'): P[k[:-1]+'R']=tuple(Vector((-v.x,v.y,v.z)) for v in P[k])
OLCEK=1.83/1.684
def iskelet():
    bpy.ops.import_scene.gltf(filepath=UAL)
    for x in list(bpy.data.objects):
        if x.name.startswith('Ico') or x.name.startswith('Mannequin'): bpy.data.objects.remove(x)
    r=bpy.data.objects['Rig']; r.animation_data.action=None
    for p in r.pose.bones: p.custom_shape=None; p.matrix_basis=Matrix()
    return r
def gecis(r):
    """her kemik icin A durusundan iskeletin T durusuna donusum"""
    bpy.context.view_layer.update(); rot={}; T={}; F={}
    for b in r.data.bones:
        M0=b.matrix_local.copy(); R0=M0.to_quaternion()
        if b.name not in P: rot[b.name]=Quaternion(); continue
        a,c=P[b.name]; pr=rot[b.parent.name] if b.parent else Quaternion()
        yon=(pr@R0)@Vector((0,1,0)); q=yon.rotation_difference((c-a).normalized()); rot[b.name]=q@pr
        R1=rot[b.name]@R0; M1=Matrix.Translation(a)@R1.to_matrix().to_4x4()
        ky=b.length/(c-a).length
        if 'hand' in b.name or 'toe' in b.name or 'head' in b.name or 'neck' in b.name or 'foot' in b.name: ky=OLCEK
        T[b.name]=(M0@Matrix.Diagonal((OLCEK,ky,OLCEK,1))@M1.inverted()); F[b.name]=M1
    return T,F
def bagla():
    temiz(); g=govde(); r=iskelet()
    # A durusunda gecici iskelet, otomatik agirlik
    ad=bpy.data.armatures.new('gec'); ro=bpy.data.objects.new('gec',ad); bpy.context.scene.collection.objects.link(ro); bpy.context.view_layer.objects.active=ro; bpy.ops.object.mode_set(mode='EDIT')
    for n,(a,c) in P.items(): e=ad.edit_bones.new(n); e.head=a; e.tail=c
    bpy.ops.object.mode_set(mode='OBJECT'); bpy.ops.object.select_all(action='DESELECT'); g.select_set(True); ro.select_set(True); bpy.context.view_layer.objects.active=ro
    bpy.ops.object.parent_set(type='ARMATURE_AUTO')
    bos=[v.index for v in g.data.vertices if not v.groups]; print('AGIRLIKSIZ',len(bos),'grup',len(g.vertex_groups))
    T,F=gecis(r); ad_=[x.name for x in g.vertex_groups]
    TT=np.array([np.array(T[n]) for n in ad_]); co=np.array([[*v.co,1] for v in g.data.vertices]); W=np.zeros((len(co),len(ad_)))
    for v in g.data.vertices:
        for q in v.groups: W[v.index,q.group]=q.weight
    # kafa ve boynu yuz bozulmasin diye sertlestir
    hi=ad_.index('DEF-head'); 
    for i,v in enumerate(g.data.vertices):
        if v.co.z>1.475 or (v.co.z>1.44 and v.co.y<-.075): W[i]=0; W[i,hi]=1
    for i in bos: W[i,hi]=1
    W/=W.sum(1,keepdims=True)
    yeni=np.einsum('vb,bij,vj->vi',W,TT,co)[:,:3]
    for v,c in zip(g.data.vertices,yeni): v.co=c
    g.vertex_groups.clear()
    for j,n in enumerate(ad_):
        vg=g.vertex_groups.new(name=n)
        for i in np.nonzero(W[:,j]>.004)[0]: vg.add([int(i)],float(W[i,j]),'REPLACE')
    g.parent=None; g.modifiers.clear(); g.matrix_world=Matrix(); bpy.data.objects.remove(ro)
    m=g.modifiers.new('a','ARMATURE'); m.object=r; g.parent=r; g.name='govde'
    for p in g.data.polygons: p.use_smooth=True
    return g,r
if __name__=='__main__':
    g,r=bagla(); g.data.materials.append(mat('t',(.6,.45,.38)))
    bpy.ops.wm.save_as_mainfile(filepath=S+'/1_bagli.blend')
    for i,(a,k) in enumerate([(None,0),('Idle_Loop',10),('Walk_Formal_Loop',8),('Sitting_Idle_Loop',5),('Spell_Simple_Shoot',8),('Jog_Fwd_Loop',6)]):
        r.animation_data.action=bpy.data.actions[a] if a else None
        if a is None:
            for p in r.pose.bones: p.matrix_basis=Matrix()
        elif hasattr(r.animation_data,'action_slot') and r.animation_data.action.slots: r.animation_data.action_slot=r.animation_data.action.slots[0]
        bpy.context.scene.frame_set(k); cek(S+'/p%d.png'%i,(2.2,-4.2,1.5),(0,0,.95),lens=62,boy=(560,640),ornek=8)
