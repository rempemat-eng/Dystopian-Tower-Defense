"""Draw the eight proposed route surveys. Run with Python, Pillow and NumPy.
Usage: python3 tools/return_plans.py [09 10 ... palette]. All dimensions are drawing
coordinates, not gameplay stats. The roads are not imported by the game.
"""
from functools import lru_cache
from math import atan2, cos, dist, pi, sin, tau
from pathlib import Path
import random
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'review/next/plans'
W, H, SCALE = 1360, 860, 2
INK, FIELD, PAPER, OFF = '132426', '203437', 'f0e6ce', 'abbab0'
BRASS, CHALK, MINT, COPPER = 'e7b366', 'f1d297', '94d9bb', 'aa5136'
CREW, TRACK, STEEL = '27655e', 'b09a72', '465150'
SAND, GRANITE, RUST, QUAY, ICE = 'b39268', '9d9480', 'ab7c58', '928977', 'c1ccc8'
SHEET = {}


def tone(s):
    return '#' + s


def mix(a, b, weight):
    return ''.join(f'{int(int(a[i:i+2],16)*(1-weight)+int(b[i:i+2],16)*weight):02x}' for i in (0, 2, 4))


def scale(p):
    return tuple(round(x * SCALE) for x in p)


def vector(p, q, f):
    return tuple(a + (b - a) * f for a, b in zip(p, q))


def shift(points, x, y):
    return [(u+x, v+y) for u, v in points]


def curve(points, r=48):
    # Corners retain tangent straights between the curves. The endpoints
    # and the joins of split roads remain exact.
    out = [points[0]]
    for a, b, c in zip(points, points[1:], points[2:]):
        d = min(r, .46 * dist(b, a), .46 * dist(b, c))
        h, k = vector(b, a, d / dist(a, b)), vector(b, c, d / dist(b, c))
        for f in np.arange(17) / 16:
            out.append(vector(vector(h, b, f), vector(b, k, f), f))
    return out + [points[-1]]


def sample(points, step, start):
    # Walk by distance so curved sections have the same arrow spacing.
    remaining = start
    for a, b in zip(points, points[1:]):
        length = dist(a, b)
        while remaining < length:
            yield vector(a, b, remaining / length), atan2(b[1]-a[1], b[0]-a[0])
            remaining += step
        remaining -= length


def axis(x, y, theta, dx, dy):
    return x + dx * cos(theta) - dy * sin(theta), y + dx * sin(theta) + dy * cos(theta)


@lru_cache(None)
def font(size, face):
    suffix = {'book': '500', 'bold': 'condensed', 'black': '900'}[face]
    return ImageFont.truetype(str(ROOT / f'art/fonts/barlow-{suffix}.ttf'), size*SCALE)


class Drawing:
    def __init__(self, width, height, paint):
        self.image = Image.new('RGB', scale((width, height)), tone(paint))
        self.d = ImageDraw.Draw(self.image)

    def line(self, points, fill, width=1):
        self.d.line([scale(p) for p in points], tone(fill), max(1, round(width*SCALE)), joint='curve')

    def box(self, x, y, w, h, fill, edge=None, width=1):
        self.d.rectangle([scale((x, y)), scale((x + w, y + h))], tone(fill) if fill else None,
                         tone(edge) if edge else None, width=round(width*SCALE))

    def dot(self, x, y, r, fill, edge=None, width=1):
        self.d.ellipse([scale((x-r, y-r)), scale((x+r, y+r))], tone(fill) if fill else None,
                       tone(edge) if edge else None, width=round(width*SCALE))

    def poly(self, points, fill, edge=None, width=1):
        self.d.polygon([scale(p) for p in points], tone(fill))
        if edge:
            self.line(points + [points[0]], edge, width)

    def text(self, x, y, s, size=23, fill=PAPER, face='bold', anchor='lm'):
        self.d.text(scale((x, y)), s, font=font(size, face), anchor=anchor, fill=tone(fill))

    def paragraph(self, x, y, s, width, size=25, limit=3, fill=PAPER):
        lines = ['']
        for word in s.split():
            trial = (lines[-1] + ' ' + word).strip()
            if font(size, 'book').getlength(trial) > width * SCALE:
                lines.append(word)
            else:
                lines[-1] = trial
        assert len(lines) <= limit, (s, lines)
        for i, part in enumerate(lines):
            self.text(x, y + i * (size+5), part, size, fill, 'book')

    def bolt(self, x, y):
        self.dot(x, y, 7, INK, '475654', 1)
        self.dot(x, y-1, 4, '77807a')
        self.line([(x-3, y-2), (x+3, y)], '424c49', 1.6)

    def arrow(self, x, y, a, w=1):
        marks = [axis(x,y,a,u*w,v*w) for u,v in [(-11,-12),(2,0),(-11,12),(-3,12),(11,0),(-3,-12)]]
        self.poly(marks, CHALK)

    def letter(self, x, y, key):
        self.dot(x+2, y+3, 21, INK)
        self.dot(x, y, 20, BRASS, INK, 2)
        self.text(x, y-1, key, 25, INK, 'black', 'mm')

    def hatch(self, points):
        # Union survey paint. A continuous patch is an open building
        # area. No centre dots or numbered pads.
        x0 = min(p[0] for p in points)
        y0 = min(p[1] for p in points)
        w, h = max(p[0] for p in points)-x0+2, max(p[1] for p in points)-y0+2
        size = scale((w,h))
        patch = Image.new('RGB', size, tone(CREW))
        p = ImageDraw.Draw(patch)
        mask = Image.new('L', size, 0)
        ImageDraw.Draw(mask).polygon([scale(q) for q in shift(points,-x0,-y0)], 255)
        for k in range(-int(h), int(w), 12):
            p.line([scale((k,h)), scale((k+h,0))], tone('78b9a1'), 2*SCALE)
        self.image.paste(patch, scale((x0,y0)), mask)
        self.line(points+[points[0]], INK, 4)
        self.line(points+[points[0]], MINT, 2)

    def resources(self, x, y):
        self.box(x-20,y-20,40,40,INK,CHALK,2)
        self.dot(x,y,13,CREW,CHALK,2)
        self.line([(x-7,y),(x+7,y)],CHALK,3)
        self.line([(x,y-7),(x,y+7)],CHALK,3)


