"""DP crew-built watch decks, in the viewing direction of the comparison."""
from yardkit import *
from random import Random
def bolt(x,y,z):
    cyl((x,y,z),(x,y-.03,z),.031,'silver',6,.001)

def bag(x,y,z,a,rng):
    # Slack cloth walls with a pinched seam and gathered ends.
    dx,dy,dz=rng.uniform(.46,.54),rng.uniform(.223,.259),rng.uniform(.13,.152)
    def frac(v,p):return copysign(abs(v)**p,v)
    def point(q,t):
        xx=frac(sin(t),.72)
        yy=frac(cos(q),.59)*abs(cos(t))**.44
        zz=frac(sin(q),.67)*abs(cos(t))**.49*(1.-.41*abs(xx)**5)
        vx=xx*dx;vy=dy*yy+.048*xx**2
        return x+vx*cos(a)-vy*sin(a), y+vx*sin(a)+vy*cos(a),z+dz*zz+.021*sin(4*xx+1.1*yy)
    v=[point(tau*j/14,-1.57+i*3.14/12) for i in range(13) for j in range(14)]
    f=[(i*14+j,i*14+(j+1)%14,(i+1)*14+(j+1)%14,(i+1)*14+j) for i in range(12) for j in range(14)]
    mesh(v,f,rng.choice(['sack','sack','sack','canvas','#c2ad87']),smooth=True)
    wire([point(pi*.82,(i-4)*.37) for i in range(9)],.009,'twine')
def locker(x,y,z,a=0.,paint='green'):
    def case():
        box((0,0,.235),(.805,.438,.436),paint,.042)
        box((0,0,.45),(.827,.459,.082),paint,.019)
        for t in [-.307,.307]:
            box((t,0,.241),(.05,.47,.472),'iron')
            box((t,-.249,.359),(.07,.042,.139),'edge')
        for t in [-1,1]:
            beam((.418*t,-.12,.27),(.418*t,.12,.27),.057,.045,'tar')
        label('06  /  DP',(0,-.222,.22),.127,'white')
        box((.12,0,.495),(.098,.44,.007),'cream',0)
    group(case,(x,y,z),a)
def sheet(x,y,z,w,h,paint,angle=0.):
    def piece():
        cols=round(w/.133)*6
        v=[]
        for i in range(cols+1):
            fx=w*(i/cols-.5)
            for k in [-1,1]:
                v.append((fx,.023*cos(i*pi/3)+.008*sin(i*.17),.5*k*h+.016*sin(i*.49)))
        mesh(v,[(i*2,i*2+2,i*2+3,i*2+1) for i in range(cols)],paint)
        for i in range(0,cols,6):
            if i%12==0:
                for k in [-.35,.35]:bolt(w*(i/cols-.5),-.005,k*h)
    group(piece,(x,y,z),angle)
def ladder(x,y,h):
    for a in [-.285,.285]:
        beam((x+a,y-.6,.031),(x+a,y+.035,h+.46),.072,.085,'pine')
    for i in range(1,int(h/.319)+1):
        z=i*.314
        beam((x-.318,y-.625+.625*z/(h+.46),z),(x+.318,y-.625+.625*z/(h+.46),z),.078,.072,'wood')
def dish(x,y,z,r):
    # Wire screen catches just the sky, with open ribs beneath.
    n=28
    def screen():
        ring((0,0,.24*r),(0,0,1),r,.034,'cream',36)
        for i in range(12):
            a=i*tau/12
            wire([(r*k*cos(a),r*k*sin(a),.24*r*k*k) for k in [0,.35,.72,1]],.017,'steel')
        for i in range(-8,9):
            vx=r*i/9;reach=sqrt(r*r-vx*vx)
            for k in [0,1]:
                pts=[]
                for j in range(-3,4):
                    vy=reach*j/3;pts.append((vx if k else vy,vy if k else vx,.24*(vx*vx+vy*vy)/r))
                wire(pts,.007,'edge')
        for i in range(3):
            a=tau*i/3
            cyl((r*cos(a),r*sin(a),.24*r),(0,0,.769*r),.023,'iron',8)
        ball((0,0,.763*r),(.089,.089,.101),'oxide')
    parts=group(screen)
    rot=Euler((.78,.19,.27)).to_matrix()
    for part in parts:
        part.location=Vector((x,y,z))+rot@part.location
        part.rotation_euler=(rot@part.rotation_euler.to_matrix()).to_euler()
