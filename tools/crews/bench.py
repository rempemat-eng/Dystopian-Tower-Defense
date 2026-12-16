"""Water main study. Six static miniature silhouettes for the roster."""
from yardkit import *
from works import bag, sheet, bolt
from random import Random

def _plate(x,y,z,text,paint='teal'):
    box((x,y,z),(.84,.052,.324),paint,.024)
    for s in [-1,1]:
        for t in [-1,1]:bolt(x+s*.354,y-.024,z+t*.105)
    label(text,(x,y-.029,z),.277,'white')

def _chest(x,y,z,a,paint='green'):
    def build():
        box((0,0,.157),(.713,.397,.308),paint,.023)
        box((0,0,.329),(.733,.415,.087),paint,.012)
        for q in [-1,1]:
            box((.269*q,0,.193),(.039,.423,.382),'timber')
            box((.269*q,-.218,.261),(.065,.036,.117),'steel')
        box((.128,0,.374),(.061,.403,.008),'cream')
        wire([(-.094,-.205,.182),(-.078,-.246,.115),(.082,-.246,.115),(.094,-.205,.182)],.015,'iron')
    group(build,(x,y,z),a)

def _roll(x,y,z,a):
    def build():
        cyl((-.35,0,.138),(.35,0,.138),.133,'canvas',18,.021)
        ring((.339,0,.14),(1,0,0),.094,.018,'sack')
        for s in [-1,1]:cyl((s*.19,0,.138),(s*.232,0,.138),.143,'cloth')
        wire([(-.216,-.04,.26),(-.136,-.065,.33),(.126,-.044,.325),(.21,-.06,.26)],.015,'leather')
    group(build,(x,y,z),a)

def _bank(cx,cy,r,start,end,rows,rng):
    for j in range(rows):
        R=r-j*.063
        n=max(1,round((end-start)*R/.88)-j%2)
        step=(end-start)/(n+j%2)
        for i in range(n):
            t=start+(i+.5+j%2*.46)*step
            m=R+rng.uniform(-.028,.031)
            bag(cx+m*cos(t),cy+m*sin(t),.119+.222*j,t+pi/2+rng.uniform(-.061,.061),rng)

def _form(tall=False):
    # Solid painted profile for the illustration.
    D=Vector((.35 if tall else .53,0,1.78 if tall else 1.48))
    P=lambda f: Vector((0,0,.125))+D*f
    cyl((0,0,.014),(0,0,.104),.358,'iron',10,.013,.325)
    cyl((0,0,.093),(0,0,.147),.222,'steel',12)
    cyl(P(0),P(1),.104,'iron',24,.008,.079)
    for t,r,h,paint in [(.17,.11,.054,'steel'),(.48,.111,.084,'valve'),(.86,.088,.025,'oxide'),(.96,.092,.041,'steel')]:
        cyl(P(t),P(t+h),r,paint,24)
    cyl(P(1),P(1.004),.069,'tar',20,.001)
    for i in [-1,1]:
        B=(.664,.36*i,.043)
        beam(B,P(.513),.044,.05,'green')
        box(B,(.138,.11,.061),'iron')
    # Reclaimed survey casting, dirty rims and a small fleck of range paint.
    wire([P(.27),P(.27)+Vector((-.14,.0,.045)),P(.4)+Vector((-.14,.0,.045)),P(.4)],.019,'iron').data.bevel_resolution=0
    for sign in (-1,1):
        cyl((.33,.17*sign,.54),(.34,.243*sign,.54),.079,'steel',12)
        cyl((.34,.244*sign,.54),(.34,.256*sign,.54),.046,'iron',8)
        beam((.42,.054*sign,.882),(.664,.36*sign,.046),.045,.049,'iron')
        for j in range(4):
            f=.26+.072*j
            x=.42+(.664-.42)*f
            y=(.054+.306*f)*sign
            z=.882-.836*f
            cyl((x,y,z),(x+.006,y+.009*sign,z-.022),.047,'steel',7,.002)
    beam((.57,.244,.306),(.57,-.244,.306),.054,.066,'steel')
    cyl((.571,-.288,.303),(.571,.302,.303),.031,'steel',9)
    ring((.57,-.292,.306),(0,1,0),.077,.013,'iron',10)
    beam((.57,-.293,.239),(.57,-.293,.374),.019,.024,'iron')
    beam(P(.54),P(.54)+Vector((-.057,-.211,.074)),.057,.064,'iron')
    base=P(.54)+Vector((-.057,-.211,.074))
    box(base,(.091,.107,.117),'green',.009)
    cyl(base-Vector((1,0,0))*.083,base+Vector((1,0,0))*.102,.039,'iron',12)
    ring(base+Vector((1,0,0))*.103,(1,0,0),.036,.009,'edge',12)
    for i in range(6):
        v=Vector((cos(i*tau/6),sin(i*tau/6),0))
        cyl(v*.277+Vector((0,0,.091)),v*.277+Vector((0,0,.118)),.022,'edge',6,0.)
    wire([(.295,.014,.74),(.441,.23,.419),(.475,.18,.029)],.014,'cloth')

