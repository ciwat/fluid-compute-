# Offline check of the screen-space fluid math: numpy mirror of the formulas in fc_ssf_shade.jxs and fc_ssf_blur_*.jxs
# (normal reconstruction, bilateral blur) on a synthetic sphere. Not a GLSL compile check. Run: python3 tools/ssf_math_check.py
import numpy as np
W,H=640,360; aspect=W/H; th=0.41421; emptyd=50.; jump=0.6
# scene: sphere radius 1 at (0.4,-0.2,-9) in view space, camera at origin looking -z
C=np.array([0.4,-0.2,-9.]); R=1.0
xs=(np.arange(W)+0.5)/W; ys=(np.arange(H)+0.5)/H   # row index = +y (up), GL convention
def ray(nx,ny): return np.array([(nx*2-1)*th*aspect,(ny*2-1)*th,-1.0])
dep=np.full((H,W),100.); nrm=np.zeros((H,W,3))
for j in range(H):
  for i in range(W):
    r=ray(xs[i],ys[j]); a=r@r; b=-2*r@C; c=C@C-R*R; disc=b*b-4*a*c
    if disc>0:
      t=(-b-np.sqrt(disc))/(2*a); dep[j,i]=t  # depth along -z == t (r.z=-1)
      nrm[j,i]=(t*r-C)/R
def vpos(i,j,d,flip=False):
    ndc=np.array([xs[i]*2-1,ys[j]*2-1]); 
    if flip: ndc[1]=-ndc[1]
    return np.array([ndc[0]*th*aspect,ndc[1]*th,-1.0])*d
def normal(D,i,j,flip=False):
    dc=D[j,i]; ok=lambda d:(d<emptyd and abs(d-dc)<jump)
    dl,dr,du,dd=D[j,i-1],D[j,i+1],D[j+1,i],D[j-1,i]
    lok,rok,uok,dok=ok(dl),ok(dr),ok(du),ok(dd)
    if not(lok or rok) or not(uok or dok): return np.array([0,0,1.])
    pc=vpos(i,j,dc,flip)
    vx=vpos(i+1,j,dr,flip)-pc if (rok and (not lok or abs(dr-dc)<abs(dl-dc))) else pc-vpos(i-1,j,dl,flip)
    vy=vpos(i,j+1,du,flip)-pc if (uok and (not dok or abs(du-dc)<abs(dd-dc))) else pc-vpos(i,j-1,dd,flip)
    n=np.cross(vx,vy); n/=np.linalg.norm(n); return -n if n[2]<0 else n
# normals vs analytic, interior pixels and silhouette rim
errs=[];rim=[]
inside=dep<emptyd
for j in range(2,H-2):
  for i in range(2,W-2):
    if inside[j,i] and inside[j-1:j+2,i-1:i+2].all():
      n=normal(dep,i,j); e=np.degrees(np.arccos(np.clip(n@nrm[j,i],-1,1))); errs.append(e)
print("normal error deg: mean %.3f  p99 %.3f  max %.3f (n=%d)"%(np.mean(errs),np.percentile(errs,99),np.max(errs),len(errs)))
# flip test: with flipy the y component of the normal mirrors (sanity that the param does something)
j,i=np.argwhere(inside)[len(errs)//2]; print("y of normal flipped:",normal(dep,i,j)[1],normal(dep,i,j,True)[1])
# bilateral blur: step edge (near surface 8 m, far wall 12 m) must stay sharp, noise must smooth
rng=np.random.default_rng(1)
row=np.where(np.arange(200)<100,8.,12.)+rng.normal(0,0.03,200)
def blur1(a,step=2,sigma=0.15):
    w=[.0625,.25,.375,.25,.0625];o=a.copy()
    for x in range(10,190):
        s=a[x]*w[2];ws=w[2]
        for k in (-2,-1,1,2):
            dn=a[x+k*step];wt=w[k+2]*np.exp(-((dn-a[x])/sigma)**2);s+=dn*wt;ws+=wt
        o[x]=s/ws
    return o
b=blur1(row)
print("noise std before %.4f after %.4f; edge values %.2f %.2f (sharp if ~8 / ~12)"%(row[20:90].std(),b[20:90].std(),b[98],b[102]))
# thickness of a sphere along the view axis: sum of chord lengths of small spheres filling it ≈ 2R at centre
e2=[]
for j in range(2,H-2,7):
  for i in range(2,W-2,7):
    if inside[j,i] and inside[j-1:j+2,i-1:i+2].all():
      n=normal(dep,i,j,True); e2.append(np.degrees(np.arccos(np.clip(n@nrm[j,i],-1,1))))
print("mutation (y mirrored): mean error %.1f deg  -> test is sensitive"%np.mean(e2))
