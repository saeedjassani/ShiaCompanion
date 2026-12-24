"""Crop a photo and continue its plain sky upwards, so the text has clean space.

python3 sky.py IN OUT X0 X1 PAD HEIGHT   # crop fractions, sky added as a fraction of the height, px
"""
import sys,numpy as np
from PIL import Image,ImageFilter
a,b,x0,x1,pad,h=sys.argv[1],sys.argv[2],*map(float,sys.argv[3:7])
im=Image.open(a).convert('RGB');W,H=im.size
im=im.crop((int(W*x0),0,int(W*x1),H));W,H=im.size
P=int(H*pad);A=np.asarray(im).astype(float)
if P:
    k=max(8,H//50); row=A[:k].mean(0)
    n=W//12|1; q=np.pad(row,((n//2,n//2),(0,0)),'edge'); smooth=np.stack([np.convolve(q[:,c],np.ones(n)/n,'valid') for c in range(3)],1)
    slope=(A[:k].mean((0,1))-A[int(H*.08):int(H*.08)+k].mean((0,1)))/(H*.08)
    y=np.arange(P,0,-1)[:,None,None]
    ext=smooth[None]+np.clip(slope[None,None]*y*.5,-35,35)
    # blend into the real sky over a short band, with matching grain
    m=k*3; w=np.linspace(0,1,m)[:,None,None]; A[:m]=A[:m]*w+smooth[None]*(1-w)
    ext+=np.random.default_rng(1).normal(0,1.5,ext.shape[:2]+(1,))
    A=np.concatenate([ext,A])
o=Image.fromarray(np.clip(A,0,255).astype('uint8')); o=o.resize((round(o.width*h/o.height),int(h)),Image.LANCZOS); o.save(b,quality=88); print(b,o.size)
