from folio import *
p=Page(1160,1368)
R=p.rect
T=p.text
R(0,0,p.w,p.h,night);R(0,0,p.w,9,teal);p.seal(83,85,51)
T(154,67,'DUSTLINE     /     DEADWATER PASS     •     V1.3',25,ice)
T(153,128,'READING THE CONVOY',60,chalk,'x')
T(1115,69,'INDICATOR STUDY',22,brass,'b','r')
T(1114,121,'1920 × 1080     /     100%',22,fade,'r','r')
for i,(file,name,tag,copy) in enumerate([
('traffic','Survey corners','A    /    CHOSEN','Five flat ticks follow the traffic. A small chevron singles out the target. The stencil stays on the deck side of the road. Corner marks leave the ladder and shadow open.'),
('dial','Pressure dial','B    /    ALTERNATIVE','The arc borrows the face of a pressure gauge. It costs more height over a roof and repeats the ring around the deck. The two curves compete with the boundary of the range.'),
('rod','Depth staff','C    /    ALTERNATIVE','Vertical ticks recall flood height on the main. They fit between bumpers, but reach into the verge and the deck above. The two-digit priority reads like an inventory number.')]):
    y=184+371*i
    R(44,y-17,1072,2,steel)
    p.c.set_source_surface(cairo.ImageSurface.create_from_png('new/'+file+'.png'),44,y)
    p.c.rectangle(44,y,640,304);p.c.fill()
    T(721,y+33,tag,24,ice if i==0 else fade)
    T(720,y+93,name,45,chalk,'x')
    p.para(722,y+141,381,copy,25,30,paper)
R(44,1272,1072,2,steel)
T(44,1324,'CONTROL',24,brass,'x')
T(177,1324,'Same eight vehicles, health, marks, selected tower and target in all three studies.',25,fade,'r')
p.close('Indicators')
