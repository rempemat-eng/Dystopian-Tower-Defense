"""Dustline. Six nonfunctional concept miniatures for the roadside watch.
World coordinates are metres, Z up. No persistent scene state or lighting.
"""
from yardkit import *
from works import bag, sheet, dish
from random import Random

_X=Vector((1,0,0)); _Y=Vector((0,1,0)); _Z=Vector((0,0,1))

def _plate(profile, y, thickness, paint, bevel=.012):
    # Sheared stock viewed from the face, in X/Z contour order.
    n=len(profile)
    if sum(a[0]*b[1]-a[1]*b[0] for a,b in zip(profile,profile[1:]+profile[:1]))<0:
        profile=list(reversed(profile))
    pts=[(x,y+k*thickness,z) for k in [-.5,.5] for x,z in profile]
    faces=[tuple(range(n)),tuple(reversed(range(n,n*2)))]
    for i in range(n):
        j=(i+1)%n
        faces.append((i,i+n,j+n,j))
    return mesh(pts,faces,paint,bevel)

def _fleck(x,y,z,w,h,paint,seed=27):
    r=Random(seed)
    pts=[];faces=[]
    for j in range(17):
        a=x+r.uniform(-.48,.48)*w
        b=z+r.choice([-1,1])*r.uniform(.281,.492)*h
        L=r.uniform(.011,.075)*w
        t=len(pts)
        pts.extend(((a,y,b),(a+L,y,b+.006),(a+.36*L,y,b+.012+r.random()*.011)))
        faces.append((t,t+1,t+2))
    mesh(pts,faces,paint)

def _badge(x,y,z,w,sky=False):
    r=w*.179
    _plate([(x+w*fx,z+r*fz) for fx,fz in [(-.5,-.73),(-.46,-1),(.494,-1),(.5,.69),(.46,1),(-.5,1)]],
           y,.041,'blue' if sky else 'red')
    label('C–06' if sky else 'R–01',(x,y-.023,z),w*.29,'white')
    _fleck(x,y-.023,z,w,.338*w,'rust',51)
    for s in [-1,1]:
        cyl((x+s*.433*w,y-.018,z),(x+s*.433*w,y-.042,z),.023,'edge',6,.002)

def _tin(p,paint):
    x,y,z=p
    def inside():
        box((0,0,.207),(.665,.373,.39),paint,.033)
        box((0,0,.404),(.686,.406,.074),'iron',.016)
        for s in [-1,1]:
            box((s*.232,0,.21),(.036,.401,.428),'steel',.005)
            box((s*.232,-.216,.343),(.067,.031,.114),'edge',.006)
        label('PASS / 6',(0,-.189,.244),.104,'white')
        wire([(-.13,0,.425),(-.091,0,.479),(.091,0,.479),(.131,0,.419)],.014,'leather')
    group(inside,p,.063*sin(x+y))

def _lamp(p,arm):
    a=Vector(p)
    cyl(a,a+_Z*.153,.069,'amber')
    for h in [0,.141]:
        cyl(a+_Z*h,a+_Z*(h+.031),.086,'iron')
    for j in range(4):
        u=a+Vector((.072*cos(j*pi/2),.072*sin(j*pi/2),.011))
        cyl(u,u+_Z*.139,.009,'steel',7)
    b=Vector(arm)
    cyl(b,a,.037,'rust')
    wire([a,b+Vector((-.091,.04,.261)),b-_Z*.25],.012,'tar')

def _steps(x,y,h,sky=False):
    # Narrow replacement ladder, dipped lower at the outside foot.
    lean=.283 if sky else .316
    for s in [-1,1]:
        u=Vector((x+s*.221,y-lean,.018))
        a=Vector((x+s*.221,y,h+.046))
        beam(u,a,.054,.074,'rust' if sky else 'wood')
        beam(u,u.lerp(a,.14),.063,.081,'steel')
        wire([a,a+_Z*.251,a+_Z*.313+_Y*.138,a+_Y*.236],.029,'cream' if sky else 'rust')
    count=max(2,round(h/.269))
    for i in range(1,count+1):
        b=y-lean*(1-i/count)-.023
        beam((x-.265,b,i*h/count-.073),(x+.265,b,i*h/count-.072),.092,.049,'edge' if sky else 'pine')