def _rack(x,y,a):
    # Open shipping case with corner irons, straps and a sloping lid.
    def build():
        box((0,0,.066),(.768,.44,.086),'timber',.012)
        for d in (-1,1):
            box((.36*d,0,.224),(.051,.443,.304),'pine',.008)
            box((0,.204*d,.181),(.71,.041,.211),'wood',.009)
            for v in (-1,1):
                box((.339*d,.224*v,.19),(.084,.021,.295),'iron')
                cyl((.345*d,.231*v,.227),(.345*d,.245*v,.227),.017,'edge',6)
        for d in [-1,1]:
            wire([(.371*d,-.119,.26),(.42*d,-.113,.173),(.42*d,.104,.17),(.371*d,.121,.261)],.019,'twine')
        for i in range(4):
            u=(i-1.5)*.161
            cyl((u,0,.11),(u,0,.371),.061,'green',14)
            cyl((u,0,.37),(u,0,.469),.059,'steel',12,.004,.016)
            cyl((u,0,.312),(u,0,.341),.063,'cream',12)
        box((0,.253,.466),(.748,.049,.426),'green',.008,(-.18,0,0))
        for u in [-.246,.246]:
            box((u,.281,.472),(.056,.031,.414),'iron',.006,(-.18,0,0))
    group(build,(x,y,0),a)

def _tripod(x,y,z,h,r,kind):
    for i in range(3):
        a=.22+tau*i/3
        q=Vector((x+r*cos(a),y+r*sin(a),z+.018))
        p=Vector((x+.055*cos(a),y+.055*sin(a),z+h))
        cyl(q,p,.024,'steel',10)
        cyl(q.lerp(p,.34),p,.035,'ochre',12)
        cyl(q.lerp(p,.32),q.lerp(p,.39),.039,'iron',10)
        cyl(q-Vector((0,0,.014)),q+Vector((0,0,.026)),.057,'tar',10)
    t=z+h
    cyl((x,y,t-.048),(x,y,t+.07),.097,'iron',12)
    if kind:
        cyl((x,y,t+.05),(x,y,t+.155),.139,'cream',16)
        cyl((x,y,t+.142),(x,y,t+.191),.125,'oxide',16)
        cyl((x,y,z+.01),(x,y,z+.235),.051,'teal',12)
        wire([(x,y,z+.21),(x+.098,y,z+.304),(x+.132,y,t-.083),(x,y,t+.076)],.019,'tar')

def _glass(x,y,z,angle,scale=1.):
    def part():
        cyl((-.383,0,0),(.255,0,0),.093,'teal',20,.007,.158)
        cyl((-.451,0,0),(-.335,0,0),.079,'rubber',16)
        cyl((.198,0,0),(.334,0,0),.173,'brass',24)
        cyl((.318,0,0),(.342,0,0),.155,'glass',24)
        ring((.343,0,0),(1,0,0),.155,.015,'iron')
        for t in [-.201,.122]:cyl((t,0,0),(t+.043,0,0),.124 if t<0 else .154,'steel',20)
        ball((.344,-.039,.068),(.008,.056,.018),'#8cbdb3',(0.57,0,0))
    group(part,(x,y,z),angle,scale)

