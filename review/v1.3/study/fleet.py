"""Dustline | field vehicles, local +X points ahead. Units in metres."""
import math, random
from math import cos,sin,pi,radians
from mathutils import Vector

def _loft(rings,mat,closed=True):
    n = len(rings[0])
    v = [tuple(x) for ring in rings for x in ring]
    f = []
    for j in range(len(rings)-1):
        for i in range(n):
            a=j*n+i; b=j*n+(i+1)%n
            f.append((a,b,b+n,a+n))
    if closed:
        f += [tuple(range(n-1,-1,-1)),tuple(range(len(v)-n,len(v)))]
    return _geo(v,f,mat)

def _panel(pts,y0,y1,m):
    return _loft([[(x,y,z) for x,z in pts] for y in [max(y0,y1),min(y0,y1)]],m)

def _rounded(xa,xb,w,z,r):
    pts=[]
    for i,(x,y) in enumerate([(xb-r,w-r),(xa+r,w-r),(xa+r,-w+r),(xb-r,-w+r)]):
        for j in range(5):
            a=(i+j/4)*pi/2
            pts.append((x+r*cos(a),y+r*sin(a),z))
    return pts

def _shell(slices,m):
    return _loft([_rounded(*r) for r in slices],m)

def _run(points,r,m):
    for a,b in zip(points,points[1:]):
        _tube(a,b,r,m)

def _arch(x,z,r,wall,side,w,thick,m):
    rings=[]
    for a in [pi*i/18 for i in range(19)]:
        rings.append([(x+cos(a)*(r+dr),side*(w+dw),z+sin(a)*(r+dr)) for dw,dr in [(0,0),(-thick,0),(-thick,wall),(-.012,wall),(0,wall-.014)]])
    _loft(rings if side>0 else [r[::-1] for r in rings],m)

def _chips(x,y,z,w,d,count,m,face='z',seed=0):
    rnd=random.Random(int(173*x+317*z+seed))
    verts=[]; faces=[]
    for j in range(count):
        xc=rnd.uniform(-w*.5,w*.5)
        yc=rnd.uniform(-d*.5,d*.5)
        rx=rnd.uniform(.011,.073)
        ry=rnd.uniform(.004,.021)
        f=[]
        for k in range(8):
            a=k*pi/4
            b=rnd.uniform(.4,1.1)
            u,v=xc+rx*cos(a)*b,yc+ry*sin(a)*b
            f.append(len(verts))
            verts.append((x+u,y+v,z) if face=='z' else (x+u,y,z+v))
        faces.append(tuple(f if face=='z' or y<0 else f[::-1]))
    _geo(verts,faces,m)

from yardkit import *
_geo=mesh
_tube=cyl

