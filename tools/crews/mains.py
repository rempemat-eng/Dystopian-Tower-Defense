"""Deadwater · enamel and pitch. Static miniature studies for the crew board."""
from yardkit import *
from random import Random

X,Y,Z=Vector((1,0,0)),Vector((0,1,0)),Vector((0,0,1))

def _frame(axis):
    d=Vector(axis).normalized()
    u=(Z if abs(d.z)<.9 else X).cross(d).normalized()
    return d,u,d.cross(u)

def _skin(rows,paint,bevel=.0,smooth=True,close=False):
    n=len(rows[0])
    v=[tuple(q) for row in rows for q in row]
    f=[]
    for j in range(len(rows)-1):
        for i in range(n if close else n-1):
            a=j*n+i
            b=j*n+(i+1)%n
            f.append((a,b,b+n,a+n))
    mesh(v,f,paint,bevel,smooth)

def _bolts(center,normal,r,count,paint='edge',size=.025):
    # One batch of oxidation-darkened hex heads.
    d,u,v=_frame(normal)
    c=Vector(center)
    vert,faces=[],[]
    for i in range(count):
        a=(i+.5)*tau/count
        base=c+r*(cos(a)*u+sin(a)*v)
        index=len(vert)
        for h in [-.42,.82]:
            for j in range(6):
                t=j*tau/6+a
                vert.append(tuple(base+size*(u*cos(t)+v*sin(t)+h*d)))
        faces.append(tuple(index+6+j for j in range(6)))
        for j in range(6):
            h=index+j
            k=index+(j+1)%6
            faces.append((h,k,k+6,h+6))
    mesh(vert,faces,paint,.002)

def _worn(a,b,r,seed,scale=1.):
    a,b=Vector(a),Vector(b)
    d,u,v=_frame(b-a)
    rng=Random(seed)
    span=(b-a).length
    for m in ('rust','iron','steel'):
        vert,faces=[],[]
        for j in range(round(27*scale)):
            t=rng.random()*tau
            z=rng.uniform(.025,span-.025)
            h=min(rng.uniform(.01,.078),z,span-z)
            w=rng.uniform(.006,.032)/r
            if j%4==0:w*=1.83
            f=[]
            for k in range(9):
                p=k*tau/9
                q=t+w*cos(p)*rng.uniform(.49,1.23)
                offset=h*sin(p)*rng.uniform(.56,1.)
                f.append(len(vert))
                vert.append(tuple(a+d*(z+offset)+(r+.003)*(u*cos(q)+v*sin(q))))
            faces.append(tuple(f))
        mesh(vert,faces,m)

def _badge(x,y,z,text,paint):
    box((x,y,z),(1.123,.047,.349),'iron',.014)
    box((x,y-.027,z),(1.086,.024,.319),paint,.011)
    label(text,(x,y-.044,z),.235,'white')
    for dx in [-.489,.489]:
        for dz in [-.108,.108]:
            cyl((x+dx,y-.046,z+dz),(x+dx,y-.063,z+dz),.016,'edge',6,.001)

def _steps(x,y,h):
    for s in [-1,1]:
        p=x+s*.266
        beam((p,y-.377,.032),(p,y+.017,h+.14),.069,.062,'steel')
        wire([(p,y-.056,h-.088),(p,y-.112,h+.279),(p,y-.115,h+.59),(p,y+.065,h+.612),(p,y+.073,h+.011)],.023,'ochre')
    for i in range(1,round(h/.263)+1):
        t=i/round(h/.263)
        z=t*h
        dy=y-.381+.39*z/(h+.14)
        box((x,dy,z),(.597,.127,.046),'wood',.007)
        box((x,dy-.068,z),(.58,.014,.024),'edge',.002)

