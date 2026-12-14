"""One section of Deadwater Pass. All coordinates are from the frozen 1.2.1 camera."""
from yardkit import *
from random import Random
from mathutils import noise
from bisect import bisect_right
import json
U=3.5
def pos(x,z,h=0):return Vector(((x-12.25)*U,(6.95-z)*U,h))
path=[pos(x,z) for x,z in json.load(open('old/road.json'))[123:194]]
d=[0.]
for i in range(1,len(path)):d.append(d[-1]+(path[i]-path[i-1]).length)
def lane(u,v,z=.123):
    j=min(len(d)-2,max(0,bisect_right(d,u)-1));t=(u-d[j])/(d[j+1]-d[j])
    at=path[j].lerp(path[j+1],t)
    a=(path[j+1]-path[max(j-1,0)]).normalized()
    b=(path[min(j+2,len(path)-1)]-path[j]).normalized()
    norm=a.lerp(b,t).normalized()
    return at+Vector((-norm.y*v,norm.x*v,z))
def clearance(x,y):
    return sqrt(min((x-p.x)**2+(y-p.y)**2 for p in path))

def asphalt():
    # Surface wear in road coordinates. Keep the original half width of 1.07.
    rng=Random(6571)
    v=[];f=[];attr=[]
    offsets=[-4.07,-3.79,-3.51,-3.25,-2.99,-2.88,-2.67,-2.1,-1.41,-1.22,-.88,-.61,-.15,0,.15,.57,.79,1.,1.24,1.4,2.14,2.6,2.84,3.05,3.23,3.52,3.78,4.065]
    k=len(offsets);N=int(d[-1]*5)
    for i in range(N+1):
        u=i*d[-1]/N
        for j,t in enumerate(offsets):
            s=t+rng.uniform(-.068,.068)
            side=1 if t>0 else -1
            a=abs(t)
            edge=sin(.86*u+.4*side)*.121+sin(.31*u+side*6)*.158+rng.uniform(-.076,.074)
            e=abs(s)+edge
            dust=max(0,min(1,(e-3.05)/.94))
            if a>3.52:dust=max(dust,.6)
            if 47.<u<68.:
                dust=max(dust,max(0,min(.84,(e-2.17+.38*sin(u))*1.03))*(.47+.35*sin(.84*u+a)))
            rz=.118 if a<3.52 else (.086 if a<4 else -.033)
            v.append(lane(u,s,rz));attr.append((dust,0,0,1))
            if i and j:
                m=(i-1)*k+j-1;f.append((m,m+k,m+k+1,m+1))
    m=mat('asphalt').copy();m.name='DP service lane / silty shoulders'
    ns=m.node_tree.nodes;links=m.node_tree.links;shader=ns.get('Principled BSDF');sock=shader.inputs['Base Color']
    rgb=sock.links[0].from_socket
    mix=ns.new('ShaderNodeMixRGB')
    n=ns.new('ShaderNodeVertexColor');n.layer_name='windblown'
    links.new(n.outputs[0],mix.inputs[0]);links.new(rgb,mix.inputs[1]);mix.inputs[2].default_value=col('silt',.96)
    links.new(mix.outputs[0],sock)
    ob=mesh(v,f,m);a=ob.data.color_attributes.new(name='windblown',type='FLOAT_COLOR',domain='POINT')
    for i,c in enumerate(attr):a.data[i].color=c
    # Surfacing repairs, broken paint and vehicle tracks. Pack each finish into one mesh.
    batch={}
    def patch(pts,m):
        vs,fs=batch.setdefault(m,([],[]))
        fs.append(tuple(range(len(vs),len(vs)+len(pts))))
        vs.extend(pts)
    def line(u,y,du,dy,width,m,h=.13):
        v=Vector((du,dy));r=v.normalized();a=-r.y*width*.5;b=r.x*width*.5
        patch([lane(u-a,y-b,h),lane(u+du-a,y+dy-b,h),lane(u+du+a,y+dy+b,h),lane(u+a,y+b,h)],m)
    def stain(u,y,w,h,m,z):
        r=[(rng.uniform(.63,1.03)*cos(i*tau/16)*w,rng.uniform(.7,1.15)*sin(i*tau/16)*h) for i in range(16)]
        for j in range(16):
            patch([lane(u,y,z),lane(u+r[j-1][0],y+r[j-1][1],z),lane(u+r[j][0],y+r[j][1],z)],m)
    def crack(x,y,a,reach,depth):
        w=rng.uniform(.016,.052)
        for i in range(reach):
            a+=rng.uniform(-.51,.51);dist=rng.uniform(.05,.274)
            dx=cos(a)*dist;dy=sin(a)*dist
            if abs(y+dy)>3.41 or x<.5 or x>d[-1]-.5:break
            line(x,y,dx,dy,w*(1.-.72*i/reach),'tar',.147)
            x+=dx;y+=dy
            if rng.random()<.162 and depth:crack(x,y,a+rng.choice([-1,1])*1.05,rng.randint(3,7),depth-1)
    for j in range(55):
        x=rng.uniform(3,d[-1]-4);y=rng.uniform(-2.57,2.57)
        length=rng.uniform(.324,3.1);width=rng.uniform(.38,1.85)
        if j%3==0:
            m=rng.choice(['#403e3b','#56514c','#3e3936'])
            for i in range(10):
                u=x+i*.1*length
                patch([lane(u-.015,y,.123),lane(u+.103*length,y+.005,.123),lane(u+.103*length,y+width,.123),lane(u-.015,y+width-.022,.123)],m)
            for k in range(2):
                line(x,y+k*width,length,.03,.029,'tar',.127)
        elif j%2==0:
            stain(x,y,.771,.415,'tarpatch',.123)
            stain(x,y,.516,.24,'tar',.125)
            for i in range(8):
                stain(x+rng.uniform(-1,.92),y+rng.uniform(-.47,.55),.061,.052,'tar',.127)
        crack(x,y,rng.random()*tau,rng.randint(6,21),1)
    for side in [-1,1]:
        for run in range(24):
            x=rng.uniform(.01,d[-1]-12.)
            y=rng.uniform(.67,1.22);bend=rng.choice([0,.01,.04,.02,-.007])
            m=rng.choice(['#352f2b','#3a342f','#443b36','#51463e'])
            for i in range(rng.randint(9,52)):
                u=x+.227*i
                if u+.25>=d[-1]:break
                if rng.random()>.1:line(u,side*(y+i*bend),.236,bend*side,rng.uniform(.025,.096),m,.129)
    # Split the paint itself along flaky edges. One yellow dash per 4.76 m.
    def paint(x,y,w,l,key):
        for i in range(round(l/.101)):
            if rng.random()<.062:continue
            p=x+.101*i;t=y+rng.uniform(-.013,.013)
            line(p,t,.106,.01,w*rng.uniform(.7,1.03),key,.135)
            if rng.random()<.46:
                line(p,t+rng.uniform(-w*.47,w*.47),rng.uniform(.031,.154),.012,w*rng.uniform(.07,.37),'asphalt',.137)
    for i in range(1,round(d[-1]/4.76)):
        x=4.76*i-.602
        paint(x,0,.16,rng.uniform(2.01,2.72),'stripe')
        for j in [-1,1]:
            paint(x,2.997*j,.101,rng.uniform(3.99,4.72),'#bba682')
    for i in [17.4,18.32,78.17,79.1]:
        for sign in [-1,1]:line(i,.68*sign,.56,-.68*sign,.213,'#d3bb8b',.141)
    # Lime-colored gravel and ochre drift curling across the worn section.
    for i in range(160):
        u=rng.uniform(2,d[-1]-2);sign=rng.choice([-1.,1.])
        y=rng.uniform(2.95,3.7)*sign
        if 49.<u<69. and i%2==1:y*=.82
        m=rng.choice(['silt','dirt','#977859','#765d4a','#987350'])
        for j in range(9):
            x=u+rng.gauss(0,.28)
            t=y+rng.gauss(0,.128)
            line(x,t,rng.uniform(.13,1.24),rng.uniform(-.095,.111),rng.uniform(.023,.146),m,.141)
    # Old trench margins at the real soft-ground boundaries.
    for s in [-1,1]:
        a,b=d[153-123],d[174-123]
        for j in range(int((b-a)/1.17)):
            u=a+1.17*j
            line(u,2.888*s,.73,.018*s,.27,'#382d25',.145)
            line(u,2.888*s,.388,.011*s,.213,'#d7a344',.149)
        for u in (a+.34,b-.25):
            for k in range(2):
                line(u+.39*k,2.92*s,.234,-.56*s,.113,'stripe',.152)
    for m,(vs,fs) in batch.items():
        decal=mesh(vs,fs,m)
        decal.visible_shadow=False
        decal.visible_diffuse=False