def _wheel(x,s,y,r,t,big=False,inside=False):
    z=r-.009
    def disk(a,b,rr,m,n=32):
        cyl((x,s*(y+a),z),(x,s*(y+b),z),rr*r,m,n,.032 if rr==1 else .005)
    h=t*.5
    disk(-h,h,1,'rubber',48)
    top=s*(y+h)
    ring((x,top,z),(0,1,0),r*.79,.013,'rubber',40)
    # staggered outer lugs, packed into one mesh per tyre
    V=[]; F=[]
    for i in range(36):
        for sign in (-1,1):
            a=(i+.22*sign)*pi/18
            k=len(V)
            for q in (r-.015,r+.008):
                for u,v in [(0,-.055),(.92,-.038),(.92,.042),(0,.053)]:
                    V.append((x+q*cos(a+v),y*s+h*sign*u,z+q*sin(a+v)))
            for face in [(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]:
                F.append(tuple(k+j for j in (face if sign==1 else face[::-1])))
    mesh(V,F,'rubber')
    if inside: return
    disk(h-.02,h+.009,.589,'tar')
    disk(h+.005,h+.018,.544,'steel')
    ring((x,top+s*.02,z),(0,1,0),.518*r,.015,'edge',36)
    disk(h+.012,h+.02,.444,'iron')
    disk(h+.015,h+.035,.365,'edge' if big else 'ochre')
    disk(h+.02,h+.071,.175,'steel',12)
    disk(h+.066,h+.077,.122,'iron',12)
    for j in range(8 if big else 6):
        a=2*pi*j/(8 if big else 6)
        u=x+r*.252*cos(a); v=z+r*.252*sin(a)
        cyl((u,top+.031*s,v),(u,top+.05*s,v),.015,'iron',6)
        u=x+r*.455*cos(a); v=z+r*.455*sin(a)
        cyl((u,top+.017*s,v),(u,top+.022*s,v),.026,'tar',10)

def _mark(x,y,z,a):
    _panel([(x-.44*a,z),(x+.44*a,z),(x,z+.58*a)],y,y-.006,'chalk')
    _panel([(x-.43*a,z-.07*a),(x-.22*a,z-.38*a),(x+.22*a,z-.38*a),(x+.43*a,z-.07*a)],y,y-.006,'water')

def _stripe(xa,xb,za,zb,y,w,m='chalk'):
    a=-math.atan2(zb-za,xb-xa)
    box(((xa+xb)/2,y,(za+zb)/2+.003),(math.hypot(zb-za,xb-xa),w,.006),m,.001,(0,a,0))

def _pane(xa,xb,za,zb,wa,wb,wiper):
    def sheet(lo,hi,m,off,d):
        def pt(u,v):
            return (xa+(xb-xa)*u+off,(wa+(wb-wa)*u-d)*v,za+(zb-za)*u+off*.4)
        mesh([pt(lo,-1),pt(lo,1),pt(hi,1),pt(hi,-1)],[(0,1,2,3)],m)
    sheet(.045,.97,'tar',.008,0)
    sheet(.09,.925,'glass',.015,.03)
    def glint(verts,paint):
        mesh([(xa+(xb-xa)*u+.022,(wa+(wb-wa)*u-.037)*v,za+(zb-za)*u+.01) for u,v in verts],[(0,1,2,3)],paint)
    glint([(.81,-.96),(.654,.98),(.91,.98),(.91,-.96)],'#455352')
    glint([(.749,-.899),(.81,-.84),(.36,-.24),(.277,-.198)],'#4c5353')
    for s in [-1,1]:
        y=s*wa*.47
        a=(xa+.04,y+.26,za+.046); b=(xa+(xb-xa)*.20+.045,y-.11,za+.20*(zb-za))
        cyl(a,b,.013,'iron')
        beam((b[0],y-.37,b[2]),(b[0],y+.17,b[2]),.02,.023,'rubber')
    if wiper: beam((xa+.019,0,za+.04),(xb+.019,0,zb-.04),.04,.03,'iron')

def pickup():
    # ladder frame, axle casings and visible spring stacks
    for s in [-1,1]:
        box((0,.49*s,.45),(4.65,.12,.195),'iron')
        for x in [-1.405,1.535]:
            _wheel(x,s,.787,.382,.248)
            cyl((x,0,.377),(x,.758*s,.377),.071,'iron')
            _arch(x,.385,.415,.061,s,.954,.185,'blue' if x<0 else 'steel')
            _arch(x,.385,.453,.022,s,.961,.018,'edge')
            box((x-.438,s*.792,.309),(.034,.291,.262),'rubber',.01,(0,-.13,0))
    box((.812,0,.67),(2.901,1.473,.585),'iron',.054)
    # pressed steel bodywork wraps around the wheel openings
    for s in [-1,1]:
        for x,xa,xb,top,pa in [(-1.405,-2.351,-.699,1.079,'blue'),(1.535,.843,2.319,1.021,'blue')]:
            pts=[(xa,.407),(xa,top),(xb,top),(xb,.407)]
            pts.extend((x+.426*cos(i*pi/22),.391+.426*sin(i*pi/22)) for i in range(23))
            _panel(pts[::-1],s*.65,s*.889,pa)
            box(((xa+xb)/2,s*.892,.964),(xb-xa,.02,.038),'blue')
            box(((xa+xb)/2,s*.906,.952),(xb-xa,.01,.012),'edge')
        # short cab, welded-in donor door
        box((.087,s*.813,.749),(1.477,.168,.65),'blue',.056)
        box((.098,s*.901,.758),(1.208,.021,.579),'tar',.008)
        box((.098,s*.913,.758),(1.183,.022,.554),'green' if s<0 else 'blue',.011)
        box((.098,s*.93,.538),(1.13,.01,.034),'steel')
        box((-.326,s*.939,.958),(.184,.037,.048),'iron')
        box((-.326,s*.96,.961),(.161,.02,.022),'silver')
        box((.05,s*.845,.414),(1.478,.118,.083),'steel')
        cyl((-.60,s*.965,.364),(.805,s*.965,.364),.036,'edge')
        for t in [-.38,.48]:
            cyl((t,.75*s,.368),(t,.96*s,.368),.028,'iron')
        # window gaskets follow inward lean
        def side_window(loop,m,d):
            v=[(x,s*(.871-(z-1.09)*.157+d),z) for x,z in loop]
            mesh(v, [tuple(range(len(v))) if s<0 else tuple(reversed(range(len(v))))],m)
        side_window([(-.482,1.085),(.807,1.085),(.785,1.17),(.374,1.624),(-.454,1.624)],'rubber',.017)
        side_window([(-.435,1.121),(.746,1.121),(.737,1.157),(.355,1.586),(-.408,1.586)],'glass',.021)
        side_window([(-.38,1.45),(.391,1.515),(.334,1.573),(-.38,1.573)],'#435251',.023)
        beam((.416,s*.896,1.095),(.372,s*.814,1.596),.028,.031,'steel')
        beam((-.476,s*.896,1.09),(.78,s*.896,1.09),.035,.038,'edge')
        beam((.526,s*.865,1.104),(.615,s*1.079,1.24),.025,.03,'iron')
        box((.616,s*1.084,1.244),(.083,.191,.124),'steel',.03,(0,0,-s*.17))
        box((.574,s*1.084,1.244),(.009,.16,.095),'glass',.004,(0,0,-s*.17))
        _chips(-1.51,s*.89,.915,1.43,.057,18,'rust','y')
        _chips(.054,s*.927,.591,1.05,.058,12,'rust','y')
    _mark(.36,-.93,.777,.257)
    label('17',(-.072,-.934,.767),.178,'white')
    _shell([(-.651,.985,.899,1.006,.091),(-.638,.924,.881,1.092,.083),(-.567,.428,.791,1.644,.07),(-.52,.385,.755,1.688,.067)],'blue')
    _pane(.924,.428,1.092,1.644,.795,.718,False)
    box((-.611,0,1.357),(.023,1.362,.412),'glass',.011,(0,.125,0))
    _shell([(-.613,.487,.844,1.629,.096),(-.613,.487,.844,1.655,.096),(-.541,.398,.773,1.712,.146),(-.462,.312,.69,1.725,.149)],'blue')
    for y,w in [(.287,.293)]:
        _stripe(-.462,.312,1.725,1.725,y,w)
        _stripe(-.541,-.462,1.712,1.725,y,w)
        _stripe(.312,.398,1.725,1.712,y,w)
        _stripe(.398,.487,1.712,1.655,y,w)
    for y in [-.67,.67]:
        box((-.079,y,1.717),(.748,.022,.023),'blue')
    _chips(-.22,-.12,1.726,.41,1.026,17,'rust')
    _chips(.07,.282,1.733,.431,.28,13,'blue')
    # long sloping hood, folded edges and fresh-air intakes
    _shell([(.832,2.331,.892,.966,.064),(.84,2.331,.892,1.015,.064),(.871,2.304,.835,1.039,.07)],'blue')
    def hoodz(x): return 1.151-.044*x
    _stripe(.888,2.267,hoodz(.888)-.024,hoodz(2.267)-.024,0,1.50,'iron')
    box((1.579,0,hoodz(1.579)-.025),(1.37,1.447,.05),'blue',.02,(0,.044,0))
    # A replacement bonnet with an interrupted waterline stencil.
    for sign in [1]:
        dx=Vector((1.643,-.119,hoodz(1.643)+.009))
        u=Vector((0,1,0))*.523
        up=Vector((1.,0,-.044))*.52
        mesh([dx+up*.641,dx+.446*u,dx-.446*u],[(0,1,2)],'cream')
        mesh([dx-.072*up-.427*u,dx-.072*up+.427*u,dx-.368*up+.219*u,dx-.368*up-.219*u],[(0,1,2,3)],'water')
    for s in [-1,1]:
        _stripe(.948,2.209,hoodz(.948)+.003,hoodz(2.209)+.003,s*.608,.02,'edge')
        for i in range(10):
            y=s*(.143+i*.04)
            box((.963,y,1.112),(.083,.018,.008),'iron',.003)
        for x in ([1.971,2.05,2.129] if s<0 else []):
            box((x,-.365,hoodz(x)+.004),(.043,.268,.01),'iron',.005,(0,.044,0))
            box((x+.015,-.365,hoodz(x)+.009),(.012,.27,.009),'steel')
        for x in [2.163]:
            box((x,.582*s,hoodz(x)+.01),(.127,.067,.013),'steel')
            cyl((x,.582*s,hoodz(x)),(x,.582*s,hoodz(x)+.039),.02,'edge')
    _chips(2.157,.289,hoodz(2.157)+.011,.12,.262,12,'rust')
    # broad recessed grille with round sealed-beam lamps
    box((2.267,0,.717),(.152,1.747,.564),'blue',.056)
    box((2.341,0,.806),(.053,1.73,.325),'edge',.026)
    box((2.362,0,.806),(.045,1.676,.273),'tar',.021)
    for z in [.717,.775,.833,.891]:
        box((2.394,0,z),(.024,1.066,.018),'steel',.004)
    for s in [-1,1]:
        for x,r,pa in [(2.383,.129,'iron'),(2.406,.113,'silver'),(2.419,.094,'lamp')]:
            cyl((x-.025,s*.684,.812),(x,s*.684,.812),r,pa,32)
        box((2.18,s*.899,.887),(.135,.021,.059),'amber')
        box((2.359,s*.598,.598),(.045,.21,.066),'amber')
        box((2.444,s*.462,.48),(.089,.084,.246),'iron',.02)
    box((2.34,0,.476),(.195,1.863,.161),'steel',.041)
    box((2.435,0,.48),(.018,.347,.118),'cream')
    label('DL  17',(2.447,0,.475),.091,'ink',(pi/2,0,pi/2))
    box((2.409,0,.807),(.032,.111,.068),'oxide')
    # open ribbed bed, wood side slats, gate and bumper
    box((-1.529,0,.583),(1.704,1.477,.178),'steel')
    for j in range(10):
        y=(j-4.5)*.128
        box((-1.519,y,.676),(1.63,.067,.018),'edge')
    for x in [-.748,-2.301]:
        box((x,0,.852),(.095,1.751,.467),'blue',.024)
    for s in [-1,1]:
        box((-1.52,s*.804,1.087),(1.68,.189,.04),'blue')
        _chips(-1.54,s*.818,1.109,1.528,.13,25,'rust')
        for x in [-.813,-2.207]:
            box((x,s*.773,1.153),(.069,.078,.205),'iron')
        box((-1.51,.777*s,1.192),(1.571,.053,.109),'wood',.006)
        for x in [-.813,-2.207]:
            cyl((x,s*.79,1.197),(x,s*.813,1.197),.02,'edge')
        box((-2.355,s*.81,.844),(.052,.127,.288),'red')
        box((-2.36,s*.81,.94),(.057,.132,.069),'amber')
        for x in [-2.212,-2.075]:
            box((x,s*.893,.733),(.074,.012,.226),'steel',.004,(0,-.29,0))
    box((-2.357,0,.48),(.178,1.858,.126),'steel',.024)
    # side rails and A-frame behind cab
    for s in [-1,1]:
        _run([(-1.442,s*.758,1.098),(-.837,s*.707,1.631),(-.795,s*.634,1.695)],.031,'steel')
        cyl((-.795,s*.706,1.098),(-.816,s*.706,1.635),.036,'steel')
    cyl((-.795,-.644,1.695),(-.795,.644,1.695),.032,'edge')
    # spare, canisters, tarpaulin roll lashed over tool chest
    ring((-1.704,.205,.806),(0,0,1),.291,.108,'rubber',36)
    cyl((-1.704,.205,.787),(-1.704,.205,.869),.21,'ochre',32)
    ring((-1.704,.205,.867),(0,0,1),.193,.014,'steel')
    cyl((-1.704,.205,.855),(-1.704,.205,.887),.075,'iron')
    for i in range(6):
        a=i*pi/3
        u,v=-1.704+.133*cos(a),.205+.133*sin(a)
        cyl((u,v,.866),(u,v,.881),.023,'iron')
    box((-1.082,0,.877),(.417,1.264,.394),'oxide',.032)
    box((-1.082,0,1.073),(.433,1.297,.067),'red',.018)
    for y in [-.42,.42]:
        box((-1.082,y,1.113),(.45,.044,.023),'edge')
        box((-1.314,y,1.058),(.023,.049,.115),'edge')
    for j in [0,1]:
        x=-1.536-j*.37
        box((x,-.419,.923),(.324,.204,.471),'red' if j==0 else 'ochre',.033)
        box((x,-.419,1.191),(.154,.034,.046),'iron')
        for a in [-.063,.063]:
            box((x+a,-.419,1.164),(.033,.041,.079),'iron')
        cyl((x+.115,-.419,1.15),(x+.115,-.419,1.183),.039,'steel')
    cyl((-1.069,-.402,1.219),(-1.069,.474,1.219),.135,'canvas',16,.036)
    for y in [-.251,.311]:
        cyl((-1.069,y-.027,1.219),(-1.069,y+.027,1.219),.14,'leather')
        box((-1.069,y,1.361),(.062,.064,.013),'edge')

def _tanker_chassis():
    # Dual drive axles, strapped fuel tank and stop boxes
    box((0,0,.836),(6.792,.968,.31),'iron',.028)
    for x in [-2.351,-1.174,2.219]:
        cyl((x,-1.007,.497),(x,1.007,.497),.103,'steel')
        ball((x,0,.514),(.247,.243,.20),'iron')
        for s in [-1,1]:
            _wheel(x,s,1.009,.501,.305,True)
            if x<0:
                _wheel(x,s,.688,.501,.298,True,True)
            _arch(x,.49,.548,.047,s,1.195,.413,'iron')
            _arch(x,.49,.568,.038,s,1.201,.032,'steel')
            if x!=-1.174:
                box((x-.553,s*.941,.376),(.044,.487,.471),'rubber',.015,(0,-.109,0))
                box((x-.593,s*.941,.198),(.014,.465,.042),'steel')
    box((-1.041,0,1.093),(4.80,2.345,.136),'steel',.025)
    for s in [-1,1]:
        box((-1.041,s*1.174,1.092),(4.79,.048,.106),'iron')
        for x in [-3.24,-2.54,-1.70,-.608,.22,1.181]:
            box((x,s*1.204,1.105),(.147,.019,.043),'amber')
        for x in [-2.644,-.075]:
            box((x,s*.614,1.202),(.164,.662,.201),'oxide')
    cyl((-.482,-.834,.68),(.601,-.834,.68),.273,'edge',32,.044)
    for x in [-.286,.411]:
        cyl((x-.03,-.834,.68),(x+.03,-.834,.68),.281,'iron',32)
        box((x,-.656,.736),(.063,.329,.407),'iron')
    cyl((.353,-1.047,.832),(.353,-1.12,.919),.076,'steel')
    for j in range(2):
        x=-.141+j*.631
        box((x,.811,.698),(.594,.644,.575),'green',.035)
        box((x,1.141,.701),(.517,.035,.5),'steel',.01)
        box((x,1.168,.83),(.129,.023,.077),'iron')
    box((-3.342,0,.698),(.203,2.221,.317),'iron',.021)
    for s in [-1,1]:
        box((-3.457,s*.914,.717),(.044,.291,.159),'red')
        box((-3.462,s*.716,.717),(.052,.101,.159),'amber')
        box((-3.237,s*.804,.476),(.121,.139,.384),'steel')
    box((-3.263,0,.348),(.173,2.293,.124),'edge')
    # front folding access stairs cut around the steering tyre
    for s in [-1,1]:
        box((3.031,s*.83,.732),(.424,.16,.629),'iron')
        for j in range(3):
            z=.397+j*.236
            box((3.011,s*1.021,z),(.453,.386,.052),'steel')
            box((3.011,s*1.207,z),(.455,.036,.044),'edge')
            for k in range(3):
                box((3.011,s*(1.087+.041*k),z+.029),(.374,.023,.011),'iron')
        box((2.312,s*1.136,1.101),(1.654,.101,.105),'steel')

def _lorrycab():
    # pressed corners, recessed seals and tinted split screen
    _shell([(1.44,3.36,1.067,1.036,.106),(1.41,3.417,1.147,1.157,.139),
            (1.41,3.417,1.147,1.837,.139),(1.438,3.396,1.133,1.957,.142),
            (1.496,3.208,1.056,2.735,.143),(1.541,3.119,1.017,2.821,.168)],'oxide')
    _pane(3.396,3.208,1.957,2.735,.993,.913,True)
    # engine cover under the cabin and front panel
    box((2.385,0,.883),(1.732,1.43,.497),'iron',.06)
    box((3.326,0,.911),(.146,2.229,.604),'oxide',.034)
    box((3.428,0,1.285),(.067,1.394,1.011),'steel',.033)
    box((3.454,0,1.285),(.047,1.303,.933),'tar',.02)
    for z in [1.001,1.598]:
        box((3.492,0,z),(.035,1.356,.042),'edge')
    for i in range(11):
        z=.851+i*.079
        box((3.48,0,z),(.034,1.238,.029),'iron' if i%3 else 'steel')
    box((3.507,0,1.301),(.036,.286,.187),'oxide',.021)
    label('S  6',(3.532,0,1.306),.12,'white',(pi/2,0,pi/2))
    box((3.379,0,.593),(.26,2.393,.325),'steel',.052)
    box((3.504,0,.645),(.019,2.201,.048),'edge')
    box((3.521,0,.571),(.026,.47,.153),'cream')
    label('DL  06',(3.54,0,.57),.115,'ink',(pi/2,0,pi/2))
    for s in [-1,1]:
        box((3.414,s*.898,1.097),(.074,.408,.439),'iron',.031)
        box((3.446,s*.898,1.217),(.046,.333,.095),'amber',.018)
        for y in [.806,.989]:
            cyl((3.446,s*y,1.005),(3.489,s*y,1.005),.094,'silver',24)
            cyl((3.481,s*y,1.005),(3.506,s*y,1.005),.073,'lamp',24)
        box((3.515,.633*s,.59),(.091,.173,.376),'rubber',.02)
        ring((3.563,.457*s,.495),(0,1,0),.065,.019,'oxide')
        for x in [3.002,3.062,3.122]:
            box((x,s*1.174,1.382),(.028,.01,.18),'red')
        # doors, sill, A pillar, corner glass, mirror arms
        box((2.526,1.149*s,1.524),(1.329,.021,.699),'rubber')
        box((2.526,1.166*s,1.524),(1.3,.024,.671),'oxide' if s<0 else 'red')
        box((2.526,1.184*s,1.245),(1.24,.017,.041),'rust')
        box((2.526,1.185*s,1.743),(1.234,.018,.051),'cream')
        box((2.03,1.194*s,1.626),(.184,.031,.061),'tar')
        box((2.03,1.214*s,1.646),(.179,.016,.027),'edge')
        box((3.086,1.187*s,1.78),(.112,.022,.041),'amber')
        for i in range(7):
            box((1.693,1.154*s,1.346+i*.065),(.198,.028,.028),'iron')
        def side(loop,m,off):
            pts=[(x,s*(1.133-.099*(z-1.957)+off),z) for x,z in loop]
            mesh(pts,[tuple(range(len(pts))) if s<0 else tuple(reversed(range(len(pts))))],m)
        side([(1.866,1.901),(3.239,1.901),(3.067,2.689),(1.921,2.689)],'rubber',.016)
        side([(1.91,1.953),(3.18,1.953),(3.035,2.644),(1.963,2.644)],'glass',.026)
        beam((2.862,s*1.177,1.949),(2.792,s*1.106,2.676),.047,.042,'steel')
        beam((1.856,s*1.184,1.897),(3.234,s*1.184,1.897),.029,.038,'edge')
        _run([(3.133,s*1.115,1.928),(3.248,s*1.349,2.02),(3.246,s*1.349,2.592),(3.052,s*1.099,2.673)],.019,'iron')
        box((3.252,s*1.381,2.339),(.104,.209,.359),'iron',.038,(0,0,-s*.207))
        box((3.198,s*1.381,2.339),(.017,.176,.32),'glass',.008,(0,0,-s*.207))
        _chips(2.547,s*1.18,1.351,1.13,.079,18,'rust','y')
    _mark(2.734,-1.186,1.487,.345)
    label('06',(2.168,-1.189,1.451),.243,'white')
    # curved roof cap with visor, emergency vent and cab lights
    _shell([(1.418,3.264,1.126,2.719,.138),(1.419,3.27,1.128,2.778,.146),
            (1.481,3.184,1.076,2.852,.166),(1.561,3.091,.989,2.888,.201)],'oxide')
    _stripe(3.181,3.417,2.794,2.734,0,2.116,'red')
    box((3.41,0,2.718),(.052,2.103,.071),'oxide')
    box((3.398,0,2.702),(.086,1.941,.017),'iron')
    for y,w in [(.376,.315),(.589,.032)]:
        _stripe(1.561,3.091,2.888,2.888,y,w)
        _stripe(3.091,3.184,2.888,2.852,y,w)
    for y in [-.933,-.782,.782,.933]:
        box((2.273,y,2.894),(1.164,.041,.023),'oxide')
    box((2.031,-.259,2.892),(.604,.711,.047),'iron',.02)
    box((2.031,-.259,2.934),(.543,.656,.054),'red',.024)
    for j in range(5):
        x=1.903+j*.062
        box((x,-.259,2.961),(.023,.534,.02),'oxide')
    for y in [-.927,-.33,0,.33,.927]:
        box((3.059,y,2.893),(.146,.096,.053),'iron')
        box((3.081,y,2.934),(.115,.08,.049),'amber',.022)
    cyl((1.768,-.791,2.873),(1.768,-.791,2.958),.104,'iron')
    cyl((1.768,-.791,2.957),(1.768,-.791,3.072),.082,'amber',24,.02,.071)
    _chips(2.699,-.185,2.891,.604,1.344,26,'rust')
    _chips(2.442,.379,2.896,1.263,.304,31,'oxide')

def _cistern():
    # elliptical pressure vessel, rolled end caps and paired hold-downs
    def hoops(slices,pa,closed=False):
        rings=[[(x,1.078*r*cos(i*pi/32),1.976+.847*r*sin(i*pi/32)) for i in range(64)] for x,r in slices]
        ob=_loft(rings,pa,closed)
        for p in ob.data.polygons:
            p.use_smooth=True
    end=[(.0,.042),(.009,.307),(.033,.56),(.067,.773),(.117,.901),(.173,.971),(.221,1)]
    hoops([(-3.359+x,r) for x,r in end]+[(.636-x,r) for x,r in end[::-1]],'cream',True)
    def band(a,b,r,pa):
        hoops([(a,r-.009),(a+.006,r),(b-.006,r),(b,r-.009)],pa)
    band(-2.063,-.722,1.008,'teal')
    for x in [-2.081,-.704]:
        band(x-.035,x+.035,1.012,'chalk')
    for x in [-2.808,.056]:
        band(x-.064,x+.064,1.033,'iron')
        band(x-.036,x+.036,1.038,'steel')
        for s in [-1,1]:
            cyl((x,s*1.118,1.162),(x,s*1.118,1.995),.024,'steel')
            box((x,s*1.087,1.223),(.127,.123,.074),'iron')
            cyl((x,s*1.118,1.224),(x,s*1.118,1.321),.044,'edge',6)
    for x in [-3.139,.414]:
        band(x-.019,x+.019,1.009,'rust')
    # surface-following enamel mark
    def hullpaint(shape,m):
        def point(x,t):
            return (-1.40+x,-1.094*cos(t),1.976+.86*sin(t))
        vv=[point(*p) for p in shape]
        mesh(vv,[tuple(range(len(vv)))],m)
    for i in range(9):
        a,b=i/9,(i+1)/9
        hullpaint([(-.318*(1-a),.174+.455*a),(.318*(1-a),.174+.455*a),(.318*(1-b),.174+.455*b),(-.318*(1-b),.174+.455*b)],'white')
    for i in range(6):
        a,b=i/6,(i+1)/6
        hullpaint([(-.168-.14*a,-.203+.323*a),(.168+.14*a,-.203+.323*a),(.168+.14*b,-.203+.323*b),(-.168-.14*b,-.203+.323*b)],'water')
    # fill neck, flanges, folding clamp and breather
    x=-1.386
    for z,r,h,m in [(2.751,.351,.113,'steel'),(2.858,.369,.056,'iron'),(2.908,.352,.042,'oxide'),(2.946,.293,.022,'red')]:
        cyl((x,0,z),(x,0,z+h),r,m,40,.01)
    ring((x,0,2.956),(0,0,1),.283,.013,'edge',36)
    for i in range(10):
        a=i*pi/5; u=x+.321*cos(a); v=.321*sin(a)
        cyl((u,v,2.936),(u,v,2.975),.021,'edge',6)
    _run([(x,-.118,2.962),(x,-.118,3.031),(x,.118,3.031),(x,.118,2.962)],.021,'iron')
    box((x-.191,0,2.971),(.064,.363,.009),'chalk')
    for z,r,h,m in [(2.765,.149,.064,'steel'),(2.819,.103,.112,'teal'),(2.927,.136,.032,'steel')]:
        cyl((-.404,0,z),(-.404,0,z+h),r,m,24)
    # grating and rolled handrail on far side, return ladder
    for y in [.397,.754]:
        box((-1.573,y,2.738),(3.546,.043,.109),'iron')
    for i in range(38):
        box((-3.294+i*.093,.572,2.779),(.046,.362,.034),'steel',.005)
    for x in [-3.282,-2.493,-1.652,-.848,.118]:
        cyl((x,.746,2.511),(x,.746,3.123),.022,'iron')
        beam((x,.411,2.765),(x,.747,2.523),.046,.048,'iron')
    for z in [2.937,3.127]:
        cyl((-3.302,.746,z),(.122,.746,z),.02,'edge')
    for y in [.377,.746]:
        wire([(-3.448,y,.926),(-3.448,y,2.759),(-3.414,y,3.038),(-3.248,y,3.121)],.024,'steel')
        cyl((-3.448,y,1.537),(-3.018,y,1.537),.032,'iron')
        cyl((-3.448,y,2.321),(-3.018,y,2.321),.032,'iron')
    for i in range(7):
        cyl((-3.448,.377,1.051+i*.258),(-3.448,.746,1.051+i*.258),.023,'edge')
    # near-side water feed, hose cradle and red shutoff wheel
    wire([(-3.352,0,1.926),(-3.479,-.027,1.752),(-3.465,-.35,1.442),(-3.393,-.881,1.384),(-3.102,-1.062,1.382),(-2.765,-1.081,1.373)],.072,'teal')
    cyl((-2.813,-1.08,1.371),(.064,-1.08,1.371),.079,'teal',24)
    for x in [-2.789,-2.381,-2.026,-1.283,-.48,.043]:
        cyl((x-.033,-1.08,1.371),(x+.033,-1.08,1.371),.093,'edge',20)
    for x in [-1.284,-.48]:
        box((x,-1.079,1.217),(.087,.11,.16),'iron')
    cyl((-2.198,-1.078,1.372),(-2.198,-1.265,1.661),.062,'steel')
    ring((-2.198,-1.26,1.664),(0,-1,.324),.224,.025,'red',32)
    for i in range(4):
        a=i*pi/2
        cyl((-2.198,-1.26,1.664),(-2.198+.224*cos(a),-1.26+.068*sin(a),1.664+.209*sin(a)),.017,'oxide')
    cyl((-2.198,-1.263,1.661),(-2.198,-1.323,1.682),.047,'iron',6)
    wire([(.052,-1.081,1.371),(.247,-1.08,1.372),(.353,-1.01,1.529),(.353,-.913,1.759)],.073,'teal')
    for r in [.158,.219,.28]:
        ring((-2.996,-1.149,1.811),(0,1,0),r,.034,'rubber',36)
    for x in [-3.126,-2.871]:
        box((x,-1.147,2.077),(.069,.121,.148),'leather')
    label('WATER',(-.355,-1.091,1.995),.143,'ink')
    label('9200 L',(-.355,-1.091,1.859),.081,'ink')

def _boom():
    # compact folded service crane and outriggers located aft of the cab
    box((1.033,0,1.289),(.562,2.227,.257),'oxide',.024)
    for s in [-1,1]:
        box((1.013,s*1.072,.951),(.219,.234,.915),'iron',.025)
        cyl((1.013,s*1.072,.351),(1.013,s*1.072,.697),.069,'silver')
        cyl((1.013,s*1.072,.312),(1.013,s*1.072,.385),.146,'steel')
        box((1.013,s*1.191,1.018),(.186,.019,.618),'ochre')
        for i in range(4):
            box((1.016,s*1.204,.793+.138*i),(.191,.012,.065),'iron',.004,(0,-.44,0))
    cyl((1.038,.608,1.394),(1.038,.608,1.537),.326,'iron',36)
    cyl((1.038,.608,1.531),(1.038,.608,1.621),.293,'edge',36)
    beam((1.032,.615,1.602),(1.032,.861,2.432),.344,.402,'oxide',.038)
    # main lift and return jib, articulated across the width of the truck
    beam((.981,.855,2.391),(.981,-.812,2.696),.263,.314,'ochre',.032)
    beam((.981,-.903,2.574),(.981,.339,2.098),.194,.202,'oxide',.026)
    beam((.981,.304,2.113),(.981,.588,2.014),.148,.133,'steel')
    for y,z,r in [(.824,2.392,.199),(-.848,2.655,.171),(.422,2.084,.111),(.509,1.733,.103)]:
        cyl((.808,y,z),(1.202,y,z),r,'ochre',20,.016)
        cyl((.786,y,z),(1.221,y,z),r*.617,'iron',20)
        cyl((.776,y,z),(1.241,y,z),r*.344,'edge',12)
    for x in [.791,1.193]:
        a=Vector((x,.508,1.742)); b=Vector((x,-.437,2.569))
        cyl(a,a.lerp(b,.674),.062,'red',20)
        cyl(a.lerp(b,.639),b,.037,'silver',16)
        cyl(a.lerp(b,.609),a.lerp(b,.696),.072,'iron')
        wire([(x,.592,1.538),(x,.923,1.874),(x,1.054,2.362),(x,.818,2.586),(x,-.631,2.831),(x,-.917,2.821),(x,-1.003,2.521),(x,-.803,2.427)],.018,'rubber')
    for y in [-.614,-.489,.493,.618]:
        box((.981,y,2.727-.181*y),(.233,.06,.014),'iron',.002,(-.181,0,0))
    cyl((1.017,.311,2.1),(1.017,.314,1.836),.014,'iron')
    ring((1.017,.314,1.769),(1,0,0),.071,.024,'ochre')
    # spooled line and control bank
    for x,r,l,m in [(.825,.194,.051,'steel'),(.876,.151,.272,'iron'),(1.149,.194,.051,'steel')]:
        cyl((x,-.542,1.637),(x+l,-.542,1.637),r,m,24)
    for i in range(9):
        ring((.903+.027*i,-.542,1.637),(1,0,0),.149,.012,'steel')
    box((.988,-.997,1.595),(.403,.249,.313),'green',.025)
    for i in range(4):
        x=.877+.072*i
        cyl((x,-1.077,1.736),(x,-1.135,1.876),.012,'steel')
        ball((x,-1.135,1.876),.032,'red' if i==0 else 'iron',n=10)

def tanker():
    _tanker_chassis()
    _lorrycab()
    _cistern()
    _boom()
