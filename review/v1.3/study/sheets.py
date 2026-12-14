"""Lay out original, unscaled camera rectangles on the review pages."""
from folio import *
from functools import lru_cache

positions=json.load(open('old/positions.json'))
manifest=[]
@lru_cache(None)
def load(name):
    return cairo.ImageSurface.create_from_png(name+'.png')

def place(p,path,x,y,sx,sy,w,h):
    img=load(path)
    assert all(int(i)==i for i in [x,y,sx,sy,w,h])
    assert 0<=sx<=img.get_width()-w and 0<=sy<=img.get_height()-h,(path,sx,sy,w,h)
    assert 0<=x<=p.w-w and 0<=y<=p.h-h
    c=p.c
    c.save()
    c.rectangle(x,y,w,h)
    c.clip()
    c.set_source_surface(img,x-sx,y-sy)
    c.get_source().set_filter(cairo.FILTER_NEAREST)
    c.paint()
    c.restore()
    manifest.append((p.name,x,y,w,h,path,sx,sy))

def title(name,height,n,heading,caption):
    p=Page(1440,height);p.name=name
    p.rect(0,0,p.w,p.h,night)
    p.rect(0,0,p.w,9,teal)
    p.seal(85,87,52)
    p.text(158,62,'DUSTLINE     /     DEADWATER PASS',26,ice)
    p.text(156,128,heading,66,chalk,'x')
    p.text(1396,61,'WORKS   06      /      '+n+'   OF   03',24,brass,'b','r')
    p.text(1396,100,'V1.3     •     ART STUDY',23,fade,'r','r')
    p.rect(44,160,1352,2,steel)
    p.text(44,205,caption,27,chalk,'r',limit=1352)
    p.rect(44,height-77,1352,2,steel)
    p.text(44,height-33,'CAMERA PROOF     /     Open at actual size for one image pixel per display pixel.',23,fade,'r')
    p.text(1396,height-33,'V1.2.1   GODOT      /      V1.3   STAGED RENDERS',22,ice,'b','r')
    return p

def road():
    p=title('Deadwater',2032,'01','THE SERVICE BEND','The reservoir feeds the teal line. Paired valve boxes mark its buried crossing. A shed and tyre ruts show where the crew works.')
    def pair(y,h,label,old,new,sx=0,sy=0,caption=''):
        p.text(44,y,'V1.2.1    /    '+label,26,fade)
        p.text(756,y,'V1.3    /    '+label,26,ice)
        if old=='close':
            place(p,'old/'+old,44,y+17,sx,sy+168,640,h)
        else:
            off=(1060,532) if old=='fit' else (0,0)
            place(p,'old/'+old,44,y+17,*off,640,h)
        place(p,'new/'+new,756,y+17,sx,sy,640,h)
        p.text(44,y+h+55,caption,25,chalk,'r',limit=1352)
    pair(261,304,'PLAY CAMERA    ·    100%','fit','fit',caption='Four defences at rest. Ladders, a sandbag wall and angled braces replace the repeated white collars.')
    pair(680,304,'EIGHT DAMAGED VEHICLES    ·    100%','traffic','traffic',caption='Survey corners pick out the selected deck. A stencil gives priority, a chevron tracks the Runner and two gold nuts mark the convoy.')
    pair(1097,423,'MAIN 06    ·    CLOSE','close','detail',113,971,'The water tank, stores and workbench sit against the service line. A different sheet of tin covers each roof repair.')
    pair(1631,242,'ROAD EDGE    ·    CLOSE','close','detail',2768,928,'Worn chevrons carry direction. Broken ochre stripes follow the edges of the soft ground.')
    p.close(p.name)

def sheet(vehicles=False):
    # name, kind, caption, key, alternate fittings, close top & height, fit top & height
    data=[
      ('Ratchet','LEVEL 1','An open deck, a ladder and two low courses of sacks leave the timber easy to see.','repeater1',False,255,423,43,82),
      ('Redline','RATCHET    /    LEVEL 2','A folded teal hood, rotary silhouette and numbered sheets enclose the front.','repeater2',False,303,495,54,95),
      ('Double clutch','RATCHET    /    LEVEL 3','A crossbeam spans the deck. Wide feet, extra storage and a long front profile carry the added weight.','repeater3',False,386,566,69,103),
      ('Sky dish','RATCHET    /    LEVEL 2','An open mesh face rises clear of the deck. The warm timber shows through it.','repeater2',True,395,585,70,102),
      ('Downwash','RATCHET    /    LEVEL 3','Twin dishes at different heights leave a gap in the skyline. The deck gains an awning.','repeater3',True,412,597,72,105),
      ('Stovepipe','LEVEL 1','The low square pit sits in the ground. Half a wall, a store box and a strip of open boards frame its centre.','mortar1',False,345,508,62,101)
    ]
    if vehicles:
        data=[
          ('Runner','DIRT BIKE','A pale work jacket separates the rider from the asphalt. The gaps between frame and tyres stay open.','bike',False,170,294,36,63),
          ('Buggy','PICKUP','One swapped door, a split drop on the bonnet and loose service parts in the long bed.','buggy',False,210,332,42,66),
          ('Bowser','TANKER','A wide water band wraps the tank. A folded lifting arm occupies the gap behind the cab.','hauler',False,241,370,44,69)]
    H=271+sum(v[6]+22 for v in data)+83
    if vehicles:
        p=title('Convoy',H,'03','THE WATER CREW','The repair stripe, split drop and crew paint tie a work bike, a mixed-panel pickup and a tanker to the same shift.')
    else:
        p=title('Emplacements',H,'02','THE WATCH DECKS','Both Ratchet branches share a crew platform. Follow the roofline from the bare timber deck to a canopy or a pair of dishes.')
    for x,t,c in [(44,'V1.2.1    /    CLOSE',fade),(600,'V1.3    /    CLOSE',ice),(1162,'PLAY CAMERA    /    100%',brass)]:
        p.text(x,253,t,24,c)
    y=271
    for name,kind,body,key,sky,above,H,up,h in data:
        tag='sky' if sky else ''
        cx,cy=[round(n) for n in positions[tag+'close']['actors'][key]['ground_pixel']]
        fx,fy=[round(n) for n in positions[tag+'fit']['actors'][key]['ground_pixel']]
        cx+=14 if key.startswith('repeater') else 0
        ox,oy=(1344,260) if sky else (0,168)
        place(p,'old/'+tag+'close',44,y,cx-272,cy-above,544,H)
        place(p,'new/'+tag+'detail',600,y,cx-272-ox,cy-above-oy,544,H)
        # Same physical anchor for each fit pair, including the release's level pips.
        p.rect(1162,y,234,2,steel)
        p.text(1162,y+30,kind,21,brass)
        p.text(1162,y+73,name,39 if len(name)>11 else 43,chalk,'x',limit=234)
        p.text(1162,y+113,'V1.2.1',21,fade)
        p.text(1284,y+113,'V1.3',21,ice)
        place(p,'old/'+tag+'fit',1162,y+125,fx-56,fy-up,112,h)
        place(p,'new/'+tag+'fit',1284,y+125,fx-56-1060,fy-up-532,112,h)
        bottom=p.para(1162,y+h+159,234,body,21 if vehicles else 24,24 if vehicles else 28,fade)-24
        if bottom>y+H:print('Long caption',name,bottom-y-H)
        y+=H+22
    p.close(p.name)
road()
sheet()
sheet(True)
json.dump(manifest,open('out/crops.json','w'))