class Plan(Drawing):
    def __init__(self, number, name, region, reserve, paint):
        super().__init__(W, H, paint)
        self.number, self.name, self.region, self.reserve = number, name, region, reserve
        self.r = random.Random(8812+number*121)
        self.s = np.random.default_rng(1107+number)
        self.paint = paint
        self.notes, self.labels, self.travel = [], [], []
        self.terrain()

    def terrain(self):
        # Printed contour and mineral grain underneath the site survey.
        relief = np.zeros((H,W), 'f')
        for octave, gain in [(5,1.), (12,.36), (31,.095), (92,.022)]:
            z = self.s.standard_normal((octave,octave*2)).astype('f')
            relief += gain*np.array(Image.fromarray(z).resize((W,H),Image.Resampling.BICUBIC))
        shaded = relief*4 - np.maximum(0.,1.-abs((relief*4)%1-.5)*24)*19
        ground = np.array(self.image.resize((W,H))).astype('f') + shaded[:,:,None]
        ground += self.s.normal(0.,3.,(H,W,1))
        self.image.paste(Image.fromarray(ground.clip(0,255).astype('uint8')).resize(scale((W,H)),Image.Resampling.BICUBIC))
        rule = mix(self.paint, '604837', .18)
        for x in range(40,W,128):
            for y in range(44,H,128):
                self.line([(x-5,y),(x+5,y)],rule)
                self.line([(x,y-5),(x,y+5)],rule)
        for _ in range(1340):
            x, y = self.r.randrange(W), self.r.randrange(H)
            self.line([(x,y),(x+self.r.randint(1,6),y-1)],mix(self.paint, self.r.choice(['393936','efe2cc']),self.r.uniform(.11,.3)),1.1)

    def ridge(self, points, face='785a43', sun='cab18b'):
        self.poly(shift(points,8,12),mix(face,INK,.55))
        self.poly(points,face)
        centre = np.mean(points,axis=0)
        for inset in [.1,.21,.33,.44]:
            row = [vector(q,centre,inset+self.r.uniform(-.036,.036)) for q in points]
            self.poly(row,mix(face,sun,inset))
            self.line(row+[row[0]],mix(face,sun,min(1.,1.6*inset)),2)
        for p,a in sample(points+[points[0]],18,7):
            z = vector(p,centre,self.r.uniform(.04,.23))
            self.line([p,z],mix(face,INK,.15),self.r.randint(2,5))
            self.line([p,axis(*z,a,6,0)],mix(face,sun,.51),2)

    def water(self, points, blue='456868'):
        self.poly(points,blue)
        # Clip ripples precisely to their bank.
        mask = Image.new('L',scale((W,H)))
        ImageDraw.Draw(mask).polygon([scale(p) for p in points],255)
        veil = Drawing(W,H,blue)
        for _ in range(2650):
            x,y = self.r.randrange(W),self.r.randrange(H)
            width=self.r.randint(5,49)
            c = self.r.choice(['1e3338','dbe0bd'])
            veil.line([(x,y),(x+width,y+self.r.random()*1.6)],mix(blue,c,self.r.uniform(.08,.38)),self.r.randint(1,2))
        self.image.paste(veil.image, (0,0),mask)
        self.line(points+[points[0]],mix(blue,INK,.66),7)
        self.line(points+[points[0]],mix(blue,'e4ddb5',.69),3)

    def access(self, *points):
        path = curve(points,20)
        self.line(path,mix(self.paint,'634f3e',.51),20)
        self.line(path,mix(self.paint,'e4cfaa',.58),16)
        self.line(path,mix(self.paint,'8f7654',.75),9)
        self.line(path,mix(self.paint,'c5b396',.87),5)

    def main(self, *points, width=13):
        self.line(points,'23393a',width+5)
        self.line(points,'427975',width)
        self.line(shift(points,-1,-2),'96b4a4',width*.25)
        for (x,y),a in sample(points,61,24):
            self.line([axis(x,y,a,0,-width*.72),axis(x,y,a,0,width*.72)],'223638',6)
            self.line([axis(x,y,a,-1,-width*.69),axis(x,y,a,-1,width*.69)],'ab9975',2)

    def shed(self, x, y, w, h, c='94604a', vent=True):
        self.box(x+7,y+11,w+2,h+2,'46403a')
        self.box(x-3,y-3,w+6,h+6,'3c3831')
        self.box(x,y,w,h,c)
        ridge=y+h*.47
        self.box(x,y,w,h*.47,mix(c,PAPER,.18))
        for i in range(3,w-1,8):
            self.line([(x+i,y+1),(x+i,y+h-1)],mix(c,INK,.38),2)
            self.line([(x+i+2,y+1),(x+i+2,y+h-1)],mix(c,PAPER,.42),1)
        self.line([(x-1,ridge+3),(x+w+1,ridge+3)],'373539',3)
        self.line([(x-1,ridge),(x+w+1,ridge)],mix(c,PAPER,.49),4)
        if vent and w>=72:
            self.box(x+w-45,y+6,32,16,'3d4b49','a8a68d',2)
            for i in range(5):
                self.line([(x+w-40+5*i,y+8),(x+w-40+5*i,y+19)],'858e82',2)
        self.box(x+w*.17,y+h-3,w*.25,7,'cfb684',INK,1)

    def tank(self,x,y,r,c='657c74'):
        self.dot(x+7,y+10,r+3,'49413a')
        self.dot(x,y,r+2,INK)
        self.dot(x,y,r,c,'e2c796',2)
        for i in range(16):
            a=i*tau/16
            self.line([(x,y),axis(x,y,a,r-2,0)],mix(c,INK,.24),2)
            self.line([(x,y),axis(x,y,a,r-2,2)],mix(c,PAPER,.32),1)
        self.dot(x,y,r*.71,None,mix(c,INK,.35),1.5)
        self.dot(x,y,r*.22,mix(c,'c57e59',.36),INK,2)
        self.dot(x-r*.52,y-r*.31,r*.1,'bac3a8',INK,1)
        self.box(x+r-9,y-11,10,22,'2b4041')
        for i in range(4):
            self.box(x+r-9,y-9+5*i,9,2,'d5c39e')

    def yard(self,x,y,w,h,colour=None):
        c=colour or mix(self.paint,'6f6760',.39)
        self.box(x,y,w,h,c,mix(c,INK,.25),2)
        for u in range(x+52,x+w,52):self.line([(u,y),(u,y+h)],mix(c,INK,.1))
        for v in range(y+42,y+h,42):self.line([(x,v),(x+w,v)],mix(c,INK,.1))

    def lane(self, points, width=53, bend=54, start=60, step=196):
        self.travel.append((curve(points,bend),width,start,step))

    def roads(self):
        for stroke,colour in [(13,'423c36'),(9,'ceba94'),(3,'373c3c'),(0,'454542')]:
            for points,width,_,_ in self.travel:
                self.line(points,colour,width+stroke)
        for points,width,start,step in self.travel:
            for (x,y),a in sample(points,31,8):
                self.line([axis(x,y,a,-6,0),axis(x,y,a,6,0)],'aaa48f',1.7)
            for (x,y),a in sample(points,step,start):
                self.arrow(x,y,a)
        self.travel.clear()

    def tag(self, x, y, label, style='site'):
        self.labels.append((x,y,label.upper(),style))

    def call(self, x, y, heading, comment):
        self.notes.append((x,y,heading,comment))

    def render(self, prompt):
        assert len(self.notes)==3
        areas = []
        for x,y,title,style in self.labels:
            size=21 if style=='site' else 23
            face='bold' if style=='site' else 'black'
            width=font(size,face).getlength(title)/SCALE+20
            height=32 if style=='site' else 36
            tint,fg={'site':('263638',PAPER),'in':(CHALK,INK),'end':(CREW,'f8edd6')}[style]
            x0,y0=x-width/2,y-height/2
            assert 0<x0 and x0+width<W and 0<y0 and y0+height<H,(self.name,title)
            for u,v,w,h,name in areas:
                assert x0+width<u or x0>w or y0+height<v or y0>h,(title,name)
            areas.append((x0,y0,x0+width,y0+height,title))
            self.box(x0+1,y0+2,width,height,INK)
            self.box(x0,y0,width,height,tint,INK if style!='end' else MINT,1.5)
            self.text(x,y-1,title,size,fg,face,'mm')
        for (x,y,_,_),k in zip(self.notes,'ABC'):
            for u,v,w,h,name in areas:
                assert x+21<u or x-21>w or y+21<v or y-21>h,(k,name)
            self.letter(x,y,k)
        frame(self,prompt)


