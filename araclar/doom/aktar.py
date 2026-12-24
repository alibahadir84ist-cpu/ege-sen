import sys; sys.path.insert(0,__import__('os').path.dirname(__import__('os').path.abspath(__file__))); from kumas import *
AD={'pelvis':'DEF-hips','spine_01':'DEF-spine.001','spine_02':'DEF-spine.002','spine_03':'DEF-spine.003','neck_01':'DEF-neck','Head':'DEF-head','root':'root'}
for a,b in (('l','L'),('r','R')):
    AD.update({'clavicle_'+a:'DEF-shoulder.'+b,'upperarm_'+a:'DEF-upper_arm.'+b,'lowerarm_'+a:'DEF-forearm.'+b,'hand_'+a:'DEF-hand.'+b,'thigh_'+a:'DEF-thigh.'+b,'calf_'+a:'DEF-shin.'+b,'foot_'+a:'DEF-foot.'+b,'ball_'+a:'DEF-toe.'+b})
    for n,m in (('index','f_index'),('middle','f_middle'),('ring','f_ring'),('pinky','f_pinky'),('thumb','thumb')):
        for k in (1,2,3): AD['%s_0%d_%s'%(n,k,a)]='DEF-%s.0%d.%s'%(m,k,b)
def aktar_hareket(r,kaynak,adlar):
    """ikinci hareket paketini ayni iskelete tasir"""
    once=set(bpy.data.objects); eski=set(bpy.data.actions); bpy.ops.import_scene.gltf(filepath=kaynak); yeni=[o for o in bpy.data.objects if o not in once]; k=[o for o in yeni if o.type=='ARMATURE'][0]; sc=bpy.context.scene; son=[]
    for ad,yad in adlar:
        a=[x for x in bpy.data.actions if x not in eski and x.name.split('.')[0]==ad][0]; k.animation_data.action=a
        if a.slots: k.animation_data.action_slot=a.slots[0]
        f0,f1=int(a.frame_range[0]),int(a.frame_range[1]); y=bpy.data.actions.new(yad); r.animation_data.action=y; ters={b:a_ for a_,b in AD.items()}
        for f in range(f0,f1+1):
            sc.frame_set(f); M_={}
            for b in r.data.bones:
                if b.name not in ters or ters[b.name] not in k.pose.bones: continue
                kb=k.pose.bones[ters[b.name]]; kr=k.data.bones[ters[b.name]].matrix_local; D=(kb.matrix.to_quaternion()@kr.to_quaternion().inverted())@b.matrix_local.to_quaternion(); p=kb.matrix.translation-kr.translation; M_[b.name]=(D,p)
            for b in r.data.bones:
                pb=r.pose.bones[b.name]
                if b.name not in M_: continue
                ust=b.parent; Pq=M_[ust.name][0] if ust and ust.name in M_ else (ust.matrix_local.to_quaternion() if ust else Quaternion()); Pr=ust.matrix_local.to_quaternion() if ust else Quaternion()
                L=Pr.inverted()@b.matrix_local.to_quaternion(); pb.rotation_mode='QUATERNION'; pb.rotation_quaternion=L.inverted()@(Pq.inverted()@M_[b.name][0]); pb.keyframe_insert('rotation_quaternion',frame=f-f0)
                if b.name=='DEF-hips': pb.location=b.matrix_local.to_quaternion().inverted()@M_[b.name][1]; pb.keyframe_insert('location',frame=f-f0)
        son.append(y); print('BILGI hareket',yad,f1-f0)
    for o in yeni: bpy.data.objects.remove(o)
    for x in list(bpy.data.actions):
        if x not in eski and x not in son: bpy.data.actions.remove(x)
    return son
