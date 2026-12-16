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

def _profile():
    # Four feet share the cross-members of the turntable. Keep the
    # forward edge above the eye and the rear edge inside the deck.
    for x in (-1.36,.187):
        for y in (-.929,.399):
            cyl((x,y,-.431),(x,y,.453-.161*y),.034,'steel',10)
            box((x,y,-.413),(.118,.102,.107),'iron',.009)
        beam((x,.401,-.437),(x,-.937,-.437),.067,.06,'timber')
        beam((x,.399,.389),(x,-.929,.603),.043,.044,'steel')
    for y in (-.902,.371):
        beam((-1.391,y,-.435),(.239,y,-.435),.066,.081,'iron')
        beam((-.908,y,-.436),(-.025,0,-.477),.098,.082,'steel')
    for j in range(8):
        x=-1.417+j*.21
        z=.391+.022*sin(6.28*j/4.)
        w=.391+.022*sin(6.28*(j+1)/4.)
        mesh([(x,.443,z),(x+.211,.443,w),(x+.211,-.977,w+.228),(x,-.977,z+.228)],[(3,2,1,0)],'oxide' if j==1 else 'canvas')
    for y in [-.936,.408]:
        beam((-1.412,y,.39+.16*(.4-y)),(.237,y,.39+.16*(.4-y)),.026,.034,'cloth')
    # Dark miniature silhouette, carried together with its canvas rest.
    box((.052,0,.009),(.521,.096,.103),'tar',.021)
    box((-.229,0,-.035),(.301,.093,.109),'wood',.023,(0,-.122,0))
    box((-.376,0,-.052),(.041,.107,.138),'leather',.011)
    for x in (-.23,-.214):box((x,0,-.034),(.012,.106,.117),'twine')
    wire([(-.28,.038,-.066),(-.138,.043,-.107),(.064,.039,-.127),(.316,0,-.032)],.011,'leather')
    for x in (-.071,.141):box((x,0,.088),(.042,.079,.098),'steel',.004)
    ring((-.136,0,.143),(1,0,0),.054,.012,'steel')
    ring((.227,0,.143),(1,0,0),.051,.011,'leather')
    cyl((.247,0,.034),(.822,0,.034),.034,'tar',14,.005,.024)
    cyl((.742,0,.034),(.851,0,.034),.039,'iron',16)
    box((.017,0,.091),(.209,.067,.068),'iron',.011)
    cyl((-.136,0,.143),(.216,0,.143),.054,'tar',16)
    cyl((.213,0,.143),(.23,0,.143),.049,'amber',14)
    for side in (-1,1):
        beam((.307,0,.014),(.394,.149*side,-.212),.041,.038,'iron')
        box((.397,.149*side,-.226),(.12,.071,.035),'rubber')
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
    for i in [-1,1]:
        beam((1.475,i*1.222,h+.032),(1.48,i*1.211,h+.575),.093,.103,'wood')
        beam((-.697,i*1.216,h+.038),(-.691,i*1.226,h+.473),.092,.1,'pine')
        beam((-1.569,i*1.21,h+.325),(1.568,i*1.21,h+.387),.106,.13,'timber')
        for x in [-.698,1.47]:bolt(x,-1.26,h+.371)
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

def rifle(k):
    h=[.747,1.899,.389][k]
    rng=Random(137+k)
    _timbers(h,rng)
    # Leave the rotating litter clear. The bags travel with the operator.
    cyl((0,-.124,h),(0,-.124,h+.568),.166,'iron',18)

    group(_profile,(0,-.211,h+.942),-.164)
    if k!=2:
        # The canopy follows the bed so its posts cannot cross a turning rider.
        bag(1.143,.568,h+.127,pi*.503,rng)
        bag(.426,.873,h+.131,-.133,rng)
        bag(-.183,-.901,h+.132,.053,rng)
        if k==1:
            # Lookout glass stands apart on the high side of the deck.
            _tripod(.534,.611,h+.008,1.317,.393,False)
            _glass(.582,.603,h+1.481,-.457,1.472)
            beam((.57,.615,h+.637),(.567,1.151,h+.322),.067,.071,'steel')
            for x in [-1.478,1.445]:
                cyl((x,1.238,h),(x,1.246,h+1.047),.034,'steel')
            for z in [h+.708,h+1.002]:
                cyl((-1.477,1.236,z),(1.445,1.247,z),.025,'steel')
            wire([(-1.472,1.23,h+1.017),(-.788,1.285,h+.768),(.073,1.26,h+.914)],.014,'twine')
            sheet(1.439,.761,h+.411,.925,.729,'blue',pi/2)
        else:
            bag(-1.104,-1.408,.129,-.046,rng)
            bag(-.132,-1.43,.127,.125,rng)
            bag(-.508,-1.351,.349,.046,rng)
            sheet(-1.551,.389,h+.149,1.378,.34,'valve',pi/2)
    else:
        # The continuous striped edge is visible with the camera above the model.
        for x in [-1.332,-.089,1.377]:
            y=-.798-.117*x
            box((x,y,h+.238),(.101,.09,.472),'iron')
        beam((-1.512,-.622,h+.468),(1.952,-1.027,h+.468),.132,.102,'teal')
        beam((-1.514,-.625,h+.523),(1.949,-1.029,h+.523),.036,.014,'cream')
        for i in range(12):
            x=-1.362+.281*i
            y=-.798-.117*x
            box((x,y,h+.526),(.024,.132,.018),'brass',.003,(0,0,-.117))
        for x in [-1.284,1.541]:
            y=-.798-.117*x
            ring((x,y,h+.653),(1,-.117,0),.139,.022,'ochre')
            for i in [-1,1]:
                box((x,y+i*.109,h+.538),(.084,.041,.127),'iron')
        for j in range(3):
            bag(.771-j*.819,.858,h+.12,.074-.12*j,rng)
        sheet(-.924,1.21,h+.389,1.284,.76,'teal')
        sheet(.462,1.21,h+.29,1.432,.533,'oxide')
        for t in [-1,1]:
            sheet(1.435,t*.883,h+.299,.611,.537,'green',pi/2)
            beam((1.411,t*1.273,h+.568),(1.431,t*.548,h+.589),.062,.071,'pine')
        _bank(0,0,1.594,-2.171,-1.002,1,rng)
