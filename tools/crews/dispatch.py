"""Dustline concept plates. Closed locker props and salvage optics only."""
from yardkit import *


class _Frame:
    def __init__(self, xyz, yaw=0., rise=0.):
        self.origin=Vector(xyz)
        self.r=Euler((0.,-rise,yaw)).to_quaternion()
    def p(self,x,y,z):
        return self.origin + self.r @ Vector((x,y,z))
    def box(self,c,d,m,b=.009,rot=(0,0,0)):
        return box(self.p(*c),d,m,b,self.r@Euler(rot).to_quaternion())
    def cyl(self,x1,x2,y,z,r,m,n=24,r2=None):
        return cyl(self.p(x1,y,z),self.p(x2,y,z),r,m,n,.004,r2)
    def rim(self,x,y,z,r,w,m):
        return ring(self.p(x,y,z),self.r@Vector((1.,0.,0.)),r,w,m,32)
    def text(self,t,c,h,m,rot=(pi/2,0,0)):
        return label(t,self.p(*c),h,m,self.r@Euler(rot).to_quaternion())
    def line(self,pts,r,m):
        wire([self.p(*q) for q in pts],r,m)
    def rod(self,a,b,r,m):
        cyl(self.p(*a),self.p(*b),r,m,10,.002)
    def shell(self,profile,m,arc=(-pi,pi),n=48):
        # Lathed sheet with the seam on the underside, angles from the crown.
        verts=[]; faces=[]
        for j,(x,r) in enumerate(profile):
            for i in range(n+1):
                t=arc[0]+(arc[1]-arc[0])*i/n
                verts.append(self.p(x,r*sin(t),r*cos(t)))
                if j and i:
                    a=len(verts)-1
                    faces.append((a-n-2,a-1,a,a-n-1))
        mesh(verts,faces,m,smooth=True)


def _plaque(x,y,z,code):
    box((x,y,z),(.95,.045,.268),'iron')
    box((x,y-.028,z),(.911,.021,.235),'teal',.009)
    label('DP   '+code,(x+.035,y-.041,z),.182,'white')
    for s in (-1,1):
        cyl((x+.415*s,y-.039,z),(x+.415*s,y-.056,z),.021,'brass',6,.001)


def _stores(x,y,z,paint='wood',angle=0.):
    a=_Frame((x,y,z),angle)
    a.box((0,0,.156),(.772,.424,.298),paint,.021)
    a.box((0,0,.314),(.797,.45,.061),'timber')
    a.box((0,0,.344),(.765,.419,.025),'pine' if paint=='wood' else paint)
    for s in (-1,1):
        a.box((s*.257,0,.18),(.054,.454,.36),'steel')
        a.box((s*.257,-.23,.273),(.064,.036,.098),'iron')
    a.line([(-.131,-.219,.215),(-.095,-.252,.142),(.093,-.252,.142),(.13,-.214,.215)],.013,'tar')
    a.text('DP',(.009,.0,.358),.135,'white',(0,0,0))


def _foot(x,y,cap):
    X,Y,Z=cap
    box((x,y,.065),(.403,.395,.13),'concrete',.028)
    box((x,y,.152),(.348,.322,.061),'iron')
    for a in (-1,1):
        cyl((x+.12*a,y-.116,.169),(x+.12*a,y-.116,.206),.028,'edge',6)
    beam((x,y,.186),(X,Y,Z),.137,.157,'oxide')
    beam((x,y-.081,.211),(X,Y-.081,Z),.149,.028,'iron')
    box((x,y,.241),(.203,.207,.133),'rust')


