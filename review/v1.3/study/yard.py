"""Deadwater Pass · No. 06 water service shed. Local dimensions in metres."""
from yardkit import *
from random import Random


def _iron(mesh, rng, title, map_point, span, runs, faceset, rust, scale=1., damage=1.):
    """Roll-formed iron. Each length has its own bent hem and oxidation."""
    for sheet, finish in enumerate(faceset):
        width = span / len(faceset)
        waves = round(width / (.149*scale))
        n = 6*waves
        steps = round(runs / (.059*scale))
        r0 = rng.uniform(-.03,.045)
        torn = rng.choice([0.,0.,0.,.085,.145])*damage
        lbad = rng.choice([-1,1])
        splay = rng.uniform(-.016,.012)
        seed = rng.random()*5
        # Rust creeps up the channels and under failed fasteners.
        spots = [(rng.random(), rng.choice([.965,.03,rng.random()]),
                  rng.uniform(.033,.22),rng.uniform(.022,.12))
                 for i in range(round(11*damage))]
        def at(u,v):
            a = (sheet + u)*width
            lift = (sin(pi*(u-.5))*lbad*.5+.5)**5 * v**11
            b = v*(runs+r0) - torn*lift*.65
            k = splay*v + .004*(sheet%2)
            k += scale*(.022*cos(2*pi*waves*u) -.008*sin(pi*v))
            k += (.008*sin(24*u+seed)+.006*sin(41*u))*v**12
            return map_point(a,b,k+torn*lift)
        mats = {m:([],[]) for m in [finish,*rust]}
        grid = [[at(i/n,j/steps) for i in range(n+1)] for j in range(steps+1)]
        refs = {m:{} for m in mats}
        streaks=[rng.uniform(-.08,.09) for _ in range(n)]
        for j in range(steps):
            for i in range(n):
                u,v = (i+.5)/n,(j+.5)/steps
                r = max((1-((u-x)/w)**2-((v-y)/h)**2 for x,y,w,h in spots),default=-1.)
                r = max(r, 1 - 33*(1-v) + .17*sin(68*u+seed))
                r += streaks[i]+rng.uniform(-.34,.25)
                mat = finish if r < .16 else rust[0 if r < .60 else 1]
                pts,polys = mats[mat]
                ids = refs[mat]
                quad = []
                for key in ((j,i),(j,i+1),(j+1,i+1),(j+1,i)):
                    if key not in ids:
                        ids[key]=len(pts)
                        pts.append(grid[key[0]][key[1]])
                    quad.append(ids[key])
                polys.append(quad)
        # Folded edges close the reveals between unevenly splayed sheets.
        pts,polys=mats[rust[1]]
        paths=([row[0] for row in grid],grid[-1],list(reversed([row[-1] for row in grid])))
        for path in paths:
            for ix,(x,y,z) in enumerate(path):
                j=len(pts)
                pts.extend([(x,y,z),(x,y,z-.033)])
                if ix:
                    polys.append((j-2,j,j+1,j-1))
        for mat,(pts,polys) in mats.items():
            if polys:
                mesh(title,pts,polys,mat)


def _canvas(mesh, x, y, z, w, d, cloth, edge):
    """Rectangular cover pulled down over a spare motor, with a scalloped hem."""
    pts,faces,binding = [],[],[]
    n=72
    for j in range(20):
        t=j/19
        for i in range(n):
            a=2*pi*i/n
            ux,uy=cos(a),sin(a)
            r=(abs(ux)**6+abs(uy)**6)**(-1/6)
            fold=.053*cos(14*a+3*t)+.029*cos(21*a-4*t)+.019*sin(28*a)
            k = .83 + .145*sin(min(t*8,pi*.5)) + .14*t*t + fold*(.18+t*t)
            height = z*(.965-.895*t**1.53) + fold*.18 + (.09*sin(5*a)+.075*cos(3*a))*t**5
            pts.append((x+ux*r*w*k/2, y+uy*r*d*k/2, max(.032,height)))
            if j:
                k0=(j-1)*n+i
                k1=(j-1)*n+((i+1)%n)
                (binding if j==19 else faces).append((k0,k0+n,k1+n,k1))
    for j in range(1,10):
        t=1-j/10
        for i in range(n):
            u,v,h=pts[i]
            k0=len(pts)
            pts.append((x+(u-x)*t,y+(v-y)*t,h+(.11+.055*sin(u*6))*(1-t*t)))
            a,b=(k0-n if j>1 else i), (k0-n-i+(i+1)%n if j>1 else (i+1)%n)
            faces.append((a,b,k0-i+(i+1)%n,k0))
    faces.append(tuple(range(len(pts)-n,len(pts))))
    mesh("Motor cover",pts,faces,cloth)
    mesh("Canvas hem",pts[18*n:20*n],[tuple(k-18*n for k in f) for f in binding],edge)


