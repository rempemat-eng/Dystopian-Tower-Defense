"""Dustline • roadside civil works, local metres, +Z up."""
from yardkit import *
from math import pi, sin, cos, exp, sqrt, atan2, radians
from mathutils import Vector
from random import Random


def _lathe(origin, profile, finish, n=40, axis='z', warp=None, smooth=True):
    """Profile of (depth, radius) from the lower rim to the upper rim."""
    x,y,z = origin
    v, f = [], []
    for j,(d,r) in enumerate(profile):
        for i in range(n):
            a = 2*pi*i/n
            p = warp(a,d,r) if warp else r
            u,t = p*cos(a),p*sin(a)
            v.append((x+u,y+t,z+d) if axis=='z' else (x+d,y+u,z+t))
            if j:
                k = (j-1)*n+i
                h = (j-1)*n+(i+1)%n
                f.append((k,h,h+n,k+n))
    mesh(v,f,finish,smooth=smooth)


def _patina(origin, r, lo, hi, rng, count, finish, axis='z', scale=1., warp=None):
    """Irregular exposed islands and narrow runoff trails on the outer shell."""
    v,f = [],[]
    x,y,z = origin
    for j in range(count):
        a = rng.uniform(-pi,pi)
        mid = rng.uniform(lo,hi)
        reach = scale*rng.uniform(.008,.064)
        width = scale*rng.uniform(.004,.037)
        if j%3==1:
            reach *= 1.6
            width *= .27
        idx = len(v)
        for k in range(11):
            t = k*2*pi/11
            q = rng.uniform(.45,1.19)
            d = min(hi,max(lo,mid+q*sin(t)*reach))
            p = a + q*cos(t)*width/r
            rad = (warp(p,d,r) if warp else r)+.0015
            u,w = rad*cos(p),rad*sin(p)
            v.append((x+u,y+w,z+d) if axis=='z' else (x+d,y+u,z+w))
        f.append(tuple(range(idx,len(v))))
    mesh(v,f,finish)


