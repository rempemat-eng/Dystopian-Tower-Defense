"""Yard courier on the single-cylinder dispatch bike. All sizes in meters."""
from yardkit import *

X,Y,Z=Vector((1,0,0)),Vector((0,1,0)),Vector((0,0,1))
def signpow(a,p):
    return copysign(abs(a)**p,a)
def loft(rings,m,colors=None,wrap=False):
    # Closed profiles, right-handed with the section normal along travel.
    n=len(rings[0])
    verts=[tuple(v) for row in rings for v in row]
    faces=[]
    for i in range(len(rings)-1+int(wrap)):
        x=i*n; y=((i+1)%len(rings))*n
        for j in range(n):
            k=(j+1)%n
            faces.append((x+j,x+k,y+k,y+j))
    if not wrap:
        faces+=[tuple(reversed(range(n))), tuple(range(len(verts)-n,len(verts)))]
    obj=mesh(verts,faces,m,smooth=True)
    if colors:
        for c,bands in colors.items():
            idx=len(obj.data.materials)
            obj.data.materials.append(mat(c))
            for band in bands:
                for j in range(n):
                    obj.data.polygons[band*n+j].material_index=idx
    return obj
def form(rows,m,colors=None,p=.78,v=X,w=Y,n=24,wrinkle=0):
    loops=[]
    for i,(center,r,s) in enumerate(rows):
        ring=[]
        for j in range(n):
            a=tau*j/n
            d=1+wrinkle*(.48*sin(4*a+.6*i)+.32*cos(7*a+1.1*i)+.2*cos(2*a+i))
            ring.append(Vector(center)+d*(v*r*signpow(cos(a),p)+w*s*signpow(sin(a),p)))
        loops.append(ring)
    return loft(loops,m,colors)
def shell(rows,m,colors=None,p=.55):
    return form([((x,0,z),w,h) for x,z,w,h in rows],m,colors,p,Y,Z)
def limb(a,b,rows,m,colors=None,p=.85,wrinkle=.043):
    a=Vector(a); b=Vector(b)
    V=(b-a).normalized()
    U=Y.cross(V).normalized(); W=V.cross(U)
    return form([(a.lerp(b,t),r,r*s) for t,r,s in rows],m,colors,p,U,W,20,wrinkle)