def _telephone(x,y,z,radio=False):
    a=_Frame((x,y,z),-.14)
    a.box((0,0,.122),(.347,.237,.235),'iron',.025)
    a.box((0,-.12,.121),(.302,.019,.187),'green')
    a.box((-.064,-.133,.142),(.122,.01,.067),'lamp')
    for j in range(3):
        a.rod((.032+j*.041,-.13,.143),(.032+j*.041,-.152,.143),.017,'rubber')
    for j in range(6):
        a.box((-.1+j*.038,-.134,.066),(.013,.012,.036),'ink',.002)
    a.box((0,0,.259),(.389,.135,.056),'teal')
    a.line([(-.171,-.031,.293),(-.111,-.021,.338),(.111,-.021,.338),(.171,-.031,.293)],.026,'rubber')
    for s in (-1,1):
        a.rod((.154*s,-.022,.306),(.154*s,-.067,.263),.057,'tar')
    a.line([(-.176,-.038,.321),(-.24,-.096,.294),(-.248,-.492,.084),
            (-.171,-.491,-.209),(.139,-.449,-.102),(.208,-.415,.073),(.18,-.045,.104)],.009,'rubber')
    if radio:
        a.rod((.119,.077,.199),(.119,.077,.693),.011,'red')


def _desk(x,y,phone):
    # Small unpaid clerk's corner. Route chalked on the unfolding map.
    for s in (-1,1):
        for q in (-1,1):
            beam((x+s*.566,y+q*.302,.026),(x+s*.514,y+q*.238,.846),.044,.051,'steel')
        beam((x+s*.528,y-.269,.264),(x+s*.528,y+.269,.264),.046,.061,'rust')
    box((x,y,.788),(1.195,.568,.125),'timber')
    for j in range(4):
        box((x,y+(j-1.5)*.17,.881),(1.265,.166,.063),'wood' if j!=2 else 'pine')
    a=_Frame((x-.153,y-.024,.918),-.09)
    a.box((0,0,.002),(.722,.491,.009),'cream',.002)
    a.box((.012,0,.01),(.382,.48,.006),'sack',.002)
    path=[(-.329,-.037),(-.253,.134),(-.082,.187),(-.032,.058),(.112,-.079),(.253,.102),(.329,.076)]
    a.line([(u,v,.018) for u,v in path],.009,'blue')
    for u,v in path[1::2]:
        a.rod((u,v,.016),(u,v,.022),.023,'oxide')
    a.rod((-.317,-.212,.049),(-.317,.207,.049),.039,'chalk')
    a.rod((.146,-.173,.025),(.307,-.145,.025),.012,'red')
    if phone:
        _telephone(x+.388,y+.1,.917,True)
    else:
        cyl((x+.41,y+.169,.923),(x+.41,y+.169,1.071),.061,'teal')
        cyl((x+.41,y+.169,1.065),(x+.41,y+.169,1.078),.058,'tar')
        ring((x+.475,y+.169,.996),(0,1,0),.047,.011,'teal')
    wire([(x-.562,y+.26,.904),(x-.592,y+.26,1.327),(x-.391,y+.17,1.432),(x-.273,y+.057,1.382)],.021,'iron')
    cyl((x-.273,y+.057,1.396),(x-.21,y+.017,1.297),.037,'teal',24,.005,.119)
    ball((x-.21,y+.017,1.293),(.071,.066,.04),'lamp')
    # Seat pushed under the lip of the desk.
    for i in range(3):
        t=i*tau/3
        beam((x+.123+.214*cos(t),y-.377+.214*sin(t),.024),
             (x+.123+.117*cos(t),y-.377+.117*sin(t),.503),.053,.048,'timber')
    cyl((x+.123,y-.377,.49),(x+.123,y-.377,.549),.205,'wood',24,.017)