def pole():
    rng = Random(5117)
    def radius(z):
        return .172-.0118*z + .016*exp(-3*z)
    def wav(a,z,r):
        return radius(z) + .003*cos(8*a+z*.3)+.002*sin(19*a-z*.7)
    _lathe((0,0,0),[(i*.16,radius(i*.16)) for i in range(41)],'wood',32,warp=wav,smooth=False)
    cyl((0,0,6.37),(0,0,6.412),.100,'pine',24)
    for m in ['timber','pine','cloth']:
        v,f = [],[]
        for _ in range(34):
            a = rng.uniform(-pi,pi)
            z0 = rng.uniform(.02,6.1)
            h = min(6.39-z0,rng.uniform(.11,1.25))
            w = rng.uniform(.019,.108)
            for j in range(7):
                s = j/6
                z = z0+h*s
                mid = a+.045*sin(z*4)+rng.uniform(-.025,.025)
                for p in (mid,mid+w*(.08+sin(s*pi))):
                    r = wav(p,z,0)+.002
                    v.append((r*cos(p),r*sin(p),z))
                if j:
                    i=len(v)-4
                    f.append((i,i+1,i+3,i+2))
        mesh(v,f,m)
    # Bitumen collar and galvanized reinforcement bands.
    cyl((0,0,0),(0,0,.29),.194,'tar',22,r2=.176)
    for i,z in enumerate([.36,1.13,1.92,3.27,5.15,5.36,6.1,6.31]):
        r = radius(z)+.016
        cyl((0,0,z-.035),(0,0,z+.035),r,'iron' if i%3 else 'rust',24)
        box((r,.01,z),(.042,.09,.073),'steel')
        cyl((r-.01,0,z),(r+.037,0,z),.023,'edge',6)
    # Galvanized service conduit to a small tin splice box.
    wire([(-.17,-.107,.01),(-.148,-.104,1.18),(-.143,-.095,1.48),(-.16,-.087,2.05)],.022,'steel')
    box((-.176,-.081,2.245),(.217,.147,.375),'iron',.027)
    box((-.176,-.16,2.245),(.199,.045,.348),'blue',.015)
    box((-.176,-.089,2.433),(.249,.221,.04),'steel')
    for x in (-.25,-.105):
        for z in (2.105,2.383):
            cyl((x,-.175,z),(x,-.19,z),.012,'edge',6)
    for z in (2.305,2.326,2.347):
        box((-.176,-.184,z),(.111,.009,.012),'iron')
    wire([(-.194,-.067,2.431),(-.21,-.04,2.78),(-.13,-.03,3.27),(-.119,-.032,4.41),(-.109,-.046,5.34),(-.113,-.15,5.893),(-.008,-.2,6.052)],.014,'tar')
    for i in range(9):
        s = (-1)**i
        z = 2.735 + i*.275
        cyl((s*.07,.02,z),(s*.281,.02,z),.017,'iron',10)
        cyl((s*.266,.02,z-.009),(s*.266,.02,z+.066),.018,'rust',10)
    # Numbered inspection plate and two carriage bolts.
    box((0,-.166,1.582),(.216,.024,.315),'iron')
    box((0,-.181,1.582),(.192,.013,.29),'ochre')
    label('37',(0,-.19,1.58),.141,'ink')
    for z in (1.461,1.702):
        cyl((0,-.184,z),(0,-.205,z),.013,'steel',8)
    # Crossarm and knee braces.
    box((0,-.21,6.095),(2.48,.182,.202),'wood',.015)
    for s in (-1,1):
        beam((s*.024,-.153,5.28),(s*.88,-.292,6.079),.057,.052,'iron')
        beam((s*.024,.117,5.28),(s*.88,-.115,6.079),.055,.048,'steel')
        box((s*1.157,-.21,6.091),(.052,.196,.216),'iron')
        box((s*1.24,-.21,6.095),(.008,.146,.174),'pine')
    for x in (-.88,-.06,.06,.88):
        cyl((x,-.275,6.085),(x,-.324,6.085),.047,'steel')
        cyl((x,-.318,6.085),(x,-.347,6.085),.028,'rust',6)
    # Pins with stacked undercut ceramic skirts. Cable centers are at z=6.52.
    for x in (-1.04,0.,1.04):
        y = -.21
        cyl((x,y,5.939),(x,y,6.504),.031,'iron')
        cyl((x,y,5.945),(x,y,5.995),.055,'steel',6)
        cyl((x,y,6.192),(x,y,6.221),.076,'steel')
        cyl((x,y,6.277),(x,y,6.576),.057,'cream')
        for i,r in enumerate((.106,.098,.089)):
            z = 6.29+.068*i
            cyl((x,y,z),(x,y,z+.025),r,'cream',24)
            cyl((x,y,z+.025),(x,y,z+.062),r,'cream',24,r2=.062)
        ring((x,y,6.51),(0,0,1),.061,.009,'iron')
        cyl((x,y,6.534),(x,y,6.579),.079,'cream',24,r2=.066)
        ball((x,y,6.575),(.067,.067,.025),'cream')