def company(sky=False,traffic=False):
    bodies={}
    from works import ratchet,pit
    from runner import bike
    from fleet import pickup,tanker
    poses=json.load(open('old/positions.json'))['fit']['actors']
    if traffic:
        poses={k:v for k,v in poses.items() if 'level' in v}
        poses.update({str(i):v for i,v in enumerate(json.load(open('old/traffic.json')))})
    for name,rec in poses.items():
        u,v,w=rec['xyz']
        coll=bpy.context.scene.collection.objects
        start=len(coll)
        if name.startswith('repeater'):
            level=rec['level'];yaw=[0,-.225,.257,-.135][level]
            if sky and level==1:continue
            group(lambda:ratchet(level,sky,yaw),pos(u,w),yaw)
        elif not sky:
            if name.startswith('mortar'):group(pit,pos(u,w),-.152)
            else:group({'hauler':tanker,'buggy':pickup,'bike':bike}[rec['type']],pos(u,w,.137),-rec['angle_rad'])
        if len(coll)>start:
            bodies[name]=coll[start:]
    return bodies

def trail(t,path,side):
    # Rear tyres cut inside a turn. The second pass pulls into the yard.
    r=.822+.101*sin(12*t+path+side)+.061*sin(t*22+side)
    x=-3.59+1.351*sin(t*3.66)+.18*sin(10*t)+side*r+.24*side*sin(4*t)
    if path==1: x+=.29*sin(5*t)+6*t**2-1.065
    return x

