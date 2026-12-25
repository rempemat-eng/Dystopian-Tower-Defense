"""Main 06. The wash stand and the crossing gang's fixed verge shed."""
from yardkit import *
from recovery import _skirt, _pin, _console
from mains import _dial,_wheel,_cuff,_casting,_bolts
from random import Random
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


# The winding shaft turns with the actual strip. Only the drum and its
# washers are on the rotating joint. The fork, pawl and throat stay still.
def _reel(x,y,h,r,width):
    _pin(x,y,h,.103,'iron',width+.31)
    _pin(x,y,h,r-.094,'tar',width)
    for i in range(8):
        ring((x,y+width*((i+.5)/8-.5),h),Y,r-.087,.031,'rubber',28)
    for sign in [-1,1]:
        face=y+sign*width*.5
        _pin(x,face,h,r,'iron',.044)
        ring((x,face+sign*.025,h),Y,r-.035,.016,'steel',22)
        for i in range(4):
            a=tau*i/4+.27
            arm=Vector((cos(a),0,sin(a)))
            center=Vector((x,face+sign*.025,h))
            beam(center+.105*arm,center+(r-.05)*arm,.024,.046,'steel')
        _pin(x,face+sign*.151,h,.088,'steel',.048)
        _pin(x,face+sign*.185,h,.042,'brass',.025)

def _spine(y):
    # Galvanised hollow piercing teeth in individual folding sockets.
    # Two rows of pinned links disappear down the launch ramp towards
    # the cable ferrule at Depot.MOUTH (Blender X, Y, height).
    for sign in [-1,1]:
        lane=y+sign*.193
        beam((-.49,lane,.37),(1.55,lane,.134),.095,.122,'iron')
        for post in [-.28,.41,1.26]:
            beam((post,lane,.066),(post,lane,.32-.115*post),.099,.087,'steel')
    for x in [-.32,.48,1.26]:
        box((x,y,.054),(.236,.569,.108),'timber')
    pitch=.402
    for i in range(5):
        x=-.276+pitch*i
        h=.447-(x+.38)*.115
        box((x,y,h),(pitch-.016,.642,.143),'rubber',.023,(0,.115,0))
        for sign in [-1,1]:
            a=y+sign*.277
            box((x,a,h+.061),(pitch-.023,.099,.068),'ochre' if i!=2 else 'rust',.009,(0,.115,0))
            _pin(x-.154,a+sign*.049,h+.012,.044,'edge',.037)
            _pin(x-.154,a+sign*.073,h+.012,.024,'iron',.019)
        _pin(x,y,h+.118,.109,'steel',.464)
        # Flats and a chisel point catch the sun against the dark links.
        root=Vector((x,y,h+.133))
        tip=root+Vector((.153,.0,.857 if i%2 else .884))
        cyl(root,tip,.166,'silver',7,.005,.033)
        cyl(root.lerp(tip,.32),tip+Vector((.008,0,.043)),.132,'white',7,.003,.012)
        cyl(root,root.lerp(tip,.16),.176,'iron',9,.005,.157)
        beam((x-.151,y+.173,h+.061),root.lerp(tip,.31)+Y*.062,.057,.067,'steel')
    for sign in (-1,1):
        wire([(1.19,y+sign*.167,.21),(1.402,y+sign*.158,.187),(1.574,y+sign*.079,.135)],.034,'steel')
    cyl((1.519,y,.135),(1.739,y,.135),.087,'iron',14)
    cyl((1.604,y,.135),(1.685,y,.135),.097,'brass',14)