def frame(p, prompt):
    sheet=Drawing(1920,1200,INK)
    sheet.box(18,18,1884,1164,None,'53645d',2)
    sheet.box(32,32,1856,109,FIELD)
    sheet.box(32,32,124,109,'243537',BRASS,2)
    sheet.text(94,83,f'{p.number:02}',78,BRASS,'black','mm')
    sheet.text(184,58,'WATERWORKS UNION    /    REGIONAL LINE',23,OFF)
    sheet.text(182,103,p.name.upper(),57,PAPER,'black')
    sheet.text(1378,61,p.region.upper(),28,BRASS,'black','rm')
    sheet.text(1378,107,'RETURN JOURNEY',22,OFF,'bold','rm')
    sheet.line([(1412,45),(1412,125)],'65766a',2)
    sheet.resources(1464,86)
    sheet.text(1505,61,'PROTECT',22,OFF)
    sheet.text(1504,101,p.reserve.upper(),39,PAPER,'black')
    sheet.image.paste(p.image,scale((36,160)))
    sheet.box(35,159,1362,862,None,'98a696',2)
    for x in range(76,1390,128):
        for y,v in [(160,10),(1020,-10)]:
            sheet.box(x-1,min(y,y+v),2,10,INK)
    for y in range(204,1010,128):
        sheet.box(36,y,10,2,INK)
        sheet.box(1386,y,10,2,INK)
    sheet.box(1416,160,470,860,FIELD,'5c6960',2)
    sheet.text(1442,197,'FIELD NOTES',33,PAPER,'black')
    sheet.bolt(1858,197)
    for i,((_,_,title,words),key) in enumerate(zip(p.notes,'ABC')):
        yy=228+i*181
        sheet.line([(1442,yy),(1858,yy)],'63706b',1.6)
        sheet.letter(1462,yy+37,key)
        sheet.text(1498,yy+36,title.upper(),28,CHALK,'black')
        sheet.paragraph(1444,yy+83,words,407,24,3)
    sheet.box(1436,781,431,219,'162b2b')
    sheet.box(1436,781,6,219,MINT)
    sheet.text(1463,818,'WHERE TO HOLD',25,MINT,'black')
    sheet.paragraph(1463,864,prompt,382,26,5)
    sheet.box(32,1041,1856,121,FIELD)
    sheet.text(63,1075,'MAP KEY',21,OFF,'black')
    sheet.box(64,1104,73,34,'474845',CHALK)
    sheet.arrow(101,1120,0,.8)
    sheet.text(152,1120,'Raider route',25)
    sheet.hatch([(365,1104),(430,1104),(423,1137),(359,1137)])
    sheet.text(446,1120,'Crew ground',25)
    sheet.line([(667,1120),(731,1120)],'c6af8c',17)
    sheet.line([(667,1120),(731,1120)],'887353',10)
    sheet.line([(667,1120),(731,1120)],'c7b497',6)
    sheet.text(749,1120,'Service access',25)
    sheet.line([(978,1120),(1049,1120)],'578478',13)
    sheet.line([(978,1117),(1049,1117)],'87b6a6',3)
    for x in [990,1037]:sheet.box(x,1111,5,18,'c9b996')
    sheet.text(1066,1120,'Supply pipe',25)
    sheet.resources(1312,1120)
    sheet.text(1351,1120,'Store',25)
    sheet.line([(1519,1061),(1519,1144)],'62716a',2)
    sheet.text(1549,1086,'PROPOSAL   /   %02d OF 08'%(p.number-8),23,BRASS,'black')
    sheet.text(1549,1124,'Top view    ·    Not to scale',24,OFF,'book')
    for x in [27,1893]:
        for y in [27,1173]:
            sheet.bolt(x,y)
    target=OUT / (f'{p.number:02}-'+p.name.lower().replace(' ','-')+'.png')
    sheet.image.resize((1920,1200),Image.Resampling.LANCZOS).save(target)
    print(target.relative_to(ROOT))


# The swatches are print references, in display sRGB. A full sheet uses the
# same drawing primitives and typefaces as the survey. Cab and load samples
# describe a recurring job, never a faction-wide tint.
PALETTES = {
    9: ('The long siphon', 'High desert',
        ('Wash sand','b39268'), ('Pipe shade','6a5642'), ('Hard noon','eed39d'),
        ('Old turquoise','395654'), ('Dust canvas','c4a469')),
    10: ('First draw', 'Clinic district',
        ('Brick dust','967761'), ('Arcade soot','504946'), ('Window light','d8c8a8'),
        ('Olive plate','45483a'), ('Ambulance ivory','bdae8c')),
    11: ('Wind registry', 'Dry salt lake',
        ('Salt crust','dfddd0'), ('Storm front','80796d'), ('Cut glare','f0e8ce'),
        ('Burnt umber','573c31'), ('Dune mustard','b38c4d')),
    12: ('Chain ferry', 'Tidal harbour',
        ('Quay stone','928977'), ('Soundings','414f53'), ('Sea mist','c2cdca'),
        ('Hull navy','2d424d'), ('Cork floats','bd8051')),
    13: ('Filter beds', 'Wet reed beds',
        ('Rush mat','879362'), ('Wet silt','3c5548'), ('Cloud break','d7dfbb'),
        ('Pitch brown','49392e'), ('Flax canvas','c7af7d')),
    14: ('Snow gallery', 'Mountain pass',
        ('Packed snow','c1ccc8'), ('Ice shade','728592'), ('Sun through slots','ece2ca'),
        ('Boiler iron','343f48'), ('Rescue ochre','d6a447')),
    15: ('Kilometre zero', 'Spring canyon',
        ('Red sandstone','b4684a'), ('Gorge shade','643d42'), ('Dawn rim','f4b577'),
        ('Blue shale','344a54'), ('Pale rope','d9c6a1')),
    16: ('Tap street', 'Market town',
        ('Dusk paving','676272'), ('Roof slate','403e50'), ('Lantern glass','ebaf65'),
        ('Pipe tar','332c33'), ('Tin cladding','b3b9ae')),
}


def palette():
    p=Drawing(1920,1200,INK)
    p.box(18,18,1884,1164,None,'53645d',2)
    p.box(32,32,1856,105,FIELD)
    p.text(64,61,'WATERWORKS UNION    /    RETURN JOURNEY    /    DESIGN STUDY',22,OFF)
    p.text(62,103,'LIGHT AND LIVERY',49,PAPER,'black')
    p.text(1850,83,'09 — 16',41,BRASS,'black','rm')
    p.text(62,176,'STOP    /    TERRAIN',22,OFF)
    for i,label in enumerate(['GROUND','SHADOW','LIGHT','HAUL BOARD   /   CAB','LOAD OR TRIM']):
        x=423+285*i+(22 if i>=3 else 0)
        p.text(x,176,label,23,BRASS if i>=3 else OFF)
    for row,(number,(title,place,*swatches)) in enumerate(PALETTES.items()):
        y=201+109*row
        p.box(38,y,1840,102,FIELD if row%2==0 else '1a2c2f')
        p.text(61,y+48,f'{number:02}',39,BRASS,'black')
        p.text(136,y+37,title.upper(),25,PAPER,'black')
        p.text(137,y+69,place,21,OFF,'book')
        p.line([(1264,y+12),(1264,y+90)],'60716b',1)
        for i,(label,c) in enumerate(swatches):
            x=423+285*i+(22 if i>=3 else 0)
            assert font(20,'book').getlength(label)/SCALE<173
            p.box(x,y+18,83,65,c,mix(c,'e6ddc3',.42),1.25)
            p.text(x+98,y+36,label,20,PAPER,'book')
            p.text(x+98,y+68,'#'+c.upper(),20,OFF)
    p.box(38,1092,1840,71,FIELD)
    p.text(66,1127,'sRGB',25,BRASS,'black')
    p.text(168,1127,'Keep the cab low in value. Catch light on a raised load or a worn edge. Keep department colours on Union crews.',23,PAPER,'book')
    for x in [27,1893]:
        for y in [27,1173]:p.bolt(x,y)
    target=OUT/'light-and-livery.png'
    p.image.resize((1920,1200),Image.Resampling.LANCZOS).save(target)
    print(target.relative_to(ROOT))