def earth():
    rng=Random(520)
    vs=[];fs=[];K=251
    for j in range(159):
        y=(j-79)*.362
        for i in range(K):
            x=(i-125)*.37
            h=.008+.022*sin(.65*x+1.39*y)+.013*sin(2.71*x+.55*y)+rng.uniform(-.017,.02)
            h+=.19*exp(-((x-3.)/6.)**2-((y-8.5)/4.)**2)*(.74+.26*sin(1.8*y))
            h+=.2*exp(-((x-22.)/7.)**2-((y+12.)/4.)**2)
            h+=.134*exp(-((x+16.)/5.)**2-((y+6.)/3.)**2)
            vs.append((x,y,h))
            if j and i:
                a=(j-1)*K+i-1;fs.append((a,a+1,a+K+1,a+K))
    soil=mat('silt').copy()
    soil.name='Work apron, mixed into natural earth'
    ns=soil.node_tree.nodes;l=soil.node_tree.links;p=ns.get('Principled BSDF')
    a=ns.new('ShaderNodeVertexColor');a.layer_name='disturbance'
    layer=ns.new('ShaderNodeMixRGB');layer.blend_type='MULTIPLY'
    layer.inputs[0].default_value=1.
    l.new(p.inputs['Base Color'].links[0].from_socket,layer.inputs[1]);l.new(a.outputs[0],layer.inputs[2]);l.new(layer.outputs[0],p.inputs['Base Color'])
    ob=mesh(vs,fs,soil,smooth=True)
    attr=ob.data.color_attributes.new(name='disturbance',type='FLOAT_COLOR',domain='POINT')
    for j,(x,y,z) in enumerate(vs):
        k=rng.uniform(.89,1.09)
        for cx,cy in [(-19.425,14.875),(-4.375,7.175),(16.275,7.35),(-12.25,-9.45)]:
            rr=hypot(x-cx,y-cy)+.14*sin(3.125*x)+.21*sin(2.45*y)
            k*=1.-.59*exp(-(rr/2.88)**4)+.35*exp(-((rr-3.175)/.616)**2)
        if -17.4<y<-6.3:
            t=(-6.26-y)/11.023
            for side in (-1,1):
                for trip in [0,1]:
                    q=x-trail(t,trip,side)
                    k*=1.-(.13+.085*sin(17*t+side+trip))*exp(-(q/.23)**2)
        if -22.<x<-12.:
            q=(x+12.1)/-9.27
            e=y+4.62+3.073*q-.21*cos(7*q)
            k*=1.0+.19*exp(-e*e)-.39*exp(-((abs(e)-.887)/.22)**2)
        for jx,jy in [(6.738,-9.2),(6.738,-17.7),(19.42,16.39),(6.738,13.96)]:
            k*=1.-.64*exp(-((x-jx-.282*sin(4*y))/1.021)**2-((y-jy)/1.55)**2)
        k*=1.-.21*exp(-((x+24.818)/6.65)**2-((y+7.24)/4.75)**2)
        attr.data[j].color=(k,k,k,1.)
    # The lip of Deadwater reservoir intersects the northern edge.
    def bank(t,r,h):
        drift=.84*sin(t*7+.8)+.42*cos(15*t)+.201*sin(27*t)+.132*sin(57*t)
        return 6.125+cos(t)*(16.275+r+drift),27.825+sin(t)*(11.03+r+drift),h
    v=[];f=[]
    for i in range(81):
        a=-pi+i*pi/80
        for r,h in [(-2.11,.153),(-.63,.184),(-.219,.336),(.301,.268),(1.24,-.044)]:
            v.append(bank(a,r+rng.uniform(-.25,.25),h+rng.uniform(-.039,.041)))
        if i:
            for j in range(4):
                a=(i-1)*5+j;f.append((a,a+1,a+6,a+5))
    mesh(v,f,'#75634c')
    water=mat('#375957');water.node_tree.nodes.get('Principled BSDF').inputs['Roughness'].default_value=.365
    mesh([(6,27,.284)]+[bank(-pi+i*pi/80,-.052,.284) for i in range(81)],[(0,i,i+1) for i in range(1,81)],water)
    for i in range(75):
        a=-pi+i*pi/75
        wet=sin(21*a)<-.5
        drop=rng.choice([.16,.19,.22]) if wet else rng.uniform(-.05,.07)
        if rng.random()>.23:
            u=rng.uniform(-.17,.13)
            beam(bank(a,u,.455-drop),bank(a+pi/75*rng.uniform(.78,1.026),u+.041,.436-drop+rng.uniform(-.13,.093)),rng.uniform(.29,.508),rng.uniform(.411,.62),rng.choice(['concrete','stone','#867969','#928773']),.041)
        for j in range(rng.randint(2,8)):
            x,y,h=bank(a+rng.uniform(-.036,.036),rng.uniform(-.69,1.86),.17)
            box((x,y,.174),(.11+rng.random()*.43,.109+rng.random()*.29,.132+rng.random()*.257),rng.choice(['mud','stone','#655343']),.036,(rng.random()*.46,rng.random()*.67,rng.random()*pi))
        if wet:
            for j in range(4):
                x,y,_=bank(a+rng.uniform(-.03,.03),rng.uniform(-1.246,.455),.169)
                ball((x,y,.27),.253,'#615745').scale=(2.65,1.63,.18)