def _yardskin(rng,water=False):
    # Old ties lie across a spalled rectangular maintenance pad.
    for i in range(10):
        x=(i%5-2)*.59+rng.uniform(-.029,.029)
        y=(i//5-.5)*1.064+rng.uniform(-.034,.034)
        box((x,y,.051),(.603+rng.uniform(-.06,.048),1.09+rng.uniform(-.089,.054),.123),rng.choice(['concrete','rock','concrete','stone']),.042,(rng.uniform(-.024,.026),.012,rng.uniform(-.024,.021)))
    for i in range(20):
        x=rng.uniform(-1.49,1.4)
        y=rng.choice([-1.,1.])*rng.uniform(1.02,1.37)
        if x<-.35 and y<0:continue
        r=rng.uniform(.037,.158)
        box((x,y,r*.201),(1.37*r,r*.83,r*.564),rng.choice(['stone','rock','concrete','mud']),.019,(rng.uniform(-.34,.21),.187,rng.random()*pi))
    if water:
        for s in [-1,1]:
            box((s*.932,0,.186),(.304,2.247,.179),'timber',.024,(0,0,.018*s))
            for q in [-.93,.952]:
                cyl((s*.93,q,.262),(s*.93,q,.314),.042,'iron',6)

def _deck(h,k):
    rng=Random(229+k)
    depth=1.19 if k==1 else .969
    for x in [-1.129,.867]:
        for s in [-1,1]:
            y=depth*s*.814
            box((x,y,.18),(.376,.343,.179),'stone',.043)
            box((x,y,h*.51),(.167,.183,h-.234),'timber',.019)
            box((x,y,.319),(.202,.205,.134),'iron')
            beam((x,y,.371),(x,y*.181,h-.17),.079,.113,'wood')
            beam((x,y,.371),(x*.41,y,h-.17),.083,.092,'pine')
            if y<0:
                for z in (.324,h-.171):
                    cyl((x,y-.082,z),(x,y-.117,z),.035,'edge',6)
        box((x,0,h-.201),(.158,depth*2+.131,.247),'wood',.016)
    for y in [-depth,depth]:
        box((-.09,y,h-.176),(2.79,.119,.218),'rust',.016)
        for z in (h-.274,h-.083):
            box((-.081,y,z),(2.815,.177,.027),'iron',.004)
    for i in range(15):
        x=(i-7)*.18-.085
        box((x,0,h-.057),(.177,depth*2+rng.uniform(.0,.137),.116),rng.choice(['wood','timber','wood','pine']),.009,(0,rng.uniform(-.022,.021),rng.uniform(-.012,.012)))
    # The western stair used to open straight into the second tank.
    # Keep the operator's walk on the clear side of the catch pan.
    group(lambda:_steps(0.,0.,h),(1.266,-.429,0),pi/2)
    # Enclose the timber staging with the folded steel drip cabinet
    # and low return sump of a retired pavement cart.
    box((-.091,0,.217),(2.519,depth*1.766,.229),'iron',.039)
    box((-.815,0,h*.514),(.773,depth*1.691,h-.389),'valve',.027)
    for side in [-1,1]:
        x=-.611+side*.413
        box((x,-depth+.059,h*.483),(.794,.112,h-.35),'blue',.036)
        box((x,-depth-.004,h*.475),(.66,.039,h-.512),'valve',.009)
        box((x+.223*side,-depth-.031,h*.526),(.032,.066,.209),'edge',.006)
        for k_ in range(3):
            box((x,-depth-.033,.327+.073*k_),(.338,.064,.037),'iron',.004,(.144,0.,0.))
    for j in [-1,1]:
        box((.88,.503*j,h*.522),(.146,.735,h-.418),'blue',.018)
        box((.964,.503*j,h*.503),(.049,.549,h-.541),'steel',.011)
    box((-.063,-depth+.023,.207),(2.591,.126,.11),'iron',.014)
    box((-.989,-depth+.011,.233),(.517,.131,.071),'ochre',.009)
    # A narrow salvage panel fills only one bay.
    box((.294,-depth+.125,h*.509),(1.053,.046,h-.429),'char')
    for j in range(10):
        x=-.188+j*.109
        box((x,-depth+.081,h*.509),(.102,.042,h-.466),rng.choice(['steel','rust','iron','oxide']),.008,(0,.019,.035))
    _badge(.399,-depth-.071,h-.334,'DP  P-02','ochre')
    for t in (-1.341,-.134,1.111):
        cyl((t,depth-.069,h),(t,depth-.069,h+.849),.031,'iron',10)
    for z in [.413,.819]:
        wire([(-1.341,depth-.069,h+z),(-.133,depth-.102,h+z-.037),(1.111,depth-.069,h+z+.004)],.024,'steel')
    if k==2:
        for s in [-1,1]:
            beam((s*.795,-.752,h-.222),(s*1.507,-1.304,.101),.113,.136,'steel')
            box((s*1.507,-1.304,.079),(.321,.354,.138),'iron')
    if k==1:
        for s in [-1,1]:
            y=s*1.32
            box((.365,y,h-.043),(1.479,.491,.126),'iron',.03)
            for i in range(7):
                box((-.22+i*.19,y,h+.028),(.153,.456,.022),'steel')
            for x in [-.204,.913]:
                beam((x,s*.763,.283),(x,y,h-.081),.082,.102,'rust')

def _pot(c,h,r,seed):
    c=Vector(c)
    top=c+Z*h
    cyl(c,top,r,'#a67432',36,.031)
    _worn(c,top,r,seed)
    ball(top,(r,r,r*.533),'ochre',n=36)
    cyl(c+Z*h*.736,c+Z*h*.805,r+.006,'cream',28,.003)
    for t in [.042,.279,.852,.982]:
        at=c+Z*h*t
        cyl(at-Z*.037,at+Z*.037,r+.019,'iron' if t<.97 else 'rust',36)
        ring(at+Z*.029,Z,r+.016,.009,'steel',36)
    ring(top+Z*r*.469,Z,r*.449,.034,'iron')
    cyl(top+Z*r*.435,top+Z*r*.549,r*.387,'steel',24)
    _bolts(top+Z*r*.551,Z,r*.318,7,'iron',.019)
    # Old depot stencil cut into the broad amber enamel.
    p=c-Y*(r+.005)+Z*h*.561
    label('02',p,.283,'cream')
    for z in [-.163,.163]:
        box(p+Z*z,(.187,.009,.021),'cream',.002)
    for side in [-1,1]:
        x=r*.67*side
        beam(c+X*x+Z*.211,c+X*x*1.56+Z*.043,.087,.136,'iron')

def _shroud(root,axis,r,span,spotted):
    d,u,v=_frame(axis)
    c=Vector(root)
    # Deeply folded, soot-black half-shell over a reclaimed casting.
    # Long shadows between overlapping cheeks keep the silhouette open.
    for side in [-1,1]:
        profile=[(-.384,.792),(-.278,.971),(-.242,1.),(.096,1.03),(.139,1.05),(.33,.977),(.347,1.005)]
        def point(t,p,k=1.):
            q=side*(.106+p*1.947)
            return c+d*t*span+r*k*(u*sin(q)+v*cos(q))
        rows=[]
        for t,k in profile:
            rows.append([point(t,j/21,k) for j in range(22)])
        _skin(rows if side<0 else list(reversed(rows)),'char')
        wire([point(.348,i/12,1.012) for i in range(13)],.019,'iron').data.resolution_u=2
        for t in [-.236,.131]:
            wire([point(t,i/12,1.042) for i in range(13)],.018,'steel').data.resolution_u=2
        for j in range(4):
            t=.117-j*.079
            beam(point(t,.571,1.075),point(t-.057,.726,1.075),.052,.021,'ochre')
        if spotted:
            for j in range(6):
                t=-.219+j*.084
                p=point(t,.919,1.057)
                a=(u*side*.933-v*.361).normalized()
                cyl(p-a*.011,p+a*.008,.033,'tar',12,.003)
                ring(p+a*.008,a,.032,.006,'rust',12)

def _silhouette(root,dx,mode):
    c,d=Vector(root),Vector(dx)
    n,u,v=_frame(d)
    broad=mode==1
    r=(.096,.092,.081)[mode]
    cyl(c-.307*n,c+.313*n,r*1.34,'iron',20,.021)
    _shroud(c,n,.141,.52,False)
    chin=c+d*.39-v*.154
    beam(c+n*.127,chin,.052,.077,'steel')
    cyl(chin-u*.094,chin+u*.107,.051,'brass',12)
    ring(chin+u*.124,u,.087,.014,'rust',14)
    beam(chin+u*.124-v*.085,chin+u*.124+v*.085,.021,.022,'oxide')
    wire([c-n*.213-v*.094,c-v*.338,chin-v*.07,c+d*.81-v*.108,c+d*.954-v*.079],.027,'rubber')
    beam(c+d*.86-v*.069,c+d*.995-v*.068,.032,.037,'brass')
    cyl(c+d*.992-v*.069,c+d*1.018-v*.069,.022,'amber',9)
    a=c+n*.173
    z=c+d
    cyl(a,z,r,'char',26,.009,r*(.91 if broad else .75))
    for t in (.38,.79):
        p=c+d*t
        cyl(p-n*.035,p+n*.035,r*(1.30 if broad else 1.11),'rust',26)
        ring(p+n*.016,n,r*(1.314 if broad else 1.12),.011,'iron')
    if mode==2:
        p=c+d*.588
        cyl(p-n*.112,p+n*.112,r*1.091,'steel',24)
        for side in [-1,1]:
            beam(p+u*.157*side,z+u*.121*side,.025,.028,'iron')
        wire([c-u*.287-v*.252,c+n*.436-u*.206-v*.165,z-n*.41-u*.188-v*.101,z-n*.141-u*.105-v*.066],.029,'brass')
    # A narrow soot-dark end with a low ochre spine. Leave clear air
    # between the short, asymmetrical cheek plates in profile.
    cyl(z-.212*n,z+.104*n,r*.72,'iron',18,.008,r*.49)
    ring(z+.105*n,n,r*.46,.007,'copper',16)
    cyl(z+.105*n,z+.109*n,r*.34,'tar',16)
    for side in (-1,1):
        cheek=u*(r*.84*side)
        beam(z-.373*n+cheek,z-.127*n+cheek,.043,.096,'oxide')
        beam(z-.188*n+cheek,z-.092*n+cheek,.024,.061,'rust')
        for x in (.16,.302):
            t=z-x*n+cheek
            cyl(t,t+u*.032*side,.016,'steel',8)
    beam(z-n*.425+v*.081,z-n*.223+v*.087,.052,.064,'ochre')
    ring(z-.195*n,n,r*.83,.014,'iron',16)

def fire(k=0):
    rng=Random(677+k)
    _yardskin(rng)
    h=(.974,1.193,1.422)[k]
    _deck(h,k)
    _pot((-.815,.228,h+.008),1.257,.516,337)
    if k==1:
        for post in (-1.21,-.445):
            beam((post,.27,h),(post,.27,h+1.928),.085,.075,'iron')
        box((-.816,.27,h+1.928),(1.471,1.08,.117),'steel',.026,(0,.135,0))
        _pot((-.836,-.693,h+.009),.927,.326,183)
    elif k==2:
        _pot((-.791,-.681,h+.006),1.456,.289,365)
    top=(2.314,2.557,3.218)[k]
    center=Vector((.261,-.122,top))
    cyl((.261,-.122,h),(.261,-.122,h+.163),.486,'iron',20)
    cyl((.261,-.122,h+.134),(.261,-.122,top-.281),.291,'oxide',16,.017,.202)
    _bolts((.261,-.122,h+.166),Z,.401,12)
    for side in [-1,1]:
        bottom=Vector((.248,side*.517-.122,h+.177))
        end=center+Y*side*.251
        beam(bottom,end,.136,.161,'steel')
        beam(bottom+X*.321,end,.069,.084,'rust')
        box(bottom,(.554,.219,.084),'iron')
    if k==1:
        beam((.153,-1.184,top-.311),(.153,1.247,top-.311),.256,.194,'iron')
        for s in [-1,1]:
            p=Vector((.256,.713*s,top-.013))
            beam(p-Z*.276,(.78,1.291*s,h+.111),.111,.171,'steel')
            beam(p-Z*.276,(-.021,1.28*s,h+.125),.111,.171,'iron')
            cyl(p-Z*.422,p,.167,'oxide',12)
            _silhouette(p,(1.239,.471*s-.071,.079),1)
            wire([(-.814,s*.616,h+.778),(-.251,s*1.061,h+.483),(.213,s*1.209,h+.939),p-Y*.093*s-X*.188],.063,'rubber')
    else:
        _silhouette(center,(1.786,-.334,.443) if k==2 else (1.274,-.319,.098),k)
        cyl(center-Y*.351,center+Y*.351,.199,'steel')
        cyl(center-Y*.399,center-Y*.356,.127,'rust',12)
        wire([(-.769,-.221,h+.936),(-.53,-.711,h+.317),(.207,-.744,h+.25),(.416,-.695,top-.383),center-Y*.353],.063,'rubber')
    if k==2:
        wire([(-.779,-.68,h+1.496),(-.407,-.758,top-.053),center-Y*.371+Z*.049,center+X*.444-Y*.31-Z*.12],.034,'amber')
        for j in range(7):
            z=h+.417+j*.14
            box((.26,-.359,z),(.363,.065,.066),'iron',.011)
        for side in [-1,1]:
            beam((.52*side,-.358,h+.313),(.248*side,-.358,top-.285),.067,.078,'ochre')
    # Amber pilot sight glass on the front of the enamel heat hood.
    # Deliberately solid, visible even when the equipment is idle.
    loc=center+Vector((-.014,-.412,.106))
    if k==1:loc=Vector((.252,-1.012,top+.049))
    box(loc+Y*.078,(.293,.173,.251),'iron',.033)
    cyl(loc-Y*.011,loc-Y*.041,.118,'copper',22)
    cyl(loc-Y*.034,loc-Y*.061,.094,'amber',24)
    ball(loc-Y*.06,(.068,.021,.073),'lamp')
    beam(loc-X*.11-Y*.081,loc+X*.11-Y*.081,.009,.017,'iron')
    # Apron of tar-stained steel, hammered over the old timber bay.
    for y in [-.658,-.235]:
        box((.788,y,h+.011),(.663,.076,.044),'steel',.005)
    for i in range(5):
        p=Vector((.546+.121*i,-.443,h+.044))
        box(p,(.096,.631,.032),'iron',.003)


def _casting(path,radius,paint):
    pts=[Vector(v) for v in path]
    extended=[pts[0]]+pts+[pts[-1]]
    rows=[]
    n=24
    for i in range(1,len(pts)):
        a,b,c,d=extended[i-1:i+3]
        for step in range(8 if i==len(pts)-1 else 7):
            t=step/7
            p=.5*((2*b)+(-a+c)*t+(2*a-5*b+4*c-d)*t*t+(-a+3*b-3*c+d)*t**3)
            axis=((-a+c)+2*t*(2*a-5*b+4*c-d)+3*t*t*(-a+3*b-3*c+d)).normalized()
            u=axis.cross(Y).normalized()
            v=axis.cross(u)
            rows.append([p+radius*(u*cos(j*tau/n)+v*sin(j*tau/n)) for j in range(n)])
    _skin(rows,paint,0,True,True)

def _cuff(origin,axis,r,paint='teal',bolt=True):
    p=Vector(origin)
    d=Vector(axis).normalized()
    cyl(p-d*.086,p+d*.088,r*.991,'rubber',32)
    for side in (-1,1):
        q=p+side*d*.056
        cyl(q-d*.043,q+d*.043,r,paint,32,.009)
        if bolt:_bolts(q+side*d*.045,side*d,r*.844,10,'iron' if side<0 else 'edge',.024 if r>.25 else .016)

def _wheel(p,n,r,paint='red'):
    p=Vector(p)
    d,u,v=_frame(n)
    cyl(p-.227*d,p+.092*d,.059,'brass')
    cyl(p-.046*d,p+.061*d,.093,paint,16)
    cyl(p+.059*d,p+.096*d,.053,'steel',6)
    ring(p,d,r,.031 if r>.25 else .021,paint,40)
    for j in range(6):
        t=(.42+j)*pi/3
        offset=(u*cos(t)+v*sin(t))*r
        cyl(p-.017*d,p+offset,.024 if r>.25 else .016,paint,10)
        if j==1:
            cyl(p+offset,p+offset+d*.128,.023,'iron',10)

def _dial(p,r):
    p=Vector(p)
    d=(Z*.47-Y).normalized()
    v=d.cross(X)
    cyl(p-.083*d,p+.024*d,r,'iron',30)
    ring(p+.021*d,d,r*.927,r*.081,'brass',34)
    cyl(p+.018*d,p+.028*d,r*.828,'cream',32)
    q=p+.031*d
    for i in range(13):
        t=radians(217-i*21)
        ray=(X*cos(t)+v*sin(t))*r
        cyl(q+ray*.633,q+ray*.796,.005,'oxide' if i>9 else 'ink',6,.001)
    cyl(q-(X+v)*r*.122,q+(X+v)*r*.417,.009,'red',6,.001)
    cyl(q,q+.012*d,.017,'iron',8)
