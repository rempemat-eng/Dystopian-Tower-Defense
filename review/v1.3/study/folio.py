"""Typeset the proof. One source pixel per page pixel for every camera crop."""
from math import *
from pathlib import Path
import cairo
import json
import os
import sys
os.chdir(os.path.dirname(os.path.realpath(__file__)))
Path('out').mkdir(exist_ok=True)
char='1a2426';night='10191b';paper='e9e4d5';steel='374344';chalk='edeadc';ice='8ec7ba';teal='246b63';rust='984228';brass='dfb66a';grey='586462';fade='b1bfb8'
class Page:
    def __init__(self,w,h,pdf=None):
        self.w=w;self.h=h
        self.surface=cairo.ImageSurface(cairo.FORMAT_RGB24,w,h) if not pdf else cairo.PDFSurface(pdf,595.28,841.89)
        self.c=cairo.Context(self.surface)
        if pdf:self.c.scale(595.28/w,841.89/h)
        self.pdf=pdf
        options=cairo.FontOptions()
        options.set_hint_metrics(cairo.HINT_METRICS_OFF)
        self.c.set_font_options(options)
    def paint(self,color):
        self.c.set_source_rgb(*(int(color[k:k+2],16)/255. for k in (0,2,4)))
    def rect(self,x,y,w,h,c):
        self.paint(c);self.c.rectangle(x,y,w,h);self.c.fill()
    def circle(self,x,y,r,c):
        self.paint(c);self.c.arc(x,y,r,0,tau);self.c.fill()
    def poly(self,verts,c):
        self.paint(c);self.c.move_to(*verts[0])
        for v in verts[1:]:self.c.line_to(*v)
        self.c.close_path();self.c.fill()
    def face(self,font,n):
        self.c.select_font_face({'b':'Barlow Condensed','x':'Barlow Condensed Black','r':'Barlow Condensed Medium'}[font],0,1 if font=='b' else 0); self.c.set_font_size(n)
    def text(self,x,y,st,n,col=char,font='b',where='l',limit=0):
        self.face(font,n);L=self.c.text_extents(st).x_advance
        if limit and L>limit:print("Overrun",round(L-limit),st)
        if where=='m':x-=L*.5
        if where=='r':x-=L
        self.paint(col);self.c.move_to(x,y);self.c.show_text(st)
    def para(self,x,y,w,text,n=26,dy=32,col=char,font='r'):
        self.face(font,n)
        for line in text.split('|'):
            words=line.split();buf=''
            for word in words:
                nextline=(buf+' '+word).lstrip()
                if self.c.text_extents(nextline).x_advance>w and buf:
                    self.text(x,y,buf,n,col,font);y+=dy;buf=word
                else:buf=nextline
            self.text(x,y,buf,n,col,font);y+=dy
        return y
    def seal(self,x,y,r):
        self.poly([(x+r*cos(pi/8+k*pi/4),y+r*sin(pi/8+k*pi/4)) for k in range(8)],ice)
        self.circle(x,y,r*.719,night)
        for a in range(8):self.circle(x+r*.815*cos(tau*a/8),y+r*.815*sin(tau*a/8),.046*r,char)
        self.poly([(x-r*.44,y+.04*r),(x-.37*r,y-.126*r),(x,y-.565*r),(x+.37*r,y-.126*r),(x+.44*r,y+.04*r)],chalk)
        self.poly([(x-.439*r,y+.139*r),(x+.439*r,y+.139*r),(x+.328*r,y+.346*r),(x+.174*r,y+.452*r),(x-.174*r,y+.452*r),(x-.328*r,y+.346*r)],ice)
    def close(self,name):
        if self.pdf:self.c.show_page();self.surface.finish()
        else:self.surface.write_to_png('out/'+name+'.png')