def _deck(k,h,sky=False):
    r=Random(9038+k)
    # Pier spacing and colour break the symmetry of the front of the truss.
    w=1.184 if not k else 1.33
    d=.991 if not k else 1.123
    edge='rust' if sky else 'timber'
    for s in [-1,1]:
        for t in [-1,1]:
            x=s*(w-.178);y=t*(d-.151)
            f=Vector((x+.157*s,y+.109*t,.139))
            top=Vector((x,y,h-.094))
            box(f,(.417,.447,.271),'concrete',.051,(0,r.uniform(-.03,.03),r.uniform(-.101,.113)))
            box(f+_Z*.146,(.309,.299,.064),'iron')
            beam(f,top,.142,.159,'blue' if sky else 'timber')
            beam(f.lerp(top,.177),f.lerp(top,.254),.157,.185,'steel')
            beam(f.lerp(top,.46),top-_X*s*.474,.077,.104,'rust' if sky else 'wood')
            beam(f.lerp(top,.51),top-_Y*t*.375,.077,.099,'steel' if sky else 'pine')
        box((s*(w-.144),0,h-.143),(.158,2*d+.122,.159),edge)
        box((0,s*(d-.112),h-.146),(2*w+.079,.151,.174),'iron' if sky else 'wood')
        # Diagonals leave room for old cabling and the lower equipment rack.
        for j in [-1,1]:
            x=(w-.093)*s+j*.039
            beam((x+s*.137,j*(d-.032),.344),(x,-j*(d-.161),h-.142),.065,.084,'iron' if j==1 else 'pine')
    beam((w-.038,-d+.016,.367),(-w+.103,-d+.091,h-.167),.077,.091,'steel' if sky else 'wood')
    beam((-w+.029,d-.052,.314),(w-.221,d-.127,h-.142),.101,.117,edge)
    box((0,0,h-.13),(.189,2*d,.145),'timber')
    for j in range(13):
        p=(r.uniform(-.043,.041),(j-6)*2*d/13,h-.046+r.uniform(-.003,.003))
        box(p,(2*w+.081+r.uniform(-.02,.044),2*d/13-.008,.093),r.choice(['wood','wood','pine','timber']),.006,(0,0,r.uniform(-.007,.007)))
    for s in [-1,1]:
        box((s*(w+.021),0,h-.046),(.077,2*d+.056,.114),'iron')
    _steps(-w+.41,-d-.109,h,sky)
    _tin((.258,-.46,.009),'green' if sky else 'teal')
    if not sky:
        # A salvage sill and canvas cheeks give the gate crew a low,
        # warm foot. Keep the left face free for the access ladder.
        corner=Random(810+k)
        box((.917,-.35,.058),(.672,1.224,.126),'timber',.021)
        box((.293,-.818,.058),(.933,.438,.126),'timber',.018)
        for i in range(2):
            bag(.947,-.332,.263+.222*i,1.572+.092*i,corner)
        if k!=2:bag(.307,-.887,.263,-.063,corner)
        # The service loop was suspended between the trestles.
        beam((w-.121,-.068,h-.189),(w-.121,-.068,h*.47+.242),.062,.074,'iron')
        box((w-.121,-.082,h*.47+.242),(.092,.217,.058),'edge',.006)
        if k:
            # Tie both sheet edges into the existing beam instead of
            # leaving the lower corners hanging on a diagonal.
            for y in [-.482,.663]:
                beam((w-.071,y,h-.128),(w-.071,y,h*.215),.088,.095,'timber')
            for x in [-.073,.976]:
                beam((x,-d+.095,h-.141),(x,-d+.095,h*.219),.064,.097,'wood')
        else:
            box((.419,-d+.012,h-.149),(.956,.191,.267),'wood')
            for x in [.107,.68]:
                box((x,-d-.014,h-.052),(.068,.067,.241),'iron')
    # A loop of orange extension cable peeks out of the shade.
    for j in range(3):
        ring((w-.121,-.034-j*.038,h*.47),_Y,.24+.008*j,.019,'copper',21)
    wire([(w-.19,-.091,h*.297),(w-.349,-.018,.138),(.693,.324,.037),(.482,-.295,.105)],.019,'tar')
    if k:
        sheet(.465,-d+.054,h*.518,1.172,h*.541,'blue' if sky else 'rust')
        sheet(w-.028,.057,h*.479,1.204,h*.487,'rust' if sky else 'steel',pi/2)
        for x in ([] if not sky else [.137,.378,.623]):
            box((x,-d-.004,h*.512),(.083,.023,.244),'cream',.003,(0,.46,0))
    return w,d