def fence(length):
    """Interwoven diamond fabric on a wind-bent frame with a curled tear."""
    rng = Random(98)
    bays = max(1,round(length/2.38))
    w = length/bays
    tops = []
    for i in range(bays+1):
        x = i*w-length*.5
        end = i in (0,bays)
        r = .061 if end else .041
        b = Vector((x,0,0))
        p = Vector((x+rng.uniform(-.077,.051),rng.uniform(-.054,.19),rng.uniform(1.72,1.79)))
        tops.append(p)
        cyl(b,p*1.027-b*.027,r,'steel' if i%3 else 'iron',14)
        cyl(b,b.lerp(p,.14),r+.007,'rust')
        cyl(b,b.lerp(p,.052),r*1.82,'concrete',8)
        cyl(p,p+(p-b)*.032,r+.014,'edge')
        ball(p+(p-b)*.032,(r+.012,r+.012,.031),'steel')
        for t in (.11,.47,.89,.985):
            q = b.lerp(p,t)
            cyl(q-(p-b)*.012,q+(p-b)*.012,r+.012,'iron')
            box((q.x,q.y-r,q.z),(.083,.038,.055),'rust')
        if end and bays>=2:
            s = 1 if i==0 else -1
            cyl(b.lerp(p,.77),(x+s*w*.49,.017,.057),.029,'steel')
    for i in range(bays):
        p,q = tops[i],tops[i+1]
        cyl(p,q,.033,'steel',12)
        for t in (.042,.94):
            cyl(p.lerp(q,t),p.lerp(q,t+.024),.043,'rust',12)
    sx = max(12,round(length/.082))
    sz = 20
    xc = .38*w if bays%2==0 else .035
    def pt(i,j):
        bx = i*bays/sx
        k = min(int(bx),bays-1)
        u = bx-k
        t = j/sz
        foot = Vector((length*(i/sx-.5),0,.081))
        top = tops[k].lerp(tops[k+1],u)
        pos = foot.lerp(top,t)
        pos.y += -.032+.089*sin(pi*u)*sin(t*pi)+.011*sin(i*.34-j*.44)
        pos.z -= sin(pi*u)*(.022+.062*(1-t))
        dx = foot.x-xc
        tear = exp(-1.12*(dx/.68)**2-1.3*((t-.26)/.34)**2)
        pos.y -= tear*(.34+.086*cos(dx*11))
        pos.x += tear*(.29 if dx>0 else -.17)
        pos.z += tear*.25
        return pos, (dx/.401)**2+((t-.199)/.286)**2 < 1+.19*sin(i*7+j*3)
    grid = {(i,j):pt(i,j) for i in range(sx+1) for j in range(sz+1) if (i+j)%2==0}
    batches = {m:([],[]) for m in ('steel','rust','iron')}
    def link(p,q,finish):
        v,f = batches[finish]
        axis = (q-p).normalized()
        ax = axis.cross(Vector((0,1,0))).normalized()*.007
        ay = axis.cross(ax)
        off = axis*.005
        start = len(v)
        for c in [p-off,q+off]:
            for j in range(4):
                v.append(tuple(c+cos(j*pi/2)*ax+sin(j*pi/2)*ay))
        for j in range(4):
            k,h = start+j,start+(j+1)%4
            f.append((k,h,h+4,k+4))
    for (i,j),(p,cut) in grid.items():
        for s in (-1,1):
            if (i+s,j+1) not in grid:
                continue
            q,cut2 = grid[i+s,j+1]
            if cut and cut2:
                continue
            if cut!=cut2:
                if cut:
                    a,b = q,p
                else:
                    a,b = p,q
                b = a.lerp(b,.53)+Vector((rng.uniform(-.053,.05),-.08,rng.uniform(-.04,.04)))
                link(a,b,'rust')
            else:
                color = 'rust' if j<2 or rng.random()<.035 else ('iron' if (i+j)%10==0 else 'steel')
                dy = Vector((0,.0045*s*(-1)**j,0))
                link(p+dy,q-dy,color)
    for m,(v,f) in batches.items():
        if f:
            mesh(v,f,m)


