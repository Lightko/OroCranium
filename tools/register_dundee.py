"""Run with portable Blender: register the Dundee lymphatics model to the Z-Anatomy skull (similarity ICP)."""
import bpy, numpy as np, re, json, math
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
from mathutils import Vector, kdtree
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=str(ROOT / 'assets/source/z-anatomy/Resources/Models/FBX/SkeletalSystem100.fbx'), use_anim=False)
keep=('frontal bone','parietal bone','occipital bone','temporal bone','sphenoid bone','zygomatic bone','maxilla','mandible','nasal bone')
ours=[]
for o in bpy.data.objects:
    if o.type=='MESH' and re.sub(r'\.[rl]$','',o.name.lower()) in keep:
        w=o.matrix_world; ours+=[w@v.co for v in o.data.vertices]
ours=np.array(ours)
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
bpy.ops.import_scene.gltf(filepath=str(ROOT / 'assets/source/dundee/lymphatics/lymphatics_of_head_and_neck.glb'))
src=[]
for o in bpy.data.objects:
    if o.type=='MESH' and o.name in ('Object_40','Object_37'):
        w=o.matrix_world; src+=[w@v.co for v in o.data.vertices]
src=np.array(src)
A=np.array([[1,0,0],[0,0,1],[0,-1,0]],float)*0.001
rng=np.random.default_rng(2)
P=(src@A.T)[rng.choice(len(src),6000,replace=False)]
Q=ours[rng.choice(len(ours),15000,replace=False)]
def tree(X):
    k=kdtree.KDTree(len(X))
    for i,x in enumerate(X): k.insert(Vector(x),i)
    k.balance(); return k
kQ=tree(Q); kP=tree(P)
def rot(ax,a):
    c,s=math.cos(a),math.sin(a)
    if ax==0: return np.array([[1,0,0],[0,c,-s],[0,s,c]])
    if ax==1: return np.array([[c,0,s],[0,1,0],[-s,0,c]])
    return np.array([[c,-s,0],[s,c,0],[0,0,1]])
def icp(R,s,t,iters,scale_from):
    for it in range(iters):
        X=s*P@R.T+t
        f=[kQ.find(Vector(x)) for x in X]; d=np.array([a[2] for a in f]); Y=Q[[a[1] for a in f]]
        Xi=((Q-t)@R)/s
        b=[kP.find(Vector(x)) for x in Xi[::2]]; db=np.array([a[2] for a in b])*s
        Xs=np.vstack([P[d<np.percentile(d,90)],P[[a[1] for a in b]][db<np.percentile(db,90)]])
        Ys=np.vstack([Y[d<np.percentile(d,90)],Q[::2][db<np.percentile(db,90)]])
        mx,my=Xs.mean(0),Ys.mean(0); Xc,Yc=Xs-mx,Ys-my
        U,S_,Vt=np.linalg.svd(Yc.T@Xc); D=np.eye(3); D[2,2]=np.sign(np.linalg.det(U@Vt))
        R=U@D@Vt
        if it>=scale_from: s=(S_*np.diag(D)).sum()/(Xc**2).sum()
        t=my-s*(R@mx)
    err=float(np.median(np.concatenate([d,db])))
    return R,s,t,err
best=None
for ax,a in [(0,0)]+[(ax,math.radians(g)) for ax in (0,1,2) for g in (-20,-10,10,20)]:
    R0=rot(ax,a); s0=1.0; t0=np.median(Q,0)-s0*(np.median(P,0)@R0.T)
    R,s,t,err=icp(R0,s0,t0,25,999)
    print('start',ax,round(math.degrees(a)),'err mm',round(err*1000,2))
    if best is None or err<best[3]: best=(R,s,t,err)
R,s,t,err=icp(best[0],best[1],best[2],40,10)
print('final scale',round(s,4),'median mm',round(err*1000,2))
M=np.eye(4); M[:3,:3]=s*R@A; M[:3,3]=t
json.dump(M.tolist(),open(str(ROOT / 'assets/source/dundee/lymphatics/registration.json'),'w'),indent=1)
print('saved')