def _rails(w,d,h,color,high=.937):
    for x,y in [(-w+.07,.143),(-w+.07,d-.037),(.057,d-.037),(w-.071,d-.037),(w-.071,.248)]:
        cyl((x,y,h-.089),(x,y,h+high),.036,'iron',10)
    for z in [h+.37,h+high]:
        for s in [-1,1]:
            cyl((s*(w-.07),.187,z),(s*(w-.07),d-.033,z),.029,'steel' if z<h+.59 else color,10)
        cyl((-w+.061,d-.037,z),(w-.063,d-.037,z),.036,color,10)
    wire([(-w+.07,.185,h+.79),(-w+.052,-.351,h+.55),(-w+.075,-d+.034,h+.716)],.016,'twine')
    cyl((-w+.075,-d+.034,h-.077),(-w+.075,-d+.034,h+.747),.033,'rust',10)

def _sector(center,r,width,depth,a,b,paint,steps=12):
    pts=[];faces=[]
    for i in range(steps+1):
        t=a+(b-a)*i/steps
        for j,z in [(0,0),(width,0),(width,depth),(0,depth)]:
            pts.append(Vector(center)+Vector(((r+j)*cos(t),(r+j)*sin(t),z)))
        if i:
            k=(i-1)*4
            for v in range(4):
                u=(v+1)%4
                faces.append((k+v,k+4+v,k+4+u,k+u))
    m=steps*4
    faces.extend([(0,1,2,3),(m+3,m+2,m+1,m)])
    mesh(pts,faces,paint,.005)

def _swivel(h):
    # Recovered turntable with alternating painted teeth and sector panels.
    z=h+.089
    cyl((0,0,h),(0,0,z),1.027,'iron',40,.02)
    cyl((0,0,z),(0,0,z+.126),1.148,'steel',40,.016)
    cyl((0,0,z+.111),(0,0,z+.161),1.127,'iron',40,.008)
    for i in range(22):
        a=i*tau/22
        box((1.141*cos(a),1.141*sin(a),z+.041),(.112,.124,.101),'rust' if i%5 else 'edge',.012,(0,0,a))
        if i%2==0:
            _sector((0,0,z+.161),.725,.371,.022,a,a+.528,'steel' if i%6 else 'iron',5)
        if i%2:
            cyl((.954*cos(a),.954*sin(a),z+.174),(.954*cos(a),.954*sin(a),z+.208),.035,'edge',6)
    for i in [0,1]:
        _sector((0,0,z+.166),.971,.064,.373,1.33+i*1.013,2.316+i*1.013,'iron')
        _sector((0,0,z+.533),.958,.085,.043,1.325+i*1.013,2.318+i*1.013,'steel')
    return z+.18

def _seat(x,y,h,paint):
    cyl((x,y,h),(x,y,h+.439),.051,'iron')
    cyl((x,y,h),(x,y,h+.055),.156,'steel')
    box((x,y,h+.461),(.363,.411,.116),'leather',.049)
    for s in [-1,1]:
        beam((x-.091,y+s*.126,h+.398),(x-.227,y+s*.126,h+.877),.037,.038,paint)
    box((x-.207,y,h+.794),(.08,.381,.251),'cloth',.038,(0,-.15,0))

def _links(y,z):
    # Worn brass tiles on a dark ribbon.
    pts=[]
    for j in range(13):
        t=j/12
        pts.append(Vector((-.223-.389*t,y-.194*sin(t*pi),z-.228*sin(pi*t)-t*.247)))
    ribbon=wire(pts,.039,'tar')
    ribbon.data.resolution_u=2
    ribbon.data.bevel_resolution=0
    for i,p in enumerate(pts):
        a=(pts[min(i+1,12)]-pts[max(i-1,0)]).normalized().cross(_Y)
        beam(p-a*.074,p+a*.084,.044,.048,'brass' if i%4 else 'copper',.003)
    box((-.691,y+.027,z-.374),(.308,.246,.332),'green',.027)
    box((-.691,y+.027,z-.207),(.336,.277,.052),'steel')
    box((-.699,y-.116,z-.285),(.062,.022,.105),'iron')

