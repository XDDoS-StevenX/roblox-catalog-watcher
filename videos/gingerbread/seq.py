"""seq.py dir scene a b step x0,y0,x1,y1 cols out : consecutive frames, close (coords 540x960)"""
import sys,os
from PIL import Image,ImageDraw
d,s,a,b,st,c,cols,o=sys.argv[1:9];c=[int(x) for x in c.split(',')];cols=int(cols);F=list(range(int(a),int(b)+1,int(st)))
w=1900//cols;h=round(w*(c[3]-c[1])/(c[2]-c[0]));S=Image.new('RGB',(w*cols,h*-(-len(F)//cols)))
for i,f in enumerate(F):
    while not os.path.exists(p:=f'{d}/s{s}/{f:04d}.jpg'):f-=1
    im=Image.open(p);k=im.width/540;im=im.crop([int(x*k) for x in c]).resize((w,h),Image.LANCZOS);ImageDraw.Draw(im).text((5,3),f"{f}  {f/30:.2f}",fill='yellow',stroke_width=2,stroke_fill='black');S.paste(im,(i%cols*w,i//cols*h))
S.save(o,quality=85)
