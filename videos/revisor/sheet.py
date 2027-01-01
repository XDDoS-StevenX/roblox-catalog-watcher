"""sheet.py DIR scene from to step out [x0 y0 x1 y1 crop on 1080x1920 scale] cols w"""
import sys
from PIL import Image,ImageDraw
import os
d,s,a,b,st,out=sys.argv[1:7];crop=tuple(int(v) for v in sys.argv[7].split(',')) if len(sys.argv)>7 and sys.argv[7]!='-' else None
cols=int(sys.argv[8]) if len(sys.argv)>8 else 6;w=int(sys.argv[9]) if len(sys.argv)>9 else 320
ims=[]
for i in range(int(a),int(b)+1,int(st)):
    p=f"{d}/s{s}/{i:04d}.jpg"
    if not os.path.exists(p): continue
    im=Image.open(p).convert('RGB')
    if crop: k=im.width/1080; im=im.crop(tuple(int(v*k) for v in crop))
    im=im.resize((w,round(im.height*w/im.width)),Image.LANCZOS); ImageDraw.Draw(im).text((5,5),f"s{s} {i} {i/30:.2f}",fill='red',stroke_width=2,stroke_fill='white',font_size=22); ims.append(im)
h=ims[0].height;W=Image.new('RGB',(w*cols,h*((len(ims)+cols-1)//cols)))
for n,im in enumerate(ims): W.paste(im,(n%cols*w,n//cols*h))
W.save(out,quality=88)
