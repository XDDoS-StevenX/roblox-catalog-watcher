"""The last cut: puts together the frames of corte_studio.luau. montar_corte.py FRAMES OUT.mp4 [only f1,f2,...: writes those frames to FRAMES/p/]
What does not stand in the room is drawn here: the gleam, the whip, white, the flashes of 1 to 3 frames, the negative, the cut that crosses the whole picture. Sounds are made here too (no music of the game)."""
import sys,os,subprocess,wave
import numpy as np
from PIL import Image,ImageFilter,ImageDraw
from concurrent.futures import ProcessPoolExecutor
D,OUT=sys.argv[1:3]; W,H=1080,1920; FPS=30; END=540
EX,EY=626,598
yy,xx=np.mgrid[0:H,0:W].astype(np.float32); VIG=1-.34*np.clip(((xx/W-.5)**2*1.5+(yy/H-.5)**2*1.7)*2-.25,0,1)[...,None]
# the line of the cut: from the top left to the bottom right, through him and not through her
P0=np.array([845.,830.]); DIR=np.array([.56,.83]); DIR/=np.hypot(*DIR); NOR=np.array([-DIR[1],DIR[0]]); DIST=(xx-P0[0])*NOR[0]+(yy-P0[1])*NOR[1]; ALONG=(xx-P0[0])*DIR[0]+(yy-P0[1])*DIR[1]
def src(f):
    s,i=(1,min(f,159)) if f<162 else (2,min(f-162,115)) if f<279 else (3,min(f-279,82)) if f<363 else (4,min(f-363,157))
    return np.asarray(Image.open(f"{D}/s{s}/{i:04d}.jpg").convert("RGB"),np.float32)/255