def outcrop():
    # Low broken strata instead of a wall of identical columns.
    r=Random(4496)
    for i in range(40):
        x=i*1.86-36
        for j in range(2):
            y=-24.55-j*3.3+r.uniform(-.86,.72);w=r.uniform(1.36,2.4)
            h=r.uniform(1.19,2.23)*(1.11+sin(x*.232)*.23+j*.6)
            ray=[(r.uniform(.8,1.2)*cos(k*tau/10)*w,r.uniform(.96,1.14)*sin(k*tau/10)*1.848) for k in range(10)]
            for l in range(3):
                v=[];f=[]
                for t,factor in [(0.,1.06),(.83,.986),(1.,.847)]:
                    for k,(a,b) in enumerate(ray):
                        v.append((x+a*factor-l*.105,y+b*factor-.077*l,h*(t+l)/3.14-.195+.103*sin(x*.12)+.06*a+.125*b))
                for k in range(20):f.append((k,k-k%10+(k+1)%10,k-k%10+(k+1)%10+10,k+10))
                f.append(tuple(range(20,30)))
                mesh(v,f,r.choice(['#9b684b','#996548','#966047','#976e54','#835c45']),.043)

def inventory():
    import scatter,yard
    r=Random(792)
    group(yard.yard,(-24.89,-7.27,0),-.196)
    group(scatter.drums,(-18.88,-9.65,.01),-.19)
    group(scatter.drums,(21.776,6.02,0),.31,.96)
    group(lambda:scatter.fence(10.2),(-26.32,-12.52,.02),-.11)
    group(lambda:scatter.fence(6.7),(-14.54,-14.12,.02),.066)
    group(lambda:scatter.fence(8.1),(23.71,12.428,.05),.292)
    group(lambda:scatter.fence(9.2),(22.04,-10.714,.02),.232)
    group(scatter.tree,(-30.9,3.018,.014),-.349,1.37)
    group(scatter.tree,(23.6,-6.319,.06),.327,1.091)
    group(scatter.tree,(-10.748,12.941,.04),.45,.816)
    # Visible maintenance line to the reservoir outfall. Repair bands mark
    # the buried service duct where it crosses beneath the old blacktop.
    def conduit(a,b):
        a=Vector(a);b=Vector(b)
        cyl(a,b,.158,'teal',16)
        for u in [.025,r.uniform(.36,.58),.96]:
            q=a.lerp(b,u)
            ring(q,b-a,.165,.026,'edge')
            box((q.x,q.y,.122),(.386,.406,.253),'concrete',.027)
    conduit((19.41,15.886,.371),(19.41,14.219,.371))
    conduit((19.41,14.219,.371),(6.738,14.219,.371))
    conduit((6.738,14.219,.371),(6.738,1.678,.371))
    for x,y in [(19.41,14.219),(6.738,14.219)]:
        ball((x,y,.366),.187,'iron')
    for y in [1.578,-9.012]:
        box((6.738,y,.153),(.994,.695,.277),'concrete',.038)
        cyl((6.738,y,.264),(6.738,y,.331),.276,'iron')
        for k in range(5):box((6.738+(k-2)*.081,y,.337),(.041,.38,.012),'steel')
        box((7.264,y,.715),(.156,.177,1.277),'teal')
        box((7.264,y,1.229),(.467,.209,.53),'teal')
        label('06',(7.264,y-.109,1.24),.29,'cream')
    conduit((6.738,-9.22,.371),(6.738,-18.16,.371))
    # A live spur out of the main feeds the crew shed. Worn clamps, drain,
    # and two shallow thrust blocks follow the buried-water boundary.
    y=-18.12
    group(scatter.main,(6.88,y,.026),0)
    group(scatter.main,(19.423,19.67,.034),pi*.49)
    for a,b in [(-39,3.98),(9.78,40)]:
        cyl((a,y,.778),(b,y,.778),.343,'teal',24)
        for i in range(ceil((b-a)/3.7)):
            x=a+.87+i*3.7+r.uniform(-.27,.29)
            if x>=b:break
            cyl((x,y,.778),(x+.094,y,.778),.399,'steel',22)
            if i%2==0:
                box((x,y,.232),(.687,1.127,.501),'concrete',.05)
                ring((x,y,.778),(1,0,0),.371,.069,'iron',24)
            if i%4==1:
                cyl((x-.71,y,.778),(x-.201,y,.778),.357,'rust',20)
                for k in range(2):ring((x-.614+.28*k,y,.778),(1,0,0),.37,.014,'silver',20)
    for i in range(3):
        x=-22.97+i*.216
        cyl((x,-10.,.255),(x,y,.27),.093,'rust' if i%2 else 'teal')
        cyl((x,y,.248),(x,y,.692),.093,'rust')
    for y0 in [-14.1,-15.91,-12.59]:
        box((-22.716,y0,.121),(1.019,.266,.215),'wood')
        box((-22.716,y0,.366),(.833,.134,.066),'iron')
    # Masts and slack cables across the front shoulder, never across the convoy.
    poles=[(-42,-17.1),(-19.829,-19.137),(1.55,-19.202),(27.15,-16.47),(46.0,-14.)]
    for x,y in poles[1:-1]:group(scatter.pole,(x,y,.009),pi*.5)
    for i,((x,y),(x1,y1)) in enumerate(zip(poles,poles[1:])):
        for j in range(3):
            sag=1.16+.193*sin(j*6.91+i*.69)
            wire([(x+.21+(x1-x)*k/12.,y+1.04*(j-1)+(y1-y)*k/12.-.202*sin(k*pi/12.),6.531-4*sag*k/12.*(1.-k/12.)) for k in range(13)],.028,'tar')
    wire([(-19.602,-19.137,5.83),(-21,-13.,3.634),(-23.29,-7.6,3.191)],.035,'rubber')
    # The service gate and marked boundary posts alongside the original sand wash.
    for x,y,h in [(-7.5,-14.77,1.27),(-2.1,-14.03,1.27),(6.51,-10.42,1.22)]:
        for i in range(5):cyl((x,y,i*h/5),(x,y,(i+1)*h/5),.097,'ochre' if i%2==0 else 'iron',10)
    for i in range(6):
        x=-17.47-1.32*i
        box((x,-13.7,.175),(1.236,.36,.39),'concrete',.086,(.05,.03,-.076))
    for j in range(2):
        for i in range(3):
            x=10.228+i*.54+.05*j;y=-12.28-.66*j
            ring((x,y,.094),(0,0,1),.283,.105,'rubber')
    for i in range(8):
        a=pi*.5+r.uniform(-.19,.233);x=10.512+i*.37;y=-13.26+r.uniform(-.1,.08)
        box((x,y,.21),(.181,1.544,.136),'wood' if i%3 else 'pine',.023,(.0,0,a))
    for i in range(5):
        x=-7.419-r.uniform(-.4,.53)
        box((x,7.62+i*.274,.074),(.633,1.16,.041),'steel' if i%2 else 'rust',.018,(0,.052,r.uniform(-1,.822)))
    for i in range(13):
        u=31+i*3.928;y=-4.41 if i%4 in [0,1] else 4.36
        q=lane(u,y,.088)
        if min(hypot(q.x-x,q.y-y) for x,y in [(-19,15),(-4,7),(16,7),(-12,-9)])<4.6:continue
        beam(q,q+Vector((.019,-.035,.883)),.114,.121,'wood')
        box(q+Vector((.022,-.034,.747)),(.206,.168,.329),'chalk',.017)
        box(q+Vector((.022,-.034,.734)),(.224,.181,.102),'oxide',.008)