from mathutils import Quaternion
def uyku(r):
    """tahtta otururken basi onune dusmus, agir nefes"""
    a=bpy.data.actions['Sitting_Idle_Loop']; r.animation_data.action=a; r.animation_data.action_slot=a.slots[0]; sc=bpy.context.scene; sc.frame_set(int(a.frame_range[0])+2); P={p.name:(p.location.copy(),(p.rotation_quaternion if p.rotation_mode=='QUATERNION' else p.rotation_euler.to_quaternion()).copy()) for p in r.pose.bones}
    y=bpy.data.actions.new('uyku'); r.animation_data.action=y; N=96
    for f in range(0,N+1,8):
        n=math.sin(2*PI*f/N)
        for p in r.pose.bones:
            if p.name.startswith('cape'): continue
            l,q=P[p.name]; p.rotation_mode='QUATERNION'; p.location=l; ek={'DEF-neck':24+2*n,'DEF-head':22+3*n,'DEF-spine.003':7+1.6*n,'DEF-spine.002':5+1.0*n}.get(p.name,0)
            if ek:
                x=(r.data.bones[p.name].matrix_local.to_quaternion().inverted()@Vector((1,0,0))); q=q@Quaternion(x,math.radians(ek))
            if p.name=='DEF-head': q=q@Quaternion(r.data.bones[p.name].matrix_local.to_quaternion().inverted()@Vector((0,1,0)),math.radians(11))
            p.rotation_quaternion=q; p.keyframe_insert('rotation_quaternion',frame=f)
            if p.name in('DEF-hips','root'): p.keyframe_insert('location',frame=f)
def ao(l):
    sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.samples=48; w=sc.world or bpy.data.worlds.new('w'); sc.world=w; w.light_settings.distance=.28; sc.render.bake.target='VERTEX_COLORS'
    for o in l:
        c=o.data.color_attributes.new('Col','BYTE_COLOR','CORNER'); o.data.color_attributes.active_color=c; o.data.color_attributes.render_color_index=0
    for o in l: bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o; bpy.ops.object.bake(type='AO')
HAR={'Doom_Durus':'idle','Walk_Formal_Loop':'walk','Jog_Fwd_Loop':'sprint','uyku':'sit','Spell_Simple_Shoot':'holding-right','Interact':'interact-right','Idle_Talking_Loop':'emote-yes'}
def disa_aktar(r,yol):
    durus(r,'Idle_Loop',1); bpy.context.view_layer.update(); l=[o for o in bpy.data.objects if o.type=='MESH' and o.parent==r]; ao(l); durus(r,None,1); duz_={}
    for o in l:   # golge zifiri olmasin
        c=o.data.color_attributes.active_color; v=np.empty(len(c.data)*4,dtype=np.float32); c.data.foreach_get('color',v); v=v.reshape(-1,4); v[:,:3]=.16+.84*np.clip(v[:,:3]*1.18,0,1); c.data.foreach_set('color',v.ravel())
    for o in l:
        for s in o.material_slots:
            n=s.material.name
            if n not in duz_: duz_[n]=bpy.data.materials.new(n+'_d')
            s.material=duz_[n]
    for m in list(bpy.data.materials):
        if m not in duz_.values(): bpy.data.materials.remove(m)
    for n,m in duz_.items(): m.name=n
    for a in list(bpy.data.actions):
        if a.name in HAR: a.name=HAR[a.name]; a.use_fake_user=True
        else: bpy.data.actions.remove(a)
    r.name='Doom'; bpy.ops.object.select_all(action='DESELECT'); r.select_set(True)
    for o in l: o.select_set(True)
    bpy.context.view_layer.objects.active=r
    bpy.ops.export_scene.gltf(filepath=yol,use_selection=True,export_animation_mode='ACTIONS',export_materials='EXPORT',export_vertex_color='ACTIVE',export_yup=True,export_skins=True,export_def_bones=False,export_optimize_animation_size=True,export_tangents=False,export_all_influences=False)
if __name__=='__main__':
    g,r,M=hepsi(); aktar_hareket(r,UAL2,[('Idle_FoldArms_Loop','Doom_Durus')]); uyku(r)
    for a in bpy.data.actions: a.use_fake_user=True
    bpy.ops.wm.save_as_mainfile(filepath=S+'/4_doom.blend')
    for i,(a,k,ka,he,le) in enumerate([('Doom_Durus',10,(1.2,-3.7,1.5),(0,0,.96),62),('uyku',10,(1.3,-3.0,1.4),(0,-.1,.72),62),('Walk_Formal_Loop',22,(-2.4,-3.0,1.4),(0,0,.95),62),('Doom_Durus',10,(-2.5,3.0,1.6),(0,0,.96),62)]):
        durus(r,a,k); cek(S+'/f%d.png'%i,ka,he,lens=le,boy=(560,800),ornek=24)
    disa_aktar(r,S+'/doom.glb')