def _survey():
    x,y=-1.024,.217
    for i in [-1,1]:
        for j in [-1,1]:
            beam((x+i*.371,y+j*.58,.022),(x+i*.255,y+j*.516,.821),.069,.061,'wood')
        beam((x-.33,y+i*.541,.382),(x+.336,y+i*.541,.382),.077,.074,'pine')
    for t in [-1,0,1]:
        box((x+t*.292,y,.841),(.284,1.335,.069),'pine')
    box((x,y-.205,.882),(.607,.74,.012),'#d1c097',.003,(0,0,.111))
    for k in range(4):beam((x-.191,y-.427+k*.049,.891),(x+.202,y-.381+k*.049,.891),.013,.003,'steel')
    cyl((x-.27,y-.47,.917),(x-.342,y+.055,.917),.045,'sack')
    box((x+.059,y+.39,1.003),(.528,.366,.227),'teal')
    for t in [-1,1]:
        cyl((x+.059+t*.127,y+.206,1.003),(x+.059+t*.127,y+.184,1.003),.061,'cream')
    _tripod(x,.295,1.103,.464,.213,False)
    # Distinctive horizontal survey glass.
    beam((x,-.342,1.723),(x,.958,1.723),.174,.154,'oxide')
    for b in [-.251,.844]:_glass(x,b,1.723,-.457,.843)
    _glass(x,.295,1.723,-.536,1.01)
    for a,b in [(1.19,-.59),(.727,.937)]:
        _tripod(a,b,.012,.692,.295,True)
        wire([(a,b,.717),(a-.224,b-.031,.071),(.36,b-.161,.051),(-.668,.707,.037),(x,.763,.974)],.018,'rubber')

def pit(k):
    rng=Random(804+k)
    # Sunken plank floor inside a crescent of loosely packed burlap.
    for i in range(11):
        y=(i-5)*.243
        box((.03,y,.024),(2*sqrt(1.364**2-y*y),.234,.057),rng.choice(['timber','wood','mud']),.009,(0,0,rng.uniform(-.012,.012)))
    _bank(0,0,1.481,-2.204,-.647,2,rng)
    _bank(0,0,1.499,-.651,1.135,3 if k!=2 else 2,rng)
    _bank(0,0,1.472,1.135,2.841,2,rng)
    _bank(0,0,1.64,-2.953,-2.247,1,rng)
    _plate(.069,-1.686,.272,'S – 03','oxide')
    if k==1:
        for i in [-1,1]:
            x,y=.609*i,.42*i
            _bank(x,y,.681,1.01,2.638,1,rng)
            group(_form,(x,y,.052),-.255+.074*i)
        _rack(-1.153,.331,pi-.277)
        _rack(.493,-.998,pi+.192)
        _roll(-1.153,.331,.665,-.256)
    elif k==2:
        group(lambda:_form(True),(-.01,-.163,.052),-.257)
        _survey()
        _chest(-.539,-.879,.035,-.052,'green')
    else:
        group(_form,(-.173,-.097,.052),-.301)
        _chest(-1.042,.431,.056,-.679)
        _roll(-1.05,.45,.431,-.688)
        _chest(-.598,.94,.054,-.201,'teal')
        _rack(.466,.947,pi-.235)
        bag(.702,-.771,.167,-.313,rng)
        bag(.852,-.407,.162,-.32,rng)
        bag(.755,-.571,.382,-.368,rng)
        # Waiting stool and enamel mug.
        cyl((-.929,-.574,.063),(-.929,-.574,.416),.163,'valve',12)
        cyl((-.929,-.574,.407),(-.929,-.574,.444),.185,'pine',16)
        cyl((-.916,-.641,.445),(-.916,-.641,.56),.058,'cream')
        ring((-.966,-.651,.506),(0,1,0),.038,.009,'steel',14)

