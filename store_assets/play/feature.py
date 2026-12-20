import sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
A='/Users/yac_santara/Documents/mes_applications_flutter/bird_flame-master/assets/'
W,H=1024,500
bg=Image.open(A+'images/background.png').convert('RGBA')
s=H/bg.height; t=bg.resize((round(bg.width*s),H),Image.NEAREST)
out=Image.new('RGBA',(W,H))
x=0
while x<W: out.alpha_composite(t,(x,0)); x+=t.width
g=Image.open(A+'images/ground.png').convert('RGBA'); g=g.resize((g.width*2//3*2//2, g.height*2//3)) if False else g.resize((round(g.width*0.8),round(g.height*0.8)),Image.NEAREST)
x=0
while x<W: out.alpha_composite(g,(x,H-g.height+20)); x+=g.width
p=Image.open(A+'images/pipe.png').convert('RGBA'); pr=p.transpose(Image.FLIP_TOP_BOTTOM)
def pillar(px,top_h,bot_y):
    out.alpha_composite(pr.resize((70,top_h),Image.NEAREST).crop((0,0,70,top_h)),(px,0))
    out.alpha_composite(p.resize((70,H-bot_y),Image.NEAREST),(px,bot_y))
pillar(830,150,360); pillar(930,90,290)
b=Image.open(A+'images/bird_midflap.png').convert('RGBA')
b=b.resize((b.width*2,b.height*2),Image.NEAREST)
glow=Image.new('RGBA',out.size); gd=ImageDraw.Draw(glow)
bx,by=560,215
gd.ellipse((bx-30,by-30,bx+b.width+30,by+b.height+30),fill=(255,140,0,110))
out.alpha_composite(glow.filter(ImageFilter.GaussianBlur(30)))
out.alpha_composite(b,(bx,by))
d=ImageDraw.Draw(out)
f=ImageFont.truetype(A+'fonts/Game.ttf',118); f2=ImageFont.truetype(A+'fonts/Game.ttf',40)
def txt(xy,s,font,fill):
    x,y=xy
    for dx in range(-6,7,2):
        for dy in range(-6,7,2): d.text((x+dx,y+dy),s,font=font,fill=(40,10,10))
    d.text(xy,s,font=font,fill=fill)
txt((70,95),'BIRD',f,(255,200,60)); txt((70,215),'FLAME',f,(255,120,30))
txt((74,350),'Envol de feu',f2,(255,255,255))
out.convert('RGB').save('feature_1024x500.png')