def life():
    import scrub
    rng=Random(63680)
    clumps=[];chips={}
    def debris(x,y,z,r,m,shape=0):
        size=rng.uniform(.44,1.)
        height=r*rng.uniform(.33,.89)
        a=rng.random()*tau
        vs,fs=chips.setdefault(m,([],[]))
        b=len(vs);n=6 if r>.11 else 4
        for j in range(2):
            for i in range(n):
                ax=rng.uniform(.8,1.17)*r*cos(i*tau/n);ay=rng.uniform(.66,1.1)*r*size*sin(i*tau/n)
                vx=ax*(1.-.388*j)+j*r*.143;vy=ay*(1.-.303*j)
                vs.append((x+vx*cos(a)-vy*sin(a),y+vx*sin(a)+vy*cos(a),z+((.9+j*.093)*height*rng.uniform(.8,1.23) if j else -height*.39)))
        for i in range(n):
            k=(i+1)%n;fs.append((b+i,b+k,b+k+n,b+i+n))
        fs.append(tuple(range(b+n,b+2*n)))
    # Broad scuffed areas below the deck; pale soil and ash around stones.
    def scuff(x,y,w,h,z,m,angle=0.):
        vs,fs=chips.setdefault(m,([],[]));N=21;b=len(vs)
        vs.append((x,y,z+.016))
        for j in range(N):
            a=tau*j/N;k=rng.uniform(.674,1.196);u=w*k*cos(a);v=h*k*sin(a)
            vs.append((x+u*cos(angle)-v*sin(angle),y+u*sin(angle)+v*cos(angle),z+rng.uniform(-.034,.019)))
        for j in range(N):
            fs.append((b,b+1+j,b+1+(j+1)%N))
    pads=[(-19.425,14.875),(-4.375,7.175),(16.275,7.35),(-12.25,-9.45)]
    for i,(x,y) in enumerate(pads):


        for j in range(67):
            a=rng.random()*tau;r=rng.uniform(2.44,3.77)
            debris(x+cos(a)*r,y+sin(a)*r,.036,rng.uniform(.029,.142),rng.choice(['rock','dust','wood','stone']))
    # Double service ruts from the shoulder to the gate, two turning off into the bay.
    for u in range(3):
        for t in range(-2,82):
            b=t/80
            for side in [-1,1]:
                if u==2:
                    x=-12.1-9.27*b
                    y=-4.62-b*3.073+.21*cos(7*b)+side*(.814+.11*sin(9*b))
                else:
                    x=trail(b,u,side);y=-6.26-b*11.023
                if clearance(x,y)<4.047:continue
                amount=sin(17*b+side*1.73+u*5)*.19+.51+.14*sin(32*b+side)
                if rng.random()>amount+.154:continue
                scuff(x+rng.uniform(-.08,.08),y,rng.uniform(.072,.171),rng.uniform(.095,.257),rng.uniform(.021,.062),rng.choice(['#7b6348','#a5835c','#816344','#655341','#997c5a']),1.74 if u==2 else rng.uniform(-.47,.81))
    # Yard rubble and piles of ballast, in batches to leave open sight lines.
    for j in range(52):
        x=rng.uniform(-35,34);y=rng.uniform(-17.4,22.1)
        if clearance(x,y)<5.18:continue
        if j%3==1:
            scuff(x,y,2.81,.623,.022,rng.choice(['#977350','#735942','#644e3d','#aa8863']),rng.uniform(-.6,.6))
        clumps.append((x,y))
    for x,y in clumps:
        for i in range(24):
            px=x+rng.gauss(0,1.348);py=y+rng.gauss(0,.752)
            if clearance(px,py)<4.05:continue
            r=.052+rng.random()**3*.237
            debris(px,py,.02,r,rng.choice(['stone','dust','rock','rock','#846747','#534431']))
    for i in range(1850):
        u=rng.uniform(9.8,d[-1]);a=rng.choice([-1.,1.])
        t=rng.uniform(3.166,4.983);p=lane(u,a*t)
        r=rng.uniform(.014,.061)+rng.random()**6*.131
        debris(p.x,p.y,.126 if t<3.5 else .082 if t<3.89 else .018,r,rng.choice(['rock','stone','#584130','dust','iron','asphalt']))
    for m,(vs,fs) in chips.items():mesh(vs,fs,m)
    # Wind combs the verges. Break the placement rhythm with broad gaps.
    for i in range(208):
        t=rng.uniform(11,d[-1]-7);sgn=rng.choice([-1,1])
        if sin(t*.571+2*sgn)>.63:continue
        v=(4.22+rng.expovariate(1.36))*sgn
        p=lane(t,v)
        clumps.append((p.x,p.y))
    for i in range(21):
        clumps.extend([(-23.+i*.73,-14.842+rng.random()*.37),(-3.7+i*.822,16.02-rng.random()*.932),(9.3+i*.746,-17.557+rng.random()*.761)])
    for i,(x,y) in enumerate(clumps):
        if min(hypot(x-t,y-s) for t,s in pads)<3.6 or ((x-6)/16.32)**2+((y-27.84)/11.65)**2<1.:continue
        if -30.<x<-20.1 and -11<y<-4.51:continue
        if i%5==1 and abs(x)<32.85 and clearance(x,y)>5.2:
            f=scrub.aloe if i%4==1 else scrub.sage
            part=f(i);part.location=(x,y,.014)
        for j in range(1+rng.randrange(3)):
            px=x+rng.uniform(-.57,.57);py=y+rng.uniform(-.36,.36)
            if clearance(px,py)<4.16:continue
            tuft=scrub.tussock(i*3+j);tuft.location=(px,py,.016);tuft.scale*=rng.uniform(.73,1.42)
    # Service well under the reservoir overflow. Silt, a rickety timber
    # landing, salt-stained ladders at the waterline.
    x,y=19.4,16.31
    for i in range(2):box((x+(i-.5)*1.138,y,.436),(.42,2.18,1.156),'concrete',.07)
    box((x,y-.712,.976),(1.771,.577,.411),'concrete',.06)
    box((x,y-.21,.073),(1.47,2.269,.108),'tar')
    for i in range(16):
        a=(1 if i%2 else -1)
        box((x+a*.774,y+(i%8)*.27,.247),(.357,.23,.51),'rock',.042)
    for i in range(12):
        box((3.16+rng.uniform(-.058,.022),15.79+i*.29,.812),(1.895,.271,.144),rng.choice(['timber','wood','wood']),.037)
    for a in [-1,1]:
        for j in [16.03,18.67]:
            cyl((3.13+a*.774,j,0),(3.13+a*.774,j,.917),.128,'timber')
        beam((3.13+a*.754,15.47,.684),(3.13+a*.754,19.162,.684),.167,.194,'timber')
    for j in range(18):
        a=rng.uniform(-2.31,-1.001);r=rng.uniform(8.67,10.21)
        p=(6.125+1.465*r*cos(a),27.825+r*sin(a),.288)
        beam(p,(p[0]+rng.uniform(.12,.847),p[1],.288),.023,.005,'#6f8676',.001)