def ss(a,b,x): u=np.clip((x-a)/(b-a),0,1); return u*u*(3-2*u)
def gray(a): return (a@np.array([.3,.59,.11],np.float32))[...,None]
def ink(seed,n=26):
    r=np.random.default_rng(seed); im=Image.new("L",(W//2,H//2)); d=ImageDraw.Draw(im)
    for _ in range(n):
        u=r.normal(0,330); v=r.normal(0,70); c=P0/2+DIR*u+NOR*v; k=r.uniform(8,46); m=r.integers(7,12)
        d.polygon([tuple(c+np.array([np.cos(a),np.sin(a)])*k*r.uniform(.3,1.2)) for a in np.linspace(0,6.28,m)[:-1]],fill=255)
    return np.asarray(im.resize((W,H)).filter(ImageFilter.GaussianBlur(1.5)),np.float32)[...,None]/255
def whip(k):
    r=np.random.default_rng(k); im=Image.new("L",(W,H)); d=ImageDraw.Draw(im)
    for _ in range(90): y=r.uniform(-200,H); x=r.uniform(-500,W); l=r.uniform(300,1500); w=int(r.choice([3,5,9,20,44])); d.line([(x,y),(x+l,y+l*.22)],fill=int(r.uniform(60,255)),width=w)
    return np.asarray(im.filter(ImageFilter.GaussianBlur(3)),np.float32)[...,None]/255
def split(a,px): # the two halves slide along the cut
    if abs(px)<.5: return a
    sx,sy=DIR*px; o=a.copy(); im=Image.fromarray((np.clip(a,0,1)*255).astype(np.uint8)); b=np.asarray(im.transform((W,H),Image.AFFINE,(1,0,-sx,0,1,-sy),Image.BILINEAR),np.float32)/255; c=np.asarray(im.transform((W,H),Image.AFFINE,(1,0,sx,0,1,sy),Image.BILINEAR),np.float32)/255; m=(DIST>0)[...,None]; return shake(np.where(m,b,c),0,0,1+abs(px)*.0021)
def shake(a,x,y,z=1.03):
    w,h=W/z,H/z; im=Image.fromarray((np.clip(a,0,1)*255).astype(np.uint8)); l,t=(W-w)/2+x,(H-h)/2+y; return np.asarray(im.transform((W,H),Image.EXTENT,(l,t,l+w,t+h),Image.BILINEAR),np.float32)/255
def frame(f):
    if f>=520: return np.zeros((H,W,3),np.float32)
    a=src(f)
    if f<162:
        a=a*ss(0,26,f); u=(f-123)/30
        if 0<=u<1.0: # one red gleam in her eye, that runs sideways and dies
            k=min(1,u/.07)*np.exp(-max(0,u-.1)*4.2); wide=90+900*ss(0,.5,u); dx,dy=xx-EX,yy-EY
            core=np.exp(-(dx**2+dy**2)/(2*34**2)); halo=np.exp(-(dx**2+dy**2)/(2*150**2))*.5; line=np.exp(-dy**2/(2*(5+4*k)**2))*np.exp(-np.abs(dx)/wide)
            a=a+k*((core*1.3+halo+line*1.1)[...,None]*np.array([1,.06,.08],np.float32)+((core**3+line**3*np.exp(-np.abs(dx)/200))[...,None])*.75)
    elif f<166: a=np.clip(gray(src(162))*.35+whip(f)*1.25,0,1)*np.ones(3,np.float32); a=1-a if f==165 else a
    elif f<279:
        u=f-166; k=np.exp(-u/5.5); g=gray(a); a=a*(1-.8*k)+.8*k*np.clip((g-.12)*2.4,0,1)+.3*k; a=np.clip(a,0,1)
        w=ss(238,259,f)**1.5; a=a*(1-w)+w*(1+.0*a)
        if f in(266,267): a=np.ones_like(a); a[:,:W//2]=.14
    elif f<363:
        for J,p in((306,20),(322,34),(339,26)):
            u=f-J
            if 0<=u<8: q=p*np.exp(-u/2.6); a=shake(a,q*np.cos(u*2.6),q*.7*np.sin(u*3.1+1),1.05)
            if u==0: a=a*.35+.65*(1-gray(a))*np.array([1,.92,.92],np.float32)
        w=1-ss(279,290,f); a=a*(1-w)+w
    else:
        n=f-363; red=np.array([.86,.02,.04],np.float32)
        if n==0: a=np.ones_like(a); a[:,:W//2]=.02
        elif n in(1,2): a=np.where(gray(a)>.24,red,0)*(1-ink(n,60)); a=split(a,18*n)
        elif n in(3,4): a=np.ones_like(a)*red
        elif n==5: a=np.zeros_like(a)+np.exp(-np.abs(DIST)/3)[...,None]
        else:
            g=gray(a); neg=np.clip(.93-1.55*g,0,1); m=ss(40,58,n); neg=neg*(1-.95*ink(7)*(1-ss(22,46,n)))
            a=neg*(1-m)+a*m; px=30*(1-ss(44,70,n)); a=split(a,px)
            wd=(26*np.exp(-(n-6)/5)+9)*(1-ss(58,104,n)); ta=np.clip(1-np.abs(ALONG)/1500,0,1)**.5; L=DIST/np.maximum(wd*ta,.01)
            if wd>.15:
                dark=np.exp(-(L*.42)**4)[...,None]; edge=np.exp(-((np.abs(L)-1.5)*2.2)**2)[...,None]; core=np.exp(-L**2*1.6)[...,None]; halo=np.exp(-np.abs(DIST)/46)[...,None]*m*.55*(1-ss(70,104,n))
                a=a*(1-dark*(1-m))+edge*.95*(1-m)+(core*1.3+halo*np.array([1,.45,.4],np.float32))*m
            a=a*(1-ss(132,156,n))
    if not(162<=f<166 or 255<=f<285 or 363<=f<370): a=a*VIG
    return np.clip(a,0,1)
def out(f):
    a=frame(f); r=np.random.default_rng(f); a=a+(r.normal(0,.012,(H//2,W//2)).repeat(2,0).repeat(2,1))[...,None]*(a.mean()<.9) if f<520 else a
    return (np.clip(a,0,1)*255+.5).astype(np.uint8).tobytes()
def sound(path):
    R=48000; N=int(END/FPS*R); r=np.random.default_rng(4); t=np.arange(N)/R; o=np.zeros(N)
    def nz(n,lo,hi): # noise between two pitches
        s=np.fft.rfft(r.normal(0,1,n)); q=np.fft.rfftfreq(n,1/R); s*=np.exp(-(np.maximum(0,lo-q)/(lo*.3))**2)*np.exp(-(np.maximum(0,q-hi)/(hi*.3))**2); x=np.fft.irfft(s,n); return x/np.abs(x).max()
    def put(at,x,v): i=int(at*R); m=min(len(x),N-i); o[i:i+m]+=x[:m]*v
    def env(n,a,d): s=np.arange(n)/R; return np.minimum(1,s/a)*np.exp(-np.maximum(0,s-a)/d)
    def ring(fs,d,n=2.5): n=int(n*R); s=np.arange(n)/R; return sum(np.sin(2*np.pi*q*s)*np.exp(-s/(d/(1+k*.35)))/(1+k*.5) for k,q in enumerate(fs))
    def boom(p0,p1,d): n=int(d*4*R); s=np.arange(n)/R; return np.sin(2*np.pi*np.cumsum(p1+(p0-p1)*np.exp(-s*16))/R)*np.exp(-s/d)
    e=lambda a,b,x:ss(a,b,x)
    drone=(np.sin(2*np.pi*46*t)+.6*np.sin(2*np.pi*69.3*t+np.sin(t*.7))+.25*np.sin(2*np.pi*92.4*t))*.5; o+=drone*.13*e(0,1.5,t)*(1-e(8.55,8.62,t)); o+=nz(N,90,420)*.05*(1-e(8.5,8.6,t))*(.7+.3*np.sin(t*.9))
    put(4.1,ring([1760,2637,3520],.5),.045); put(5.3,nz(int(.5*R),900,7000)*env(int(.5*R),.1,.1),.5); put(5.5,boom(150,38,.34),.75); put(5.5,nz(int(1.6*R),120,2400)*env(int(1.6*R),.01,.38),.34)
    n=int(1.3*R); s=np.arange(n)/R; put(7.35,nz(n,1500,9000)*(s/1.3)**2.2,.34); put(7.35,np.sin(2*np.pi*np.cumsum(220+900*(s/1.3)**2)/R)*(s/1.3)**2,.05); put(8.62,ring([3136,4699],1.1),.03)
    for a,v in((10.2,.42),(10.73,.6)): put(a,nz(int(.5*R),1800,11000)*env(int(.5*R),.002,.06),v); put(a,boom(190,60,.1),v*.9)
    put(11.3,ring([2210,3475,5230,7410],.55),.16); put(11.3,nz(int(.12*R),3000,14000)*env(int(.12*R),.001,.02),.6); put(11.3,boom(120,55,.07),.5)
    put(12.05,nz(int(.5*R),1200,12000)*env(int(.5*R),.05,.09),.75); put(12.27,boom(95,30,.75),.8); put(12.28,ring([1480,2793,4186],1.5,4),.05)
    fire=nz(N,150,1500)*.13; cr=np.zeros(N)
    for q in r.uniform(13.3,17.4,70): i=int(q*R); m=min(int(.02*R),N-i); cr[i:i+m]+=r.normal(0,1,m)*np.exp(-np.arange(m)/R/.004)*r.uniform(.1,.5)
    o+=(fire+cr*.16)*e(13.1,14.4,t)*(1-e(16.9,17.4,t)); put(15.42,boom(100,48,.11),.5); put(15.42,nz(int(.2*R),100,900)*env(int(.2*R),.004,.05),.3)
    o=np.tanh(o*1.15)*.85; w=wave.open(path,"wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((o*32767).astype("<i2").tobytes()); w.close()
if __name__=="__main__":
    if len(sys.argv)>3:
        os.makedirs(D+"/p",exist_ok=True)
        with ProcessPoolExecutor(4) as ex:
            L=[int(x) for x in sys.argv[3].split(",")]
            for f,b in zip(L,ex.map(out,L)): Image.frombytes("RGB",(W,H),b).save(f"{D}/p/{f:04d}.jpg",quality=90)
    else:
        sound(D+"/s.wav"); p=subprocess.Popen(["ffmpeg","-v","error","-y","-f","rawvideo","-pix_fmt","rgb24","-s",f"{W}x{H}","-r",str(FPS),"-i","-","-i",D+"/s.wav","-c:v","libx264","-preset","fast","-crf","17","-pix_fmt","yuv420p","-c:a","aac","-b:a","192k","-shortest","-movflags","+faststart",OUT],stdin=subprocess.PIPE)
        with ProcessPoolExecutor() as ex:
            for b in ex.map(out,range(END),chunksize=4): p.stdin.write(b)
        p.stdin.close(); p.wait()