def rim(x,r,t,b,front):
    hub=Vector((x,0,r))
    def loop(profile,m):
        loft([[hub+y*Y+rad*(sin(tau*i/64)*X+cos(tau*i/64)*Z) for y,rad in reversed(profile)] for i in range(64)],m,wrap=True)
    # Carcass with broad reinforced sidewalls
    rr=r-.012
    loop([(-b*.68,t),(-b*.94,t+.022),(-b,t+.042),(-b*.93,rr-.016),(-b*.65,rr-.004),
         (0,rr),(b*.65,rr-.004),(b*.93,rr-.016),(b,t+.042),(b*.94,t+.022),(b*.68,t)],'rubber')
    loop([(-.029,t+.005),(-.032,t),(-.025,t-.015),(-.016,t-.022),(.016,t-.022),(.025,t-.015),(.032,t),(.029,t+.005)][::-1],'steel')
    for s in [-1,1]:
        ring(hub+s*.031*Y,Y,t-.003,.005,'edge',56)
        ring(hub+s*b*.97*Y,Y,t+.031,.0025,'tar',48)
    # Interleaved shoulder lugs in one mesh
    vs=[]; fs=[]
    for i in range(38):
        for j in [-1,0,1]:
            a=tau*(i+bool(j)*.5)/38
            out=sin(a)*X+cos(a)*Z
            tang=cos(a)*X-sin(a)*Z
            center=hub+(r-.012-.009*abs(j))*out+j*b*.74*Y
            h=.39 if j else .53
            slope=j*.47
            for z,k in [(-.013,1),(.011,.88)]:
                for u,v in [(-1,-1),(1,-1),(1,1),(-1,1)]:
                    vs.append(tuple(center+k*(.016*u+.005*v*(j or (-1)**i))*tang+
                      (v*b*h*cos(slope)*k+z*sin(slope))*Y+(z*cos(slope)-v*b*h*sin(slope)*k)*out))
            start=len(vs)-8
            for f in [(0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]:
                fs.append(tuple(start+l for l in f))
    mesh(vs,fs,'#343434',bevel=.002)
    cyl(hub-Y*.055,hub+Y*.055,.045,'iron')
    for s in [-1,1]:
        cyl(hub+Y*.032*s,hub+Y*.043*s,.062,'steel',24,.003)
        for j in range(16):
            a=tau*(j*2+int(s>0))/32; d=a+(.37 if j%2 else -.37)
            cyl(hub+Y*.035*s+.052*(sin(d)*X+cos(d)*Z),hub+Y*.011*s+(t-.015)*(sin(a)*X+cos(a)*Z),.0029,'edge',6,0)
        cyl(hub+Y*.05*s,hub+Y*.127*s,.018,'steel',12,.003)
        cyl(hub+Y*.125*s,hub+Y*.134*s,.016,'edge',6,.002)
    disk=hub-Y*.055
    ring(disk,Y,.103,.012,'edge',40)
    for i in range(6):
        a=tau*i/6
        v=sin(a)*X+cos(a)*Z
        beam(disk+v*.037,disk+v*.105,.009,.022,'steel',.002)
        cyl(disk+v*.052,disk+v*.052-Y*.009,.007,'iron',8,.001)
    if front:
        box((x-.079,-.065,r+.061),(.058,.047,.091),'iron',.012,(0,-.46,0))
    else:
        for i in [-1,1]:
            beam((x,-.06,r+i*.108),(-.17,-.099,.465+i*.046),.015,.013,'iron',.003)

def frame():
    rim(-.738,.338,.229,.066,False)
    rim(.738,.357,.267,.051,True)
    for s in [-1,1]:
        y=s*.085
        beam((-.752,y,.336),(-.165,y,.463),.046,.066,'steel')
        beam((-.64,y,.38),(-.265,y,.548),.031,.03,'iron')
        cyl((-.173,.072*s,.463),(-.173,.125*s,.463),.042,'edge')
        for a,b in [
          ((-.805,y,.815),(-.172,y,.475)),((-.827,y,.834),(.27,y,.867)),
          ((-.17,y,.426),(.063,y,.861)),((-.17,y,.426),(.145,y,.363)),
          ((.145,y,.363),(.266,y,.441)),((.266,y,.441),(.387,y*.62,.951))]:
            cyl(a,b,.018,'oxide')
        cyl((-.453,y,.411),(-.345,y,.819),.026,'iron')
        for i in range(9):
            ring((-.409+i*.006,y,.569+i*.022),(.108,0,.408),.035,.007,'ochre',14)
        # Telescopic fork, gaiter top seals and angled front guards
        axis=Vector((-.314,0,.717))
        origin=Vector((.722,.093*s,.35))
        def tube(t,u,r,m):cyl(origin+axis*t,origin+axis*u,r,m,20,.003)
        tube(-.02,1.005,.019,'silver')
        tube(-.027,.29,.032,'steel')
        tube(.24,.31,.035,'iron')
        tube(.512,1,.032,'copper')
        tube(.48,.535,.035,'iron')
        tube(.94,1.025,.036,'steel')
        beam(origin+.012*X+.057*axis,origin+.022*X+.366*axis,.057,.049,'cream',.012)
        cyl((.421,0,1.058),(.421,.114*s,1.058),.03,'iron')
        cyl((.479,0,.91),(.479,.115*s,.91),.031,'steel')
    wire([(.7,-.09,.422),(.637,-.14,.58),(.508,-.153,.857),(.431,-.119,1.17),(.389,-.28,1.145)],.007,'tar')
    # Cylinder and lower crankcase
    box((0,0,.496),(.349,.212,.217),'iron',.052)
    box((.135,0,.635),(.151,.189,.223),'iron',.024,(0,.32,0))
    for i in range(7):
        box((.104+i*.007,0,.553+i*.023),(.189,.204,.011),'steel',.004,(0,.32,0))
    for s in [-1,1]:
        cyl((.019,.097*s,.473),(.019,.133*s,.473),.104,'steel',24,.009)
        cyl((.019,.123*s,.473),(.019,.146*s,.473),.079,'iron',24,.008)
        cyl((.019,.14*s,.473),(.019,.149*s,.473),.055,'steel')
        for i in range(6):
            a=tau*i/6
            v=Vector((.019+.09*sin(a),.131*s,.473+.09*cos(a)))
            cyl(v,v+Y*s*.008,.008,'edge',6,.001)
        box((-.047,.185*s,.325),(.064,.164,.026),'iron',.006)
    shell([(-.182,.38,.081,.011),(-.153,.351,.107,.018),(.13,.332,.105,.017),(.22,.369,.114,.021),(.298,.49,.097,.01)],'steel')
    # Raised pipe and thin rolled heat shield
    wire([(.21,-.025,.647),(.312,-.081,.561),(.255,-.126,.424),(.112,-.125,.406),(-.354,-.118,.583),(-.492,-.135,.682)],.025,'rust')
    a=Vector((-.424,-.135,.651)); b=Vector((-.901,-.137,.805))
    cyl(a,b,.055,'iron',24)
    cyl(a.lerp(b,.1),a.lerp(b,.91),.06,'edge',24)
    for t in [.18,.81]:cyl(a.lerp(b,t),a.lerp(b,t+.038),.062,'steel')
    cyl(b,b+(b-a)*.102,.032,'steel')
    cyl(b+(b-a)*.1,b+(b-a)*.11,.024,'tar')

def coachwork():
    # Rear mudguard, signal block and saddle
    shell([(-1.012,.807,.057,.012),(-.984,.837,.079,.018),(-.746,.867,.107,.025),(-.438,.823,.107,.032),(-.29,.734,.096,.05)],'oxide',{ 'cream':[0,1] })
    box((-.969,0,.805),(.066,.146,.061),'tar',.011,(0,.14,0))
    box((-1.003,0,.81),(.017,.108,.038),'red',.008,(0,.14,0))
    box((-.942,0,.747),(.02,.131,.107),'rubber',.006,(0,.41,0))
    shell([(-.673,.83,.076,.025),(-.59,.815,.11,.059),(-.345,.784,.127,.097),(-.232,.754,.118,.107),(-.116,.747,.112,.087),(.035,.83,.107,.027)],'oxide')
    for s in [-1,1]:
        # Cream riveted side covers over the air filter
        box((-.397,.125*s,.784),(.291,.041,.141),'cream',.018,(0,.126,0))
        for x in [-.5,-.292]:
            cyl((x,.143*s,.786),(x,.153*s,.786),.009,'iron',8,.001)
        for i in range(3):
            box((-.43+i*.033,.146*s,.785),(.016,.007,.062),'iron',.003,(0,.4,0))
    shell([(-.652,.886,.081,.02),(-.58,.888,.115,.036),(-.446,.866,.128,.046),(-.227,.846,.12,.047),(-.128,.842,.107,.039),(.013,.875,.09,.036),(.098,.922,.078,.022)],'leather',p=.62)
    for s in [-1,1]:
        wire([(-.63,s*.093,.878),(-.47,s*.125,.857),(-.211,s*.12,.833),(-.1,s*.103,.834),(.016,s*.09,.876)],.004,'cloth')
    # Scalloped dispatch tank and worn filler
    shell([(-.066,.839,.082,.034),(-.014,.845,.103,.073),(.104,.856,.127,.103),(.236,.873,.144,.126),(.294,.883,.133,.117),(.366,.897,.099,.077),(.382,.918,.055,.038)],'oxide',p=.68)
    shell([(.01,.861,.106,.016),(.144,.878,.139,.039),(.243,.882,.15,.047),(.306,.888,.137,.046),(.373,.903,.095,.029)],'cream',p=.74)
    cyl((.259,0,.991),(.259,0,1.011),.048,'iron')
    cyl((.259,0,1.007),(.259,0,1.021),.039,'edge',10,.003)
    # Front guard curves above the suspension travel
    shell([(.314,.728,.066,.011),(.386,.772,.078,.018),(.485,.812,.089,.029),(.635,.846,.098,.026),
        (.803,.858,.104,.024),(.926,.845,.101,.022),(1.03,.817,.09,.019),(1.081,.819,.068,.014),
        (1.103,.83,.057,.009)],'cream',{'oxide':[5,6],'red':[7]},p=.81)
    for s in [-1,1]:
        beam((.482,.069*s,.918),(.655,.071*s,.84),.014,.016,'iron')
    # Lamp sealed into a folded fairing
    box((.516,0,.994),(.099,.263,.21),'oxide',.031,(0,-.22,0))
    box((.556,0,1.006),(.07,.228,.171),'cream',.029,(0,-.22,0))
    box((.577,0,1.085),(.107,.234,.021),'oxide',.008,(0,-.12,0))
    cyl((.555,0,.992),(.607,0,.987),.081,'iron',32)
    cyl((.599,0,.987),(.615,0,.986),.068,'lamp',32)
    ring((.611,0,.986),X,.068,.006,'steel',32)
    for i in [-1,0,1]:
        cyl((.622,-.07,.986+.032*i),(.622,.07,.986+.032*i),.004,'iron',8,.001)
    for s in [-1,1]:
        cyl((.49,.099*s,1.032),(.49,.157*s,1.032),.014,'rubber')
        ball((.502,.157*s,1.032),(.023,.026,.022),'amber')
        wire([(.411,0,1.087),(.425,.118*s,1.09),(.462,.217*s,1.126),(.416,.321*s,1.123),(.391,.393*s,1.12)],.014,'edge')
        cyl((.44,s*.276,1.126),(.387,s*.405,1.119),.02,'rubber')
        cyl((.445,s*.258,1.126),(.433,s*.289,1.124),.029,'iron')
        cyl((.391,s*.396,1.12),(.385,s*.411,1.119),.022,'edge')
        # Flexible lever guards
        wire([(.445,s*.269,1.125),(.501,s*.289,1.118),(.478,s*.4,1.116),(.392,s*.411,1.119)],.009,'steel')
        box((.488,s*.356,1.126),(.04,.134,.059),'oxide',.019,(0,-.2,.215*s))
    box((.419,0,1.091),(.057,.145,.042),'steel',.01)
    cyl((.422,0,1.096),(.397,0,1.138),.047,'iron',24)
    cyl((.397,0,1.138),(.394,0,1.143),.04,'glass',24,.001)
    cyl((.392,0,1.143),(.388,-.027,1.14),.003,'chalk',6,0)
    # Parcel carrier, rain canvas, belt buckles and tool wallet
    box((-.778,0,.904),(.366,.296,.032),'iron')
    for s in [-1,1]:
        wire([(-.91,.157*s,.913),(-.941,.171*s,.93),(-.623,.17*s,.923),(-.58,.124*s,.886)],.012,'steel')
    a=Vector((-.773,0,1.015))
    form([(a+y*Y,r,r*.94) for y,r in [(-.245,.072),(-.237,.093),(-.206,.103),(-.147,.099),
        (-.114,.092),(-.046,.099),(.032,.102),(.131,.092),(.175,.099),(.223,.095),(.244,.081)]],
        'canvas',p=.88,v=Z,w=X,wrinkle=.067)
    for s in [-1,1]:
        ring(a+.242*s*Y,Y,.056,.008,'sack')
        ring(a+.244*s*Y,Y,.032,.006,'cloth')
        cyl(a+.102*s*Y,a+.137*s*Y,.099,'leather',24,.004)
        box((-.808,s*.119,1.109),(.039,.049,.009),'steel',.002,(0,-.42,0))
        box((-.807,s*.119,1.114),(.023,.032,.007),'leather',.002,(0,-.42,0))
    box((-.647,.209,.775),(.254,.156,.242),'cloth',.036,(0,.074,0))
    box((-.657,.222,.829),(.26,.161,.14),'leather',.027,(0,.074,0))
    for x in [-.713,-.573]:
        box((x,.299,.777),(.027,.013,.193),'rust',.006,(0,.074,0))
        box((x,.308,.758),(.036,.017,.035),'edge',.003)

def helmet():
    # Forward cant of the neck and slight turn towards the passing lane
    from mathutils import Euler
    turn=Euler((-.014,.115,-.09)).to_matrix()
    base=Vector((.176,0,1.646))
    def P(x,y,z):
        return base+turn@Vector((x,y,z))
    # Continuous stripe over the crown and back. Side normals along Y.
    h=[]
    for y,k in [(-.124,.12),(-.12,.32),(-.109,.55),(-.091,.752),(-.066,.902),(-.04,.965),(-.019,.994),
            (-.014,.998),(.014,.998),(.019,.994),(.04,.965),(.066,.902),(.091,.752),(.109,.55),(.12,.32),(.124,.12)]:
        row=[]
        for i in range(40):
            co=cos(tau*i/40); si=sin(tau*i/40)
            z=.013+k*(.132 if co>0 else .127)*signpow(co,.93)
            x=-.012+k*(.144 if si<0 else .151)*signpow(si,.88)
            row.append(P(x,y,z))
        h.append(row)
    loft(h,'chalk',{'oxide':[7],'cream':[6,8]})
    def stack(rows,m,colors=None,p=.83):
        return form([(P(x,0,z),r,s) for z,x,r,s in rows],m,colors,p,turn@X,turn@Y,n=40)
    # Seal rolled over the bottom and the sculpted chin piece
    stack([(-.119,.028,.124,.081),(-.114,.026,.134,.095),(-.103,.024,.143,.099),
           (-.094,.019,.151,.105),(-.074,.018,.155,.113),(-.054,.013,.148,.117),(-.033,.006,.144,.12),(-.021,-.002,.139,.119)],
           'cream',{'rubber':[0,1],'oxide':[3]},.76)
    # Wide wrap-around smoke visor and gasket
    n=32
    rows=[]
    for z,r,w,m in [(-.055,.126,.118,.018),(-.045,.146,.124,.013),(-.036,.149,.125,.009),
                 (.016,.15,.127,0),(.045,.143,.124,-.001),(.053,.14,.12,-.002),(.059,.129,.115,-.005)]:
        row=[]
        for i in range(n):
            a=tau*i/n
            row.append(P(m+r*signpow(cos(a),.78),w*signpow(sin(a),.86),z))
        rows.append(row)
    loft(rows,'glass',{'tar':[0,1,4,5]})
    # Curved sun peak, overhanging the glass
    h=[]
    for x,w,z in [(.008,.12,.048),(.031,.129,.052),(.118,.133,.07),(.179,.113,.074),(.208,.079,.069),(.215,.04,.066)]:
        row=[]
        for i in range(36):
            a=tau*i/36
            q=signpow(cos(a),.48)
            row.append(P(x,w*q,z+.007*signpow(sin(a),.5)-.022*q*q))
        h.append(row)
    loft(h,'cream',{'oxide':[3,4]})
    for s in [-1,1]:
        cyl(P(.015,s*.119,.009),P(.015,s*.133,.009),.029,'tar',24,.002)
        cyl(P(.015,s*.13,.009),P(.015,s*.136,.009),.019,'steel',16,.002)
        cyl(P(.015,s*.134,.009),P(.015,s*.139,.009),.01,'silver',6,.001)
        wire([P(-.063,.052*s,.126),P(-.014,.051*s,.137),P(.045,.051*s,.123)],.005,'iron')
        wire([P(-.055,.062*s,.124),P(-.014,.062*s,.134),P(.047,.062*s,.122)],.005,'cream')
        wire([P(.116,.091*s,-.071),P(.081,.104*s,-.071),P(.033,.114*s,-.07)],.005,'iron')
    for z in [-.079,-.067]:
        wire([P(.163,-.029,z),P(.173,0,z),P(.163,.029,z)],.004,'tar')

def courier():
    trouser='#474843'
    patch='#363a37'
    coat='#e0cda1'
    duck='#c2a273'
    boot='#4b382d'
    ball((-.212,0,.999),(.14,.172,.123),trouser,n=30)
    for s in [-1,1]:
        hip=Vector((-.19,.112*s,.996))
        knee=Vector((.151,.231*s,.7))
        ankle=Vector((-.069,.225*s,.419))
        # Outer trouser stripe follows the hip. Shaping over the knee is cut fuller.
        limb(hip,knee,[(-.226,.044,.82),(-.176,.081,.8),(-.07,.114,.72),(.08,.124,.7),(.24,.116,.74),
            (.39,.105,.79),(.47,.109,.77),(.53,.099,.78),(.73,.089,.84),(.758,.094,.8),
            (.794,.081,.89),(.864,.085,.85),(.93,.078,.91),(1,.075,.91),(1.08,.066,.86),(1.145,.038,.79),(1.155,.012,.7)],
            trouser,{patch:[12,13,14,15]},wrinkle=.05)
        limb(knee,ankle,[(-.122,.037,.98),(-.071,.062,.94),(.001,.078,.92),(.14,.077,.94),
            (.22,.069,.91),(.248,.077,.94),(.28,.067,.94),(.347,.073,.88),(.48,.07,.9),(.72,.059,.87),(.9,.049,.95)],
            trouser,{patch:[0,1,2]},wrinkle=.064)
        box((.001,.25*s,.869),(.146,.037,.147),patch,.018,(0,.65,s*.29))
        box((.027,.272*s,.902),(.153,.022,.06),trouser,.01,(0,.65,s*.29))
        # Oiled work boots with welt, folded heel and shin buckles
        y=ankle.y
        form([((x,y,z),r,w) for x,z,r,w in [
          (.015,.333,.134,.052),(.015,.337,.145,.056),(.015,.356,.145,.056),(.016,.363,.146,.057),
          (.016,.37,.141,.054),(.017,.388,.138,.055),(.013,.403,.128,.053),(-.004,.411,.108,.05),
          (-.032,.424,.083,.049),(-.055,.442,.062,.052),(-.047,.46,.064,.054),
          (-.038,.474,.066,.057),(-.031,.48,.062,.055),(.014,.549,.07,.06),(.026,.564,.074,.064),
          (.042,.58,.074,.063),(.048,.595,.07,.06),(.046,.599,.061,.053)]],
          boot,{'rubber':[0,1,2,14,15],'cloth':[3,11]},.6,wrinkle=.015)
        for i in range(2):
            box((-.037+i*.041,y+.058*s,.471+i*.057),(.095,.014,.022),'leather',.006,(0,.02,0))
            box((-.005+i*.041,y+.067*s,.471+i*.057),(.027,.01,.023),'steel',.004)
    # Tucked underlayer, belt and the back of the collar
    form([((x,0,z),r,w) for x,z,r,w in [(-.203,.98,.137,.157),(-.189,1.021,.145,.171),(-.181,1.064,.141,.163),(-.14,1.13,.125,.149)]],'leather',p=.8)
    # Jacket, roomy at the shoulders with graded folds above the belt.
    rows=[]
    for i,(x,z,r,w,a) in enumerate([
        (-.173,1.012,.134,.152,.05),(-.169,1.023,.151,.171,.08),(-.161,1.046,.153,.175,.12),
        (-.152,1.053,.14,.165,.12),(-.151,1.072,.156,.168,.173),(-.13,1.11,.154,.169,.201),
        (-.133,1.129,.146,.161,.18),(-.111,1.15,.151,.166,.26),(-.099,1.197,.142,.159,.3),
        (-.064,1.264,.144,.171,.377),(-.049,1.287,.138,.177,.386),(-.033,1.321,.138,.18,.401),
        (-.016,1.362,.141,.196,.396),(.007,1.397,.142,.205,.377),(.024,1.427,.14,.213,.35),
        (.039,1.455,.132,.216,.324),(.052,1.487,.121,.207,.32),(.063,1.509,.099,.179,.295),
        (.075,1.53,.081,.11,.3),(.08,1.533,.074,.087,.31)]):
        row=[]
        for j in range(40):
            q=tau*j/40
            d=1+.024*cos(5*q+i*.53)+.017*sin(7*q-.35*i)+.014*sin(12*q+.53*i)
            depth=signpow(cos(q),.87)*r*d
            row.append((x+depth*cos(a),w*d*signpow(sin(q),.87),z-depth*sin(a)+.005*cos(4*q+i)))
        rows.append(row)
    loft(rows,coat,{'red':[9,11,12,14,15,16],'cream':[10,13],'cloth':[0,2]})
    wire([row[0] for row in rows],.007,'leather')
    limb((.076,0,1.49),(.144,0,1.617),[(0,.08,1),(.42,.078,1.03),(1,.067,1.05)],'tar')
    limb((.058,0,1.462),(.105,0,1.55),[(0,.111,1.1),(.33,.118,1.09),(.7,.116,1.06),(.88,.104,1.09),(1,.092,1.04)],'cloth',{'leather':[3]})
    for s in [-1,1]:
        shoulder=Vector((.044,.184*s,1.444))
        elbow=Vector((.147,.354*s,1.188))
        hand=Vector((.416,.337*s,1.131))
        # Rolled raglan sleeve and high-visibility tape
        limb(shoulder,elbow,[(-.239,.031,1),(-.201,.058,.89),(-.101,.082,.91),(.034,.093,.95),
            (.15,.095,.92),(.273,.09,.93),(.37,.088,.97),(.446,.085,.98),(.545,.082,.96),
            (.608,.083,.95),(.703,.077,.98),(.745,.084,.98),(.796,.077,.97),(.871,.077,.95),
            (.92,.075,.96),(1,.068,.98),(1.104,.062,.92),(1.18,.044,.9),(1.208,.012,.81)],
            coat,{'oxide':[0,1,2,3,6,8],'cream':[7],'cloth':[15,16,17]},wrinkle=.047)
        limb(elbow,hand,[(-.162,.047,.92),(-.092,.064,.91),(-.005,.074,.93),(.167,.075,.95),
            (.23,.07,.97),(.27,.078,.95),(.426,.069,.94),(.54,.063,.92),(.569,.067,.94),
            (.62,.059,.94),(.687,.062,.9),(.745,.053,.96),(.81,.049,.94),(.822,.042,.94)],
            duck,{'cloth':[0,1,11,12],'ochre':[7],'cream':[8]},wrinkle=.064)
        limb(elbow,hand,[(.747,.049,.97),(.783,.052,.97),(.875,.046,1.07),(.948,.042,1.12),
            (1.01,.045,1.15),(1.085,.041,1.04),(1.117,.029,1.14)],'leather',{'rubber':[1]},wrinkle=.029)
        for i in range(4):
            y=s*(i-1.5)*.022
            ball(hand+Vector((.023-.37*s*y,y,-.013)),(.021,.014,.037),'leather',(0,-.128,s*.27))
        ball(hand+Vector((-.012,-.04*s,-.025)),(.032,.018,.021),'leather',(0,.34,-.58*s))
    helmet()

def bike():
    frame()
    coachwork()
    courier()
