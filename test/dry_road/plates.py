"""Typeset the seven 35 degree design reviews from original Godot crops.
Usage: python3 test/dry_road/plates.py /path/to/stock [output.pdf]
Dependencies: ReportLab, PyMuPDF and Pillow. Never resample either render.
"""
from pathlib import Path
import io
import sys

import fitz
from PIL import Image, ImageChops
from reportlab.lib.colors import HexColor
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.pdfgen.canvas import Canvas
from fieldbook import ROOT, JOBS, PLATES

DATA = [
    ('runner', 'Outrider', 'A water can hangs low on each side. The fork stays clear to pick a path along the verge.'),
    ('breaker', 'Queue shunt', 'The coupe carries two sprung stops from a rail siding. Watch for the orange crossbeam.'),
    ('picker', 'Wreck recovery', 'A second pair of eyes above the cab calls loose loads. The open boom keeps the hook visible.'),
    ('auger', 'Soft ground', 'Pit hands lowered a shuttered cab between two tracks. The screw works only in loose ground.'),
    ('bowser', 'Bulk draw', 'The pump hand works under canvas. A reel and tank bands take the place of a spiked skirt.'),
    ('chief', 'Convoy command', 'The boss keeps the only intact black shell. A signal flag is a privilege of command.'),
    ('train', 'Reserve train', 'The two cisterns have separate ladders, valves and bands. Read them as two separate claims.'),
]
for font,suffix in [('Heavy','900'),('Book','500')]:
    pdfmetrics.registerFont(TTFont(font,str(ROOT / 'art' / 'fonts' / f'barlow-{suffix}.ttf')))
stock=Path(sys.argv[1])
paper,ink,gold,dim='#eee3ca','#132427','#e7af59','#bdd0c7'
art=PLATES/'DryRoad.png'
assert Image.open(art).size==(1122,1402)
book=fitz.open()
for i, (key,job,build) in enumerate(DATA):
    name,_,rule,_,_=JOBS[i]
    w=1122 if i==6 else 561
    W,H=w+1216,1012
    left=32
    right=w+64
    buf=io.BytesIO()
    page=Canvas(buf,pagesize=(W,H),invariant=1)
    def text(x,y,s,size=24,col=paper,font='Book',limit=0):
        if limit:assert pdfmetrics.stringWidth(s,font,size)<limit, s
        page.setFont(font,size)
        page.setFillColor(HexColor(col))
        page.drawString(x,H-y,s)
    def fill(x,y,width,height,color):
        page.setFillColor(HexColor(color))
        page.rect(x,H-y-height,width,height,stroke=0,fill=1)
    fill(0,0,W,H,ink)
    fill(32,22,W-64,2,gold)
    text(32,83,'%02d   %s'%(i+1,name.upper()),58,paper,'Heavy')
    text(right,63,'MAIN 06    /    DEADWATER PASS      +      '+job.upper(),25,gold,'Heavy')
    text(right+908,63,'DUSTLINE     /     07',23,dim,'Heavy')
    text(32,131,'ORIGINAL PAINT STUDY',22,dim,'Heavy')
    text(right,131,'GODOT      /      ROAD INSPECTION     +     35°',22,dim,'Heavy')
    x=561*(i%2)
    top,btm=[(48,367),(367,722),(722,1054),(1054,1402)][i//2]
    y=151+(355-(btm-top))//2
    page.saveState()
    clip=page.beginPath()
    clip.rect(32,H-y-(btm-top),w,btm-top)
    page.clipPath(clip,stroke=0,fill=0)
    page.drawImage(str(art),32-x,H-y+top-1402,1122,1402)
    page.restoreState()
    text(left,556,'PLAY     /     165%     +     1920 × 1080     /     ACTUAL PIXELS',22,dim,'Heavy',w)
    px=32+(w-400)//2
    fill(left,580,w,224,'#22383a')
    checks=[]
    for k,xx,yy,width,height in [('detail',right,151,1120,758),('play',px,580,400,224)]:
        source=stock/f'{key}-{k}.png'
        assert Image.open(source).size==(width,height)
        page.drawImage(str(source),xx,H-yy-height,width,height)
        checks.append((xx,yy,width,height,source))
    text(32,854,'ONE VEHICLE ON THE EASTERN CUT',23,gold,'Heavy')
    text(32,887,'High preset   /   staged model   /   live road and light',23,paper,'Book',w)
    fill(32,931,W-64,1,'#68807d')
    text(32,963,'BUILD',22,gold,'Heavy')
    text(32,992,'RULE',22,gold,'Heavy')
    text(125,963,build,24,paper,'Book',W-160)
    text(125,992,rule,24,paper,'Book',W-160)
    page.showPage()
    page.save()
    sheet=fitz.open(stream=buf.getvalue(),filetype='pdf')
    pix=sheet[0].get_pixmap(alpha=False)
    proof=Image.frombytes('RGB',(W,H),pix.samples)
    for xx,yy,width,height,source in checks:
        actual=proof.crop((xx,yy,xx+width,yy+height))
        assert ImageChops.difference(actual,Image.open(source).convert('RGB')).getbbox() is None,source
    path=PLATES/('%02d-%s.png'%(i+1,name.replace(' ','')))
    pix.save(str(path))
    print(path.name,flush=True)
    book.insert_pdf(sheet)
if len(sys.argv)>2:book.save(sys.argv[2],garbage=4,deflate=True)