def salt_pan(p,shore):
    # A cracked salt pan, cut by connected seams, under ribbons of moving sand.
    c=PALETTES[11][2][1]
    crust=Drawing(W,H,c)
    mask=Image.new('L',crust.image.size)
    ImageDraw.Draw(mask).polygon([scale(q) for q in shore],255)
    rng=random.Random(717)
    for j in range(9):
        for i in range(14):
            x,y=241+63*i+rng.uniform(-21,21),190+58*j+rng.uniform(-16,16)
            edge=[axis(x,y,k*tau/8,rng.uniform(22,43),rng.uniform(-5,5)) for k in range(8)]
            crust.poly(edge,mix(c,rng.choice(['a7ab9f','fffbec']),rng.uniform(.03,.27)))
            crust.line(edge[:rng.randrange(3,8)],'c1c1b3',1.4)
            crust.line(shift(edge[:3],1,2),'f9f6e6',2)
    for i in range(1,5):
        rim=[vector(u,(676,376),i*.056+rng.uniform(-.035,.055)) for u in shore]
        crust.line(rim+[rim[0]],'b4b09e',2)
    p.image.paste(crust.image,(0,0),mask)
    p.line(shore+[shore[0]],'bab298',4)
    for x,y,length,rise in [(22,613,126,34),(435,503,129,31),(636,336,87,43),
                            (687,511,148,26),(821,184,108,27),(795,541,92,16)]:
        edge=curve([(x-length,y),(x-length*.3,y-9),(x+14,y-rise-17),
                    (x+length*.43,y-rise-24),(x+length,y-rise-21)],41)
        for i,colour in enumerate(['ad8255','c49c62','dfba79','eacca0','f4e3c1']):
            spine=[(u,v-rise*.19*(i+1)*sin(pi*(u-edge[0][0])/(edge[-1][0]-edge[0][0]))) for j,(u,v) in enumerate(edge)]
            p.poly(edge+spine[::-1],colour)
            edge=spine
        for _ in range(43):
            v=rng.uniform(0,1)
            u,w=x-length+v*2*length,y-(rise+25)*v+rng.uniform(-55,25)
            p.line([(u,w),(u+rng.uniform(14,57),w-12)],rng.choice(['ecd7b4','d8c395','f0eadf']),1.5)


def marsh(p,points):
    p.water(points,'3c5548')
    rng=random.Random(int(points[0][0]+191))
    for (x,y),a in sample(points+[points[0]],9,4):
        if rng.random()<.18:continue
        for _ in range(rng.randint(3,7)):
            u,v=axis(x,y,a,rng.uniform(-7,7),rng.uniform(-10,10))
            p.line([(u+3,v+2),(u+7,v+7)],'394937',3)
            leaf=rng.choice(['556139','697446','a9ac6b','af944d'])
            p.line([(u,v),(u+rng.uniform(-5,8),v-rng.uniform(6,19))],leaf,rng.uniform(1.5,4))


def terrace(p,x,y,widths,height):
    # Flat masonry houses round shared alleys. Small roof cisterns and one
    # lit doorway per dwelling leave room for the two delivery avenues.
    for i,w in enumerate(widths):
        h=height-6*(i%2)
        roof=['7a6b69','595967','79655f','5e5363'][i%4]
        p.box(x+9,y+11,w,h,'353642')
        p.box(x,y,w,h,roof,'343342',3)
        p.box(x+5,y+5,w-10,h-10,None,mix(roof,'dcc09d',.35),3)
        p.line([(x+4,y+4),(x+4,y+h-4)],'c68659',3)
        p.box(x+12,y+13,13,22,'3f3944','9c8270',2)
        if i%2==0:
            p.dot(x+w-18,y+19,11,'35414b','a79581',2)
            p.line([(x+w-19,y+21),(x+w-19,y+32),(x+w-7,y+32)],'b2a387',2)
        p.box(x+12,y+h-4,18,6,'ce874a',INK)
        p.box(x+15,y+h-2,12,2,'ffe0a8')
        x+=w+6


def lamp_pool(p,x,y,r):
    glow=Image.new('RGBA',scale((r*2,r*2)))
    tip=ImageDraw.Draw(glow)
    for s in range(r,0,-2):
        tip.ellipse([scale((r-s,r-s)),scale((r+s,r+s))],(255,180,81,int(122*(1-s/r)**1.6)))
    p.image.paste(glow,scale((x-r,y-r)),glow)
    p.dot(x,y,6,'43373c','dca873',2)
    p.dot(x,y,3,'ffe5ad')


def survey(number):
    def register(fn):
        SHEET[number]=fn
        return fn
    return register


@survey(9)
def siphon():
    p=Plan(9,'The long siphon','Desert','Water',RUST)
    p.ridge([(-12,226),(95,229),(248,241),(397,270),(427,287),(367,303),(222,328),(51,360),(-14,344)])
    p.ridge([(156,-14),(769,-18),(865,92),(877,176),(847,252),(745,384),(664,429),(412,509),
             (390,495),(474,444),(566,400),(688,322),(679,240),(589,179),(394,106),(127,75)])
    p.ridge([(-16,644),(87,641),(221,743),(393,803),(756,773),(1013,821),(1052,874),(-28,892)])
    p.ridge([(1113,265),(1379,232),(1376,465),(1241,439),(1118,470),(1029,405)])
    p.water([(992,-28),(1079,-23),(1164,34),(1382,35),(1386,93),(1154,91),(1075,55),(979,52)])
    p.yard(905,35,156,194)
    p.yard(1128,513,190,240)
    p.yard(42,472,102,123)
    p.access((204,510),(132,510),(87,532))
    p.access((1030,183),(1023,142),(951,142),(941,110))
    p.access((1123,621),(1123,718),(1136,755),(1170,754),(1170,729))
    p.main((1364,68),(989,68),(972,234),(863,259),(831,375),(685,478),(460,516),(395,470))
    p.main((979,105),(927,161),(900,368),(1037,500),(1232,548),(1240,610))
    p.hatch([(28,177),(124,184),(214,197),(193,221),(34,215)])
    p.hatch([(473,262),(541,263),(574,282),(521,315),(459,302)])
    p.hatch([(244,473),(368,443),(353,481),(294,503),(243,508)])
    p.hatch([(598,522),(725,499),(801,529),(773,570),(558,590)])
    p.hatch([(1047,220),(1131,195),(1208,206),(1147,242),(1064,277),(1019,293)])
    p.hatch([(939,555),(1074,557),(1092,590),(964,590)])
    p.hatch([(916,699),(1087,688),(1104,749),(926,765)])
    merge=(904,625)
    p.lane([(-41,131),(240,149),(438,187),(621,246),(634,320),(572,362),(237,435),(192,504),
            (230,572),(401,672),(680,646),merge],57,67)
    p.lane([(1410,142),(1107,142),(992,193),(946,304),(885,397),(864,533),merge],44,45)
    p.lane([merge,(1040,637),(1162,623)],57,32,88,180)
    p.roads()
    p.shed(51,535,79,44,'77544a')
    p.shed(906,60,73,50,'586b63')
    p.tank(1028,73,35)
    p.tank(1211,612,58)
    p.shed(1145,695,109,40)
    p.dot(395,468,16,STEEL,CHALK,3)
    p.dot(395,468,5,CHALK)
    p.resources(1156,622)
    p.tag(108,83,'In   /   Brake road','in')
    p.tag(1234,204,'In   /   Flume','in')
    p.tag(887,29,'Header')
    p.tag(519,107,'Escarpment')
    p.tag(189,275,'Loaded descent')
    p.tag(404,578,'Bleed outlet')
    p.tag(847,708,'Merge')
    p.tag(1216,787,'Cistern','end')
    p.call(613,189,'Brake road','A loaded tractor takes two wide bends to lose height. The returning lane comes back within reach of the same crew.')
    p.call(982,336,'Flume patrol','Runners use the inspection road beside the open flume. The narrow ledge keeps tankers off it.')
    p.call(427,444,'Header bleed','A pressure valve vents on a fixed beat. The wash can catch the cab and leave its second cart on dry road.')
    p.render('Set a mortar above the descent to hit a stalled train, or keep a fast crew at the merge for riders arriving from the flume.')


