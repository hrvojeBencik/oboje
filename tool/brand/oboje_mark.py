import math
"""Oboje mark: two open arcs. Geometry in a 1024 box, centred."""
from PIL import Image, ImageDraw
COBALT=(31,75,255); WHITE=(255,255,255)
def mark(size, stroke, scale, bg=COBALT, fg=WHITE, ss=4, dx=213.5, dy=85.5, R=213.0, transparent=False):
    N=size*ss; k=N/1024*scale; c=N/2
    im=Image.new('RGBA',(N,N),(0,0,0,0) if transparent else bg+(255,))
    d=ImageDraw.Draw(im); w=stroke*k
    for (cx,cy,start,end) in ((c-dx*k,c-dy*k,90,360),(c+dx*k,c+dy*k,-90,180)):
        r=R*k
        # PIL draws the stroke inside the bbox: grow the box by half the width
        box=(cx-r-w/2,cy-r-w/2,cx+r+w/2,cy+r+w/2)
        d.arc(box,start,end,fill=fg+(255,),width=int(round(w)))
        for a in (start,end):
            ex=cx+r*math.cos(math.radians(a)); ey=cy+r*math.sin(math.radians(a))
            d.ellipse((ex-w/2,ey-w/2,ex+w/2,ey+w/2),fill=fg+(255,))
    return im.resize((size,size),Image.LANCZOS)
