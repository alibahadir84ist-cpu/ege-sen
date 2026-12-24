import bpy, math, sys, os
from mathutils import Vector, Matrix
S=os.environ['DOOM_KLASOR']   # indirilen modeller, dokular ve ciktilar burada
HBM=S+'/hbm/human-base-meshes-bundle-v1.4.1/human_base_meshes_bundle.blend'
UAL=S+'/ual/Animation Library[Standard]/Godot/AnimationLibrary_Godot_Standard.glb'
UAL2=S+'/ual2/Universal Animation Library 2 [Standard]/Unreal-Godot/UAL2_Standard.glb'
def temiz(): bpy.ops.wm.read_factory_settings(use_empty=True)
def al(adlar):
    with bpy.data.libraries.load(HBM) as (a,b): b.objects=[o for o in a.objects if o in adlar]
    for o in b.objects: bpy.context.scene.collection.objects.link(o)
    return b.objects
def cek(ad, kam, hedef, lens=60, boy=(700,900), ornek=24, isik=True, gok=(0.05,0.055,0.06)):
    sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.device='CPU'; sc.cycles.samples=ornek; sc.cycles.use_denoising=True
    sc.render.resolution_x,sc.render.resolution_y=boy; sc.view_settings.view_transform='AgX'
    w=sc.world or bpy.data.worlds.new('w'); sc.world=w; w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(*gok,1); w.node_tree.nodes['Background'].inputs[1].default_value=6.0
    for o in list(bpy.data.objects):
        if o.name.startswith('_t'): bpy.data.objects.remove(o)
    c=bpy.data.objects.new('_tkam',bpy.data.cameras.new('_tkam')); sc.collection.objects.link(c); c.location=kam; c.rotation_euler=(Vector(hedef)-Vector(kam)).to_track_quat('-Z','Y').to_euler(); c.data.lens=lens; sc.camera=c
    if isik:
        for i,(p,e,r,b) in enumerate([((2.2,-3,3.2),260,(1,.95,.88),1.6),((-3,-1.6,1.8),110,(.7,.85,1),2.0),((0.5,3,3.0),260,(.6,1,.75),1.4)]):
            l=bpy.data.lights.new('_tl%d'%i,'AREA'); l.energy=e; l.color=r; l.size=b; o=bpy.data.objects.new('_tl%d'%i,l); sc.collection.objects.link(o); o.location=p; o.rotation_euler=(Vector((0,0,1.1))-Vector(p)).to_track_quat('-Z','Y').to_euler()
    sc.render.filepath=ad; bpy.ops.render.render(write_still=True)
def mat(ad,renk,metal=0,puruz=.5):
    m=bpy.data.materials.new(ad); m.use_nodes=True; b=m.node_tree.nodes['Principled BSDF']; b.inputs['Base Color'].default_value=(*renk,1); b.inputs['Metallic'].default_value=metal; b.inputs['Roughness'].default_value=puruz; return m