def _rat_head(k):
    # Solid graphic castings. The horizontal profile stays deliberately low
    # in contrast with Cloudburst's long, rising silhouette.
    big=k==1
    base=.8 if big else .739
    cyl((0,0,0),(0,0,.116),.401,'steel',24)
    cyl((0,0,.097),(0,0,.184),.344,'rust',24)
    cyl((0,0,.166),(0,0,base),.175,'iron',18,.014,.119)
    for s in [-1,1]:
        beam((.175,s*.163,.172),(-.014,s*.193,.878),.063,.094,'steel')
        beam((-.221,s*.168,.146),(-.048,s*.181,.681),.057,.08,'rust')
    z=.926 if big else .952
    box((-.091,0,z),(.963,.364,.281),'iron',.043)
    box((-.137,0,z+.144),(.821,.351,.094),'steel',.018)
    box((-.174,0,z+.211),(.488,.178,.052),'steel',.012)
    box((-.09,0,z+.24),(.133,.152,.027),'cream',.003)
    for s in [-1,1]:
        y=.189*s
        profile=[(-.473,z-.093),(-.227,z-.174),(.257,z-.154),(.374,z+.078),(.27,z+.144),(-.355,z+.147)]
        _plate(profile,y,.041,'steel' if s==1 else 'iron')
        for x in [-.352,.244]:
            cyl((x,y,z+.039),(x,y+s*.04,z+.039),.029,'edge',6)
    _fleck(-.076,-.211,z,.632,.241,'rust')
    for i in [-1,1]:
        cyl((-.16,.2*i,z+.035),(-.16,.287*i,z+.035),.031,'iron',8)
        cyl((-.201,.287*i,z+.035),(-.083,.287*i,z+.035),.037,'wood',9)
        box((.103,.216*i,z+.086),(.291,.028,.056),'oxide')
        for j in range(3):
            cyl((.009+j*.09,.223*i,z+.086),(.009+j*.09,.241*i,z+.086),.014,'edge',6)
    box((-.077,0,z-.207),(.266,.154,.11),'steel',.016)
    box((-.077,0,z-.263),(.202,.119,.014),'tar',.002)
    for t in [-.131,-.041,.049]:
        box((t,-.215,z+.02),(.033,.012,.148),'cream',.002,(0,.361,0))
    if big:
        cyl((.174,0,z),(.541,0,z),.224,'iron',12)
        cyl((.231,0,z),(.477,0,z),.231,'steel',12)
        drum_start=len(bpy.context.scene.collection.objects)
        for i in range(5):
            a=i*tau/5+.27
            off=Vector((0,.128*cos(a),.128*sin(a)))
            cyl(Vector((.454,0,z))+off,Vector((1.622,0,z))+off,.047,'steel',12)
            cyl(Vector((1.549,0,z))+off,Vector((1.637,0,z))+off,.053,'iron',12)
            cyl(Vector((1.634,0,z))+off,Vector((1.641,0,z))+off,.035,'tar',12,.001)
        for x,c in [(.597,'iron'),(.92,'steel'),(1.411,'iron')]:
            cyl((x,0,z),(x+.082,0,z),.184,c,16)
            ring((x+.074,0,z),_X,.182,.012,'edge')
        for ob in bpy.context.scene.collection.objects[drum_start:]:ob['rotor']=True
        # The spare drum was visually competing with the carrier. Give
        # this edition a narrow battered lock box and crossed seams.
        box((-.358,-.17,z-.018),(.51,.164,.244),'steel',.017)
        box((-.358,-.17,z+.098),(.522,.167,.039),'iron',.007)
        for x in [-.514,-.23]:
            box((x,-.257,z-.012),(.04,.022,.236),'rust')
            cyl((x,-.263,z+.011),(x,-.287,z+.011),.026,'edge',6)
    else:
        L=1.401 if k==0 else 1.26
        cyl((.345,0,z),(.643,0,z),.098,'iron')
        cyl((.604,0,z),(L,0,z),.054,'steel')
        cyl((.641,0,z),(L-.149,0,z),.082,'iron',14)
        for j in range(5):
            x=.722+j*(L-.945)*.24
            for side in [-1,1]:
                cyl((x,.069*side,z),(x,.085*side,z),.029,'tar',8,.001)
            cyl((x,0,z+.066),(x,0,z+.084),.027,'tar',10,.001)
        for x,c in [(.413,'oxide'),(.555,'edge'),(.671,'iron')]:
            cyl((x,0,z),(x+.051,0,z),.106 if x<.6 else .071,c)
        cyl((L-.121,0,z),(L+.052,0,z),.079,'iron')
        cyl((L+.041,0,z),(L+.067,0,z),.085,'edge')
        cyl((L+.067,0,z),(L+.07,0,z),.056,'tar',16,.001)
        if k==2:_links(-.258,z)
        else:
            box((-.314,-.277,z-.14),(.286,.172,.293),'green',.019)
            box((-.314,-.278,z+.014),(.303,.181,.043),'edge')
    wire([(-.484,.1,z-.04),(-.614,.21,.632),(-.449,.28,.247),(-.341,.134,.083)],.022,'rubber')

