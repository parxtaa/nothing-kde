"""Draws the wave wallpaper at any size. Needs numpy and pillow.
Usage: make-waves.py OUT.png [WIDTH HEIGHT]"""
import numpy as np, sys, os, math
from PIL import Image
s=math.sqrt(.5); SL=-.01; L=592.
E=[(497.4,35.8,-131.7),(665.9,35.4,46.0),(829.9,36.1,62.4),(1030.2,35.4,-149.8),(1243.0,34.9,52.5),(1479.3,35.5,-144.5),(1782.7,32.8,149.1)]
COL=np.array([(1,1,1),(15,17,14),(26,28,25),(58,58,58),(112,112,112),(161,161,161),(178,178,178),(208,208,208)],float)
def fields(x,y):   # signed distance-like value to every edge, source pixels
    t=(x+y)*s; u=(x-y)*s; out=[]
    for c,A,ph in E:
        w=2*np.pi*u/L+np.radians(ph); f=t-(c+SL*u+A*np.sin(w)); out.append(f/np.sqrt(1+(SL+A*2*np.pi/L*np.cos(w))**2))
    return out
def blur(m,sg):
    r=int(sg*3.5)+1; k=np.exp(-.5*(np.arange(-r,r+1)/sg)**2); k/=k.sum()
    for ax in (0,1):
        p=[(0,0),(0,0)]; p[ax]=(r,r); q=np.pad(m,p,mode="edge")
        o=np.zeros_like(m)
        for i,w in enumerate(k): o+=w*(q[i:i+m.shape[0]] if ax==0 else q[:,i:i+m.shape[1]])
        m=o
    return m
def shadows(x0,y0,w,h,step,sg):  # blurred masks on a coarse grid with margin
    M=120; xs=np.arange(x0-M,x0+w+M,step); ys=np.arange(y0-M,y0+h+M,step); X,Y=np.meshgrid(xs,ys)
    return [blur(np.clip(f/step+.5,0,1),sg/step) for f in fields(X,Y)],xs,ys
def up(m,xs,ys,xq,yq):
    fx=(xq-xs[0])/(xs[1]-xs[0]); fy=(yq-ys[0])/(ys[1]-ys[0]); i=fx.astype(int); j=fy.astype(int); a=(fx-i)[None,:]; b=(fy-j)[:,None]
    r=m[:,i]*(1-a)+m[:,i+1]*a; return r[j]*(1-b)+r[j+1]*b
def render(x0,y0,w,h,W,H,sg,op,step=3.):
    px=w/W; xq=x0+(np.arange(W)+.5)*px; yq=y0+(np.arange(H)+.5)*px; sh,xs,ys=shadows(x0,y0,w,h,step,sg); X,Y=np.meshgrid(xq,yq); F=fields(X,Y)
    img=np.broadcast_to(COL[0],(H,W,3)).copy()
    for i in range(7):
        img*=(1-op*up(sh[i],xs,ys,xq,yq))[...,None]; a=np.clip(F[i]/px+.5,0,1)[...,None]; img=img*(1-a)+COL[i+1]*a
    return img
if __name__=="__main__":
    W,H=(int(sys.argv[2]),int(sys.argv[3])) if len(sys.argv)>3 else (3840,2160)
    w=1720.; h=w*H/W; img=render(-3,(938-h)/2,w,h,W,H,34,.8)
    rng=np.random.default_rng(1); img+=(rng.random(img.shape[:2])-rng.random(img.shape[:2]))[...,None]*.5
    Image.fromarray(np.clip(img+.5,0,255).astype(np.uint8)).save(sys.argv[1])