def _shade(h,hi):
    # Salvaged canvas with irregular hems, folded ridge and replaced corner.
    def p(u,v,d=0.):
        x=-1.652+1.478*u
        y=-.663+1.957*v
        z=h+1.139+.281*u+.128*v+(.243 if hi else 0)
        z-=.112*sin(pi*u)+.145*sin(pi*v)
        z+=(.023*sin(17*v+u)+.013*cos(36*v+u))*sin(pi*v)
        return (x,y,z+d)
    for u in [0,1]:
        for v in [0,1]:
            x,y,z=p(u,v)
            cyl((x+.082*(1-u),y,h-.032),(x,y,z+.044),.033,'steel',10)
            ring((x,y,z),(0,0,1),.048,.012,'brass',14)
            wire([(x,y,z),(x+.09-.2*u,y+.092-.162*v,z-.148),(x,y,z-.147)],.011,'twine')
        beam(p(u,0),p(u,1),.041,.039,'timber')
    def panel(u,v,w,l,d,paint):
        n,m=16,28
        points=[p(u+w*i/n,v+l*j/m,d) for i in range(n+1) for j in range(m+1)]
        faces=[(a,a+m+1,a+m+2,a+1) for i in range(n) for j in range(m) for a in [i*(m+1)+j]]
        mesh(points,faces,paint,smooth=True)
    panel(0,0,1,1,0,'#44616b' if hi else '#697f81')
    panel(.127,0,.193,1,.006,'cream')
    panel(.64,.54,.288,.32,.009,'timber' if not hi else 'valve')
    # The rolled survey cloth has a turned hem and tied corners.
    for x,y in [(-1.571,-.663),(-1.571,1.294),(-.174,-.663),(-.174,1.294)]:
        box((x,y,h+.044),(.154,.109,.216),'iron',.012)
    for y in [-.626,1.248]:
        beam((-1.518,y,h-.075),(-.254,y,h-.075),.138,.141,'blue')
    for i in range(4):
        u=.006+.247*i
        x,y,z=p(u,.008)
        xx,yy,zz=p(u+.239,.008)
        mesh([(x,y,z),(xx,yy,zz),(xx,yy-.016,zz-.163),(x,y-.016,z-.151)],
            [(0,1,2,3)],'blue' if i else 'cream')
    for v in [0,.413,.818,1]:
        wire([p(i/8,v,.008) for i in range(9)],.011,'twine')
    for u in [0,1]:wire([p(u,i/12,.007) for i in range(13)],.014,'cloth')
    wire([p(0,1),(-1.705,1.441,h+.827),(-1.696,1.524,.155)],.013,'twine')
    cyl((-1.696,1.524,-.02),(-1.696,1.524,.219),.032,'steel',7)
    wire([p(1,0),(-.276,-1.001,h+.685),(-.349,-1.321,h)],.012,'twine')
    beam((-.349,-1.321,h),(-.349,-1.147,h-.031),.069,.067,'iron')