def _rag(p,w,h,paint,phase):
    q=Vector(p)
    v=[];f=[]
    for j in range(13):
        for i in range(5):
            u=j/12
            t=i/4
            v.append(q+Vector((w*u,-.098*u+.077*sin(8*u+phase)*u,.061*u*sin(11*u+phase+t)-.115*u**1.7-h*t*(1.-.211*u**7))))
            if j and i:
                k=j*5+i
                f.append((k-6,k-5,k,k-1))
    mesh(v,f,paint,smooth=True)
    wire(v[::5],.009,'twine')

def _apron(x,y,z,w,h,paint):
    profile=[(x+w*a,z+h*b) for a,b in [(-.5,-.38),(-.34,-.5),(.47,-.5),(.5,.319),(.428,.463),(-.391,.5),(-.5,.34)]]
    _plate(profile,y,.057,paint)
    beam((profile[4][0],y,profile[4][1]),(profile[5][0],y,profile[5][1]),.081,.037,'steel')
    _fleck(x,y-.029,z,w*.88,h*.901,'rust')
    for s in [-1,1]:
        for v in [-1,1]:
            t=(x+w*.393*s,y-.024,z+h*.301*v)
            cyl(t,Vector(t)-_Y*.029,.024,'edge',6,.002)

def ratchet(k):
    rng=Random(991+k)
    h=[1.25,1.49,1.779][k]
    w,d=_deck(k,h)
    _rails(w,d,h,'iron')
    if k==0:
        # The first watch is still all timber and sandbags. One short
        # corrugated sheet blocks the low western sun over the stores.
        sheet(-w+.068,.497,h+.416,1.012,.734,'teal',pi*.5)
        _tin((-.681,.559,h),'green')
        _seat(-.611,-.108,h,'iron')
        for j in range(2):
            for i in range(2):
                bag(-.166+i*.918+j*.104,-d+.204+.056*j,h+.136+.232*j,rng.uniform(-.081,.09),rng)
        bag(.99,.119,h+.136,pi/2+.122,rng)
        bag(.966,.626,h+.323,pi/2-.031,rng)
        _badge(.383,-d-.056,h+.034,.829)
        group(lambda:_rat_head(k),(.284,.026,h),-.219)
    elif k==1:
        z=_swivel(h)
        group(lambda:_rat_head(k),(.136,-.01,z),-.131)
        _seat(-.598,.035,z,'oxide')
        # Two low cutouts leave the warped circular casting visible.
        _apron(.739,-d-.012,h+.327,.989,.733,'oxide')
        _apron(-.151,-d+.004,h+.228,.739,.574,'iron')
        _badge(.697,-d-.07,h+.318,.807)
        group(lambda:_apron(.043,0,h+.281,1.679,.622,'red'),(w-.028,-.067,0),pi/2)
        # Top profile of the folded side screens.
        for i in [-1,1]:
            _apron(.09,i*.812,h+.644,1.184,.913,'steel')
    else:
        # Offset balconies with clear space between their silhouettes.
        box((-.286,.571,h+.238),(1.881,.872,.418),'timber',.019)
        for i in range(6):
            box((-.286,.237+i*.141,h+.479),(1.926+rng.uniform(-.034,.01),.134,.079),rng.choice(['wood','pine']))
        for x in [-1.137,.561]:
            box((x,.523,h+.251),(.094,.83,.452),'iron')
            beam((x,.183,h+.139),(x,.991,h+.5),.067,.071,'rust')
        group(lambda:_rat_head(k),(.451,-.357,h),-.324)
        group(lambda:_rat_head(k),(-.182,.589,h+.519),.112)
        _seat(-.606,-.369,h,'iron')
        _seat(-.932,.589,h+.519,'rust')
        _apron(.071,-d,h+.275,1.071,.756,'oxide')
        _apron(.934,-d+.024,h+.284,.629,.564,'rust')
        _badge(.117,-d-.058,h+.273,.818)
        for s in [-1,1]:
            group(lambda:_apron(0,0,h+.357,1.128,.739,'red' if s>0 else 'rust'),(s*(w-.034),-.487 if s>0 else .607,0),s*pi*.5)
        bag(.787,.624,h+.131,.917,rng)
        box((.964,-d-.021,h+.212),(.302,.062,.198),'cream')
        label('II',(.963,-d-.057,h+.211),.196,'ink')
        cyl((-1.16,.986,h),(-1.241,.931,h+2.048),.042,'steel')
        _rag((-1.238,.933,h+1.987),.596,.209,'red',1.1)
        _rag((-1.223,.941,h+1.714),.463,.121,'cream',.4)

