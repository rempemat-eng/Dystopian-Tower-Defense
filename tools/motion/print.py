"""Print native RGB tiles from test/work_cycle.gd and test/load_cycle.gd.
From the project root run python3 tools/motion/print.py INPUT FOLDER [crew|road].
"""
from pathlib import Path
import sys
from PIL import Image,ImageFont,ImageDraw

INK, RAIL, PAPER, BRASS, ENAMEL = '#121b1d','#1e2b2e','#dadacc','#d7a66a','#9bc7b9'
BARLOW = 'art/fonts/barlow-condensed.ttf'

def panel(path,folder,subject,name,times,tile,jobs):
    jobs=list(jobs)
    dx,dy=tile[0]+8,tile[1]+60
    width,height=dx*len(times)+64,dy*len(jobs)+145
    board=Image.new('RGB',(width,height),INK)
    p=ImageDraw.Draw(board)
    def text(x,y,s,hue,size,side='lm'):
        p.text((x,y),s,hue,ImageFont.truetype(BARLOW,size),anchor=side)
    p.rectangle((0,0,width,77),RAIL)
    text(32,39,'MAIN 06      /      '+subject.upper(),PAPER,37)
    text(width-35,39,'DEADWATER     /     35°     /     300%     /     HIGH',ENAMEL,26,'rm')
    p.line((0,77,width,77),fill='#544635',width=2)
    for i,tag in enumerate(times):
        text(36+i*dx,114,tag,BRASS,28)
    tiles=[]
    for j,entry in enumerate(jobs):
        key,label,note=entry
        y=148+j*dy
        for i in range(len(times)):
            data=(path/f'{key}-{i}.rgb').read_bytes()
            assert len(data)==tile[0]*tile[1]*3
            origin=(36+dx*i,y)
            board.paste(Image.frombytes('RGB',tile,data),origin)
            tiles.append((origin,data))
        text(36,y+tile[1]+24,label,PAPER,24)
        text(width-36,y+tile[1]+24,note,ENAMEL,23,'rm')
    out=folder/f'{name}.png'
    folder.mkdir(parents=True,exist_ok=True)
    board.save(out,compress_level=4)
    saved=Image.open(out)
    for (x,y),pixels in tiles:
        assert saved.crop((x,y,x+tile[0],y+tile[1])).tobytes()==pixels

def crew(path,folder):
    def stock(subject,name,rows):
        panel(path,folder,subject,name,('BEFORE','+33 MS','+133 MS','+467 MS','+717 MS','+1.17 S'),(544 if name=="Reel" else 348,264),rows)
    stock('Firing line','Stroke',[
        ('repeater','01     RATCHET     /     Double clutch','The drive keeps turning between pulses.'),
        ('mortar','03     STOVEPIPE','The arm dips while the load is still in flight.'),
        ('sight','04     LONG SIGHT     /     Still hand','A short lift, then a slow return to the sight line.'),
        ('rack','05     BOTTLE RACK','Two strokes, then the longest pause on the line.'),
    ])
    stock('Pressure and tension','Return',[
        ('pitch','02     PITCH POT     /     Backdraught','The working arm sweeps as the spray passes.'),
        ('standpipe','09     STANDPIPE','The joint holds high under pressure.'),
        ('watch','10     NIGHT WATCH','A moving mark without a kick.'),
        ('winch','08     TOW HOOK','Slack runs out. The line draws tight.'),
    ])
    stock('Verge and sky','Reel',[
        ('comb','07     ROAD COMB','The last section takes a load. The drum draws it back.'),
        ('flak','06     CLOUDBURST     /     Second ceiling','The joint lifts onto a Glider, then returns.'),
    ])

def road(path,folder):
    panel(path,folder,'Rolling stock','Contact',
        ('BEFORE','+33 MS','+183 MS','+250 MS','+367 MS','+683 MS'),
        (422,294),[
            ('buggy','BUGGY','Light springs give, then check against the axle.'),
            ('hauler','BOWSER','The cage takes the load, rocks back and settles.'),
            ('boss','TOLL COLLECTOR','A plate comes off. The cab keeps its health.'),
        ])

if __name__=='__main__':
    src,dest=map(Path,sys.argv[1:3])
    if sys.argv[3:] in ([],['crew']):crew(src,dest)
    if sys.argv[3:] in ([],['road']):road(src,dest)