@survey(10)
def clinic():
    p=Plan(10,'First draw','Ruined city','Medicine',GRANITE)
    # Opposite loading doors. The freight yard ends at the rail buffer,
    # leaving room to unload before the east delivery road turns south.
    p.yard(10,20,365,378)
    p.yard(784,15,325,230)
    p.yard(1040,463,320,369)
    p.yard(290,667,380,183)
    p.yard(661,300,154,246,'9e9a81')
    p.yard(500,313,123,216)
    p.access((225,462),(205,344),(179,292),(179,188),(232,184),(270,163))
    p.access((438,165),(350,164),(272,110))
    p.access((1034,305),(1045,225),(1053,120))
    p.access((945,581),(1071,580),(1230,573),(1368,585))
    p.access((806,699),(667,700),(521,697),(278,738),(-10,738))
    p.main((1368,438),(1059,438),(892,421),(785,404))
    p.hatch([(240,320),(329,308),(370,349),(368,403),(274,403)])
    p.hatch([(243,514),(421,509),(424,567),(305,578),(234,549)])
    p.hatch([(455,252),(519,223),(583,223),(605,270),(606,295),(456,290)])
    p.hatch([(820,352),(890,341),(909,386),(873,407),(821,394)])
    p.hatch([(836,467),(897,453),(898,567),(838,579)])
    p.hatch([(978,361),(1133,353),(1159,414),(1035,408),(986,429)])
    p.hatch([(1023,631),(998,729),(963,768),(937,746),(977,641)])
    p.lane([(-12,621),(121,616),(222,463),(410,458),(410,164),(597,164),(646,256),(651,385),(696,390)],54,44)
    p.lane([(1222,-35),(1217,306),(1027,306),(950,380),(950,625),(880,703),(772,700),(762,527)],54,48)
    p.roads()
    for i in range(2):
        x=882+55*i
        for y in range(0,220,10):p.box(x-15,y,30,4,'5d4a38')
        for a in (-9,9):p.box(x+a,-4,3,222,'42484a')
        p.box(x-14,209,31,9,INK)
    p.box(962,18,41,196,'a49475',INK)
    for y in [11,99]:p.shed(800,y+18,58,62,'5c6b68')
    p.shed(1028,32,64,88,'715447')
    for i in range(3):
        for j in range(2):
            p.shed(31+i*53,52+j*108,40,84,'956556')
    p.shed(218,222,116,60,'6c6e69')
    p.shed(193,53,82,92,'665c52')
    for j in range(3):
        p.shed(1059+j*88,474,72,55,'725448')
        p.shed(1076+j*70,687,57,110,'65726f')
        p.shed(318+j*109,741,89,76,'77604d')
    # Long broken colonnade, leaving only the former stalls as cover.
    for i in range(5):
        for x in (515,592):p.box(x,336+i*34,20,25,'666962',INK)
    for i in range(45):
        x,y=p.r.randint(542,586),p.r.randint(326,500)
        p.poly([(x,y),(x+9,y-3),(x+13,y+4),(x-4,y+9)],p.r.choice(['816e5e','ccc2a7','545958']))
    p.shed(695,322,96,170,'65847c')
    p.box(717,388,51,16,'e6ddc7')
    p.box(734,371,17,51,'e6ddc7')
    p.resources(691,388)
    p.resources(761,516)
    p.tag(121,678,'In   /   Market','in')
    p.tag(1221,112,'In   /   Freight','in')
    p.tag(257,174,'Produce hall')
    p.tag(966,264,'Freight yard')
    p.tag(547,541,'Ruined arcade')
    p.tag(729,280,'Clinic','end')
    p.tag(681,596,'Cold store')
    p.tag(1181,627,'Ambulance yard')
    p.call(358,404,'Market door','The Shutter lorry stops to raise an insulated screen. A Wrecking ball can push it clear of the sightline.')
    p.call(1044,350,'Freight door','An escort can use the south loading ramp while the first queue is stalled at the arcade.')
    p.call(815,505,'One cold store','Both doors draw medicine from the same cases. The arcade blocks direct shots between the two roads.')
    p.render('Guard the freight door with a fast gun. Use Stovepipe to fire over the shutter on the market road.')


@survey(11)
def wind():
    p=Plan(11,'Wind registry','Salt desert   /   Dune storm','Water','b9b5a3')
    p.ridge([(-23,27),(120,32),(233,69),(416,62),(528,9),(827,-11),(-23,-12)],'80796d','e4ddc7')
    p.ridge([(-7,674),(173,618),(262,670),(368,794),(514,867),(-6,878)],'766d60','e2dbc3')
    p.ridge([(1026,72),(1219,102),(1364,157),(1384,435),(1211,442),(1125,338)],'80796d','e2dbc3')
    # Broken evaporite crust provides a light cut across the wind basin.
    shore=[(233,385),(402,249),(601,202),(764,191),(897,245),(994,345),(1042,600),
           (964,629),(881,562),(694,545),(514,578),(396,555),(326,476)]
    salt_pan(p,shore)
    p.yard(75,230,173,124)
    p.yard(1118,527,177,249)
    p.access((137,406),(135,320),(172,290))
    p.access((664,721),(640,762),(552,803),(498,880))
    p.access((1106,661),(1142,763),(1206,763))
    p.main((-19,284),(182,284),(310,156),(510,123),(848,69),(989,172),(1160,552),(1201,630))
    p.hatch([(120,474),(241,461),(265,503),(235,550),(128,536)])
    p.hatch([(327,278),(421,217),(480,188),(452,163),(354,185),(291,246)])
    p.hatch([(511,189),(671,148),(705,171),(607,208),(539,220)])
    p.hatch([(445,585),(595,610),(700,587),(830,590),(853,628),(554,658)])
    p.hatch([(818,309),(907,341),(943,446),(900,441)])
    p.hatch([(976,703),(1110,724),(1105,782),(1019,787)])
    fork,join=(274,414),(1059,664)
    p.lane([(-12,414),fork],56,42)
    p.lane([fork,(401,340),(480,285),(763,236),(862,252),(951,316),(1000,452),join],42,37,92)
    p.lane([fork,(311,541),(397,709),(534,747),(721,689),(892,738),join],59,63,86)
    p.lane([join,(1169,654)],53,32,44,200)
    p.roads()
    p.shed(73,241,61,67,'776c57')
    p.tank(1213,648,56)
    p.shed(1142,546,113,42,'786158')
    p.shed(630,781,90,44)
    p.resources(1159,654)
    for a in range(12):
        if a in [5,6,9]:continue
        q=a*tau/12
        p.line([(189,284),axis(189,284,q,47,0)],STEEL,4)
        p.poly([axis(189,284,q,u,v) for u,v in [(23,-2),(49,-3),(48,11),(26,5)]],'967053',INK,1.4)
    p.dot(189,284,10,'555143',INK,2)
    p.tag(135,362,'In   /   Bore road','in')
    p.tag(167,196,'Dead wind pump')
    p.tag(552,424,'Salt crust')
    p.tag(745,129,'Light cut')
    p.tag(876,812,'Survey road')
    p.tag(1215,739,'Bore tank','end')
    p.call(331,395,'Split at the pump','The lake crust takes bikes but breaks under a loaded Bowser. The trucks have to follow the outer survey pegs.')
    p.call(882,223,'Dune storm','A forecast crosswind shuts one shoulder of the cut. Riders lose their passing space until the next shift in the dune.')
    p.call(1092,589,'One last bend','Both routes join just short of the bore tank. A Road boss can signal from the cut as the Kiln rake rounds the outside.')
    p.render('Stop riders before the two roads meet, or use the long sightline on the survey road to cut the heavy convoy down first.')


