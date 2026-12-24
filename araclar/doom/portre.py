import sys; sys.path.insert(0,__import__('os').path.dirname(__import__('os').path.abspath(__file__))); from kumas import *
bpy.ops.wm.open_mainfile(filepath=S+'/4_doom.blend'); r=bpy.data.objects['Rig']; durus(r,'Doom_Durus',10)
m=mat('fon',(.012,.035,.02),0,.9); bpy.ops.mesh.primitive_plane_add(size=6,location=(0,1.6,1.5),rotation=(PI/2,0,0)); bpy.context.object.data.materials.append(m)
cek(S+'/portre.png',(.30,-2.3,1.66),(.0,0,1.585),lens=112,boy=(720,880),ornek=96,gok=(.05,.08,.06))