def tree():
    """A broken, sun-bleached snag, with fluted heartwood and twisting feeder roots."""
    rng = Random(9227)
    up = Vector((0,0,1))
    def limb(rows,finish='wood',broken=False):
        pts = [Vector(row[:3]) for row in rows]
        radii = [row[3] for row in rows]
        n = 16 if radii[0]>.12 else (10 if radii[0]>.045 else 7)
        v,f = [],[]
        phase = rng.random()*2*pi
        prev = None
        for j,(c,r) in enumerate(zip(pts,radii)):
            axis = (pts[min(j+1,len(pts)-1)]-pts[max(j-1,0)]).normalized()
            if prev is None:
                prev = Vector((1,0,0)) if abs(axis.x)<.9 else up
            b = axis.cross(prev).normalized()
            a = b.cross(axis)
            prev = a
            for i in range(n):
                p = 2*pi*i/n
                t = p+.13*j
                k = r*(1+.094*sin(5*p+phase)+rng.uniform(-.083,.079))
                split = axis*(rng.uniform(-1.1,1.45)*r) if broken and j==len(pts)-1 else axis*0
                v.append(tuple(c+k*(a*cos(t)+b*sin(t))+split))
                if j:
                    h = (j-1)*n+i
                    k = (j-1)*n+(i+1)%n
                    f.append((h,k,k+n,h+n))
        f.append(tuple(range(n-1,-1,-1)))
        f.append(tuple(range(len(v)-n,len(v))))
        o = mesh(v,f,finish,smooth=True)
        if radii[0]>.045:
            indices = []
            for m in ('pine','timber'):
                o.data.materials.append(mat(m))
                indices.append(len(o.data.materials)-1)
            for i in range(n):
                if rng.random()<.39:
                    idx = rng.choice(indices)
                    for j in range(rng.randint(1,len(pts)-1)):
                        o.data.polygons[j*n+i].material_index = idx
            o.data.polygons[len(f)-1].material_index = indices[0]
        return pts
    trunk = [(0,0,-.045,.354),(.019,.044,.214,.277),(-.074,.032,.56,.219),(-.16,.018,.81,.202),(-.15,-.01,1.11,.178),(-.081,.031,1.41,.206),(.064,.012,1.675,.168),(.114,-.025,2.094,.16),(.028,.064,2.351,.133),(.134,.136,2.602,.099),(.154,.219,2.83,.087),(.382,.317,3.06,.067),(.448,.421,3.42,.057),(.365,.552,3.69,.037)]
    limb(trunk,broken=True)
    for i in range(10):
        a = 2*pi*i/10+rng.uniform(-.22,.21)
        r = rng.uniform(.41,.94)
        def root(t,z,s):
            p = a+.285*sin(t*4+i)
            return (cos(p)*r*t,sin(p)*r*t,z,s)
        limb([(-.065,.017,rng.uniform(.26,.57),.137),root(.26,.195,.127),root(.48,.097,.09),root(.73,.059,.047),root(1.,-.016,.023)],rng.choice(['wood','timber']))
    limbs = [
        [(-.08,.04,1.36,.147),(-.43,.085,1.73,.128),(-.648,.15,2.047,.104),(-.946,.153,2.161,.092),(-1.195,.263,2.445,.07),(-1.273,.335,2.713,.059),(-1.556,.364,2.969,.044),(-1.649,.44,3.306,.029)],
        [(-.648,.15,2.047,.084),(-.715,.01,2.349,.065),(-.685,-.113,2.679,.053),(-.756,-.228,2.948,.039),(-.659,-.186,3.27,.028)],
        [(-.946,.153,2.161,.063),(-1.277,.08,2.181,.056),(-1.542,.112,2.239,.046),(-1.771,.006,2.197,.029)],
        [(.109,-.015,2.084,.128),(.462,-.121,2.37,.091),(.712,-.118,2.539,.085),(.986,-.185,2.64,.072),(1.302,-.14,2.657,.056),(1.536,-.044,2.803,.042),(1.824,-.045,2.78,.03)],
        [(.712,-.118,2.539,.073),(.882,-.084,2.808,.058),(.91,-.047,3.131,.052),(1.076,.04,3.391,.037),(1.36,.114,3.562,.025)],
        [(.064,.012,1.675,.098),(.335,-.255,1.768,.084),(.482,-.515,1.922,.073),(.758,-.714,2.042,.051),(.831,-.986,2.315,.04),(.866,-1.086,2.49,.022)],
        [(.031,.064,2.351,.088),(-.164,.361,2.521,.082),(-.379,.659,2.585,.059),(-.438,.909,2.785,.047),(-.359,1.179,3.012,.032)],
        [(.154,.219,2.83,.077),(-.054,.102,3.184,.064),(-.228,.085,3.38,.04),(-.176,.182,3.684,.026),(-.258,.108,3.949,.016)]]
    for k,branch in enumerate(limbs):
        pts = limb(branch,broken=True)
        for j in range(1,len(pts)):
            if j==1 and k in [0,3,5,6]:
                continue
            p = pts[j]
            a = (p-pts[j-1]).normalized()
            side = Vector((rng.uniform(-1,1),rng.uniform(-1,1),rng.uniform(-.4,.42))).normalized()
            z = 1 if p.z<3.35 else -.22
            d = (a*.45 + side*.78 + up*z*.32).normalized()
            length = rng.uniform(.23,.59)
            r = min(branch[j][3]*.57,.031)
            q = p+d*(length*.34)
            s = q+(d*.65+a*.36+up*.22*z)*(length*.41)
            t = s+(d+side.cross(up)*.32)*(length*.35)
            limb([(*p,r),(*q,r*.77),(*s,r*.48),(*t,.0065)],'wood')
            for w in [q,s]:
                b = (a*.3-d.cross(up)*rng.uniform(-1,1)+up*rng.uniform(.14,.89)*z).normalized()
                u = w+b*length*.26
                v = u+(b+d*.54)*length*.21
                limb([(*w,r*.56),(*u,r*.32),(*v,.004)],rng.choice(['wood','timber','wood','pine']))
    # Snapped off side limbs expose a torn pale face.
    for i in (3,5,7,10,12):
        p = Vector(trunk[i][:3])
        a = i*2.06
        d = Vector((sin(a),cos(a),.34))
        q = p+d*(trunk[i][-1]+rng.uniform(.096,.21))
        limb([(*p,.097),(*q,.059)],'timber',True)