@survey(12)
def ferry():
    p=Plan(12,'Chain ferry','Harbour','Diesel',QUAY)
    p.water([(-24,-22),(1375,-22),(1375,139),(1023,139),(785,113),(684,87),(483,89),
             (404,116),(284,113),(284,291),(455,294),(531,291),(698,366),(781,420),(812,467),
             (695,504),(552,475),(361,510),(153,573),(152,744),(442,703),(646,715),(702,796),(786,820),(834,899),(-24,899)],'365d63')
    p.water([(1281,223),(1381,223),(1382,862),(1124,878),(1125,777),(1287,774)],'365d63')
    for pts in [[(3,198),(283,198)],[(0,650),(152,650)]]:
        for (x,y),a in sample(pts,32,13):
            p.line([(x,y),axis(x,y,a,15,0)],'d7cdad',3)
    for x,y in [(289,201),(155,642)]:
        p.box(x-7,y-56,144,112,'66655c',INK,4)
        for u in range(10):p.box(x+5+u*12,y-54,3,108,'a89c7e')
        for k in (-46,46):
            p.box(x-7,y+k-3,144,7,BRASS)
            p.dot(x+100,y+k,9,INK,'ccb17f',3)
    p.yard(1028,234,235,421)
    p.yard(710,615,299,182)
    p.yard(558,117,128,90)
    p.access((788,298),(714,221),(645,179))
    p.access((858,558),(851,675),(1027,729),(1071,560))
    p.access((1096,317),(1124,184),(1374,184))
    p.main((1181,315),(1187,612),(1219,689),(1380,685))
    p.main((1173,437),(1060,437),(1060,530))
    p.main((1060,437),(1060,325))
    p.hatch([(445,131),(542,121),(548,168),(463,167)])
    p.hatch([(754,368),(794,361),(923,370),(906,408),(845,427)])
    p.hatch([(823,169),(982,188),(998,249),(819,243)])
    p.hatch([(356,544),(538,504),(593,525),(565,556),(379,574)])
    p.hatch([(393,650),(516,629),(643,634),(659,690),(403,686)])
    p.hatch([(859,444),(964,436),(980,475),(867,491)])
    p.lane([(271,198),(498,198),(611,240),(763,315),(1049,319)],54,50,51)
    p.lane([(143,648),(278,648),(381,610),(556,585),(759,594),(940,537),(1052,531)],54,52,55)
    p.roads()
    p.shed(573,119,99,44,'81503d')
    p.shed(724,644,100,63,'62706c')
    p.shed(734,726,157,42,'905341')
    for x,y in [(1178,324),(1178,544)]:
        p.tank(x,y,50,'8e6953')
    for x,y in [(1060,319),(1060,531)]:
        p.box(x-26,y-30,69,60,STEEL,INK,3)
        p.resources(x,y)
    # The ferry winch pulls line towards bollards on the quay.
    for x,y in [(457,257),(323,544)]:
        p.dot(x,y,16,STEEL,INK,3)
        p.dot(x,y,9,BRASS,INK,2)
    p.tag(111,117,'Outer slip   /   In','in')
    p.tag(111,761,'Inner slip   /   In','in')
    p.tag(343,390,'Broken shore road')
    p.tag(1149,200,'Fuel berth','end')
    p.tag(918,825,'Chain store')
    p.tag(1149,422,'Twin hoses')
    p.call(426,218,'Outer landing','The Line boat tows a loaded cart. Together they take four diesel. Keep the slip under fire all the way to the berth.')
    p.call(335,628,'Inner landing','Ferries unload in order. A Pontoon van can keep its floats up on this approach while the upper slip is busy.')
    p.call(1014,416,'No shared choke','The hoses serve one diesel berth. Neither road crosses the other, so a trapped escort buys no time on the far shore.')
    p.render('Put Quay runner between the slips. Add a fixed gun to cover the crossing when both ferries land together.')


@survey(13)
def beds():
    p=Plan(13,'Filter beds','Desert   /   Wet reed beds','Water','879362')
    # Dark silt collects in the inlet drain and outfall, outside crew ground.
    marsh(p,[(-9,574),(104,520),(139,467),(185,496),(141,592),(78,612),(-9,618)])
    marsh(p,[(277,-8),(444,-3),(528,41),(471,73),(389,64),(318,38)])
    marsh(p,[(196,868),(214,796),(370,775),(482,805),(601,818),(621,870)])
    marsh(p,[(694,860),(644,794),(747,734),(833,682),(903,686),(931,786),(881,876)])
    marsh(p,[(1166,865),(1174,754),(1259,681),(1365,671),(1372,883)])
    p.ridge([(-22,239),(104,257),(184,318),(131,417),(39,510),(-30,539)],'4b5840','9b975e')
    p.yard(197,218,583,402,'797d66')
    p.yard(1100,265,215,339)
    p.yard(968,68,227,161)
    p.access((1002,180),(1131,161),(1379,163))
    p.access((1173,428),(1175,524),(1237,564),(1369,546))
    p.access((213,171),(256,227),(256,264),(438,265))
    p.access((432,708),(449,599),(454,572))
    p.main((65,-23),(66,99),(172,308),(285,349),(492,349))
    p.main((695,418),(833,418),(894,419),(1204,419),(1228,73),(1380,73))
    for x,w in [(239,220),(503,248)]:
        p.water([(x,272),(x+w,272),(x+w,544),(x,544)],'446960' if x==503 else '585e41')
        for i in range(1,4):
            p.line([(x+4,272+i*68),(x+w-5,272+i*68)],'acaa88',6)
        # Suspended scraper arms turn around the wall-mounted return.
        p.line([(x+w/2,262),(x+w/2,549)],'394948',12)
        p.line([(x+w/2+2,262),(x+w/2+2,549)],'968e70',4)
        for y in (279,538):p.dot(x+w/2,y,9,STEEL,CHALK,2)
    p.water([(1064,831),(938,689),(990,603),(1053,320),(888,126),(854,-13),(932,-17),(956,114),(1122,302),
            (1074,623),(1037,682),(1165,871),(1094,882)],'4d706c')
    p.hatch([(299,201),(535,199),(561,245),(288,248)])
    p.hatch([(617,179),(780,196),(776,247),(614,249)])
    p.hatch([(232,563),(390,562),(409,616),(215,625)])
    p.hatch([(483,562),(671,561),(677,618),(467,628)])
    p.hatch([(772,443),(801,426),(852,466),(813,516),(773,525)])
    p.hatch([(922,259),(959,266),(1018,328),(972,329)])
    p.lane([(-24,167),(169,166),(306,125),(536,133),(684,104),(827,156),(912,319),(975,415)],55,62)
    p.lane([(-16,701),(119,674),(286,701),(576,702),(758,653),(885,544),(975,415)],54,48)
    p.lane([(975,415),(1189,415)],57,50,107)
    p.roads()
    # The wash spill channel passes beneath one reinforced deck.
    for offset in (-39,39):
        p.line([(1003,415+offset),(1139,415+offset)],INK,7)
        p.line([(1003,415+offset),(1139,415+offset)],CHALK,3)
    p.tank(1220,415,69,'557f72')
    p.resources(1144,414)
    p.shed(1017,84,124,57,'715444')
    p.shed(1090,536,93,59,'676c59')
    p.tag(136,108,'In   /   Silt bank','in')
    p.tag(131,760,'In   /   Sand bank','in')
    p.tag(1066,206,'Wash house')
    p.tag(354,393,'Silt bed')
    p.tag(612,394,'Sand bed')
    p.tag(1186,289,'Clean tank','end')
    p.tag(1052,696,'Backwash')
    p.tag(789,775,'Reed drain')
    p.call(542,189,'Wall footings','Only the raised walls will carry a crew. The upper apron covers a straight approach and the lower one overlooks a bend.')
    p.call(457,581,'Recovery window','A scheduled backwash isolates one salvage apron at a time. Traffic keeps moving on both banks.')
    p.call(1089,484,'Shared crossing','A narrow bridge carries the last stretch over the wash channel. A Rail jack can threaten a wreck left in that queue.')
    p.render('Bank the wreck before the apron floods, or let the next train stack up behind it and fire from the wall.')


