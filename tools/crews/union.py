"""Main 06. The wash stand and the crossing gang's fixed verge shed."""
from yardkit import *
from recovery import _strip, _skirt, _reel, _pin, _console
from mains import _dial,_wheel,_cuff,_casting,_bolts
from random import Random
from works import sheet
X,Y,Z=Vector((1,0,0)),Vector((0,1,0)),Vector((0,0,1))

def grate(x,y,w,d,h):
    for j in [-1,1]:
        box((x+j*(w/2-.06),y,h-.045),(.12,d,.09),'iron')
    n=ceil(d/.155)
    for i in range(n):
        box((x,y+d*((i+.5)/n-.5),h+.016),(w,d/n-.015,.053),'steel' if i%4 else 'edge')
    for a in [-1,1]:
        box((x+a*w/2,y,h+.024),(.062,d,.081),'ochre')

def monitor(k):
    # A slim changing outline: open nozzle, folded wrap and dark recess.
    n=2 if k==2 else 1
    R=.165 if k==1 else .142
    for i in range(n):
        yaw=(i-.5)*.483 if n==2 else -.235
        axis=Vector((cos(yaw),sin(yaw),.36 if k!=1 else .413)).normalized()
        a=Vector((0,(i-.5)*.55 if n==2 else 0,.475+i*.19))
        q=lambda t:a+axis*t
        cyl(a,q(1.128),R,'teal',26,.008,R*.73)
        cyl(q(.195),q(.795),R*1.025,'steel',26,.008,R*.87)
        cyl(q(.861),q(1.31),R*.99,'iron',24,.017,R*1.21)
        for s,col,r in ((.203,'cream',1.06),(.767,'brass',.972),(.939,'steel',1.18),(1.237,'ochre',1.248)):
            cyl(q(s),q(s+.054),R*r,col,18)
        for j in range(6):
            lug=Vector((0,cos(j*pi/3),sin(j*pi/3)))*R*1.17
            cyl(q(1.202)+lug,q(1.325)+lug,.032,'brass',8)
        cyl(q(1.302),q(1.507),R*1.21,'silver',24,.007,R*.76)
        cyl(q(1.487),q(1.541),R*.853,'iron',22)
        cyl(q(1.539),q(1.551),R*.616,'tar',22)
        _casting([(.0,0,-.07),(-.124,.0,.116),a+Vector((-.371,0,-.173)),a-X*.347-Z*.053,q(.128)],R*1.19,'teal')
        cyl(a-.211*Y,a+.213*Y,R*1.498,'teal',26)
    center=Vector((0,0,.464))
    for side in (-1,1):
        a=Y*side*.261
        beam((0,0,.057),a+Z*.19,.136,.118,'valve')
        beam(a+Z*.13,a+Z*.479,.138,.095,'iron')
        cyl(a+Z*.47,a+Z*.47+side*Y*.079,.141,'brass',18)
    _wheel((0,-.35,.462),-Y,.19,'ochre')
    wire([(0,-.222,.479),(-.61,-.284,.464),(-1.083,-.283,.438),(-1.092,.255,.446),(-.722,.253,.452),(0,.22,.491)],.046,'iron')
    cyl((-1.084,-.196,.433),(-1.09,.182,.44),.066,'rubber',16)
    wire([(-.044,.317,.46),(-.329,.359,.191),(-.614,.3,.121),(-.956,.275,.443)],.021,'rubber')
def standpipe(k):
    # Cast base, return line rising at the back, and a walkway at hand height.
    h=[1.401,1.957,1.697][k]
    rng=Random(92)
    for j in range(3):
        box((.331,j*.412-.441,.11),(1.302+rng.uniform(-.039,.062),.406,.204),'concrete',.03,(0,0,rng.uniform(-.013,.019)))
    for a in [-1,1]:
        box((.297+a*.433,-.018,.267),(.163,1.345,.114),'iron')
        for b in [-1,1]:
            cyl((.297+a*.433,.55*b,.31),(.297+a*.433,.55*b,.367),.048,'steel',6)
    x=.193
    cyl((x,0,.211),(x,0,.387),.474,'iron',22)
    cyl((x,0,.27),(x,0,h),.302 if k!=1 else .349,'teal',28,.016,.206)
    _cuff((x,0,.417),Z,.416,'teal');_cuff((x,0,h-.048),Z,.303,'steel')
    cyl((x,0,h-.35),(x,0,h-.23),.246,'cream',28)
    cyl((x,0,h-.277),(x,0,h-.254),.251,'red',28)
    cyl((x,-.464,.844),(x,0,.844),.133,'valve',22)
    _wheel((x,-.526,.834),-Y,.288)
    _dial((x+.358,-.282,1.281),.17)
    cyl((x,0,.883),(x+.358,-.221,1.263),.039,'brass',12)
    # Main rises through a square access hatch. Return bend faces the operator.
    a=Vector((x+.317,.023,.564))
    end=Vector((x+.897,.724,.053))
    _casting([(x,0,.521),a,(x+.718,.053,.565),(x+.892,.314,.532),(x+.897,.631,.39),end],.184,'teal')
    box((end.x,end.y,.047),(.727,.816,.092),'iron')
    label("06 IN",(end.x,end.y+.299,.099),.171,'white',(0,0,0))
    _cuff((x+.671,.05,.555),X,.248,'valve')
    _cuff((end.x,end.y-.036,.142),Z,.278,'teal')
    for a in [-1,1]:
        box((-.897,a*.652,.11),(.842,.183,.227),'timber')
    offset=h-1.184
    grate(-.875,0,1.02,1.685,offset)
    for a in [-1,1]:
        for b in [-1,1]:
            beam((-.88+a*.374,b*.702,.118),(-.88+a*.374,b*.702,offset),.083,.077,'steel')
        beam((-1.272,.676*a,.134),(-.51,.676*a,offset),.052,.056,'iron')
    for j in range(2 if k==1 else 1):
        box((-.876,-.914-j*.217,(offset+.049)*(1.-(j+1)/(3 if k==1 else 2))),(.837,.223,.137),'wood')
    box((-.854,-.859,offset-.045),(.897,.053,.211),'valve')
    label('DP  W-09',(-.854,-.892,offset-.038),.149,'white')
    # Operator's back rail, weather cloak on the automatic station.
    hand=offset+.998
    axis=[(-1.359,-.604),(-1.368,.794),(-.459,.809)]
    for u,v in axis:
        cyl((u,v,offset),(u,v,hand),.037,'iron',10)
    for first,last in zip(axis,axis[1:]):
        for dh in [0,-.437]:cyl((*first,hand+dh),(*last,hand+dh),.039 if dh==0 else .023,'ochre' if dh==0 else 'steel',10)
    if k==1:
        for j in range(2):
            b=Vector((-.44+j*.641,.94,.096))
            cyl(b,b+Z*1.401,.231,'blue',22)
            ball(b+Z*1.376,(.224,.224,.221),'teal')
            for rise in [.263,1.151]:cyl(b+Z*rise,b+Z*(rise+.104),.245,'iron',18)
            wire([b+Z*1.581,b+Z*1.733,(.211,.497,1.482),(.225,.132,1.334)],.035,'teal')
        box((-.114,.937,.047),(1.264,.612,.085),'timber')
    if k==2:
        _console(-.987,.421,'B / 2','teal')
        beam((.199,.257,1.071),(-.447,.819,.314),.133,.079,'steel')
        box((-.961,.81,offset+.494),(.913,.051,.873),'iron')
        _skirt(-.961,.777,offset+.763,.897,.31)
    group(lambda:monitor(k),(x,0,h))