def _tyre(x,y,z,offset):
    profile = [(.027,.174),(.009,.191),(.003,.243),(.013,.284),(.026,.317),(.041,.337),(.058,.345),(.153,.345),(.175,.334),(.185,.318),(.198,.277),(.205,.245),(.202,.206),(.186,.18),(.171,.174),(.167,.192),(.174,.224),(.161,.278),(.14,.302),(.076,.302),(.051,.279),(.03,.231),(.04,.192),(.027,.174)]
    _lathe((x,y,z),profile,'rubber',56)
    for d,r in ((.203,.216),(.199,.271),(.176,.329)):
        ring((x,y,z+d),(0,0,1),r,.004,'tar',52)
    v,f=[],[]
    for j in range(38):
        for side in (-1,1):
            p = 2*pi*j/38+offset+side*.014
            i = len(v)
            for rad in (.331,.353):
                for u,t in [(-.056,-.032),(.056,-.032),(.056,.032),(-.056,.032)]:
                    a = p+u+t*.88*side
                    v.append((x+rad*cos(a),y+rad*sin(a),z+.104+.035*side+t))
            for face in ((4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)):
                f.append(tuple(k+i for k in face))
    mesh(v,f,'rubber',.002)


def drums():
    rng = Random(181)
    for k,(x,y,color,band,rot) in enumerate([(-.618,.233,'blue','cream',.51),(.052,.334,'rust','ochre',-.67),(-.245,-.303,'oxide','cream',.17)]):
        def dent(a,z,r):
            return r-(.021+.009*k)*exp(-45*(1-cos(a+2.1-rot))-130*(z-.725)**2)
        _lathe((x,y,0),[(.01+i*.021,.283) for i in range(41)],color,48,warp=dent)
        for z in (.021,.272,.568,.843):
            ring((x,y,z),(0,0,1),.284,.014,'rust' if z>.8 or z<.1 else color,48)
            ring((x,y,z+.008),(0,0,1),.289,.004,'steel',48)
        cyl((x,y,.807),(x,y,.836),.281,color,48)
        ring((x,y,.833),(0,0,1),.254,.007,'iron',44)
        for i,(a,r) in enumerate(((rot,.044),(rot+pi,.024))):
            u,v = x+.186*cos(a),y+.186*sin(a)
            cyl((u,v,.834),(u,v,.853),r+.009,'iron',20)
            ring((u,v,.852),(0,0,1),r,.005,'edge')
            if k!=1 or i!=0:
                cyl((u,v,.845),(u,v,.861),r*.88,'steel',8)
                box((u,v,.862),(r*1.24,.008,.007),'iron',.001,(0,0,a+.14))
            else:
                cyl((u,v,.85),(u,v,.855),r*.9,'tar')
        low,high = (.358,.489) if k!=1 else (.111,.192)
        cyl((x,y,low),(x,y,high),.285,band,48,.001)
        if k!=1:
            label('SAE  40',(x+.288*sin(rot),y-.288*cos(rot),.424),.082,'ink',(pi/2,0,rot))
        for m,count in (('rust',65),('iron',30),('steel',23)):
            _patina((x,y,0),.285,.032,.832,rng,count,m,scale=.88,warp=dent)
        for j in range(13):
            a = rng.uniform(0,2*pi)
            d = rng.uniform(.196,.254)
            ball((x+d*cos(a),y+d*sin(a),.836),(rng.uniform(.006,.034),rng.uniform(.005,.014),.0025),rng.choice(['iron','rust']),(0,0,a+1.32),8)
    _tyre(.517,-.219,0,.1)
    _tyre(.642,-.145,.198,.23)
    for i,(x,y,a) in enumerate(((-.81,-.27,-.73),(-.696,-.48,.44),(.098,-.615,.27))):
        d = Vector((cos(a),sin(a),0))
        p = Vector((x,y,.058))
        cyl(p-.074*d,p+.074*d,.057,['steel','rust','ochre'][i])
        cyl(p+.07*d,p+.079*d,.061,'edge')
        cyl(p+.078*d,p+.081*d,.051,'iron')
        cyl(p-.076*d,p-.069*d,.061,'rust')
    for j in range(24):
        a = rng.uniform(0,2*pi)
        x,y = rng.choice([(-.82,-.419),(.063,-.537),(.659,.437)])
        x += rng.uniform(-.17,.173)
        y += rng.uniform(-.16,.16)
        if j%5:
            box((x,y,.013),(rng.uniform(.04,.134),rng.uniform(.017,.046),.016),rng.choice(['pine','steel','rust','timber']),.003,(0,.079,a))
        else:
            ring((x,y,.014),(0,.23,1),.034,.012,'iron',12)