def _locker(a,j,y,z,x,l,coat):
    # Solid pressed metal numbered inspection covers. No internal geometry.
    nose=x+l/2
    a.box((x,y,z),(l,.371,.394),coat,.048)
    a.box((x,y,z+.193),(l-.092,.186,.03),'teal' if coat=='teal' else 'steel')
    a.box((nose-.097,y,z),(.122,.389,.417),'iron',.021)
    a.cyl(nose-.042,nose+.018,y,z,.179,'steel',16)
    a.cyl(nose+.015,nose+.042,y,z,.157,'tar',24)
    a.cyl(nose+.039,nose+.053,y,z,.133,'oxide' if j%4 else 'ochre',24)
    a.text('%02d'%j,(nose+.056,y,z+.006),.155,'white',(pi/2,0,pi/2))
    a.box((nose+.037,y,z+.154),(.081,.194,.034),'edge')
    a.box((nose+.054,y,z-.139),(.058,.063,.059),'iron')
    a.box((nose-.292,y,z+.214),(.116,.252,.015),'cream')
    a.box((x-.31,y,z+.215),(.128,.218,.019),'iron')
    a.line([(x-.366,y-.064,z+.216),(x-.354,y-.051,z+.254),
            (x-.354,y+.051,z+.254),(x-.366,y+.064,z+.216)],.012,'edge')