def bible(pdf=None):
    p=Page(1440,2036,pdf);R,T,W=p.rect,p.text,p.para
    R(0,0,1440,2036,paper);R(0,0,1440,293,night)
    R(0,0,1440,11,teal)
    p.seal(103,102,61)
    T(190,78,'DUSTLINE     /     ART BIBLE',29,ice,'b')
    T(187,151,'THE WATER MAIN',81,chalk,'x')
    T(1382,75,'FIELD COPY      01   /   02',24,brass,'b','r')
    T(1382,112,'V1.3     •     FOR REVIEW',22,fade,'r','r')
    T(58,209,'A patched teal main links the canyon reservoir to the sea, with numbered valve boxes where it dives under the road.',31,chalk,'r',limit=1325)
    T(58,253,'The same split drop travels from a crew’s shed to a tanker door and a watch deck built from that shed’s spare parts.',31,chalk,'r',limit=1325)
    T(58,349,'01    /    PLACE AND LIGHT',33,teal,'x')
    T(1382,346,'Four local surfaces per stop. Sample dry midtones before lighting.',24,grey,'r','r')
    specs=[
    ('DEADWATER PASS','Late sun through dust', [('Ironstone','845441'),('Dry silt','987b59'),('Patch tar','48423f'),('Tank water','375957')]),
    ('LIMEKILN CUT','Blue dusk, warm kiln mouths', [('Quarry slate','384852'),('Lime ash','b6b6a7'),('Cold zinc','778886'),('Fired brick','935744')]),
    ('SALT EXCHANGE','Low dawn glare from the east', [('Salt crust','d4ccae'),('Brine pan','a67170'),('Rail scale','655348'),('Box steel','506870')]),
    ('LOW TIDE WORKS','Overcast squall, wet edges', [('Sea glass','386560'),('Flood silt','695f50'),('Wet iron','28383b'),('Spume','9baea6')])]
    for j,(loc,sky,palette) in enumerate(specs):
        y=374+j*87
        R(58,y,1324,1.7,'bdbbae')
        T(58,y+36,loc,27,char,'x');T(58,y+66,sky,23,grey,'r')
        for k,(name,c) in enumerate(palette):
            a=407+k*247
            R(a,y+15,75,56,c)
            T(a+89,y+38,name,24,char);T(a+89,y+65,'#'+c.upper(),21,grey,'r')
    R(58,727,1324,93,char)
    T(79,767,'ACCENTS',24,chalk,'x');T(79,795,'One per subject',20,fade,'r')
    for i,(t,c) in enumerate([('Water / selection','85d4c5'),('Scrap / hazard','eac05c'),('Warning / hit','eb704a'),('Crew chalk','ebe9df')]):
        x=303+268*i;R(x,750,13,47,c)
        T(x+26,766,t,23,chalk);T(x+26,795,'#'+c.upper(),21,fade,'r')
    def block(x,y,title,paras):
        R(x,y,634,3,steel)
        T(x,y+47,title,32,teal,'x')
        yi=y+92
        for cat,body in paras:
            T(x,yi,cat,24,rust,'b')
            yi=W(x,yi+31,634,body,25,28.2)+14
        print(title,round(yi-38))
    block(58,862,'02    /    MATERIAL AND WEAR',[
    ('DETAIL BY JOB    /    SEE PLATE 02','Read the silhouette first. Pick one joint and one supply cue. Chip enamel on handles, stain below bolts. One sky glint on glass. Leave broad faces quiet.'),
    ('FIBRE AND WOOD','Show grain along the plank, sags between ties and weight in each sandbag. See through chain-link. Keep corrugations broad enough to survive at fit.'),
    ('GROUND AND LIGHT','Low sun or cloud, soft shadows, contact shade. Native pixels and clean edges on every preset. Keep haze off the road. No dither.')])
    block(748,862,'03    /    PROPORTION AND FORM',[
    ('DEFENCES','Give the crew a way up. Show what takes the load, where they stand and what moves. Read the level by its roofline or footprint at Play.'),
    ('TRAFFIC','A rider fits between two exposed wheels. Show the bed of a pickup and all three axles of a tanker. Give each load its own outline at Play.'),
    ('STRUCTURES AND IRREGULARITY','Size rails and steps to one worker. Let fences lean and cables sag. Break banks, slump stones. Tracks wander, cross and fade. No perfect arcs or evenly spaced scrub.')])
    block(58,1311,'04    /    CREW MARKS',[
    ('VALVE SEAL','Cut a bone-white crown above a teal foot with a clear gap at the waterline. Use the drop on a door or tank band. Keep the bolted surround for a depot or interface seal.'),
    ('PAINT AND TYPE','Teal band, chalk repair stripe. MAIN 06 on the branch, DP / 06 on gear, fleet numbers on cabs. Stencils and HUD use Barlow Condensed, Black for headings and Medium for notes.')])
    block(748,1311,'05    /    PLAY COMES FIRST',[
    ('ORDER OF ATTENTION','A threatened leak or claimed wreck leads. Next come the selected tower, its target and the convoy. Keep props in clusters around work sites. Leave clear road between them.'),
    ('NOISE LIMIT','Survey corners only on selection. Five ticks on damage, target or inspection. One spark or puff per hit. One urgent call per direction. Pair colour with shape. Keep steel HUD plates.')])
    R(0,1667,1440,369,char)
    T(58,1714,'06    /    REJECT ON SIGHT',32,brass,'x')
    T(1382,1714,'No mobile ad gloss, military kits, generic ruins or Mad Max costumes.',24,chalk,'r','r')
    reject=[
    'Flat facets on stock trees, rocks or towers. Plastic highlights on every face.',
    'Bulbous towers on round pads. Spikes, glowing crystals, orbs or idle rings.',
    'Candy green, yellow or purple fields. Flat fill, repeating tiles or noise as soil.',
    'Mixed packs with different scale, lighting, edges or detail density.',
    'Gold bevels, gradients, glow, drop shadows, clip art, coins, hearts or bubbly type.',
    'Oversized bars, labels or badges that cover the vehicle or road.',
    'Purple lightning, orange fireballs, circles of light and reward bursts.',
    'Thick cartoon outlines. Let contact shade and worn edges separate forms.',
    'Scattered props with no focal point. Every scrap pile needs a reason to be there.']
    for i,body in enumerate(reject):
        x=58+(i%3)*450;y=1759+(i//3)*72
        T(x,y,'%02d'%(i+1),23,ice,'b')
        bottom=W(x+36,y,392,body,22,25,chalk,'r')
        if bottom>y+51:print('Too tall',i)
    R(58,1964,1324,1.7,'606e6e')
    T(58,2007,'REVIEW TEST',24,brass,'x')
    T(243,2007,'All stops · Low and High · Play and 300% · Inspect 1× and 2× pixels. Read the bike, rig level and depot at Play.',25,chalk,'r',limit=1140)
    if pdf:
        plate=Path('../roster/DetailRule.png')
        if not plate.exists():
            plate=Path('out/DetailRule.png')
        if not plate.exists():
            raise FileNotFoundError('The Standpipe example is required for page two.')
        source=cairo.ImageSurface.create_from_png(str(plate))
        w,h=source.get_width(),source.get_height()
        scale=1190.55/w
        p.c.show_page()
        p.surface.set_size(w*scale, h*scale)
        p.c.identity_matrix()
        p.c.scale(scale,scale)
        p.c.set_source_surface(source)
        p.c.get_source().set_filter(cairo.FILTER_NEAREST)
        p.c.paint()
    p.close('Art-Bible')
if __name__=='__main__':
    bible();bible('out/Art-Bible.pdf')