def _gauge(x,h):
    # Dial tilted towards the observer. Pointer, scale and telltale occupy separate planes.
    c = Vector((x,-.155,h))
    n = Vector((0,-.823,.568)).normalized()
    u = Vector((1,0,0))
    v = n.cross(u)
    cyl((x,-.054,1.051),(x,-.054,1.201),.076,'valve',8)
    cyl((x,-.054,1.19),(x,-.054,1.263),.051,'brass',6)
    cyl((x,-.054,1.241),c-.05*n,.035,'copper')
    cyl(c-.084*n,c+.031*n,.18,'iron',36)
    cyl(c-.055*n,c+.033*n,.187,'steel',36)
    cyl(c+.031*n,c+.038*n,.164,'chalk',40)
    ring(c+.038*n,n,.167,.015,'silver',48)
    for j in range(29):
        a = radians(225-j*270/28)
        d = u*cos(a)+v*sin(a)
        p = c+.041*n
        cyl(p+d*(.102 if j%4==0 else .124),p+d*.144,.006 if j%4==0 else .003,'red' if j>=24 else 'ink',6,.001)
    p = c+.048*n
    d = u*.714+v*.70
    cyl(p-d*.029,p+d*.127,.011,'red',8,.001,.004)
    cyl(p,p+n*.014,.022,'iron')
    label('bar',c-v*.055+n*.041,.045,'ink',(atan2(-n.y,n.z),0,0))