@survey(14)
def gallery():
    p=Plan(14,'Snow gallery','North','Heating oil',ICE)
    p.ridge([(-20,226),(232,219),(507,253),(764,225),(889,272),(600,340),(454,377),
            (277,401),(89,512),(-20,503)],'657779','d4dcd1')
    p.ridge([(566,486),(908,394),(1089,383),(1308,278),(1371,326),(1379,543),(1139,551),(876,509),(675,554)],
            '596e75','dbe1d7')
    p.ridge([(-41,626),(99,688),(194,796),(502,774),(902,851),(944,898),(-40,895)],'637274','c7ceca')
    p.yard(1105,579,186,196)
    p.yard(322,439,136,130)
    p.yard(933,117,109,126)
    p.access((964,120),(974,206),(1023,219))
    p.access((357,475),(406,544))
    p.access((1083,644),(1212,724),(1369,721))
    p.main((1356,796),(1238,793),(1187,679),(1174,609))
    p.hatch([(238,127),(411,130),(506,171),(410,197),(241,184)])
    p.hatch([(870,210),(929,181),(934,253),(895,273),(854,264)])
    p.hatch([(1116,89),(1278,142),(1262,276),(1191,306),(1176,184)])
    p.hatch([(219,551),(290,510),(325,567),(299,603),(229,610)])
    p.hatch([(492,518),(529,516),(682,572),(681,596),(482,602)])
    p.hatch([(754,682),(904,671),(1004,701),(959,761),(757,744)])
    p.lane([(-23,144),(288,78),(509,129),(823,97),(1068,129),(1142,223),(1097,296),(623,395),
            (257,469),(157,554),(165,650),(284,707),(722,643),(951,620),(1145,664)],54,75,48,174)
    p.roads()
    # Recessed under an avalanche roof, with a dashed sightline key.
    a=atan2(74,-366)
    for side in (-1,1):
        p.line([axis(658,387,a,-181,side*47),axis(658,387,a,187,side*47)],INK,11)
    for i in range(23):
        u=-176+16*i
        p.line([axis(658,387,a,u,-44),axis(658,387,a,u,45)],'586364',16)
        p.line([axis(658,387,a,u+6,-43),axis(658,387,a,u+6,45)],'b1bdb5',4)
    for n in [-180,178]:
        p.line([axis(658,387,a,n,-54),axis(658,387,a,n,54)],'344448',14)
        p.line([axis(658,387,a,n,-48),axis(658,387,a,n,48)],BRASS,4)
    for t in [-134,135]:p.arrow(*axis(658,387,a,t,0),a)
    p.shed(354,503,84,49,'647074')
    p.shed(969,184,59,46,'916354')
    p.tank(1186,668,53,'92594a')
    p.shed(1128,562,100,39,'585e62')
    p.resources(1135,665)
    p.tag(129,76,'In   /   Fuel road','in')
    p.tag(1033,54,'High turn')
    p.tag(647,385,'Avalanche roof')
    p.tag(220,390,'Lower portal')
    p.tag(1122,521,'Boiler house','end')
    p.call(924,226,'Upper turnout','A Clearing train banks snow at one of the two turnouts. The blocked shoulder forces the following riders in behind it.')
    p.call(765,445,'Blind middle','The roof keeps the road open under the snow shelf. Crews must stop firing as a cab enters and reacquire it at the exit.')
    p.call(344,453,'Lower turnout','A plough shed overlooks the approach and the returning climb. Gritter can strip skis for the rest of the route.')
    p.render('Break the lead train at the high turn, or hold fire until the whole queue emerges below the gallery.')