def cage(x,y,k):
    rng=Random(65)
    # Repaired canopy. A spare stack sits on the ground by its hinged leaf.
    for j in range(6):box((x,y+(j-2.5)*.171,.099),(1.531,.161,.138),'wood' if j%2 else 'timber')
    h=1.87 if k!=2 else 2.316
    for i in [-1,1]:
        for j in [-1,1]:
            p=Vector((x+.66*i,y+.43*j,.146))
            beam(p,p+Z*(h-.103+.139*j),.076,.086,'steel')
            beam(p+Z*(h-.127+.139*j),p-X*i*.36+Z*(h-.736+.139*j),.057,.043,'iron')
    sheet(x,y+.433,h*.471,1.345,h*.756,'teal')
    sheet(x-.667,y,h*.416,.821,h*.661,'oxide',pi/2)
    box((x,y,h),(1.698,1.241,.065),'timber',.008,(.237,0,.018))
    for i in range(12):
        box((x+(i-5.5)*.144,y,h+.051),(.131,1.302+rng.uniform(-.013,.045),.048),'ochre' if i in [1,2,3,8,9] else ('iron' if i%3 else 'steel'),.006,(.231,0,.021))
    box((x,y-.607,h-.182),(1.689,.074,.173),'iron')
    label('DP  /  B-07',(x,y-.659,h-.18),.153,'white')
    box((x,y+.148,.592),(1.21,.413,.119),'wood')
    box((x+.326,y+.11,.774),(.311,.186,.259),'teal')
    cyl((x-.42,y+.074,.632),(x-.42,y+.074,.816),.085,'cream')
    if k==2:
        box((x,y+.41,h+.246),(1.381,.063,.343),'cream')
        for a in [-1,1]:beam((x+a*.586,y+.426,h),(x+a*.586,y+.426,h+.418),.045,.054,'iron')
        label('HOLD',(x,y+.37,h+.255),.327,'oxide')

def comb(k):
    cage(-.526,.587,k)
    _console(.717,.644,'LINE','oxide')
    y=-.645
    x=-.584
    for s in [-1,1]:
        q=y+s*.434
        box((x,q,.126),(1.388,.157,.236),'timber',.018)
        for a in [-1,1]:
            beam((x+a*.519,q,.164),(x,q,.837),.124,.082,'steel')
        _pin(x,q,.837,.102,'iron',.156)
    _reel(x,y,.837,.644,.678,'ochre','rubber')
    # A single strip curls out under the drum and onto the lane.
    _strip(y,-.108,1.774,6)
    for s in [-1,1]:
        wire([(-.783,y+s*.303,.283),(-.433,y+s*.303,.177),(-.232,y+s*.303,.119),(-.066,y+s*.303,.12)],.039,'iron')
    if k==1:
        _reel(1.286,.459,.578,.457,.622,'teal','iron')
        for s in [-1,1]:
            beam((1.16,.459+s*.405,.04),(1.283,.459+s*.405,.578),.096,.154,'oxide')
    else:
        for j in range(3 if k!=2 else 4):
            box((1.281,.531,.136+j*.177),(.517,1.056,.166),'rubber')
            _skirt(1.281,0,.136+j*.177,.492,.124,n=3)
        for a in [-1,1]:
            box((1.281+.138*a,.517,.324),(.051,1.096,.677),'rust')
    if k==2:
        p=(1.54,-.011)
        cyl((*p,.04),(*p,1.293),.079,'oxide')
        for j in range(7):
            q=Vector((*p,1.293))+Vector((-.22,-.036,.976))*j*.151
            box(q,(.137,.134,.154),'cream' if j%2 else 'oxide',.007,(0,-.228,0))
        box((*p,1.291),(.318,.241,.346),'iron')
        cyl((1.531,-.112,1.287),(1.531,-.183,1.287),.111,'amber',16)