def main():
    """Section of a riveted water line with external sleeve and cast gate valve."""
    rng = Random(314)
    z = .749
    x0 = .389
    # End-open steel barrel, with dark bore and raw cut edges.
    for lo,hi in ((-2.9,x0-.51),(x0+.51,2.9)):
        _lathe((0,0,z),[(lo,.343),(hi,.343)],'teal',64,'x')
        _lathe((0,0,z),[(hi,.304),(lo,.304)],'iron',64,'x')
        _lathe((0,0,z),[(lo,.304),(lo,.343)],'rust',64,'x')
        _lathe((0,0,z),[(hi,.343),(hi,.304)],'rust',64,'x')
        for color,count,scale in [('rust',101,1.7),('iron',56,1.11),('edge',42,.73)]:
            _patina((0,0,z),.343,lo,hi,rng,count,color,'x',scale)
        # Raised longitudinal seam.
        cyl((lo,-.223,z+.258),(hi,-.223,z+.258),.009,'valve',8)
    for x in (-2.83,2.83):
        ring((x,0,z),(1,0,0),.343,.014,'valve',48)
    # Concrete piers, steel saddle, folded straps, hold-down stud and jam nut.
    for x in (-2.088,2.024):
        box((x,0,.092),(.648,1.072,.184),'concrete',.038)
        box((x,0,.238),(.461,.944,.282),'concrete',.028)
        box((x,0,.384),(.49,.957,.049),'iron')
        box((x,0,.416),(.281,.73,.042),'steel')
        for side in (-1,1):
            y = side*.414
            beam((x,y*.76,.425),(x,y*.56,.513),.258,.076,'steel')
            box((x,y,.434),(.191,.117,.046),'rust')
            cyl((x,y,.406),(x,y,.554),.024,'edge')
            cyl((x,y,.457),(x,y,.503),.05,'iron',6)
            cyl((x,y,.501),(x,y,.534),.042,'rust',6)
            beam((x,y*.954,.446),(x,side*.356,z),.115,.029,'steel')
        v,f=[],[]
        for j in range(33):
            a = pi*j/32
            for d,r in ((-.064,.34),(.064,.34),(.064,.36),(-.064,.36)):
                v.append((x+d,r*cos(a),z+r*sin(a)))
            if j:
                for i in range(4):
                    k,h = (j-1)*4+i,(j-1)*4+(i+1)%4
                    f.append((k,h,h+4,k+4))
        mesh(v,f,'steel',.004)
    # Repair sleeve with a folded seam, heavy clamps and bridging studs.
    x = -1.429
    cyl((x-.259,0,z),(x+.259,0,z),.356,'rubber',48)
    cyl((x-.233,0,z),(x+.233,0,z),.372,'steel',48)
    for s in (-1,1):
        a = x+s*.173
        cyl((a-.036,0,z),(a+.036,0,z),.386,'ochre',48)
        box((x,-.364,z+s*.057),(.45,.127,.048),'iron')
        for t in (-1,1):
            k = x+t*.117
            cyl((k,-.393,z-.127),(k,-.393,z+.127),.021,'edge')
            cyl((k,-.393,z+s*.081),(k,-.393,z+s*.108),.034,'rust',6)
    _patina((0,0,z),.372,x-.233,x+.233,rng,53,'rust','x',.77)
    # Cast valve body, pair of flanges either side of gasket, twelve studs each.
    cyl((x0-.589,0,z),(x0+.589,0,z),.355,'valve',48)
    ball((x0,0,z),(.449,.448,.461),'teal',n=40)
    for side in (-1,1):
        a = x0+side*.631
        cyl((a-.028,0,z),(a+.028,0,z),.455,'rubber',44)
        for s in (-1,1):
            cyl((a+s*.016,0,z),(a+s*.102,0,z),.474,'valve' if side*s<0 else 'teal',48,.013)
            cyl((a+s*.101,0,z),(a+s*.159,0,z),.383,'valve',40,r2=.351)
            ring((a+s*.033,0,z),(1,0,0),.468,.008,'rust',48)
        for i in range(12):
            t = (i+.5)*pi/6
            y,h = .416*cos(t),z+.416*sin(t)
            cyl((a-.159,y,h),(a+.159,y,h),.021,'edge',10,.003)
            for s in (-1,1):
                cyl((a+s*.099,y,h),(a+s*.144,y,h),.038,rng.choice(['rust','steel','iron']),6,.004)
    # Flanged bonnet and screw housing.
    cyl((x0,0,z),(x0,0,1.191),.341,'teal',36,r2=.299)
    for i in range(8):
        a = pi*i/4
        dx,dy = cos(a),sin(a)
        beam((x0+.39*dx,.39*dy,z+.166),(x0+.296*dx,.296*dy,1.17),.067,.052,'valve')
    for h,r,m in [(1.112,.353,'valve'),(1.168,.343,'iron'),(1.202,.362,'teal')]:
        cyl((x0,0,h),(x0,0,h+.057),r,m,40)
    for j in range(10):
        a = j*pi/5
        x,y = x0+.313*cos(a),.313*sin(a)
        cyl((x,y,1.247),(x,y,1.316),.021,'edge',12)
        cyl((x,y,1.256),(x,y,1.299),.036,'rust' if j%3 else 'steel',6)
    cyl((x0,0,1.255),(x0,0,1.388),.276,'teal',36,.012,.172)
    cyl((x0,0,1.383),(x0,0,1.427),.185,'valve',32)
    cyl((x0,0,1.41),(x0,0,1.494),.124,'brass',8)
    cyl((x0,0,1.487),(x0,0,1.948),.044,'steel',20)
    for j in range(11):
        ring((x0,0,1.499+j*.029),(0,0,1),.044,.007,'iron',16)
    for s in (-1,1):
        a,b=x0+s*.197,x0+s*.104
        beam((a,0,1.348),(a,0,1.613),.071,.06,'valve')
        beam((a,0,1.61),(b,0,1.727),.071,.06,'valve')
    box((x0,0,1.731),(.304,.14,.071),'valve',.025)
    cyl((x0,0,1.755),(x0,0,1.811),.082,'brass',8)
    # Sun-faded ochre handwheel.
    h = 1.922
    ring((x0,0,h),(0,0,1),.464,.041,'ochre',64)
    cyl((x0,0,h-.09),(x0,0,h+.049),.113,'ochre',24,.015)
    cyl((x0,0,h+.046),(x0,0,h+.082),.078,'iron',6)
    cyl((x0,0,h+.081),(x0,0,h+.109),.042,'edge')
    for i in range(6):
        a = i*pi/3+.25
        p,q = cos(a),sin(a)
        cyl((x0+.083*p,.083*q,h-.027),(x0+.46*p,.46*q,h),.037,'ochre',14,r2=.025)
        ball((x0+.454*p,.454*q,h),(.054,.047,.044),'ochre',(0,0,a))
    for j in range(23):
        a = rng.uniform(0,2*pi)
        b = rng.uniform(.51,2.61)
        d = .464+.04*cos(b)
        ball((x0+d*cos(a),d*sin(a),h+.04*sin(b)),(.011,rng.uniform(.009,.037),.004),rng.choice(['rust','iron','stripe']),(0,pi/2-b,a),8)
    _gauge(-.776,1.449)
    # Recessed brass casting tag and stamped nominal bore.
    box((x0,-.438,z),(.344,.048,.151),'valve')
    box((x0,-.465,z),(.318,.019,.131),'brass')
    label('DN 600',(x0,-.478,z),.084,'ink')
    for s in (-1,1):
        cyl((x0+.136*s,-.47,z),(x0+.136*s,-.49,z),.012,'steel',8)
