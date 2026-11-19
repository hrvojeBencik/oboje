"""Dump stills of the app section at given times for checking."""
import sys
from PIL import Image, ImageDraw
import render_app as r
from common import BG, BUILD, W, H
screens=[r.load_screen(s[0]) for s in r.SCENES]; caps=[r.caption_image(s[3]) for s in r.SCENES]; mask=r.phone_mask()
for t in map(float, sys.argv[1:]):
    frame=Image.new("RGBA",(W,H),(*BG,255))
    phone=Image.new("RGBA",(r.PW,r.PH),(0,0,0,0))
    ImageDraw.Draw(phone).rounded_rectangle([0,0,r.PW-1,r.PH-1],radius=180,fill=(28,35,56,255))
    phone.paste(r.screen_at(t,screens),(r.BEZEL,r.BEZEL),mask)
    s,ox,oy=r.camera(t); sc=phone.resize((int(r.PW*s),int(r.PH*s)))
    r._paste_clipped(frame,sc,int(ox),int(oy))
    cap,a=r.caption_at(t,caps)
    if cap: r.paste_alpha(frame,cap,((W-cap.width)/2,r.CAP_Y),a)
    frame.convert("RGB").resize((540,960)).save(BUILD/f"still_{t:.1f}.png")