def _rail_base(k):
    # Diverging sleepers and iron outriggers on separate sandstone piers.
    a=.95 if k==0 else 1.087
    r=Random(634+k)
    h=.424 if k==0 else .818
    for j in range(5):
        y=(j-2)*.483
        box((r.uniform(-.119,.04),y,.088),(2.306+r.uniform(-.136,.151),.222,.163),'timber',.014,(.012,0,r.uniform(-.026,.04)))
    for s in [-1,1]:
        for q in [-1,1]:
            f=Vector((a*s,.973*q,.142))
            b=Vector((.379*s,.309*q,h-.053))
            box(f,(.548,.464,.255),'concrete',.042,(0,.01,r.uniform(-.091,.081)))
            box(f+_Z*.135,(.351,.31,.067),'iron')
            beam(f+_Z*.131,b,.207,.128,'steel')
            beam(f+_Z*.17,b+_Z*.067,.206,.061,'blue')
            for t in [-1,1]:
                v=f+_Z*.17+_X*.119*t
                cyl(v,v+_Z*.043,.033,'edge',6)
        x=.742*s
        for z,w,t,c in [(.189,.158,.054,'iron'),(.251,.076,.119,'rust'),(.318,.118,.056,'edge')]:
            box((x,0,z),(w,2.409,t),c,.007)
    if k==1:
        for x in [-.655,.661]:
            for y in [-.644,.651]:
                beam((x,y,.288),(x,y,h),.122,.107,'steel')
        cyl((0,0,.219),(0,0,h),.483,'valve',18,.024,.605)
        _sector((0,0,.303),.526,.062,.368,4.07,5.351,'iron',8)
        for i in range(3):
            _sector((0,0,.34+i*.103),.592,.028,.032,4.273,5.123,'edge',9)
        cyl((0,0,h-.131),(0,0,h),1.245,'iron',12,.022)
        for i in range(12):
            t=i*tau/12
            _sector((0,0,h-.012),.819,.391,.062,t+.014,t+.498,'blue' if i%4 else 'steel',3)
        _steps(-.294,-1.155,h,True)
    else:
        cyl((0,0,.145),(0,0,h),.659,'iron',12,.022,.596)
        box((-.074,.146,h-.049),(2.176,1.531,.086),'steel',.033)
        box((-1.108,.084,h-.088),(.383,1.262,.131),'blue')
        for i in range(4):
            box((-1.083,-.352+i*.228,h-.008),(.369,.046,.023),'edge')
    return h

def _crest(x,y,z,w):
    # The three cloud marks are visible from above as well as from the road.
    for j in range(3):
        a=Vector((x-w*.276,y-.145*j,z))
        b=Vector((x,y+.133-.145*j,z))
        c=Vector((x+w*.276,y-.145*j,z))
        beam(a,b,.059,.012,'cream',.002)
        beam(b,c,.059,.012,'cream',.002)

def _cloud_hub(h,k):
    # Painted station casting and amber warning sectors.
    for z,depth,r,mat in [(0,.109,.796,'iron'),(.104,.08,.767,'steel'),(.18,.19,.604,'blue'),(.339,.069,.642,'iron')]:
        cyl((0,0,h+z),(0,0,h+z+depth),r,mat,28,.014)
    for i in range(15):
        t=i*tau/15
        a=Vector((.696*cos(t),.696*sin(t),h+.174))
        cyl(a,a+_Z*.041,.032,'iron',6)
    for i in range(3):
        _sector((0,0,h+.208),.604,.013,.099,4.635+i*.21,4.753+i*.21,'cream',4)
    # A shallow V repeated in the signal post trim.
    for s in [-1,1]:
        u=Vector((0,s*.373,h+.344))
        v=Vector((.062,s*.463,h+.994))
        beam(u-_X*.284,v,.111,.151,'steel')
        beam(u+_X*.272,v,.171,.136,'blue')
        beam(u-_X*.284,v-_Z*.311,.056,.076,'rust')
    cyl((.048,-.483,h+.856),(.048,.483,h+.856),.246,'iron',16)
    # Curved ribbon apron follows the turntable, exposing the gear around it.
    _sector((0,0,h+.028),.76,.063,.183,.137,1.931,'rust',13)
    _sector((0,0,h+.032),.781,.056,.213,3.789,5.842,'blue',15)
    for i in range(3):
        _sector((0,0,h+.059),.837,.017,.158,5.104+i*.149,5.179+i*.149,'cream',3)