def _bottle_bank(k,a):
    banks=[(5,.0,.0,1.887)] if k==0 else [(5,.0,.0,2.118),(4,.487,-.265,2.056)]
    for level,(count,z,x,length) in enumerate(banks):
        span=.407*count
        a.box((x,0,z-.234),(length-.024,span,.082),'iron')
        a.box((x-length/2+.056,0,z),(.112,span+.034,.461),'oxide')
        for j in range(count):
            y=(j-(count-1)*.5)*.407
            _locker(a,j+level*5+1,y,z,x,length,['teal','teal','blue','teal','teal'][j])
        for t in (-.704,.477):
            a.box((x+t,0,z+.236),(.097,span+.078,.067),'rust')
            for s in (-1,1):
                a.box((x+t,s*(span/2+.017),z),(.107,.053,.541),'oxide')
                a.rod((x+t,s*(span/2+.041),z+.188),(x+t,s*(span/2+.064),z+.188),.029,'silver')
        for s in (-1,1):
            side=s*(span/2+.053)
            a.box((x-.039,side,z-.044),(length-.128,.063,.176),'oxide')
            a.box((x-.042,side+s*.031,z-.123),(length-.145,.037,.028),'edge')
            if s<0:
                a.text('WATER    /    05',(x-.146,side-.036,z-.041),.114,'white')
        if k==1:
            # The raised crate has a comb of crooked folded fins.
            for j in range(count+1):
                y=(j-count*.5)*.407
                coords=[(-1.,.169),(-.926,.521),(-.726,.521),(-.21,.178)]
                verts=[a.p(x+t,y+q,z+h) for q in (-.016,.016) for t,h in coords]
                mesh(verts,[(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],'oxide',.008)
                a.box((x-.826,y,z+.521),(.211,.047,.028),'cream')
    a.text('DP   B-05',(-.039,0,.218 if not k else .705),.202,'white',(0,0,pi/2))


def _long_pair(a):
    for s in (-1,1):
        y=.428*s
        for t in (-.242,.242):
            a.box((.087,y+t,-.128),(3.174,.064,.184),'oxide')
            a.box((.091,y+t,-.026),(3.196,.086,.048),'edge')
            a.box((.087,y+t,-.217),(3.201,.107,.048),'iron')
        for x in (-1.287,-.727,.116,.932,1.532):
            a.box((x,y,-.17),(.077,.584,.201),'steel')
        a.box((-.102,y,.011),(2.682,.375,.358),'teal',.078)
        a.box((-.142,y,.191),(2.45,.163,.039),'blue')
        for x in (-1.32,-1.188,.691,1.166):
            a.box((x,y,.017),(.082,.402,.391),'iron' if x<0 else 'cream',.029)
        a.box((1.302,y,.009),(.171,.334,.301),'ochre',.046)
        a.box((1.389,y,.007),(.02,.261,.213),'ink')
        a.text('0%d'%(1 if s<0 else 2),(1.401,y,.009),.157,'white',(pi/2,0,pi/2))
        a.text('B - 05',(-.282,y,.216),.189,'white',(0,0,0))
        for j in range(6):
            a.box((-.917+j*.124,y,.218),(.042,.189,.019),'iron')
        a.line([(-1.34,y-.226,-.083),(-1.503,y-.285,-.077),(-1.401,y-.373,-.224),(-.713,y-.281,-.208)],.022,'copper')
    for x in (-1.009,.401):
        a.box((x,0,-.229),(.179,1.788,.153),'oxide')


def rack(k):
    """B-05. One row, high comb, long pair."""
    h=[1.668,1.941,1.789][k]
    for s in (-1,1):
        for t in (-1,1):
            _foot(.936*s,.847*t,(.314*s,.639*t,h-.387))
        beam((-.946,s*.847,.293),(.946,s*.847,.293),.1,.118,'iron')
        beam((-.311,s*.637,h-.463),(.895,s*.823,.301),.062,.069,'steel')
        beam((.314,s*.644,h-.441),(-.904,s*.818,.298),.066,.079,'steel')
        beam((s*.936,-.873,.256),(s*.936,.872,.256),.137,.124,'timber')
    for x in (-.352,.34):
        box((x,0,h-.392),(.199,1.936,.166),'rust')
    for s in (-1,1):
        box((0,.709*s,h-.269),(.702,.224,.358),'iron',.045)
        cyl((0,.73*s,h-.257),(0,.942*s,h-.257),.191,'oxide',20)
        cyl((0,.922*s,h-.257),(0,.993*s,h-.257),.131,'steel',16)
    box((0,-.827,.849),(1.226,.068,.308),'iron')
    _plaque(0,-.882,.849,'B-05')
    for j in range(6):
        box((-.847+j*.308,-1.164,.053),(.296,.646,.101),'wood' if j%3 else 'timber',.008)
    if k==2:
        _desk(-.932,-1.154,True)
        # Slender field telephone mast and slack lead.
        cyl((-1.424,-.851,.024),(-1.424,-.851,2.485),.036,'iron')
        for z in (2.148,2.301,2.458):
            cyl((-1.424,-.851,z),(-1.424,-.851,z+.048),.058,'chalk')
        wire([(-1.424,-.851,2.472),(-1.287,-.783,1.689),(-.984,-.984,1.237),(-.554,-1.029,1.055)],.013,'rubber')
    else:
        _stores(-.743,-1.219,.106,'wood',.043)
        _stores(.335,-1.194,.106,'teal',-.047)
        _stores(.372,-1.197,.467,'wood',-.126)
    _stores(1.249,-.338,0.,'green',1.4)
    a=_Frame((.02,.043,h),-.374,[.479,.678,.508][k])
    if k==2:
        _long_pair(a)
    else:
        _bottle_bank(k,a)
    a.line([(-.531,-.967,-.152),(-.673,-1.126,-.282),(-.86,-.891,-.569),
            (-.433,-.826,-.649),(-.141,-.879,-.322)],.027,'rubber')


def _watch_base(k):
    # Salvage angle tower. One narrow timber landing on the ladder side.
    for s in (-1,1):
        for t in (-1,1):
            _foot(.847*s,.716*t,(.558*s,.464*t,1.991))
        beam((-.858,s*.712,.257),(.858,s*.712,.257),.111,.112,'iron')
        beam((-.714,s*.591,1.127),(.714,s*.591,1.127),.098,.114,'teal')
        beam((-.823,s*.698,.284),(.687,s*.59,1.123),.064,.079,'steel')
        beam((.672,s*.59,1.147),(-.535,s*.469,1.964),.062,.082,'steel')
        beam((.819,s*.719,.283),(-.716,s*.613,1.123),.052,.053,'iron')
        beam((.693*s,-.574,1.134),(.693*s,.574,1.134),.094,.105,'oxide')
        beam((.799*s,.671,.294),(.571*s,-.439,1.943),.072,.082,'steel')
        beam((.776*s,-.669,.303),(.541*s,.441,1.97),.063,.062,'teal')
        box((-.212,s*.493,1.992),(1.985,.154,.175),'oxide')
        box((-.206,s*.493,2.074),(2.013,.181,.032),'edge')
        for x in (-.549,.533):
            box((x,s*.577,1.973),(.223,.036,.224),'steel')
            for q in (-1,1):
                cyl((x+.063*q,s*.588,1.971),(x+.063*q,s*.616,1.971),.026,'iron',6)
    for j in range(10):
        box((j*.193-1.08,.057,2.125),(.186,1.398,.091),
            'pine' if j==0 else ('wood' if j<4 or j>7 else 'timber'))
    box((.169,.068,2.186),(1.086,1.311,.083),'iron')
    rail=[(-1.139,-.556),(-.514,-.572),(-1.139,.716),(-.431,.716),(.696,.716)]
    for x,y in rail:
        cyl((x,y,2.11),(x,y,2.991),.024,'oxide',12)
        cyl((x,y,2.122),(x,y,2.277),.043,'iron',10)
    for l,r in ((0,1),(2,4)):
        for z in (2.617,2.958):
            cyl((*rail[l],z),(*rail[r],z),.017 if z<2.9 else .027,'ochre' if z>2.9 else 'steel',12)
    # Clear passage up the inclined ladder.
    for s in (-1,1):
        y=.101+.227*s
        beam((-1.569,y,.027),(-1.182,y,2.211),.048,.059,'teal')
        wire([(-1.201,y,2.102),(-1.13,y,2.47),(-.983,y,2.531),(-.89,y,2.157)],.021,'iron')
    for j in range(8):
        z=.206+.262*j; x=-1.57+z*.177
        cyl((x,-.141,z),(x,.346,z),.019,'edge',10)
    # Windward instrument case, coil, and loose supply cable.
    box((.278,.061,.575),(.675,.659,.912),'iron',.044)
    box((.278,.061,1.037),(.706,.704,.095),'teal')
    box((.617,.061,.619),(.077,.581,.64),'blue')
    for j in range(6):
        box((.669,.066,.475+j*.068),(.084,.425,.026),'steel',.004,(0,.17,0))
    for j in range(4):
        ring((.592,-.518-j*.031,1.443),(0,1,0),.204+j*.008,.016,'rubber',20)
    box((.578,-.556,1.638),(.092,.283,.056),'ochre')
    wire([(.539,-.568,1.681),(.381,-.558,1.439),(.408,-.589,.791),(.596,-.089,.386)],.019,'rubber')
    wire([(.493,-.481,1.839),(.717,-.527,1.141),(.744,-.354,.984),(.545,-.225,.848)],.021,'copper')
    _plaque(-.039,-.614,1.914,'N-10')
    _desk(-.369,-1.078,k==2)
    _stores(1.204,-.098,0.,'teal',1.311)
    _stores(1.209,-.058,.359,'wood',1.213)


def _yoke(x,y,base,h,yaw,r):
    # Cast yoke shared by the lanterns and the relay dish.
    a=_Frame((x,y,h),yaw)
    bottom=base-h
    rr=.147 if r<.481 else .19
    cyl((x,y,base-.028),(x,y,base+.098),rr*1.43,'iron',24)
    cyl((x,y,base+.058),(x,y,base+.182),rr,'teal',24)
    cyl((x,y,base+.172),(x,y,base+.212),rr*1.12,'brass',24)
    a.box((0,0,bottom+.218),(.127,2*r+.219,.122),'oxide',.022)
    for s in (-1,1):
        side=s*(r+.076)
        a.box((0,side,bottom/2+.1),(.154,.084,.25-bottom-.312),'oxide',.023)
        a.box((-.053,side+s*.045,bottom/2+.071),(.039,.03,max(.067,-bottom-.245)),'edge')
        a.rod((0,side-s*.137,0),(0,side+s*.071,0),.121,'iron')
        a.rod((0,side+s*.065,0),(0,side+s*.093,0),.084,'teal')
        a.rod((0,side+s*.093,0),(0,side+s*.117,0),.047,'brass')
    a.line([(-.12,-r-.068,0),(-.238,-r-.109,-.178),(-.226,-r-.091,bottom+.064),
            (-.059,-.291,bottom+.181),(-.097,-.203,bottom+.111)],.021,'rubber')


def _lamp(x,y,base,h,yaw,rise,r,coat):
    _yoke(x,y,base,h,yaw,r)
    a=_Frame((x,y,h),yaw,rise)
    # Rolled outer skin, a silvered hollow reflector and rain lip.
    a.cyl(-1.277*r,-1.182*r,0,0,r*.463,'iron',24,r*.592)
    a.cyl(-1.185*r,-.87*r,0,0,r*.588,coat,32,r*.777)
    a.cyl(-.877*r,-.652*r,0,0,r*.775,'steel',32,r*.824)
    a.cyl(-.662*r,.229*r,0,0,r*.839,coat,32,r*.909)
    a.shell([(.204*r,.906*r),(.536*r,.982*r),(.661*r,.992*r),(.767*r,r)],coat)
    a.shell([(.737*r,.893*r),(.491*r,.781*r),(.394*r,.622*r),(.327*r,.418*r),
             (.283*r,.241*r),(.271*r,.077*r)],'silver')
    a.shell([(.783*r,r),(.791*r,.899*r),(.695*r,.861*r)],'iron')
    a.shell([(.778*r,1.021*r),(1.054*r,1.059*r),(1.119*r,1.048*r)],'teal',(-1.032,.987),24)
    a.shell([(1.114*r,1.05*r),(1.121*r,.998*r)],'edge',(-1.032,.987),24)
    for u,v,c in ((-.934,.769,'iron'),(-.592,.85,'oxide'),(.17,.909,'iron'),(.567,.982,'brass'),(.758,.994,'edge')):
        a.rim(u*r,0,0,v*r,.041*r,c)
    for t in range(8):
        theta=t*tau/8.
        a.rod((-.559*r,.844*r*sin(theta),.844*r*cos(theta)),(.149*r,.909*r*sin(theta),.909*r*cos(theta)),r*.029,'steel')
        a.rod((.769*r,.948*r*sin(theta),.948*r*cos(theta)),(.819*r,.948*r*sin(theta),.948*r*cos(theta)),r*.033,'iron')
    a.cyl(.245*r,.434*r,0,0,r*.241,'brass')
    ball(a.p(.419*r,0,0),(.302*r,.253*r,.253*r),'lamp',a.r,n=24)
    # Pale glass viewed behind a fine crossed grille.
    for j in (-2,-1,0,1,2):
        q=j*.265*r; lim=sqrt((r*.936)**2-q*q)
        a.rod((.791*r,q,-lim),(.791*r,q,lim),.014*r,'iron')
    for s in (-1,1):
        a.rod((.817*r,-.909*r,s*.237*r),(.817*r,.909*r,s*.237*r),.021*r,'steel')
    a.rim(.815*r,0,0,.478*r,.018*r,'brass')
    # Salvaged rear switchbox and a leather handle on top.
    a.box((-.523*r,0,.826*r),(.611*r,.597*r,.17*r),'iron')
    a.box((-.511*r,0,.938*r),(.583*r,.569*r,.105*r),'teal')
    for j in range(5):
        a.box((r*(-.739+j*.104),0,.996*r),(.047*r,.417*r,.036*r),'tar',.002)
    a.line([(-.637*r,0,1.012*r),(-.584*r,0,1.164*r),(-.118*r,0,1.164*r),(-.074*r,0,.882*r)],.023,'leather')
    a.line([(-1.231*r,0,-.327*r),(-1.294*r,-.424*r,-.811*r),
            (-.548*r,-.942*r,-.982*r),(-.155*r,-.987*r,-.007*r)],.016,'rubber')


def _dish():
    x,y,h=.143,.199,3.056
    yaw=-.757
    _yoke(x,y,2.214,h,yaw,.631)
    a=_Frame((x,y,h),yaw,.642)
    a.cyl(-.572,-.236,0,0,.163,'iron',24,.319)
    a.cyl(-.493,-.356,0,0,.249,'teal',24,.263)
    a.rim(-.361,0,0,.261,.026,'oxide')
    # Hand-beaten segments, concentric seams and slung feed housing.
    n=16
    profile=[(-.242,.041),(-.221,.243),(-.166,.431),(-.09,.606),(.012,.741),(.129,.852)]
    for j in range(n):
        arc=(tau*j/n,tau*(j+1)/n)
        a.shell(list(reversed(profile)),['edge','silver','edge','cream','edge','silver','steel','edge'][j%8],arc,5)
        a.shell([(t-.033,r) for t,r in profile],'teal' if j%5!=4 else 'blue',arc,5)
        sn,cs=sin(arc[0]),cos(arc[0])
        a.line([(t+.004,r*sn,r*cs) for t,r in profile[1:]],.007,'steel')
        if j%2==1:
            a.rod((-.401,.159*sn,.159*cs),(.095,.845*sn,.845*cs),.019,'iron')
    a.rim(.117,0,0,.858,.034,'teal')
    a.rim(.133,0,0,.841,.014,'cream')
    a.rim(-.087,0,0,.604,.009,'edge')
    for j in range(3):
        t=j*tau/3+.105
        a.rod((.12,.847*sin(t),.847*cos(t)),(.662,.041*sin(t),.041*cos(t)),.017,'iron')
    a.cyl(.526,.617,0,0,.126,'iron')
    a.cyl(.619,.761,0,0,.106,'oxide',20,.083)
    a.cyl(.761,.79,0,0,.067,'cream',16)
    a.cyl(-.25,-.19,0,0,.155,'teal')
    for x,y,z in [(-1.067,.631,4.014),(-.779,.649,3.776)]:
        cyl((x,y,2.147),(x,y,2.637),.071,'iron')
        cyl((x,y,2.572),(x,y,2.875),.053,'red')
        cyl((x,y,2.833),(x,y,z),.024,'red',12,.003,.012)
        for j in (0,1):
            cyl((x,y,2.741+j*.095),(x,y,2.795+j*.095),.061,'chalk')
        ball((x,y,z),.033,'red')
        wire([(x,y,2.597),(x-.063,y-.108,2.421),(x-.136,y-.135,1.931),(-.677,-.263,1.377),
              (-.083,-.601,1.091),(.088,-.964,1.04)],.013,'rubber')
    box((-.907,.586,2.338),(.594,.28,.275),'teal')
    label('N - 10',(-.91,.443,2.345),.157,'white')


def spot(k):
    """N-10. One harbour lamp, a crossing pair, relay reflector."""
    _watch_base(k)
    if k==0:
        _lamp(.173,.043,2.221,3.07,-.654,.319,.58,'teal')
        # Small spare lens cabinet under the north rail.
        box((-.529,.299,2.309),(.413,.459,.302),'blue',.026)
        box((-.529,.299,2.471),(.448,.489,.057),'steel')
        label('GLASS',(-.528,.302,2.502),.131,'white',(0,0,0))
    elif k==1:
        box((.153,.011,2.271),(.461,1.74,.129),'oxide')
        beam((.217,.251,2.339),(.017,.607,2.668),.121,.109,'iron')
        box((.027,.564,2.516),(.192,.247,.407),'teal')
        box((.046,.572,2.699),(.502,.421,.089),'steel')
        _lamp(.189,-.553,2.328,2.951,-.265,.477,.434,'teal')
        _lamp(.044,.581,2.733,3.365,-1.143,.127,.397,'oxide')
    else:
        _dish()
        box((.497,-.586,2.196),(.394,.402,.082),'steel')
        _lamp(.49,-.593,2.233,2.61,-.903,.089,.213,'teal')
