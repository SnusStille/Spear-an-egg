import os
os.environ['OPENBLAS_NUM_THREADS']='1'
import numpy as np
from math import *
from functools import lru_cache
from collections import defaultdict
A=np.array
V=lambda *v:A(v,dtype='f')
norm=lambda v:v/np.linalg.norm(v)
def up(x):
    return min(1,max(0,x))
def ease(a,b,x):
    v=up((x-a)/(b-a))
    return v*v*(3-2*v)
def lerp(a,b,r):
    return a+(b-a)*r
def T(x=0,y=0,z=0):
    return A([[1.,0.,0.,x],[0.,1.,0.,y],[0.,0.,1.,z],[0.,0.,0.,1.]],dtype='f')
I=T()
def S(x,y=None,z=None):
    if y is None:y=z=x
    return A([[x,0.,0.,0.],[0.,y,0.,0.],[0.,0.,z,0.],[0.,0.,0.,1.]],dtype='f')
def X(a):
    s,c=sin(a),cos(a)
    return A([[1.,0.,0.,0.],[0.,c,-s,0.],[0.,s,c,0.],[0.,0.,0.,1.]],dtype='f')
def Y(a):
    s,c=sin(a),cos(a)
    return A([[c,0.,s,0.],[0.,1.,0.,0.],[-s,0.,c,0.],[0.,0.,0.,1.]],dtype='f')
def Z(a):
    s,c=sin(a),cos(a)
    return A([[c,-s,0.,0.],[s,c,0.,0.],[0.,0.,1.,0.],[0.,0.,0.,1.]],dtype='f')
def view(cam,at,roll=0):
    w=norm(cam-at)
    u=norm(np.cross(V(0,1,0),w))
    v=np.cross(w,u)
    m=T();m[:3,:3]=A([u,v,w]);return Z(roll)@m@T(*(-cam))
def projection(fov,aspect=16/9,n=.08,f=165):
    d=1/tan(radians(fov/2))
    return A([[d/aspect,0,0,0],[0,d,0,0],[0,0,-(f+n)/(f-n),-2*f*n/(f-n)],[0,0,-1,0]],'f')
geo={}
def grid(q,m,n):
    for i in range(m):
        for j in range(n):
            a=i*(n+1)+j;b=a+n+1
            q.extend([a,b,b+1,a,b+1,a+1])
def addgrid(name,q,m,n):
    inds=[];grid(inds,m,n)
    geo[name]=(A(q,'f'),A(inds,'i'))
def roundcube(name,r,steps):
    arr=[];inds=[]
    ts=list(np.linspace(-1,-1+r,steps+1))+list(np.linspace(1-r,1,steps+1))
    for d in range(3):
        for k in [-1,1]:
            j=[];grid(j,len(ts)-1,len(ts)-1)
            inds.extend(A(j)+len(arr))
            for a in ts:
                for b in ts:
                    p=np.roll(V(a,b,k),d)
                    c=np.clip(p,-1+r,1-r);n=norm(p-c)
                    arr.append([*(c+r*n),*n])
    geo[name]=(A(arr,'f'),A(inds,'i'))
roundcube('b',.16,2)
roundcube('soft',.48,5)
roundcube('block',.048,1)
def sphere(name,m,n,u0=0,u1=2*pi,v0=-pi/2,v1=pi/2,egg=False):
    arr=[]
    for u in np.linspace(u0,u1,m+1):
        for v in np.linspace(v0,v1,n+1):
            t=v+(0.055*sin(u*8.0+1.3)+0.029*cos(u*18))*cos(v) if egg else v
            r=cos(t);y=sin(t)
            dr=-y
            if egg:dr=dr*(1-.18*y)-.18*r*r;r*=(1-.18*y)
            N=norm(V(cos(t)*sin(u),-dr,cos(t)*cos(u)))
            arr.append([r*sin(u),y,r*cos(u),*N])
    addgrid(name,arr,m,n)
sphere('ball',24,14)
sphere('orb',10,7)
sphere('egg',96,60,egg=True)
for k in range(8):
    for j in range(3):
        lo,hi=[-pi/2,-.33,.43,pi/2][j:j+2]
        sphere('piece'+str(3*k+j),12,16,pi*k/4,pi*(k+1)/4,lo,hi,True)
def mesh(name,points,faces):
    arr=[];idx=[]
    for f in faces:
        a,b,c=A([points[x] for x in f[:3]])
        normal=norm(np.cross(b-a,c-a))
        for i in range(1,len(f)-1):
            idx.extend([len(arr),len(arr)+i,len(arr)+i+1])
        for i in f:arr.append([*points[i],*normal])
    geo[name]=A(arr,'f'),A(idx,'i')
def extrude(name,pts,depth=.05):
    n=len(pts)
    coords=[(x,y,z) for z in [depth,-depth] for x,y in pts]
    faces=[list(range(n)),list(range(2*n-1,n-1,-1))]
    for j in range(n):
        k=(j+1)%n;faces.append([j,j+n,k+n,k])
    mesh(name,coords,faces)
def cylinder(name,n,k=1):
    p=[(cos(a)*r,y,sin(a)*r) for r,y in [(1,-1),(k,1)] for a in [2*pi*i/n for i in range(n)]]
    f=[list(range(n)),list(range(2*n-1,n-1,-1))]
    for j in range(n):
        b=(j+1)%n;f.append([j,j+n,b+n,b])
    mesh(name,p,f)
cylinder('rod',16);cylinder('tube',32);cylinder('cone',9,.01);cylinder('taper',10,.59);cylinder('rock',7,.88)
mesh('gem',[(0,1,0),(1,0,0),(0,0,1),(-1,0,0),(0,0,-1),(0,-1,0)],[(i,0,i%4+1) for i in range(1,5)]+[(i,i%4+1,5) for i in range(1,5)])
@lru_cache(None)
def rgb(code):
    return V(*(int(code[k:k+2],16)/255 for k in (0,2,4)))
batch=defaultdict(list)
def draw(kind,M,c,mat=0):
    batch[kind].append((M,rgb(c),mat))
def box(M,p,s,c,kind='b',mat=0):
    draw(kind,M@T(*p)@S(*s),c,mat)
def ball(M,p,s,c,mat=0,kind='ball'):
    draw(kind,M@T(*p)@S(*s),c,mat)
def line(M,a,b,r,c,kind='rod',mat=0):
    x,y,z=a;dx=b[0]-x;dy=b[1]-y;dz=b[2]-z
    l=sqrt(dx*dx+dy*dy+dz*dz)
    if l<.0001:return
    q=T(x+dx/2,y+dy/2,z+dz/2)@Y(atan2(dx,dz))@X(acos(min(1,max(-1,dy/l))))@S(r,l/2,r)
    draw(kind,M@q,c,mat)