def yard():
    rng=Random(62195)
    pick=rng.choice
    rnd=rng.uniform
    def surface(name,pts,faces,m):
        mesh(pts,faces,m,smooth=name in ('Motor cover','Canvas hem')).name=name
    def rod(x,y,z0,z1,r,m,n=16,r2=None):
        return cyl((x,y,z0),(x,y,z1),r,m,n,r2=r2)
    def pin(x,y,z,r=.022,m='iron'):
        cyl((x,y,z),(x,y-.024,z),r,m,6,.002)
    # Sunken sleepers, lapped boards, dark end-grain under metal flashings.
    box((-.92,0,.05),(4.61,3.92,.18),'concrete',.038)
    box((2.37,-.19,.018),(2.06,3.64,.094),'mud',.018)
    for i in range(17):
        box((-.93,-1.823+i*.226,.157),(4.51,.22,.057),pick(['wood','wood','timber']),.006)
    for x in (-3.12,-.51,1.26):
        for y in (-1.81,1.8):
            box((x,y,1.34),(.16,.16,2.54),'timber')
            box((x,y,.36),(.177,.18,.38),'iron')
    for x in (-3.12,1.26):
        for y in (-1.81,1.81):
            beam((x,0,3.425),(x,y*1.151,2.44),.114,.16,'wood')
        beam((x,-1.95,2.40),(x,1.95,2.4),.15,.185,'timber')
    for y in (-1.82,1.82):
        box((-.92,y,2.406),(4.64,.155,.225),'wood')
        for x in (-3.08,1.23):
            beam((x,y,1.86),(x+(.54 if x<0 else -.54),y,2.41),.125,.092,'wood')
    # Siding on the gables, back & sleeping room.
    for i in range(22):
        x=-3.185+(i+.5)*.206
        box((x,1.85,1.34),(.202,.08,2.4),pick(['wood','timber','timber','rust']))
    for x in (-3.12,1.24):
        for i in range(18):
            y=-1.8+(i+.5)*.2
            z=3.43-.465*abs(y)
            lo=.15 if x<0 or y>-.3 else 2.348
            box((x,y,(lo+z)/2),(.08,.195,z-lo),pick(['wood','wood','timber','rust']))
    box((-1.86,-1.79,1.30),(2.56,.105,2.32),'timber')
    for i in range(14):
        m=pick(['canvas','wood','pine','wood','pine','green'])
        x=-3.148+(.5+i)*.186
        box((x,-1.87+rnd(-.01,.01),1.32),(.181,.075,2.30+rnd(-.028,.02)),m,.006)
        box((x,-1.93,.47),(.181,.048,.59+rnd(-.03,.02)),pick(['teal','green','teal']),.004)
    for z in (.25,.78,2.25):
        box((-1.86,-1.963,z),(2.63,.067,.094),'wood')
    # Window, sun-bleached shutter boards and a single replaced pane.
    box((-2.476,-1.986,1.515),(1.024,.094,1.027),'timber')
    box((-2.476,-2.034,1.515),(.942,.025,.937),'glass')
    for i in range(3):
        box((-2.476+(i-1)*.477,-2.065,1.515),(.052,.058,1.013),'cream')
        box((-2.476,-2.062,1.515+(i-1)*.473),(1.021,.06,.047),'cream')
    box((-2.71,-2.049,1.755),(.393,.014,.393),'blue')
    box((-2.476,-2.093,1.018),(1.16,.205,.098),'pine')
    for i in range(2):
        z=1.135+.19*i
        beam((-3.027,-2.127,z+.105),(-2.352,-2.127,z-.05),.046,.123,'wood' if i else 'pine')
        for x in (-2.956,-2.425): pin(x,-2.152,z+.105-(x+3.027)*.23,.015)
    box((-2.47,-2.171,2.13),(1.18,.395,.053),'rust',.01,(.29,0,.027))
    # Skinned hollow-core door with old channel repairs and a loose kick plate.
    dx=-1.218
    box((dx,-2.01,1.25),(1.18,.085,2.12),'timber')
    box((dx,-2.07,1.211),(1.026,.064,2.00),'teal')
    for x in (dx-.53,dx+.53):
        box((x,-2.11,1.236),(.095,.09,2.09),'wood')
    for i in range(6):
        box((dx-.39+i*.157,-2.112,1.16),(.15,.025,1.82),pick(['teal','teal','green','water']),.004)
    for z in (.39,1.44,2.107):
        box((dx,-2.145,z),(.954,.061,.092),'teal')
    beam((dx-.422,-2.151,.464),(dx+.416,-2.151,1.366),.053,.105,'teal')
    box((dx,-2.18,.398),(.927,.026,.316),'rust',.006,(0,.04,0))
    for z in (.63,1.904):
        box((dx+.37,-2.184,z),(.272,.029,.061),'iron')
        for x in (dx+.278,dx+.45): pin(x,-2.204,z,.018,'edge')
    box((dx-.391,-2.178,1.212),(.083,.023,.202),'iron')
    ball((dx-.39,-2.244,1.213),.055,'copper')
    box((dx,-2.114,1.787),(.525,.04,.301),'glass')
    for z in (1.63,1.95): box((dx,-2.157,z),(.59,.064,.041),'cream')
    for x in (dx-.27,dx+.27): box((x,-2.157,1.79),(.043,.064,.31),'cream')
    for i in range(3):
        box((dx,-2.28-i*.197,.102),(1.351,.191,.175),pick(['wood','pine']),.014,(0,0,rnd(-.011,.011)))
    # Lean-to is later work, bolted to the east wall.
    for x,z in ((1.44,2.595),(3.247,2.139)):
        for y in (-1.918,1.54):
            box((x,y,z/2),(.133,.133,z),'wood')
            box((x,y,.174),(.165,.165,.348),'iron')
            beam((x,y,z-.59),(x+.44*(-1 if x>2 else 1),y,z-.177+(.116 if x>2 else -.116)),.103,.101,'timber')
            pin(x,y-.073,z-.55,.031)
        box((x,-.154,z-.093),(.143,3.89,.166),'timber')
    for y in (-1.918,.036,1.53):
        beam((1.235,y,2.633),(3.43,y,2.074),.135,.148,'pine' if y<0 else 'wood')
    for x1,x2 in ((1.44,3.26),(3.26,1.44)):
        beam((x1,1.54,.117),(x2,1.54,2.06),.117,.115,'wood')
    # Corrugated galvanized iron, torch-cut and bolted back down over older holes.
    pitch=.456
    for side in (-1,1):
        def plane(a,b,h):
            return -.925+side*(a-2.455),side*b,3.595-b*pitch+h
        _iron(surface,rng,'Galvanised roofing',plane,4.91,2.118,
              ['oxide','rust','edge','oxide','oxide','red'] if side==1 else
              ['oxide','oxide','rust','edge','oxide','oxide'],('rust','iron'))
        for b in (.29,1.19,1.973):
            x,y,z=plane(2.455,b,-.109)
            box((x,y,z),(4.831,.116,.13),'timber',.008,(-side*atan2(pitch,1),0,0))
        for i in range(18):
            x,y,z=plane((i+.56)*4.91/18,1.963,.019)
            rod(x,y,z-.04,z+.025,.027,'iron',8)
        box((-.925,side*.086,3.597),(4.971,.221,.039),'rust',.008,(-side*atan2(pitch,1),0,0))
    cyl((-3.423,0,3.644),(1.572,0,3.644),.056,'oxide')
    for x in (-3.29,-1.796,.1,1.427):
        cyl((x,0,3.647),(x+.08,0,3.647),.062,'iron')
    _iron(surface,rng,'Annex roofing',lambda a,b,h:(1.233+b,1.784-a,2.801-.259*b+h),
          3.956,2.266,['steel','green','teal','teal','rust'],('rust','iron'),.92)
    for b in (.214,1.121,2.099):
        box((1.233+b,-.194,2.705-.259*b),(.119,3.927,.104),'wood')
    # A mismatched shorter sheet keeps the rain out above the sleeping room.
    _iron(surface,rng,'Salvaged patch',lambda a,b,h:(-1.61-a,-.651-b,3.667-(b+.651)*pitch+h),
          .965,1.156,['steel'],('rust','iron'),1,.72)
    for x in (-1.704,-2.473):
        for b in (.713,1.755):
            rod(x,-b,3.596-b*pitch,3.709-b*pitch,.034,'iron',8)
    # Chimney and battered spun rain cap.
    x,y=-2.88,.58
    box((x,y,3.368),(.587,.638,.057),'iron',.013,(-atan2(pitch,1),0,.026))
    rod(x,y,3.18,3.546,.212,'rust',20,.132)
    rod(x,y,3.429,4.149,.121,'iron')
    for z in (3.556,4.09): rod(x,y,z,z+.049,.143,'rust')
    for a in (0,pi*2/3,pi*4/3):
        rod(x+.102*cos(a),y+.102*sin(a),4.106,4.29,.015,'steel')
    rod(x,y,4.257,4.385,.222,'edge',18,.028)
    # Flashed sign hung forward of the eave, with a hand-painted service number.
    for x in (-.628,1.214):
        beam((x,-1.784,2.407),(x,-2.341,2.45),.09,.107,'iron')
    box((.287,-2.31,2.362),(2.201,.109,.552),'rust',.024,(0,-.026,0))
    box((.287,-2.37,2.363),(2.123,.026,.491),'cream',.011,(0,-.026,0))
    box((.287,-2.39,2.363),(2.055,.024,.429),'teal',.006,(0,-.026,0))
    label('MAIN  06',(.457,-2.408,2.366),.555,'white',(pi/2,-.026,0)).scale.x=1.12
    # Old water-service emblem, applied as a two-colour stencil.
    droplet=[(0,.172),(-.089,.054),(-.116,.001),(-.116,-.053),(-.086,-.11),
             (-.041,-.137),(0,-.144),(.056,-.132),(.105,-.085),(.117,-.025),(.097,.048)]
    mesh([(-.427+x,-2.409,2.342+z) for x,z in droplet],[tuple(range(len(droplet)))],'white')
    wire([(-.504,-2.413,2.327),(-.493,-2.413,2.284),(-.461,-2.413,2.256)],.011,'teal')
    for x in (-.676,1.241):
        for z in (2.237,2.505): pin(x,-2.408,z+(x-.287)*.026,.024)
    # Riveted round tank, standing on a low crib of railway sleepers.
    tx,ty=4.541,.474
    for x in (tx-.67,tx+.67):
        for y in (ty-.591,ty+.591):
            box((x,y,.168),(.257,.268,.452),'timber')
        box((x,ty,.333),(.202,1.831,.148),'wood')
    for i in range(9):
        box((tx+rnd(-.031,.03),ty+(i-4)*.204,.446),(1.972,.201,.106),pick(['wood','pine','timber']))
    p,f=[],[]
    rings=18
    for j in range(4*rings+1):
        r=.979+.017*cos(j*pi/2)
        for k in range(56):
            a=k*pi/28
            p.append((tx+r*cos(a),ty+r*sin(a),.497+1.703*j/(4*rings)))
            if j:
                a,b=56*(j-1)+k,56*(j-1)+(k+1)%56
                f.append((a,b,b+56,a+56))
    mesh(p,f,'teal',smooth=True).name='Tank shell'
    for j,z in enumerate((.502,.661,1.231,1.728,2.145)):
        rod(tx,ty,z,z+(.082 if j in (0,4) else .043),1.011,'rust' if j in (0,1,4) else 'iron',48)
        for k in range(10):
            a=k*pi/9
            ball((tx+1.011*cos(a),ty-1.011*sin(a),z+.025),.021,'edge',n=8)
    rod(tx,ty,1.335,1.604,1.004,'cream',48)
    # Bare metal spun top with pressed seams and an inspection lid.
    rod(tx,ty,2.183,2.353,1.033,'steel',48,.181)
    ring((tx,ty,2.203),(0,0,1),1.004,.032,'edge',48)
    for i in range(10):
        a=i*pi/5
        cyl((tx+.172*cos(a),ty+.172*sin(a),2.353),(tx+cos(a),ty+sin(a),2.196),.014,'edge',8)
    rod(tx,ty,2.32,2.404,.237,'rust',28)
    rod(tx,ty,2.4,2.433,.248,'ochre',28)
    wire([(tx-.107,ty,2.43),(tx-.093,ty,2.496),(tx+.094,ty,2.496),(tx+.108,ty,2.43)],.024,'iron')
    # Eastward fall to an inlet at the rear of the header tank.
    for y,z in ((2.077,2.52),(2.232,2.52)):
        box((-.963,y,z),(4.933,.023,.126),'rust')
    box((-.963,2.15,2.47),(4.933,.17,.035),'iron')
    wire([(1.307,2.151,2.522),(2.869,2.141,2.489),(4.17,2.142,2.457),(4.331,2.09,2.452),
          (4.413,1.95,2.447),(4.41,1.196,2.42),(4.409,1.097,2.388),(4.407,1.072,2.208)],.074,'rust')
    rod(4.409,1.07,2.211,2.342,.143,'iron')
    for x in (1.363,2.772,3.373):
        z=2.555-x*.024
        cyl((x-.062,2.146,z),(x+.062,2.146,z),.091,'steel')
    beam((3.243,1.537,1.87),(3.241,2.162,2.416),.107,.089,'wood')
    # Sluice valve, visible handwheel & cast fittings.
    wire([(tx,-.368,.919),(tx,-1.059,.919),(tx,-1.192,.88),(tx,-1.247,.752),
          (tx,-1.247,.18),(tx,-1.303,.09),(tx,-1.465,.067),(tx,-2.132,.07),
          (tx,-2.26,.032),(tx,-2.314,-.11)],.105,'rust')
    for y in (-.542,-.732,-1.015):
        cyl((tx,y-.038,.919),(tx,y+.039,.919),.164,'steel',16)
    ball((tx,-.863,.924),(.183,.195,.19),'iron')
    rod(tx,-.863,1.019,1.156,.127,'teal')
    rod(tx,-.863,1.156,1.35,.044,'copper')
    rod(tx,-.863,1.299,1.392,.066,'rust',6)
    ring((tx,-.863,1.336),(0,0,1),.281,.036,'red')
    for j in range(5):
        a=j*2*pi/5
        cyl((tx,-.863,1.335),(tx+.281*cos(a),-.863+.281*sin(a),1.336),.021,'red',10)
    for z in (.255,.622):
        rod(tx,-1.247,z,z+.078,.123,'steel')
    for y in (-1.66,-2.052):
        cyl((tx,y-.05,.082),(tx,y+.05,.082),.137,'iron')
    # Motor and pump, removed belt guard propped against a post.
    box((2.377,-1.726,.237),(1.39,.685,.337),'timber',.025)
    for x in (1.891,2.795):
        box((x,-1.723,.426),(.186,.719,.103),'iron')
    cyl((1.709,-1.744,.659),(2.345,-1.744,.659),.228,'green',24)
    for i in range(7):
        x=1.754+i*.068
        cyl((x,-1.744,.659),(x+.038,-1.744,.659),.254,'teal',24)
    box((2.004,-1.744,.927),(.308,.216,.128),'teal')
    cyl((2.274,-1.744,.659),(2.981,-1.744,.659),.092,'steel')
    for x,m,r,d in ((2.593,'rust',.302,.245),(2.809,'blue',.33,.096),(2.89,'steel',.214,.089)):
        cyl((x,-1.744,.659),(x+d,-1.744,.659),r,m,24)
    wire([(2.689,-1.787,.674),(2.689,-2.114,.674),(2.713,-2.223,.633),(2.819,-2.295,.479),
          (3.189,-2.418,.123),(3.782,-2.39,.083),(4.164,-2.139,.145),(tx,-1.923,.099)],.074,'rubber')
    for y in (-2.037,-2.126):
        cyl((2.689,y,.661),(2.689,y-.046,.661),.105,'copper')
    for x in (3.172,3.34):
        beam((x,-2.281,.048),(x,-2.029,.929),.076,.066,'iron')
    box((3.261,-2.169,.518),(.361,.042,.718),'ochre',.017,(-.286,0,0))
    for i in range(6):
        z=.39+i*.068
        box((3.261,-2.206+(z-.518)*.292,z),(.223,.026,.024),'iron',.004,(-.286,0,0))
    # A near-black doorway, a saw-bench with an old vice and open metal tool tray.
    box((.316,.644,1.294),(1.735,.086,2.291),'timber')
    for z in (.719,1.421,1.922):
        box((.339,.393,z),(1.636,.441,.084),'wood')
    for x in (-.245,1.038):
        for y in (-1.983,-2.437):
            beam((x,y,.887),(x+.085*(1 if x>0 else -1),y,.043),.084,.099,'wood')
        beam((x,-2.494,.817),(x,-1.899,.817),.116,.111,'timber')
    beam((-.235,-2.436,.249),(1.044,-2.436,.791),.079,.077,'wood')
    for i in range(3):
        box((.394,-1.998-i*.223,.915),(1.589,.216,.102),'pine' if i==1 else 'wood')
    box((.796,-2.183,1.059),(.55,.265,.19),'oxide')
    box((.796,-2.166,1.158),(.511,.236,.024),'tar')
    box((.796,-2.004,1.236),(.551,.043,.251),'red',.011,(-.232,0,0))
    box((.796,-2.316,1.083),(.079,.015,.068),'steel')
    for i in range(4):
        x=.643+i*.099
        cyl((x,-2.212,1.173),(x+.128,-2.106,1.178),.024,pick(['steel','iron','wood']))
    box((-.126,-2.413,1.024),(.231,.225,.114),'iron')
    box((-.118,-2.456,1.124),(.161,.332,.159),'blue')
    for y in (-2.583,-2.349):
        box((-.118,y,1.228),(.181,.071,.092),'iron')
        box((-.118,y,1.286),(.189,.073,.032),'edge')
    cyl((-.118,-2.72,1.115),(-.118,-2.414,1.115),.035,'steel')
    beam((-.241,-2.68,1.005),(.006,-2.68,1.215),.022,.022,'edge')
    # Chipped enamel mug left on the end of the bench.
    rod(.211,-2.335,.962,1.09,.067,'cream')
    rod(.211,-2.335,1.085,1.097,.069,'blue')
    rod(.211,-2.335,1.092,1.099,.057,'timber')
    ring((.277,-2.335,1.039),(0,1,0),.043,.011,'cream',14)
    # Frayed canvas over the spare unit, partly tied down, adjacent coiled hose.
    _canvas(surface,-3.948,-2.232,1.087,1.628,1.207,'canvas','cloth')
    for x in (-4.334,-3.546):
        wire([(x,-2.977,.076),(x,-2.894,.531),(x,-2.809,1.02),
              (x,-2.633,1.109),(x,-2.182,1.185),(x,-1.739,1.102),(x,-1.62,.916),
              (x,-1.539,.068)],.023,'timber')
    for j in range(4):
        ring((-2.617+j*.019,-2.712,.042+j*.061),(0,0,1),.367+.027*sin(j*5),.035,'rubber',32)
    wire([(-2.968,-2.702,.207),(-2.889,-2.965,.263),(-2.644,-3.133,.229),
          (-2.35,-3.101,.129),(-2.126,-3.17,.052),(-1.884,-3.218,.039)],.033,'rubber')
    cyl((-1.894,-3.218,.046),(-1.741,-3.244,.048),.052,'copper',10)
    # Hand ladder and tied-up lengths of salvaged water pipe by the west wall.
    for y in (-.672,-.119):
        beam((-3.931,y,.031),(-3.191,y,2.938),.075,.089,'pine')
    for i in range(9):
        z=.251+i*.305
        x=-3.948+z*.255
        beam((x,-.722,z),(x,-.062,z),.054,.062,'wood')
    for j in range(5):
        x=-4.663+(j%3)*.244 + (j//3)*.122
        z=.12+j//3*.21
        y=-1.18+rnd(-.236,.112)
        cyl((x,y,z),(x,2.561+rnd(-.2,.2),z),.118,'rust' if j!=1 else 'steel')
        cyl((x,y-.026,z),(x,y+.052,z),.136,'iron')
        cyl((x,y-.034,z),(x,y-.025,z),.096,'tar')
    for y in (-.542,1.799):
        wire([(-4.776,y,.049),(-4.737,y,.214),(-4.611,y,.414),(-4.416,y,.465),
              (-4.24,y,.395),(-4.101,y,.203),(-4.084,y,.049)],.017,'leather')