def ratchet(level,sky=False,yaw=0.):
    rng=Random(232+level)
    # Timbers are staggered to avoid an even perimeter at the worn slab.
    h=[0,1.48,1.91,2.25][level];w=1.68+.154*level;d=1.38+.11*level
    for j in range(12):
        a=rng.random()*tau;r=rng.uniform(1.7,2.33)
        box((r*cos(a),r*sin(a),.034),(.77,.56,.106),rng.choice(['concrete','wood','rock']),.045,(.043,0,a+.27))
    for side in [-1,1]:
        for end in [-1,1]:
            x=side*(w-.23); y=end*(d-.22)
            box((x,y,.178),(.54,.5,.397),'concrete',.078)
            box((x,y,h*.5),(.215,.244,h-.06),'timber',.02)
            for z in [.31,h-.344]:box((x,y,z),(.249,.269,.106),'iron')
            beam((x,y,.44*h),(x-side*.68,y,h-.16),.109,.125,'wood')
            beam((x,y,.44*h),(x,y-end*.53,h-.16),.13,.119,'pine')
        x=side*(w-.21)
        for i in [1,-1]:beam((x+i*.08,-d+.27,.33 if i>0 else h-.2),(x+i*.08,d-.23,h-.2 if i>0 else .34),.109,.134,'wood')
        box((x,0,h-.204),(.21,2*d+.102,.202),'timber')
        box((0,side*(d-.19),h-.202),(2*w,.19,.228),'wood')
    beam((-w+.17,-d+.17,h-.24),(w-.31,-d+.17,.22),.134,.112,'pine')
    beam((w-.21,-d+.07,h-.22),(-w+.21,-d+.07,.26),.129,.104,'iron')
    for i in range(15):
        box((rng.uniform(-.041,.041),d*(i/7.5-14/15),h-.052),(2*w+rng.uniform(-.04,.085),d*2/15-.012,.11),rng.choice(['pine','wood','wood','timber']),.009)
    if level>=2:
        sheet(.71,-d+.024,h*.53,1.72,h*.75,'steel')
        sheet(-w+.048,.5,h*.51,1.82,h*.65,'oxide',pi/2)
        sheet(w-.046,-.125,h*.45,1.96,h*.65,'teal',pi/2)
        box((.5,-d-.017,h*.62),(.87,.079,.437),'teal')
        label('D P  /  06',(.5,-d-.064,h*.62),.263,'white')
    if level==3:
        sheet(-.44,-d+.015,h*.59,.583,h*.64,'rust')
        beam((-w+.11,-d+.19,h+.06),(-w+.11,d-.07,h+.06),.137,.163,'iron')
        for side in [-1,1]:
            for end in [-1,1]:
                x=side*(w-.142);y=end*(d-.154)
                beam((x+side*.44,y+end*.21,.025),(x,y,h*.89),.112,.147,'steel')
                box((x+.44*side,y+.21*end,.055),(.4,.39,.135),'iron')
    ladder(-1.07,-d-.071,h)
    for i in [-1,1]:
        for y in (-d+.067,d-.067):
            cyl(((w-.06)*i,y,h-.25),((w-.06)*i,y,h+.938),.044,'steel',10)
        for z in [.54,.925]:
            cyl(((w-.06)*i,-d+.06,h+z),((w-.06)*i,d-.06,h+z),.031,'rust',10)
    for z in [.54,.925]:
        cyl((-w+.052,d-.067,h+z),(w-.052,d-.067,h+z),.035,'iron',10)
    sheet(-w+.071,.33,h+.438,d+.46,.814,'blue' if sky else 'teal',pi/2)
    if level>1:
        sheet(.804,d-.065,h+.39,1.63,.73,'rust')
        sheet(w-.066,-.541,h+.45,1.91,.886,'oxide',pi/2)
        # Bolt-on front apron, chipped emergency orange and white inventory ID.
        for i in range(2):
            x=.345+i*1.028
            box((x,-d+.07,h+.294),(1.012,.13,1.067 if level==3 else .77),'oxide' if i==0 else 'iron',.03,(-.08,0,0))
            for k in [-.425,.425]:
                for j in [-.209,.565]:bolt(x+k,-d-.024,h+j)
        label('R – 0'+str(level),(.34,-d-.031,h+.289),.357,'white')
    for j in range(2 if level==1 else 1):
        for i in range(3 if level==1 else 2):
            bag(w-.55-i*.943-.16*j,-d+.265+.09*j,h+.122+.222*j,rng.uniform(-.064,.052),rng)
    for i in range(level+1):
        bag(-w+.282,-d+.61+i*.71,h+.13,pi/2+.091*i,rng)
    locker(-1.01,.46,h,.12,'green')
    if level>1:locker(-1.02,.505,h+.505,.021,'steel')
    if level==3:locker(-1.47,-.59,h,pi*.5,'green')
    if sky:
        for side in [-1,1]:
            cyl((-1.27,.884+side*.329,h),(-1.233,.92,h+1.98),.057,'steel')
        dish(-1.23,.92,h+1.91,.765 if level==2 else .879)
        if level==3:
            cyl((1.07,1.05,h),(1.07,1.05,h+1.837),.071,'iron')
            dish(1.07,1.05,h+1.758,.609)
        wire([(-1.28,.95,h+1.76),(-1.2,.691,h+.78),(-.532,.299,h+.129),(.14,.073,h+.37)],.042,'tar')
    elif level==3:
        # Field patch, cable and the safety lamp at the rear.
        cyl((-1.678,1.45,h),(-1.678,1.45,h+1.94),.04,'steel')
        cyl((-1.678,1.45,h+1.926),(-1.678,1.45,h+2.138),.096,'amber')
        wire([(-1.67,1.45,h+1.86),(-1.377,1.148,h+.38),(.002,.15,h+.144)],.032,'tar')
    # Re-used galvanized guard sheets read as angles, even at fit.
    if level>=2:
        for side in [-1,1]:
            x=side*(w-.09)
            beam((x,-d+.028,h+.917),(x,d,h+.917),.085,.065,'edge')
            beam((x,-d+.028,h+.917),(x+.47*side,-d+.232,.032),.081,.087,'steel')
        sheet(-.46,d-.074,h+.53,1.083,1.042,'teal')
        if level==2:
            # Angled sheet over the locker, held on an old pipe frame.
            for y in [.063,1.411]:
                beam((-1.707,y,h+.04),(-1.707,y,h+1.347),.089,.09,'steel')
                beam((-1.707,y,h+1.306),(-.708,y,h+1.083),.066,.078,'edge')
            box((-1.232,.748,h+1.268),(1.17,1.544,.088),'teal',.012,(0,.195,0))
            box((-1.232,.997,h+1.319),(1.161,.145,.019),'cream',.002,(0,.195,0))
            label('06',(-1.284,.53,h+1.345),.574,'white',(0,.195,0))
    # Nonfunctional silhouette, independent swivelling head in the illustration.
    cyl((0,0,h),(0,0,h+.157),.653,'iron',24)
    cyl((0,0,h+.148),(0,0,h+.313),.525,'edge',24)
    cyl((0,0,h+.313),(0,0,h+.696),.272,'teal',20)
    for y in [-.268,.268]:
        beam((-.262,y,h+.344),(.003,y,h+1.186),.115,.175,'steel')
        beam((.341,y,h+.34),(.003,y,h+1.186),.122,.171,'iron')
    def swivel():
        heavy=level>1 and not sky
        z=h+1.295
        box((-.178,0,z),(1.383,.461 if heavy else .348,.41 if heavy else .303),'iron',.059)
        box((-.375,0,z+.169),(1.091,.428 if heavy else .308,.135),'red',.026)
        box((-.124,0,z+.252),(.606,.248,.068),'edge',.009)
        box((.037,0,z+.298),(.149,.249,.034),'chalk')
        for y in [-.289,.289]:
            cyl((0,y*.62,z-.119),(0,y*1.21,z-.119),.151,'edge',18)
            cyl((0,y*1.22,z-.119),(0,y*1.26,z-.119),.083,'tar',10)
        if heavy:
            L=2.034 if level==2 else 2.767
            for k in range(6):
                a=k*tau/6;v=.157*cos(a);zz=z+.157*sin(a)
                cyl((.327,v,zz),(L,v,zz),.057,'iron',12)
                cyl((L-.145,v,zz),(L+.015,v,zz),.065,'steel',12)
                cyl((L+.015,v,zz),(L+.021,v,zz),.039,'tar',12)
            for x,r,b in [(.398,.287,.271),(.833,.239,.106),(L-.378,.235,.165)]:
                cyl((x,0,z),(x+b,0,z),r,'steel' if x<1 else 'iron',20)
                cyl((x+.033,0,z),(x+.067,0,z),r+.01,'edge',20)
            if level==3:
                cyl((-.98,.283,z),(.072,.283,z),.379,'iron',24)
                for x in [-.962,-.672,-.177,.049]:ring((x,.283,z),(1,0,0),.377,.031,'edge')
                box((-.439,.387,z+.358),(.52,.331,.097),'oxide')
        else:
            L=1.943 if not sky else 2.27
            cyl((.436,0,z),(L,0,z),.074,'iron',14)
            cyl((.411,0,z),(1.143,0,z),.124,'steel',14)
            for j in range(6):
                cyl((.526+.098*j,0,z),(.571+.098*j,0,z),.129,'iron',14)
            cyl((L-.172,0,z),(L,0,z),.097,'iron',14)
            cyl((L,0,z),(L+.017,0,z),.07,'tar',14)
            for y in [-.125,.125]:
                beam((-.815,y,z+.017),(-1.102,y,z-.211),.058,.066,'wood')
        box((-.344,-.626,z-.503),(.701,.412,.549),'green',.033)
        box((-.344,-.626,z-.235),(.707,.422,.07),'edge')
        for i in range(17):
            a=i/16
            x=-.368-.086*sin(a*pi);y=-.717+.573*a;zz=z-.249+.419*sin(pi*.575*a)
            cyl((x-.105,y,zz),(x+.116,y,zz),.029,'brass' if i%3 else 'copper',9,.001)
        if level>1:
            for side in [-1,1]:
                y=side*.554
                box((.227,y,z-.081),(.091,.669,.793),'blue' if sky else 'oxide',.035,(0,-.182,-.39*side))
                box((.17,y,z+.308),(.138,.67,.056),'edge',.01,(0,0,-.39*side))
                if level==3:
                    box((-.132,side*.908,z-.237),(.765,.114,.816),'teal' if sky else 'iron',.026,(0,-.153,.236*side))
                    for j in range(3):box((-.388+j*.142,side*.909,z+.19),(.072,.114,.018),'ochre')
    group(swivel,(0,0,0),-pi/6-yaw)
    if level==3:awning(h,sky)
