"""revisar.py frames_dir order(1,2,..) : the finished pictures. Flashes, frames left over from another scene, jumps inside a scene and jump cuts."""
import sys,os
import numpy as np
from PIL import Image
d,order=sys.argv[1],[int(x) for x in sys.argv[2].split(',')]
S={s:[np.asarray(Image.open(f'{d}/s{s}/{f}').convert('L').resize((108,192)),float) for f in sorted(os.listdir(f'{d}/s{s}')) if f.endswith('.jpg')] for s in order}
df=lambda a,b:float(np.abs(a-b).mean())
n=0
def say(*a):
    global n;n+=1;print(*a)
for s in order:
    F=S[s];D=[df(a,b) for a,b in zip(F,F[1:])];m=np.median(D)
    for i,x in enumerate(D):
        loc=np.median(D[max(0,i-6):i+7])
        if x>max(6,5*loc):say(f'scene {s} | {"LEFTOVER FRAME at the start" if i==0 else "FLASH or JUMP"} | {i/30:.2f} s ({x:.1f}, normal {loc:.1f})')
for a,b in zip(order,order[1:]):
    x=df(S[a][-1],S[b][0]);norm=np.median([df(p,q) for p,q in zip(S[a][-8:],S[a][-7:])])
    A,B=S[a][-1]-S[a][-1].mean(),S[b][0]-S[b][0].mean();c=float((A*B).sum()/np.sqrt((A*A).sum()*(B*B).sum()))
    if c>.8 and x>max(1.2,1.8*norm):say(f'cut {a}>{b} | JUMP CUT | likeness {c:.2f}, change {x:.1f}, normal {norm:.1f}')
print(n,'findings')