def _blue_side(y,z,s):
    a=[(-.436,z+.083),(-.397,z-.207),(-.091,z-.428),(.293,z-.427),
       (.548,z+.104),(.171,z+.489),(-.256,z+.381)]
    _plate(a,y,.094,'blue',.02)
    _plate([(-.372,z-.166),(-.295,z-.247),(.268,z+.303),(.184,z+.39)],y+s*.051,.009,'cream',.001)
    for j in [1,2,3,4,5,6]:
        q=Vector((a[j][0]*.871,y,(a[j][1]-z)*.88+z))
        cyl(q,q+_Y*s*.071,.024,'edge',6)
    for i in range(4):
        box((-.162+i*.066,y+s*.065,z+.05),(.048,.068,.323),'steel' if i else 'rust',.006,(0,-.22,0))

def _reed(p,v,L,i,k):
    # Stylised blunt silhouette pieces with dark, flat painted end caps.
    axis=Vector(v).normalized()
    q=Vector(p)
    def part(a,b,r,c):
        cyl(q+axis*a*L,q+axis*b*L,r,c,14,.005)
    w=.092 if k==0 else (.073 if k==1 else .078)
    part(-.226,.149,w*1.89,'iron')
    part(.11,.408,w*1.57,'blue' if i%3 else 'steel')
    part(.356,.997,w,'iron')
    part(.401,.451,w*1.406,'edge')
    part(.733,.807,w*1.112,'cream')
    part(.806,.903,w*1.08,'steel')
    part(.903,.997,w*1.31,'blue' if k!=1 else 'iron')
    part(.992,1.,w*1.332,'silver')
    part(1.,1.002,w*.981,'tar')

def _cloud(k,h):
    z=h+.987
    # Open silhouette around the paired skyward booms, with a
    # narrow salvaged binocular bridge and worn observation perch.
    # A cantilever bench rides on the same pivot as the optics.
    for side in [-1,1]:
        a=Vector((-.80,.151*side,h+.454))
        b=Vector((-.29,.34*side,h+.632))
        beam(a,b,.069,.113,'steel')
        beam(a+_X*.086,b-_Z*.307,.044,.061,'rust')
        cyl(a+_X*.134-_Y*.034,a+_X*.134+_Y*.034,.079,'iron',12)
        beam(a-_X*.073,a-_X*.162+_Z*.323,.042,.064,'iron')
        beam(b-_Z*.249,b+_X*.177-_Z*.249,.181,.096,'steel')
    box((-.748,0,h+.521),(.441,.437,.103),'leather',.043)
    box((-.915,0,h+.744),(.132,.481,.265),'leather',.042,(0,-.21,0))
    box((-.962,0,h+.748),(.059,.495,.194),'steel',.018,(0,-.21,0))
    ring((-.316,-.184,z+.581),(1,0,1),.194,.018,'brass',24)
    beam((-.316,-.184,z+.389),(-.239,-.164,z+.162),.038,.032,'steel')
    width=[.926,1.192,1.298][k]
    box((-.069,.0,z),(.621,width,.502),'iron',.044,(0,-.622,0))
    box((-.206,0,z+.218),(.511,width-.082,.097),'blue',.019,(0,-.622,0))
    box((-.228,0,z+.28),(.121,width-.087,.018),'cream',.006,(0,-.622,0))
    for s in [-1,1]:
        _blue_side(width*.504*s,z,s)
    if k==0:
        for j,t in enumerate([-.216,.216]):
            _reed((.048,t,z+.045),(.726,.017,.754),1.572,j,k)
        for off in [.361,.604]:
            beam((off,-.289,z+off), (off,.289,z+off),.074,.075,'steel')
    elif k==1:
        # Two deeper lifts with a stagger between the outer and inner pair.
        for j in range(4):
            y=(j-1.5)*.263
            q=Vector((.038,y,z+.064))
            if j in [1,2]:q+=Vector((-.139,0,.157))
            _reed(q,(.612,y*.132,.771),1.734,j,k)
        beam((.277,-.563,z+.478),(.277,.563,z+.478),.095,.101,'iron')
        for s in [-1,1]:
            beam((.084,s*.524,z+.185),(.584,s*.472,z+.693),.086,.069,'ochre')
    else:
        # Separated rays lean across the front of the roof. The spacing
        # stays legible in the steeper play-camera projection.
        for j in range(5):
            t=(j-2)*.5
            q=(.084+.183*t,(j-2)*.231,z+.077)
            _reed(q,(.417+.311*t,t*.58-.067,.914-.139*t*t),1.372-.059*t*t,j,k)
        for j in range(4):
            a=(j-2)*.5;b=a+.5
            def pos(t):return (.324+.366*t,.76*t-.037,z+.54-.114*t*t)
            beam(pos(a),pos(b),.057,.061,'steel')
    for s in [-1,1]:
        wire([(-.219,s*width*.391,z-.073),(-.498,s*.533,z-.372),(-.681,s*.269,h+.226),(-.446,.066,h+.12)],.029,'tar')
    box((-.367,0,z-.081),(.123,.524,.351),'steel',.019,(0,-.318,0))
    for i in range(4):
        a=Vector((-.469,-.198,z+.011-i*.052))
        beam(a,a+_Y*.39,.021,.036,'iron')