def awning(h,sky):
    # Stitched shade thrown over a short cantilever at the back.
    for x in [-1.986,1.917]:
        cyl((x,1.491,h-.06),(x,1.491,h+1.989),.041,'steel')
        beam((x,1.491,h+1.891),(x,.819,h+1.943),.067,.071,'iron')
        beam((x,1.491,h+1.424),(x,.842,h+1.943),.059,.05,'iron')
    if sky:return
    def point(i,j):
        x=i/40;y=j/10
        return (-2.073+x*4.06,.794+1.17*y+.037*sin(x*12),h+2.06-y*.418-sin(pi*x)*.195+.028*cos(55*x)+.015*cos(22*y+9*x))
    for a,b,key in [(0,7,'teal'),(7,30,'sack'),(30,34,'cream'),(34,40,'teal')]:
        mesh([point(i,j) for i in range(a,b+1) for j in range(11)],[(i*11+j,i*11+j+11,i*11+j+12,i*11+j+1) for i in range(b-a) for j in range(10)],key,smooth=True)
    for j in [0,10]:wire([point(i,j) for i in range(41)],.019,'leather')
    wire([(-2,.87,h+1.99),(-2.06,-.561,h+1.23),(-2.04,-1.54,h+.94)],.014,'twine')
    for n in range(5):cyl((-1.88,.985+.167*n,h+1.7),(-1.88,.985+.167*n,h+2.08),.062,'wood',12)
    box((-2.154,-.178,h+.128),(.68,1.73,.202),'timber')
    for i in range(2):locker(-2.165,-.597+i*.848,h+.241,pi/2,'green')
    for i in [-.832,.517]:
        beam((-2.404,i,h-.02),(-1.792,i,h-.837),.126,.11,'steel')
    wire([(-2.21,-.64,h+.51),(-2.619,-.982,h+.147),(-2.764,-.607,h-.626),(-2.408,.345,h-.482),(-2.152,.589,h+.218)],.041,'rubber')