@survey(15)
def spring():
    p=Plan(15,'Kilometre zero','Red canyon   /   First light','Water','b4684a')
    # East-facing ledges catch the sun. The dry wash stays in shade.
    p.poly([(-9,69),(413,187),(349,206),(144,184),(59,205),(-9,185)],'643d42')
    p.poly([(-9,351),(249,465),(165,547),(41,530),(-10,590)],'643d42')
    p.poly([(753,882),(545,874),(562,800),(718,689),(1020,602),(1167,631),(1391,743),(1399,864)],'643d42')
    p.ridge([(523,885),(683,800),(777,732),(926,658),(1220,617),(1143,872)],'8f4233','e78350')
    p.ridge([(-6,41),(158,69),(341,57),(467,126),(418,204),(228,156),(149,188),(-5,153)],'763c37','f2a267')
    p.ridge([(-12,339),(199,367),(293,459),(213,518),(60,472),(-17,497)],'713435','f6af76')
    p.ridge([(905,607),(1087,566),(1385,611),(1385,882),(723,883),(663,764)],'713f42','f2a267')
    p.ridge([(789,865),(899,750),(996,725),(1090,648),(1199,627),(1290,687),(1390,706),
             (1382,865)],'873e35','e3814c')
    p.ridge([(1075,885),(1158,765),(1245,738),(1322,764),(1377,798),(1382,887)],'753e39','ef995c')
    p.yard(774,38,265,203)
    p.yard(1101,218,213,280)
    p.yard(320,460,277,130)
    p.water([(1063,4),(1224,-22),(1369,-15),(1367,151),(1283,113),(1230,133),(1145,93),(1089,98)])
    p.main((1211,50),(1176,105),(1211,277),(1201,351),(1251,421),(1360,421))
    p.access((903,358),(941,222),(1006,179),(1017,0))
    p.access((529,368),(509,477),(395,511))
    p.access((278,722),(324,597),(398,562))
    p.access((597,369),(576,260),(486,257),(487,139))
    p.access((1209,347),(1224,456),(1362,459))
    p.hatch([(304,194),(450,235),(443,272),(314,247)])
    p.hatch([(718,35),(754,49),(768,176),(718,182)])
    p.hatch([(540,478),(675,410),(705,435),(600,513)])
    p.hatch([(476,723),(604,640),(666,605),(631,692),(502,754)])
    p.hatch([(887,450),(965,392),(1115,386),(1121,432),(957,490)])
    p.hatch([(309,395),(428,415),(415,452),(312,445)])
    hub=(867,390)
    p.lane([(-20,245),(210,271),(498,359),(680,358),hub],56,59,54)
    p.lane([(650,-11),(678,183),(735,231),hub],52,45,73,171)
    p.lane([(-15,679),(123,624),(241,732),(420,726),(561,594),(690,534),hub],52,56,62,213)
    p.lane([hub,(1018,323),(1160,334)],53,49,78,159)
    p.roads()
    p.shed(794,81,120,136,'6c6761')
    p.shed(954,84,62,60,'81513e')
    p.shed(335,477,107,52)
    p.shed(467,526,99,33,'656861')
    p.shed(488,131,98,70,'635c50')
    p.tank(1205,332,59)
    p.resources(1151,336)
    # A hooded lamp sweeps one approach automatically.
    veil=Image.new('RGBA',p.image.size)
    rays=ImageDraw.Draw(veil)
    rays.polygon([scale(q) for q in [(868,287),(627,240),(596,348),(662,424)]], (251,216,125,82))
    p.image.paste(veil,(0,0),veil)
    p.dot(868,287,17,INK,BRASS,4)
    p.line([(866,288),(846,294)],CHALK,12)
    p.tag(137,340,'In   /   Bore road','in')
    p.tag(516,56,'In   /   Quarry','in')
    p.tag(142,789,'In   /   Camp','in')
    p.tag(881,245,'Engine house')
    p.tag(366,472,'Stores')
    p.tag(1215,191,'Spring')
    p.tag(1079,750,'Red gorge')
    p.tag(1193,497,'Pump house','end')
    p.call(698,214,'Three approaches','The engine house and stores block views across the yard. A crew guarding one gate cannot cover the other two.')
    p.call(909,309,'First light','Dawn reaches the rim first. A yard light sweeps the shaded gates and reveals a Covered dray in its beam.')
    p.call(1029,392,'Short delivery run','The three columns come together just before the spring. The Felt press tries to arrive with a repair balloon overhead.')
    p.render('Watch where the lamp will point next. Keep a second approach in sight with Night watch or reinforce the delivery run.')


@survey(16)
def taps():
    p=Plan(16,'Tap street','Desert town   /   Dusk','Water','676272')
    # The town wraps around the service courtyards. Alleys join streets
    # behind the market and bathhouse, out of the carriageway.
    p.access((99,221),(71,322),(116,437))
    p.access((298,314),(352,231),(475,211),(479,132))
    p.access((352,723),(296,773),(109,790),(-22,784))
    p.access((1175,547),(1210,706),(1358,731))
    p.access((1210,706),(1132,817),(959,831),(880,878))
    p.access((1291,538),(1290,337),(1280,278),(1219,199))
    terrace(p,7,65,[61],113)
    terrace(p,6,278,[45],92)
    terrace(p,318,121,[67,59],73)
    terrace(p,308,25,[71,66],57)
    terrace(p,85,672,[63,72,54],74)
    terrace(p,19,809,[68,49,80,68],65)
    terrace(p,826,12,[61,66],42)
    terrace(p,1132,276,[64,56],78)
    terrace(p,1028,699,[74,64],72)
    terrace(p,1225,757,[65,76],68)
    p.ridge([(482,-21),(774,-17),(762,212),(699,228),(631,197),(589,105)],'403e50','876874')
    p.yard(554,376,242,234)
    p.yard(109,390,215,225)
    p.yard(980,407,364,261)
    p.yard(805,69,195,149)
    p.access((173,233),(100,221),(94,-30))
    p.access((318,310),(263,356),(110,446),(102,586),(169,612),(169,578))
    p.access((461,602),(362,610),(350,722),(479,881))
    p.access((920,420),(1013,515),(1175,547),(1391,536))
    p.access((1121,229),(1096,122),(879,123))
    p.access((893,436),(807,435),(755,463))
    # Twin parapets carry the aqueduct across the ravine.
    stone=[(634,-17),(652,185),(671,367),(672,487)]
    for s in (-1,1):
        p.line(shift(stone,31*s,0),'554c45',16)
        p.line(shift(stone,31*s,0),'8a755c',9)
        for (x,y),_ in sample(shift(stone,31*s,0),42,10):p.box(x-8,y-6,15,12,'cdb386',INK)
    p.main(*stone,width=20)
    p.main((672,490),(672,679),(566,679))
    p.main((672,679),(785,679))
    p.hatch([(220,72),(279,95),(275,192),(246,229),(218,201)])
    p.hatch([(396,269),(492,268),(566,328),(555,382),(466,362)])
    p.hatch([(522,448),(570,458),(580,594),(514,575)])
    p.hatch([(1022,303),(1102,300),(1059,357),(995,346)])
    p.hatch([(765,287),(846,278),(904,310),(855,362),(773,347)])
    p.hatch([(949,631),(966,530),(1025,594),(1021,664),(943,716)])
    p.hatch([(498,738),(688,754),(839,742),(811,807),(494,793)])
    p.lane([(157,-46),(172,202),(234,290),(400,366),(450,509),(456,680),(572,680)],54,47,67,175)
    p.lane([(1402,161),(1281,150),(1100,236),(1002,228),(900,376),(900,586),(819,679),(767,679)],55,63,60,187)
    p.roads()
    p.shed(132,486,101,99,'9b633c')
    p.shed(238,433,71,124,'775849')
    p.shed(809,84,110,99,'746458')
    for i in range(3):
        p.shed(1076+i*87,435,61,79,['795745','7c715f','955d48'][i])
        p.shed(1090+i*86,578,68,53,['80583e','8e704a','776e60'][i])
    p.tank(673,486,80,'5c8373')
    p.dot(672,611,18,'755340',CHALK,5)
    p.dot(672,611,6,CHALK)
    for x in [563,781]:
        p.box(x-24,648,48,63,STEEL,INK,3)
        p.resources(x,679)
    for x,y,r in [(77,242,85),(320,221,76),(199,623,83),(318,760,60),(601,631,98),(757,634,89),
                  (868,197,64),(1133,368,86),(1084,535,74),(1212,549,95),(1228,701,85)]:
        lamp_pool(p,x,y,r)
    p.tag(302,91,'In   /   Bathhouse','in')
    p.tag(1218,73,'In   /   East avenue','in')
    p.tag(510,187,'Aqueduct')
    p.tag(679,389,'Gravity tank','end')
    p.tag(520,728,'West tap')
    p.tag(846,728,'East tap')
    p.tag(1214,390,'Market')
    p.call(430,483,'Bathhouse turn','The bathhouse road offers one long view of the last bend. The east avenue gives riders cover behind the market sheds.')
    p.call(702,591,'One stopcock','The stopcock opens as the wave starts. Both taps draw from one gravity tank. A hit at either end drains the same stock.')
    p.call(858,625,'Manifold truck','The truck parks to couple the two taps. The next leak takes one extra water and breaks the coupling.')
    p.render('Interrupt the parked truck with Tow hook or spread the crews to stop the escorts before they reach either tap.')


if __name__ == '__main__':
    OUT.mkdir(parents=True,exist_ok=True)
    if not sys.argv[1:] or 'palette' in sys.argv[1:]:palette()
    for number in (map(int,(s for s in sys.argv[1:] if s!='palette')) if len(sys.argv)>1 else SHEET):
        SHEET[number]()
