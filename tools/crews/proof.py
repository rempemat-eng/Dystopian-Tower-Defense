"""Assemble the native roll-call captures. No resize, contrast or sharpening.

Run from the source checkout with python3 tools/crews/proof.py BEFORE AFTER DEST.
Each input is the output directory from test/shift_roll.gd -- DIR review,
using the appropriate edition of the crew resource.
"""
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

INK, PLATE, TYPE, BRASS, ENAMEL = '#111a1c', '#1b282b', '#d7d4c5', '#d5a461', '#99c0b1'
BODY = Path("art/fonts/barlow-condensed.ttf")
JOBS = [
    (1, 'Ratchet', 'Double clutch', 'Split shift'),
    (2, 'Pitch pot', 'Backdraught', 'Clean break'),
    (4, 'Long sight', 'Still hand', 'Through ticket'),
]


class Board:
    def __init__(self, size, name, note):
        self.image = Image.new('RGB', size, INK)
        self.pen = ImageDraw.Draw(self.image)
        self.entries = []
        self.pen.rectangle((0,0,size[0]-1,88), fill=PLATE)
        self.title(32,43,'MAIN 06    /    '+name.upper(),36,TYPE)
        self.title(size[0]-34,43,note,26,ENAMEL,'rm')
        self.pen.line((32,86,size[0]-32,86), fill='#544635',width=2)

    def title(self,x,y,text,n,colour,anchor='lm'):
        font = ImageFont.truetype(str(BODY), n)
        self.pen.text((x,y), text, fill=colour, anchor=anchor, font=font)

    def place(self,source,at,number,index,live=False):
        field = 'play' if live else 'issued'
        name = f'{field}-{number:02d}-{index}.rgb'
        size = (340,236) if live else (548,552)
        pixels = (source/name).read_bytes()
        assert len(pixels)==size[0]*size[1]*3, name
        self.image.paste(Image.frombytes('RGB',size,pixels),at)
        self.entries.append((at,size,pixels))

    def save(self, path):
        self.image.save(path,compress_level=4)
        saved = Image.open(path)
        for (x,y),(w,h),pixels in self.entries:
            assert saved.crop((x,y,x+w,y+h)).tobytes()==pixels


def show(before,after,dest):
    dest.mkdir(parents=True,exist_ok=True)
    pairs = (before,after)
    sheet = Board((2184,1060), "Crossing duty", "DEADWATER PASS     /     HIGH     /     165%     /     35°")
    for side,name in enumerate(('BEFORE','ISSUED')):
        sheet.title(32+1080*side,120,name,29,BRASS if not side else ENAMEL)
    for row,(number,name,one,two) in enumerate(JOBS):
        y=165+row*300
        for side,source in enumerate(pairs):
            x=32+1080*side
            for i,label in enumerate((f'0{number}     {name.upper()}     I',f'III A     {one}',f'III B     {two}')):
                sheet.title(x+350*i,y,label,24,TYPE)
                sheet.place(source,(x+350*i,y+27),number,i,True)
    sheet.save(dest/'Play.png')
    sheet = Board((2312,1942), 'Yard issue', 'WORKSHOP     /     HIGH     /     35°     /     99 PX PER STUDY METRE')
    for j,(number,name,one,_) in enumerate(JOBS):
        y=121+612*j
        for k in (0,1):
            for side,source in enumerate(pairs):
                x=32+1140*k+561*side
                text=f'{name.upper()}     I' if k==0 else f'{one.upper()}     III A'
                sheet.title(x,y,text,26,TYPE)
                sheet.title(x+544,y,('BEFORE','ISSUED')[side],23,(BRASS,ENAMEL)[side],'rm')
                sheet.place(source,(x,y+25),number,k*2)
    sheet.save(dest/'Workshop.png')
    sheet = Board((1748,1336), 'Ground checks', 'WORKSHOP     /     HIGH     /     35°')
    for row,source in enumerate(pairs):
        y=121+612*row
        for j,(number,index,label) in enumerate([(7,0,'Road comb'),(9,2,'Return main'),(10,0,'Night watch')]):
            x=32+568*j
            sheet.title(x,y,f'{number:02d}     {label.upper()}',26,TYPE)
            sheet.title(x+544,y,('BEFORE','ISSUED')[row],23,(BRASS,ENAMEL)[row],'rm')
            sheet.place(source,(x,y+25),number,index)
    sheet.save(dest/'Footings.png')


if __name__ == '__main__':
    show(*map(Path,sys.argv[1:]))
