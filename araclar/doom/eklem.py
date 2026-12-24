import sys; sys.path.insert(0,__import__('os').path.dirname(__import__('os').path.abspath(__file__))); from ortak import *
import heapq, json
import bmesh
def govde():
    b=al(['GEO-body_male_realistic'])[0]; b.location=(0,0,0); b.modifiers.clear(); b.data.materials.clear()
    bm=bmesh.new(); bm.from_mesh(b.data); bmesh.ops.triangulate(bm,faces=bm.faces) if 0 else None; bm.to_mesh(b.data); bm.free(); return b
def merkez(vs): return Vector((sum(v.x for v in vs)/len(vs),sum(v.y for v in vs)/len(vs),sum(v.z for v in vs)/len(vs)))
def olc(b):
    V=[v.co.copy() for v in b.data.vertices]; E={}
    for e in b.data.edges:
        i,j=e.vertices; d=(V[i]-V[j]).length; E.setdefault(i,[]).append((j,d)); E.setdefault(j,[]).append((i,d))
    J={}
    # sol taraf (x>0): kol dilimleri
    def kol(z,k=.012):
        s=sorted([v for v in V if abs(v.z-z)<k and v.x>0.05],key=lambda v:v.x)
        # govdeden boslukla ayrilan son kume
        son=[s[-1]]
        for v in reversed(s[:-1]):
            if son[-1].x-v.x>.02: break
            son.append(v)
        return merkez(son),max(v.x for v in son)-min(v.x for v in son)
    for z in [1.25,1.2,1.15,1.12,1.1,1.08,1.05,1.0,.95,.9,.88,.86,.84,.82,.8]: 
        c,w=kol(z); print('KOL',z,[round(x,3) for x in c],round(w,3))
    def bacak(z,k=.012):
        s=[v for v in V if abs(v.z-z)<k and 0.02<v.x<.33 and not(v.x>.27 and z>.7)]; return merkez(s),max(v.x for v in s)-min(v.x for v in s),max(v.y for v in s)-min(v.y for v in s)
    for z in [.85,.8,.7,.6,.5,.47,.44,.4,.3,.2,.12,.1,.08,.05]: c,w,d=bacak(z); print('BACAK',z,[round(x,3) for x in c],round(w,3),round(d,3))
    for z in [1.66,1.6,1.55,1.5,1.45,1.42,1.4,1.38,1.35,1.3,1.2,1.1,1.0,.95,.9]:
        s=[v for v in V if abs(v.z-z)<.012 and abs(v.x)<.12]; print('ORTA',z,[round(x,3) for x in merkez(s)],'y',round(min(v.y for v in s),3),round(max(v.y for v in s),3))
    # parmaklar: bilekten jeodezik uzaklik
    c,_=kol(.86); bas=min(range(len(V)),key=lambda i:(V[i]-c).length)
    D={bas:0}; q=[(0,bas)]
    while q:
        d,i=heapq.heappop(q)
        if d>D[i]: continue
        for j,w in E[i]:
            if V[j].x>0 and d+w<D.get(j,9): D[j]=d+w; heapq.heappush(q,(d+w,j))
    el=[i for i in D if V[i].z<.88 and V[i].x>.3]
    uc=[i for i in el if all(D[j]<=D[i] for j,_ in E[i]) and D[i]>.09]
    # yakin olanlari birlestir
    sec=[]
    for i in sorted(uc,key=lambda i:-D[i]):
        if all((V[i]-V[k]).length>.018 for k in sec): sec.append(i)
    for i in sec: print('UC',i,[round(x,3) for x in V[i]],round(D[i],3))
if __name__=='__main__':
    temiz(); b=govde(); olc(b)
    b.data.materials.append(mat('t',(.6,.45,.38)))
    cek(S+'/r2a.png',(.95,-.35,.85),(.39,0,.79),lens=60,boy=(700,700),ornek=12)
    cek(S+'/r2b.png',(.0,-1.2,1.52),(0,0,1.52),lens=85,boy=(700,700),ornek=12)
    cek(S+'/r2c.png',(1.4,-1.0,1.5),(0,0,1.5),lens=110,boy=(700,700),ornek=12)
