"""Take of Studio -> upright 1080x1920 frames: python cut.py take.mp4 folder"""
import subprocess,sys,os,glob
import numpy as np
src,out=sys.argv[1:3]; os.makedirs(out,exist_ok=True)
for f in glob.glob(out+'/*'): os.remove(f)
W,H=map(int,subprocess.check_output(["ffprobe","-v","error","-select_streams","v:0","-show_entries","stream=width,height","-of","csv=p=0",src],text=True).strip().split(',')[:2])
SW=1513;SH=863
p=subprocess.Popen(["ffmpeg","-nostdin","-v","fatal","-i",src,"-fps_mode","passthrough","-f","rawvideo","-pix_fmt","rgb24","-"],stdout=subprocess.PIPE,bufsize=1<<24)
from PIL import Image
got={};n=0;fr=[]
def num(a):
    v=0
    for b in range(9):
        y=int((17+b*35)*H/SH);x=int(1495*W/SW)
        r,g,bl=a[y-3:y+4,x-3:x+4].reshape(-1,3).mean(0)
        if b==8:
            if not(r>150 and g<100):return None
        elif r+g+bl>380:v|=1<<b
    return v
cnt={}
for_first=None
while len(d:=p.stdout.read(W*H*3))==W*H*3:
    a=np.frombuffer(d,np.uint8).reshape(H,W,3);n+=1
    i=num(a)
    if i is None:continue
    cnt[i]=cnt.get(i,0)+1
    if i==0 or cnt[i]<=3: got[i]=a.copy() if i==0 or cnt[i]==1 or True else got[i]
def save(kv):
    i,a=kv
    im=Image.fromarray(a).transpose(Image.ROTATE_270)  # w=H,h=W
    w,h=im.size;h-=40;cw=round(h*9/16);x=(w-cw)//2
    im.crop((x,0,x+cw,h)).resize((1080,1920),Image.LANCZOS).save(f"{out}/{i:04d}.jpg",quality=95)
from concurrent.futures import ThreadPoolExecutor
ThreadPoolExecutor(8).map(save,got.items())
print(W,H,n,"frames; got",len(got),"max",max(got),"missing",[i for i in range(max(got)) if i not in got])