def pit():
    rng=Random(1368)
    # Broken slab floor with an opening on the approach to the road.
    for i in range(12):
        x=(i%4-1.5)*1.221;y=(i//4-1)*1.276
        box((x,y,.012),(1.22,1.26,rng.uniform(.13,.172)),'concrete',.053,(0,.007,rng.uniform(-.014,.014)))
    for j in range(2):
        for i in range(6):
            x=(i-2.47)*.923+.17*j
            bag(x,-1.824+.123*j+.046*cos(i*5),.212+.229*j,.047*sin(i*8),rng)
    for side in [-1,1]:
        for j in range(2):
            for i in range(4):
                bag(2.353*side-.067*j,-1.272+i*.845+.196*j,.195+.213*j,pi*.5+.099*sin(i*6+j),rng)
    for x in (-1.877,-.666,.556,1.767):
        box((x,1.467,.753),(1.204,.54,1.484),'concrete',.081,(0,.012,0))
        box((x,1.434,1.484),(1.173,.612,.143),'wood')
        box((x,1.18,.899),(.055,.052,.75),'iron')
        for y in (-.22,.22):box((x+y,1.467,1.557),(.129,.064,.018),'iron')
    for side in [-1,1]:
        box((2.147*side,.82,.484),(.31,1.15,.921),'wood',.024)
        for i in range(2):
            bag((1.71-i*.908)*side,1.454,1.701,.03,rng)
    for i in range(2):
        box((.369+i*.244,1.175,1.046),(.102,.024,.392),'ochre',0,(0,.39,0))
    box((-1.31,1.162,.827),(1.013,.031,.592),'teal')
    label('M  04',(-1.31,1.137,.827),.387,'white')
    # A low angular plate; only the rim of the pipe catches the light.
    cyl((0,0,.085),(0,0,.276),1.109,'iron',8,.047)
    cyl((0,0,.27),(0,0,.364),.881,'steel',12,.021)
    for i in range(8):
        x=.89*cos(i*pi/4+.39);y=.89*sin(i*pi/4+.39)
        cyl((x,y,.25),(x,y,.336),.061,'silver',6)
    o=Vector((-.412,.246,.285));d=Vector((.325,-.193,.926)).normalized()
    ax=d.cross(Vector((0,0,1))).normalized()
    # Hollow, cast exterior with a faded recognition band.
    v=ax.cross(d)
    for a,b,r,m in [(.12,1.131,.383,'iron'),(1.117,2.491,.333,'green'),(2.453,2.79,.331,'cream'),(2.791,3.035,.345,'steel')]:
        cyl(o+d*a,o+d*b,r,m,32,.02)
    def lip(pos,r,minor,m):
        ring(o+d*pos,d,r,minor,m,40)
    for a,r in [(.5,.391),(1.074,.408),(1.26,.372),(1.82,.344),(2.463,.34),(2.762,.338),(3.035,.342)]:lip(a,r,.042,'iron')
    lip(3.094,.312,.045,'edge')
    cyl(o+d*3.06,o+d*3.097,.285,'#0c0b0a',40,.004)
    for t in [-1,1]:
        toe=Vector((.72,-.458,.36))+ax*(t*.58)
        mid=o+d*1.82+ax*(t*.31)
        beam(mid,toe,.131,.115,'iron')
        beam(toe,o+d*.74+ax*t*.271,.091,.08,'teal')
        cyl(mid,mid+ax*t*.171,.131,'edge')
    locker(-1.375,-.556,.122,pi/2+.067,'oxide')
    locker(-1.419,.375,.12,pi/2+.08,'green')
    locker(-1.414,.372,.608,pi/2+.08,'green')
    locker(1.543,-.659,.115,pi/2,'steel')
    for i in range(3):
        yy=i*.237+.047
        cyl((1.626,yy,.177),(1.626,yy,.826),.103,'green')
        cyl((1.626,yy,.689),(1.626,yy,.754),.106,'ochre')
        cyl((1.626,yy,.819),(1.626,yy,.891),.111,'iron')
    for side in [-1,1]:
        box((1.626+.144*side,.281,.315),(.051,.762,.434),'wood')
    box((0,-1.319,.305),(3.286,.135,.447),'timber')
    for i in [-1,1]:
        box((1.251*i,-1.39,.326),(.18,.134,.532),'rust')
        bolt(1.251*i,-1.469,.465)
    for i in range(6):beam((-1.7-i*.24,-1.84,.049),(-2.181-i*.24,-2.94,.039),.222,.104,'wood' if i%2 else 'pine')