def _spotter(h):
    # The former platform clock housing has two glossy, unequal panes.
    base=Vector((-.912,.445,h))
    foot=Vector((-.914,.473,h+1.66))
    for j in [-1,1]:
        beam(base+_Y*.225*j,foot,.084,.091,'steel')
    cyl(base,base+_Z*.217,.164,'rust')
    cyl(foot-_Z*.235,foot+_Z*.063,.087,'iron',12)
    def head():
        box((0,0,.081),(.593,.369,.37),'ochre',.043,(0,-.249,0))
        box((-.016,.0,.277),(.707,.412,.065),'cream',.017,(0,-.249,0))
        box((-.011,-.191,.09),(.274,.031,.167),'oxide',.011,(0,-.249,0))
        label('6',(-.029,-.209,.09),.149,'white',(pi/2,-.24,0))
        for y,r in [(-.086,.073),(.079,.052)]:
            a=Vector((.281,y,.163))
            b=a+Vector((.106,0,.031))
            cyl(a,b,r+.016,'iron')
            cyl(b,b+Vector((.012,0,.003)),r,'glass')
            ring(b,(1,0,.26),r,.011,'edge')
    group(head,foot,-.423)
    wire([foot-_Z*.14,base+Vector((-.126,-.16,.619)),base+Vector((-.143,.146,.24)),base+_Z*.16],.019,'tar')
    cyl(foot-_X*.189,foot+Vector((-.268,.051,.843)),.016,'steel',8)
    ball(foot+Vector((-.268,.051,.843)),.041,'red')

def flak(k):
    if k==2:
        h=1.543
        w,d=_deck(k,h,True)
        _rails(w,d,h,'cream',.878)
        # Open signal platform, side basket and tracking screen.
        _apron(.302,-d-.017,h+.187,1.41,.598,'blue')
        _badge(.202,-d-.077,h+.194,.891,True)
        for x in [.777,.899]:
            box((x,-d-.06,h+.198),(.047,.021,.298),'cream',.002,(0,.214,0))
        _tin((.793,.77,h),'blue')
        a=Vector((-.966,.615,h))
        b=Vector((-1.041,.523,h+1.678))
        for x,y in [(-.189,-.191),(.172,-.158),(.183,.264)]:
            beam(a+Vector((x,y,0)),b,.058,.047,'iron')
        cyl(a,b,.051,'steel')
        cyl(b-_Z*.152,b+_Z*.112,.116,'blue')
        ring(b-_Z*.077,_Z,.126,.027,'ochre')
        dish(*b,.618)
        wire([b,a+Vector((-.023,-.281,.801)),a+Vector((-.149,-.179,.257)),a],.021,'tar')
        _lamp((1.202,.917,h+1.272),(1.26,.934,h+.511))
        _crest(.327,-.763,h+.017,.603)
    else:
        h=_rail_base(k)
        if k==0:
            _apron(.113,-.771,h+.022,1.232,.46,'blue')
            _badge(.031,-.834,h+.071,.779,True)
            _tin((-.776,.766,h),'green')
            _lamp((-.894,.667,h+.888),(-.831,.664,h+.297))
            for j in range(3):
                x=-.993+j*.108
                box((x,-.68,h+.014),(.041,.189,.017),'cream',.002,(0,0,-.189))
        else:
            _spotter(h)
            for i in range(3):
                a=1.186+i*.619
                p=Vector((1.156*cos(a),1.156*sin(a),h+.019))
                cyl(p,p+_Z*.784,.036,'iron')
            for z in [.353,.79]:
                _sector((0,0,h+z),1.132,.051,.043,1.19,2.421,'cream' if z>.51 else 'steel',15)
            _apron(.524,-.948,h+.123,.909,.486,'blue')
            _badge(.563,-1.011,h+.142,.73,True)
            _tin((.478,-.713,.007),'green')
    _cloud_hub(h,k)
    group(lambda:_cloud(k,h),angle=-.271 if k!=2 else -.304)
