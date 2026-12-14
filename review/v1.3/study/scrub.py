"""Roadside scrub. One mesh per individual with flat folded blades and tapered stems."""
from yardkit import Vector, mesh, mat
from math import sin, cos, sqrt, tau
from random import Random

_X,_Y,_Z=Vector((1,0,0)),Vector((0,1,0)),Vector((0,0,1))
def _rad(a):
    return Vector((cos(a),sin(a),0))
def _basis(axis):
    t=axis.normalized()
    v=t.cross(_Z if abs(t.z)<.91 else _Y).normalized()
    return v,t.cross(v)

class _Patch:
    def __init__(self):
        self.verts=[]
        self.faces=[]
        self.colors=[]
        self.slots={}
    def face(self,inds,color):
        self.faces.append(inds)
        self.colors.append(self.slots.setdefault(color,len(self.slots)))
    def twig(self,path,radii,color,n=4):
        k=len(self.verts)
        u,w=_basis(path[-1]-path[0])
        ring=[u*cos(i*tau/n)+w*sin(i*tau/n) for i in range(n)]
        for p,r in zip(path,radii):
            self.verts.extend(tuple(p+v*r) for v in ring)
        for i in range(len(path)-1):
            for j in range(n):
                a=k+j; b=k+(j+1)%n
                self.face((a,b,b+n,a+n),color)
            k+=n
        self.face(tuple(range(k,k+n)),color)
    def fold(self,path,across,widths,pitch,colors):
        # Ridged midrib. Steps follow the blade tangent as the tip folds back.
        k=len(self.verts)
        for i,p in enumerate(path):
            direction=path[min(i+1,len(path)-1)]-path[max(i-1,0)]
            normal=direction.cross(across).normalized()
            w=widths[i]
            side=w*across
            self.verts.extend((tuple(p-side),tuple(p-normal*pitch*w),tuple(p+side)))
            if i:
                c=colors[i-1]
                self.face((k,k+3,k+4,k+1),c)
                self.face((k+1,k+4,k+5,k+2),c)
                k+=3
    def ribbon(self,path,across,widths,colors):
        k=len(self.verts)
        for i,p in enumerate(path):
            side=widths[i]*across
            self.verts.extend((tuple(p-side),tuple(p+side)))
            if i:
                self.face((k,k+2,k+3,k+1),colors[i-1])
                k+=2
    def finish(self,name):
        keys=list(self.slots)
        ob=mesh(self.verts,self.faces,keys[0])
        ob.name=name
        for key in keys[1:]:
            ob.data.materials.append(mat(key))
        ob.data.polygons.foreach_set("material_index",self.colors)
        return ob

def tussock(seed):
    """Bunched dry grasses with bent awns leaning east."""
    rng=Random(seed)
    r=rng.uniform
    a=_Patch()
    h=r(.211,.432)
    drift=_X*r(.27,.48)+_Y*r(-.115,.115)
    roots=[(_rad(r(0,tau))*r(.028,.32)*h,r(.65,1.06)) for i in range(rng.randint(3,6))]
    roots.append((_X*.001,1.05))
    bleached=['#dcbd7c','#e6cc96','straw','#c09a62','#dac183']
    hay=['#906633','#846335','#ad8c4d','grass']
    # Several bunches share a crown, but each tuft leans slightly differently.
    for root,scale in roots:
        lean=(drift+_rad(r(0,tau))*r(.03,.16))
        for i in range(rng.randint(14,23)):
            theta=r(0,tau)
            s=_rad(theta)
            spread=rng.random()**.6
            base=root+s*(.083*h*spread)-.022*_Z
            dy=s*spread*r(.33,.77)+lean
            tall=(.98-.43*spread)*r(.63,1.22)
            arc=spread**2*r(.16,.52)
            length=h*scale
            fold=r(.47,.79)
            across=_rad(theta+r(1,2.2))+_Z*r(-.13,.13)
            width=r(.0045,.010)*(.62+h)
            tip=rng.choice(bleached)
            mid=rng.choice(hay if rng.random()<.56 else bleached)
            path=[base+length*((t*tall-t**3*arc)*_Z+t**1.84*dy) for t in (0,.34,fold,1)]
            a.ribbon(path,across,[.49*width,width,width*.68,.0005],[rng.choice(hay),mid,tip])
        # Fine spikelets on two or three stems per clump
        for i in range(rng.randint(1,3)):
            q=_rad(r(0,tau))
            path=[root-.017*_Z+h*scale*(t*_Z*r0+t**1.58*(lean+q*.21))
                  for t,r0 in ((0,.9),(.45,.99),(.79,1.03),(1,1.01))]
            a.ribbon(path,_Y,[.003,.0025,.002,.00065],['grass','straw',rng.choice(bleached)])
            for j in range(5):
                p=path[-2].lerp(path[-1],.17*j)
                stem=h*(_Z*r(.07,.122)+lean*.18+q*(.042 if j%2 else -.042))
                a.ribbon([p,p+.47*stem,p+stem],_Y,[.001,.005,.0005],[rng.choice(bleached),'#e1c785'])
    return a.finish('Needle grass')