def _profile(k=0):
    # Irregular two-ended hide. A taut rear selvage, sagging diagonal
    # matches and gaps in the snagged strips break the rectangular silhouette.
    posts=[(-1.39,.34,.434),(-1.28,-.92,.562),(.19,-.83,.505)]
    if k in (1,2): posts[0]=(-1.39,.34,.68)
    for x,y,z in posts:
        cyl((x,y,-.438),(x,y,z),.027,'iron',9)
        box((x,y,-.42),(.114,.12,.09),'wood',.009)
    for y in (-.902,.371):
        beam((-1.391,y,-.435),(.239,y,-.435),.066,.081,'iron')
        beam((-.908,y,-.436),(-.025,0,-.477),.098,.082,'steel')
    for x in (-1.34,.187):
        beam((x,.401,-.437),(x,-.937,-.437),.067,.06,'timber')
    a,b,c=map(Vector,posts)
    d=Vector((-.15 if k<3 else -.52,.22,.406))
    beam(a,d,.029,.042,'wood')
    beam(b,c,.033,.04,'wood')
    wire([a,b,c,d,a],.013,'twine')
    def snag(i,j):
        u,v=i/13.,j/11.
        pt=a.lerp(d,u).lerp(b.lerp(c,u),v)
        pt.z-=(.052+.027*sin(u*21.))*sin(pi*u)*sin(pi*v)
        return pt
    for i in range(14):wire([snag(i,j) for j in range(12)],.008,'twine')
    for j in range(12):wire([snag(i,j) for i in range(14)],.007,'twine')
    # At Low, individual net squares disappear during decimation.
    # Retain the shade as staggered canvas patches with a split downwind edge.
    if LOW_SHADE:
        for i,j,w,h in [(0,0,4,5),(0,5,3,4),(4,1,5,5),(4,7,4,4),(10,2,3,6),(9,8,3,2)]:
            mesh([snag(i,j),snag(i+w,j),snag(i+w,j+h),snag(i,j+h)],[(3,2,1,0)],'canvas')
    rng=Random(773+k)
    for i in range(13):
        for j in range(11):
            if rng.random()<(.33 if k<3 else .16):continue
            if LOW_SHADE:continue
            mesh([snag(i,j),snag(i+1,j),snag(i+1,j+1),snag(i,j+1)],[(3,2,1,0)],
                rng.choice(['#7d7850','#a89370','#565742','#55493e','#706341']))
    if k in [1,2]:
        wire([c,a],.018,'twine')
        for h in range(3):beam(a.lerp(b,h*.14),a.lerp(b,h*.14)+Vector((-.061,.005,.28)),.033,.031,'wood')
    if k>=3:
        for i in range(2):
            cyl(a.lerp(b,.31+i*.21),a.lerp(b,.31+i*.21)+Vector((.63,0,.06)),.112,'canvas',10)
    # Dark miniature silhouette, carried together with its canvas rest.
    box((.052,0,.009),(.521,.096,.103),'tar',.021)
    # Carved, stepped profile. The two faces share the same outline.
    from watch import _plate as contour
    # A broken ogee with a scooped lower edge. Keep the pale inlay
    # inside the dark outer silhouette, including at the smallest LOD.
    contour([(-.422,.028),(-.383,.034),(-.35,.032),(-.284,.024),
             (-.245,.011),(-.211,-.013),(-.193,-.018),(-.135,.018),(-.094,-.021),
             (-.131,-.054),(-.168,-.046),(-.201,-.051),(-.232,-.066),(-.256,-.088),
             (-.297,-.122),(-.372,-.159),(-.419,-.162)],0,.079,'wood',.008)
    contour([(-.408,.021),(-.366,.066),(-.325,.072),(-.272,.062),(-.247,.027),
             (-.259,.009),(-.392,-.013)],0,.098,'timber',.008)
    contour([(-.431,.033),(-.414,.031),(-.406,-.164),(-.431,-.17)],0,.088,'leather',.004)
    for side in [-1,1]:
        contour([(-.402,-.038),(-.252,-.019),(-.331,-.088),(-.393,-.111)],
                side*.041,.007,'timber',.002)
        wire([(-.392,side*.049,.023),(-.323,side*.052,.038),(-.272,side*.048,.033)],.004,'wood')
    wire([(-.331,-.033,-.123),(-.235,-.057,-.208),(-.067,-.066,-.254),
          (.091,-.06,-.238),(.244,-.032,-.029)],.013,'leather')
    box((.095,-.059,-.224),(.044,.028,.033),'brass',.004)
    for x in (-.071,.141):box((x,0,.088),(.042,.079,.098),'steel',.004)
    ring((-.136,0,.143),(1,0,0),.054,.012,'steel')
    ring((.227,0,.143),(1,0,0),.051,.011,'leather')
    cyl((.247,0,.034),(.822,0,.034),.034,'tar',14,.005,.024)
    cyl((.742,0,.034),(.851,0,.034),.039,'iron',16)
    box((.017,0,.091),(.209,.067,.068),'iron',.011)
    cyl((-.136,0,.143),(.216,0,.143),.054,'tar',16)
    brim=.23+(.086 if k in [1,2] else .042 if k else 0.)
    cyl((.191,0,.143),(brim,0,.143),.059,'steel' if k else 'tar',16)
    cyl((brim,0,.143),(brim+.008,0,.143),.046,'amber',14)
    for at in [-.146,brim]:
        ring((at,0,.143),(1,0,0),.055,.009,'iron',14)
    for x in [.041,.075,.11]:
        box((x,-.048,.001),(.011,.018,.068),'wood',.001)
    for i in [-1,1]:
        cyl((-.189,.035*i,-.043),(-.189,.053*i,-.043),.014,'edge',8)
    if k>=3:
        for x in [.478,.52,.562,.605]:
            cyl((x,0,.034),(x+.026,0,.034),.041,'twine',10)
    for y in (-.051,.051):
        cyl((-.32,y,-.058),(-.32,y*1.2,-.058),.009,'edge',8)
        beam((-.359,y,-.088),(-.277,y,-.073),.009,.009,'timber')
    contour([(-.188,-.035),(-.098,.001),(-.088,-.041),(-.121,-.068),
             (-.135,-.103),(-.13,-.138),(-.175,-.148),(-.184,-.123),
             (-.168,-.065)],0,.068,'wood',.007)
    cyl((-.049,-.046,.031),(-.074,-.114,.032),.014,'steel',10)
    cyl((-.074,-.114,.032),(-.046,-.131,-.045),.015,'edge',9)
    ball((-.046,-.131,-.045),.026,'brass',n=10)
    for side in (-1,1):
        foot=Vector((.37+.062*side,.186*side,-.212))
        knuckle=Vector((.317,.035*side,.005))
        beam(knuckle,foot,.038,.036,'iron')
        beam(knuckle.lerp(foot,.48),foot,.024,.045,'steel')
        box(foot-Vector((0,0,.014)),(.104,.071,.035),'rubber')
        cyl(knuckle-Vector((0,.012,0)),knuckle+Vector((0,.012,0)),.031,'rust',12)
    rng=Random(65)
    for i in range(2):
        bag(.424,-.018,-.57+i*.207,pi*.485+i*.12,rng)
    box((.391,0,-.69),(.47,.838,.084),'timber',.012)
    beam((.01,0,-.53),(.41,0,-.704),.132,.077,'iron')

