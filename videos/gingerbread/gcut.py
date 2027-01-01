"""One recording with several scenes -> folders of upright frames. gcut.py take.mp4 outdir first_scene,... [draft]"""
import subprocess,sys,os,shutil
import numpy as np
from PIL import Image
from concurrent.futures import ThreadPoolExecutor
src,out,sc=sys.argv[1:4]; sc=[int(x) for x in sc.split(',')]; draft=len(sys.argv)>4
W,H=map(int,subprocess.check_output(["ffprobe","-v","error","-select_streams","v:0","-show_entries","stream=width,height","-of","csv=p=0",src],text=True).strip().split(',')[:2])
SW,SH=1513,863
p=subprocess.Popen(["ffmpeg","-nostdin","-v","fatal","-i",src,"-map","0:v:0","-fps_mode","passthrough","-f","rawvideo","-pix_fmt","rgb24","-"],stdout=subprocess.PIPE,bufsize=1<<24)
def num(a):
    v=0
    for b in range(10):
        y=int((17+b*35)*H/SH);x=int(1495*W/SW)
        r,g,bl=a[y-3:y+4,x-3:x+4].reshape(-1,3).mean(0)
        if b==9:
            if not(r>150 and g<100):return None
        elif r+g+bl>380:v|=1<<b
    return v
def save(a,path):
    im=Image.fromarray(a).transpose(Image.ROTATE_270)
    w,h=im.size;ch=min(h,round(w*1504/848))-40;cw=round(ch*9/16);x=(w-cw)//2;y=(h-40-ch)//2
    im=im.crop((x,y,x+cw,y+ch))
    im.resize((540,960),Image.LANCZOS).save(path,quality=88) if draft else im.resize((1080,1920),Image.LANCZOS).save(path,quality=95)
k=-1;last=10**9;cnt={};n=0;got=[]
ex=ThreadPoolExecutor(6);jobs=[]
for s in sc: shutil.rmtree(f"{out}/s{s}",ignore_errors=True);os.makedirs(f"{out}/s{s}")
while len(d:=p.stdout.read(W*H*3))==W*H*3:
    n+=1;a=np.frombuffer(d,np.uint8).reshape(H,W,3);i=num(a)
    if i is None:continue
    if i==0 and last>5:
        k+=1;cnt={};got.append({})
    if k<0 or k>=len(sc):continue
    last=i;cnt[i]=cnt.get(i,0)+1
    if cnt[i]<=3: got[k][i]=a.copy()
    if len(got[k])>12:  # frames that will not change any more
        for j in [j for j in got[k] if j<i-3 and got[k][j] is not None]: jobs.append(ex.submit(save,got[k][j],f"{out}/s{sc[k]}/{j:04d}.jpg"));got[k][j]=None
    for gi,g in enumerate(got[:k]):
        for j in g:
            if g[j] is not None: jobs.append(ex.submit(save,g[j],f"{out}/s{sc[gi]}/{j:04d}.jpg"));g[j]=None
for q,g in enumerate(got):
    for j in g:
        if g[j] is not None: save(g[j],f"{out}/s{sc[q]}/{j:04d}.jpg")
for j in jobs:j.result()
print(W,H,n,[(s,max(g) if g else None,len([i for i in range(max(g)) if i not in g])) for s,g in zip(sc,got)])