def sage(seed):
    """Open woody fan of grey saltbush, with opposite pairs of folded leaves."""
    rng=Random(seed)
    r=rng.uniform
    a=_Patch()
    h=r(.65,1.05)
    n=rng.randint(6,10)
    palette=['#797f57','#858965','#999d77','#9c9e77','#7d835f','#686b4d','#8a8960']
    tips=['#b9b892','#bbc09e','#a1a27b','#c2b484']
    bark=['root','#65462c','#8a6848','bark']
    root=-.046*_Z
    fork=h*(_Z*r(.11,.19)+_X*r(.006,.055)+_Y*r(-.024,.024))
    kink=.46*fork-.023*_X
    a.twig([root,kink,fork],[.04*h,.035*h,.026*h],rng.choice(bark),7)
    def spray(start,axis,tone):
        side,_=_basis(axis)
        bend=side*(axis.length*r(-.32,.32))
        end=start+axis
        mid=start+axis*.51+bend*.53
        a.twig([start,mid,end],[.005*h,.0035*h,.0011*h],rng.choice(bark),3)
        u,v=_basis(axis)
        phase=r(0,tau)
        for j in range(4):
            t=.17+.235*j
            p=start.lerp(mid,2*t) if t<.5 else mid.lerp(end,2*t-1)
            for s in [-1,1]:
                if rng.random()<.075:continue
                x=phase+j*1.8+r(-.58,.58)
                d=s*(u*cos(x)+v*sin(x))
                w=-u*sin(x)+v*cos(x)
                lv=(d*r(.42,.94)+axis.normalized()*r(.41,1.06)+_Z*.21)*h*r(.057,.096)
                width=r(.013,.026)*h
                c=rng.choice(tips if j==3 and rng.random()<.46 else [tone,rng.choice(palette)])
                a.fold([p,p+.47*lv+.006*_Z,p+.79*lv,p+lv],w,[.002,width,.74*width,.001],.38,[tone,c,c])
    for i in range(n):
        theta=(i*2.4)+r(-.32,.32)
        v=_rad(theta)
        spread=sqrt((i+.14)/n)
        direction=(v*(spread*r(.55,.91))+_X*.083)
        side=_Z.cross(v)
        height=(1-.52*spread**2)*r(.79,.99)
        bend=side*h*r(-.09,.09)
        p0=kink.lerp(fork,r(0,.96))
        p1=p0+h*(.28*direction+.21*height*_Z)+bend*.48
        p2=p0+h*(.54*direction+.48*height*_Z)+bend
        p3=p0+h*(.77*direction+.62*height*_Z)+bend*.45
        a.twig([p0,p1,p2,p3],[h*r(.013,.024),.012*h,.008*h,.005*h],rng.choice(bark),5)
        tone=rng.choice(palette)
        spray(p3,h*(direction*.19+_Z*height*.22),tone)
        for j in range(4):
            p=p1.lerp(p2,r(.04,.89)) if j<2 else p2.lerp(p3,r(.11,.87))
            lateral=side*r(.11,.28)*(1 if j%2 else -1)
            stem=(lateral+r(-.07,.16)*v+_Z*r(.09,.26))*h
            q=p+stem
            a.twig([p,p+stem*.55+v*h*.037,q],[.009*h,.006*h,.003*h],rng.choice(bark),4)
            spray(q,stem*.37+_Z*h*r(.046,.113),tone)
            spray(p+stem*.55+v*h*.037,stem*.25+_Z*h*r(.067,.188)+v*h*r(-.13,.14),rng.choice(palette))
    return a.finish('Silver saltbush')

def aloe(seed):
    """Spiral rosette with folded blade sections, papery tips and an older skirt."""
    rng=Random(seed)
    r=rng.uniform
    a=_Patch()
    h=r(.69,.79)
    center=(_Z*r(.164,.236)+_rad(r(0,tau))*.029)*h
    a.twig([-.04*_Z,center*.61,center],[.075*h,.103*h,.056*h],'root',8)
    n=rng.randint(37,51)
    offset=r(0,tau)
    base=['#4e5034','#605739','#565333']
    center_blades=['#828540','#949b58','#a4a65e','#a3a75b','#818543']
    outer=['#7f7941','#868454','#646636','#6d723f','#697141','#838348']
    dry=['#8e643b','#986638','#a87c42','#ba905d','#a8784b']
    for j in range(n):
        age=j/n
        angle=j*2.399963+offset+r(-.16,.16)
        v=_rad(angle)
        w=_Z.cross(v)
        head=center+v*h*(.058*age)-_Z*h*.074*age
        extent=h*r(.81,1.06)
        reach=(.022+.75*age**.77)*extent
        up=(.88-.66*age**1.34)*extent
        curl=extent*r(.35,.69)*age**1.8
        wind=h*r(-.11,.11)
        path=[]
        for t in (0,.13,.36,.61,.81,.93,1):
            rise=t*up-curl*t**4
            reach_x=reach*(.72*t+.33*t*t-.17*age*t**6)
            p=head+_Z*rise+reach_x*v+wind*w*t*t
            if p.z<.008:
                p.z=.008
                p+=v*(.016*t)
            path.append(p)
        wide=h*r(.031,.056)*(.76+age*.46)
        tone=rng.choice(center_blades if age<.37 else outer)
        brown=rng.choice(dry)
        colors=[rng.choice(base),tone,tone,tone,tone,brown]
        if age>.75:
            colors[3:]=[brown,rng.choice(dry),'straw']
        if age>.91:
            colors[1:3]=[rng.choice(dry),brown]
        a.fold(path,w,[wide*k for k in (.58,.94,1,.82,.48,.21,.021)],r(.27,.52),colors)
    return a.finish('Soapweed yucca')