def _timbers(h,rng):
    for i in [-1,1]:
        x=i*1.305
        for j in [-1,1]:
            y=j*1.002
            box((x,y,.113),(.411,.414,.244),'concrete',.04)
            box((x,y,h*.5),(.162,.184,h),'blue' if h>1. else 'timber')
            for z in [.244,h-.25]:box((x,y,z),(.181,.203,.083),'steel')
        box((x,0,h-.139),(.17,2.563,.172),'pine')
        box((-.073,i*1.031,h-.236),(3.195,.159,.21),'blue')
        if h>1.:
            for j in [-1,1]:
                beam((x+j*.051,-1.05,.309 if j==1 else h-.23),(x+j*.051,1.05,h-.23 if j==1 else .338),.11,.121,'wood')
            beam((-1.298,i*1.01,.319),(1.293,i*1.01,h-.254),.104,.117,'pine')
            beam((-.746,i*1.103,h-.266),(1.219,i*1.103,.311),.091,.11,'steel')
    for i in range(14):
        box((rng.uniform(-.033,.03),i*.19-1.235,h-.045),(rng.uniform(3.067,3.25),.179,.092),rng.choice(['wood','pine','wood','timber']),.009)
    # Keep the static deck below the moving bed at every bearing.
    for i in [-1,1]:
        beam((-1.548,i*1.211,h+.042),(1.541,i*1.211,h+.044),.074,.095,'timber')
        for x in [-1.25,.007,1.226]:bolt(x,i*1.25,h+.052)
    if h>1.:
        for y in [.39,.907]:
            beam((-1.791,y,.033),(-1.426,y,h+.427),.066,.068,'pine')
        for i in range(1,7):
            beam((-1.79+i*.046,.335,.288*i),(-1.79+i*.046,.956,.288*i),.067,.072,'wood')
        sheet(.611,-1.078,.809,1.465,1.029,'blue')
        sheet(1.339,.357,.753,1.181,.84,'teal',pi/2)
        sheet(-.678,1.036,1.171,1.364,.842,'steel')
        for i in [-1,1]:
            beam((1.61,i*1.419,.048),(1.283,i*1.013,h-.105),.098,.104,'iron')
            box((1.61,i*1.419,.053),(.311,.304,.119),'rust')
        _chest(-.973,-.539,0,.164,'oxide')
        _chest(-.875,-.558,.378,-.046,'green')
        for x in [.361,.919]:
            beam((x,-1.089,.907),(x,-1.251,.907),.082,.102,'iron')
        _plate(.641,-1.261,.907,'L – 04','blue')
    else:
        sheet(-.889,-1.179,h-.049,1.184,.537,'teal')
        sheet(.408,-1.184,h-.016,1.49,.622,'iron')
        _plate(.607,-1.268,h-.007,'L – 04','blue')
        for x in [.317,.92]:
            box((x,-1.203,h-.059),(.087,.137,.191),'iron')

LOW_SHADE=False
WATCH_TIER=0
def rifle(k):
    h=[.747,1.899,.389][k]
    rng=Random(137+k)
    _timbers(h,rng)
    # Leave the rotating litter clear. The bags travel with the operator.
    cyl((0,-.124,h),(0,-.124,h+.568),.166,'iron',18)

    group(lambda: _profile(WATCH_TIER),(0,-.211,h+.942),-.164)
    # One course at deck level. The cover, mat and spotter turn as one.
    for i in [-1,1]:
        for n in range(3):
            bag(-.941+n*.937,i*1.037,h+.119,rng.uniform(-.051,.051),rng)
    if k==1:
        sheet(.012,-1.104,h-.393,.891,.504,'blue')
    elif k==2:
        sheet(-1.072,-1.21,h+.013,.791,.28,'blue')
    else:
        bag(-1.104,-1.408,.129,-.046,rng)
        bag(-.132,-1.43,.127,.125,rng)