def _folded_return():
    # Fold the tail back over the inboard rail. The two stowed points
    # lie across the skid, caught under the lip of the timber-backed shoe.
    for x in [.344,.746]:
        box((x,.455,.239),(.383,.921,.116),'rubber',.019)
        for side in (-1,1):
            edge=x+side*.158
            beam((edge,-.191,.289),(edge,.896,.289),.049,.062,'iron')
            cyl((edge,.811,.306),(edge,.811,.332),.023,'edge',7)
        _pin(x,-.266,.313,.049,'steel',.169)
        cyl((x-.191,-.156,.309),(x+.191,-.156,.309),.072,'steel',12)
        cyl((x,-.151,.323),(x,.711,.33),.143,'steel',7,.004,.018)
        cyl((x,.163,.326),(x,.718,.33),.099,'silver',7,.004,.015)
        cyl((x,-.168,.323),(x,-.074,.324),.15,'iron',11,.006,.14)
    box((.545,.724,.352),(.818,.096,.063),'leather',.01)
    for x in [.145,.545,.945]:
        box((x,.724,.256),(.044,.112,.206),'iron')
        cyl((x,.724,.377),(x,.724,.395),.027,'brass',6)

def reserve_links(clamp):
    # Service parts on the rear channel, kept below both branch rigs.
    for index in range(2 if clamp else 3):
        point=Vector((.56,.375,.221+index*.143))
        box(point,(.543,.55,.136),'iron' if clamp else 'rubber',.019)
        for sign in [-1,1]:
            _pin(point.x+.175*sign,point.y,point.z,.054,'steel',.59)
    for s in [-1,1]:
        box((.56+s*.13,.375,.233 if clamp else .302),(.049,.592,.317 if clamp else .455),'leather')

def comb(k, issued=True):
    # Low recovery sled. The strip, rather than a shelter or a striped
    # control cabinet, is the tall edge. The chain is driven from behind.
    x,y,h=-.89,-.645,.572
    for b in [-.843,-.45,.257,.55]:
        box((-.205,b,.121),(2.10,.113,.084),'iron')
    for sign in [-1,1]:
        q=y+sign*.333
        box((x,q,.141),(.884,.147,.11),'steel')
        for side in [-1,1]:
            beam((x+side*.324,q,.171),(x,q,h),.113,.113,'iron')
            cyl((x+side*.32,q,.185),(x+side*.32,q,.219),.045,'edge',6)
        _pin(x,q,h,.128,'steel',.098)
    _reel(x,y,h,.37,.47)
    for sign in (-1,1):
        lane=y+sign*.138
        wire([(x,lane,.284),(-.667,lane,.314),(-.484,lane,.419),(-.29,lane,.437)],.029,'iron')
    _spine(y)
    # Air motor bolted to the frame with a shaft through the drum bearing.
    cyl((x,-.309,h),(x,.257,h),.086,'iron')
    cyl((x,.005,h),(x,.52,h),.202,'valve',18)
    box((x,.242,.259),(.331,.42,.27),'iron',.035)
    for q in [.023,.104,.156,.208,.436,.493]:
        _pin(x,q,h,.224,'steel' if q in [.023,.493] else 'iron',.028)
    box((-.327,.344,.358),(.526,.617,.407),'steel',.023)
    box((-.327,.344,.582),(.565,.645,.072),'iron',.015)
    label('CT  07',(-.307,.362,.62),.149,'chalk',(0,0,0))
    for a in [-1,1]:
        for b in [-1,1]:
            p=(-.327+a*.232,.344+b*.275)
            cyl((*p,.612),(*p,.632),.024,'brass',6)
    for q in [.14,.28]:
        wire([(-.69,q,h),(-.641,q,.616),(-.61,q,.533)],.029,'rubber')
    # Receiver and reserve detent are tied to the same two stringers.
    box((.50,.384,.13),(.771,.67,.097),'timber')
    if issued:
        for q in [.77,.91]:
            box((.545,q,.126),(.88,.098,.11),'timber')
        for x0 in [.188,.89]:
            beam((x0,.35,.091),(x0,.94,.091),.086,.119,'iron')
        _folded_return()
    elif k==1:
        reserve_links(False)
        for s in [-1,1]:
            box((.56+s*.329,.32,.385),(.087,.528,.484),'steel')
    elif k==2:
        reserve_links(True)
        _pin(.56,.375,.61,.133,'brass',.54)
        for s in [-1,1]:
            beam((.56+s*.269,.25,.15),(.56+s*.148,.26,.627),.107,.106,'iron')
