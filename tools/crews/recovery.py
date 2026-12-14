"""Water main • dock and road crews. Stock, A, B. Metres."""
from yardkit import *

Y=(0,1,0)
Z=(0,0,1)

def _pin(x,y,z,r,m='steel',depth=.04):
    cyl((x,y-depth/2,z),(x,y+depth/2,z),r,m,20,.004)

def _skirt(x,y,z,w,h,p='ochre',q='tar',n=6):
    box((x,y,z),(w,.067,h),p,.011)
    d=w/n
    for i in range(n):
        a=x-w/2+(i+.5)*d
        beam((a-.19*d,y-.035,z-.41*h),(a+.19*d,y-.035,z+.41*h),.009,.37*d*h/hypot(.82*h,.38*d),q,.002)
    for s in (-1,1):
        _pin(x+s*(w/2-.032),y-.04,z,.016,'edge',.016)

def _console(x,y,id,paint):
    box((x,y,.075),(.51,.4,.15),'concrete',.025)
    box((x,y,.46),(.14,.13,.71),'iron')
    box((x,y,.78),(.38,.25,.48),paint,.032)
    box((x,y-.13,.8),(.328,.023,.366),'steel')
    box((x,y-.147,.764),(.247,.026,.142),'ink')
    label(id,(x,y-.164,.763),.095,'white')
    box((x,y,.998),(.425,.29,.088),'tar',.015,(.24,0,0))
    for i in range(3):
        a=x-.107+i*.107
        cyl((a,y-.026,1.02),(a,y-.06,1.10),.03,'edge')
        ball((a,y-.06,1.10),(.031,.031,.026),['red','glass','amber'][i])
    cyl((x+.14,y+.09,.98),(x+.14,y+.13,1.26),.017,'steel')
    ball((x+.14,y+.13,1.26),.041,'rubber')
    wire([(x+.11,y,.57),(x+.17,y,.32),(x+.12,y+.13,.095),(x,y+.52,.058)],.021,'rubber')

def _reel(x,y,z,r,w,paint,cord='steel'):
    # Separate iron cheeks, rubbed rims, coiled line and cast radial web.
    _pin(x,y,z,r*.788,'iron',w)
    turns=min(25,int(w/(.082*r)))
    for i in range(turns):
        ring((x,y-w*.5+(i+.5)*w/turns,z),Y,r*.788,w/turns*.52,cord if i%7 else 'iron',32)
    for s in (-1,1):
        b=y+s*w/2
        cyl((x,b,z),(x,b+s*.055,z),r,paint,36)
        ring((x,b+s*.052,z),Y,r*.96,.018,'edge',36)
        _pin(x,b+s*.082,z,r*.317,'iron',.093)
        _pin(x,b+s*.14,z,r*.21,'steel',.044)
        _pin(x,b+s*.169,z,r*.104,'tar')
        for i in range(6):
            dx,dz=cos(i*tau/6+.53)*r,sin(i*tau/6+.53)*r
            u=b+s*.06
            beam((x+dx*.26,u,z+dz*.26),(x+.92*dx,u,z+.92*dz),.043,.064,paint)
            if s<0:_pin(x+dx*.78,u-.026,z+dz*.78,.023,'edge',.024)

def _shoe(x,y,z=0):
    box((x,y,z+.098),(.49,.53,.21),'concrete',.028)
    box((x,y,z+.215),(.397,.426,.04),'rust')
    for i in (-1,1):
        for j in (-1,1):
            a,b=x+i*.146,y+j*.16
            cyl((a,b,z+.23),(a,b,z+.282),.031,'edge',6)

def _block(x,y,z,paint):
    _pin(x,y,z,.15,'iron',.098)
    for s in (-1,1):
        _pin(x,y+s*.071,z,.177,paint,.04)
        _pin(x,y+s*.102,z,.066,'steel',.041)
        _pin(x,y+s*.131,z,.033,'iron',.032)
    ring((x,y,z-.215),Y,.054,.019,'edge')
    wire([(x,y,z-.252),(x-.046,y,z-.31),(x-.026,y,z-.391),
          (x+.068,y,z-.379),(x+.089,y,z-.311)],.023,paint)
    beam((x+.082,y,z-.321),(x-.003,y,z-.292),.011,.018,'edge')

def _bracing(x,y,h):
    # I-section trestle and backstays.
    top=(x,y,h)
    for a in (-.38,1.41):
        p=(a,1.17*y,.42)
        beam(p,top,.138,.148,'ochre')
        beam((a,1.17*y-.077,.42),(x,y-.077,h),.022,.073,'rust')
        box((a,1.17*y,.49),(.31,.25,.169),'steel')
        _pin(a,1.17*y-.128,.485,.049,'iron')
    _pin(x,y,h,.165,'rust',.213)
    _pin(x,y-.122,h,.092,'steel',.045)
    _pin(x,y-.15,h,.041,'tar',.041)

def _head(x,y,h,line,drop,twin):
    # A restrained pair of cheek plates above an enamelled hanging block.
    _pin(x,y,h,.191,'iron',.162)
    for s in (-1,1):
        _pin(x,y+s*.094,h,.228,'red' if twin else 'steel',.05)
        ring((x,y+s*.12,h),Y,.167,.014,'iron')
        _pin(x,y+s*.137,h,.079,'ochre',.062)
    wire([line,(x-.127,y,h+.14),(x+.015,y,h+.19),
          (x+.14,y,h+.127),(x+.19,y,h),(x+.19,y,drop)],.023,'edge')
    _block(x+.19,y,drop,'red' if twin else 'ochre')

def winch(k):
    tall=k==1
    twin=k==2
    for x in (-1.31,1.37):
        for y in (-.98,.98):_shoe(x,y)
        box((x,0,.31),(.17,2.26,.17),'iron')
    for s in (-1,1):
        y=s*.94
        box((.025,y,.35),(3.14,.19,.226),'iron')
        box((.025,y,.451),(3.18,.221,.04),'rust')
        for x in (-1.43,-.58,.32,1.43):
            _pin(x,y-.098,.357,.024,'edge',.027)
    for i in range(13):
        box((-1.43+i*.235,0,.363),(.226,1.723,.115),['wood','timber','pine','wood'][i%4],.009)
    # Front service step, drive and manual brake.
    for a in (-.63,.27):
        beam((a,-.95,.385),(a,-1.431,.132),.065,.075,'iron')
    for b,z in ((-1.17,.278),(-1.403,.17)):
        box((-.18,b,z),(1.15,.191,.064),'steel')
        for i in (-1,0,1):box((-.18,b+.05*i,z+.033),(1.06,.015,.01),'iron')
    _console(-1.21,-1.39,'DP T-08','teal')
    for s in (-1,1):
        a=-.637
        yy=s*.844
        for i in (-1,1):
            beam((a+i*.54,yy,.455),(a,yy,1.175),.134,.14,'steel')
        box((a,yy,1.094),(.363,.154,.24),'blue',.018)
        _pin(a,yy,1.175,.142,'iron',.235)
        _pin(a,yy-.13,1.175,.093,'steel',.07)
    h=3.555 if tall else (1.904 if twin else 2.225)
    x=1.09 if tall else 1.29
    for side in (-1,1):
        _bracing(x,side*.799,h)
        for i in range(1,5 if tall else 3):
            u=i/(5 if tall else 3)
            m=1.17-.17*u
            y=side*.799*m
            z=.42+(h-.42)*u
            beam((-.38*(1-u)+x*u,y,z),(1.41*(1-u)+x*u,y,z),.064,.074,'steel')
    box((x,0,h),(.148,1.976,.15),'iron')
    box((x-.113,0,h-.093),(.12,1.91,.101),'steel')
    for b in ((-.38,.38) if twin else (0,)):
        _reel(-.637,b,1.175,.672 if twin else .706,.598 if twin else 1.38,'red' if twin else 'ochre')
        _head(x,b,h,(-.64 if not tall else -.991,b,1.667 if not tall else 1.52),h-(1.32 if tall else .62),twin)
    # Reduction box and brake wheel, set forward of the drum.
    box((-1.162,-.81,.756),(.45,.415,.538),'blue',.071)
    for i in range(6):
        box((-1.32+i*.062,-.82,.792),(.019,.42,.47),'steel',.005)
    _pin(-1.16,-1.064,.791,.189,'iron',.12)
    _pin(-1.16,-1.14,.791,.118,'edge',.052)
    _pin(-.638,-1.047,1.17,.069,'iron',.284)
    ring((-.638,-1.19,1.17),Y,.176,.018,'red')
    for i in range(3):
        beam((-.638,-1.19,1.17),(-.638+.17*cos(i*tau/3),-1.19,1.17+.17*sin(i*tau/3)),.024,.018,'red')
    wire([(-1.188,-1.019,.728),(-.99,-1.05,.493),(-.556,-1.057,.52),(-.533,-.985,.948)],.021,'rubber')
    box((.763,-1.05,.345),(1.02,.067,.224),'teal')
    label('DP  /  T-08',(.763,-1.087,.345),.154,'white')
    if tall:
        # Open-lattice crosshead and a slim service ladder on the back stay.
        for y in (-.864,.864):
            beam((.07,y,1.322),(1.41,y,3.564),.068,.083,'iron')
        for y in (-.886,.886):
            cyl((x,y,h),(x,y,h+.253),.042,'steel')
        box((x,0,h+.249),(.187,1.911,.082),'ochre')
        for i in range(7):
            beam((x,-.905+.259*i,h+.232*(i%2)),(x,-.646+.259*i,h+.232*((i+1)%2)),.054,.063,'rust')
        for y in (.49,.912):
            beam((-.48,y,.441),(.961,y,3.554),.04,.055,'iron')
        for i in range(10):
            u=(i+.65)/10.6
            a=-.48+1.441*u
            cyl((a,.49,.441+3.113*u),(a,.912,.441+3.113*u),.022,'edge')
        for side in (-1,1):
            wire([(-1.38,side*.965,.49),(-.42,side*.924,1.823),(x,side*.845,3.61)],.021,'iron')
        beam((x-.28,-.829,h-.345),(x+.21,-.907,h-.345),.142,.076,"iron")
        _skirt(x-.06,-.956,h-.345,.654,.151,n=4)
        box((x,-.825,h+.344),(.159,.154,.101),'tar')
        cyl((x,-.825,h+.393),(x,-.825,h+.486),.056,'amber')
    elif twin:
        for a in (.21,1.413):
            box((a,0,.511),(.146,1.54,.156),'timber')
        for i in range(8):
            box((.229+i*.177,0,.629),(.159,1.523,.094),'pine' if i%3 else 'wood')
        _skirt(.835,-.794,.601,1.47,.173,'cream','red',8)
        for y in (-.34,.40):
            for a in range(3):
                ring((.855,y,.704+.045*a),Z,.254,.026,'rubber')
            ring((.67,y,.876),Z,.112,.026,'red')
            beam((.671,y,.833),(1.191,y+.13,.811),.074,.071,'oxide')
    else:
        _skirt(.869,-.941,.971,.987,.178)
        for i in range(5):
            ring((.929,.083,.464+.051*i),Z,.32-.015*i,.03,'cloth')

def _strip(y,start,end,count):
    pitch=(end-start)/count
    for i in range(count):
        x=start+(i+.5)*pitch
        box((x,y,.119),(pitch-.01,.66,.16),'rubber',.027)
        for s in (-1,1):
            a=y+s*.254
            box((x,a,.196),(pitch-.012,.116,.041),'ochre' if i%2 else 'rust')
            cyl((x-pitch*.41,a,.213),(x-pitch*.41,a,.239),.026,'edge',8)
        # Blunt cast chevrons, alternating repairs in galvanized metal.
        for s in (-1,1):
            beam((x+s*.39*pitch,y-.087,.181),(x,y+.094,.481),.135,.077,
                 'steel' if i%3 else 'edge',.017)
        _pin(x,y+.092,.472,.059,'steel',.147)
        _pin(x,y+.024,.472,.031,'iron',.023)
    for s in (-1,1):
        cyl((start,y+.33*s,.092),(end,y+.33*s,.092),.034,'iron')

def _tape(x,y):
    _pin(x,y,.949,.468,'ochre',.215)
    for s in (-1,1):
        _pin(x,y+s*.11,.949,.493,'cream',.032)
        _pin(x,y+s*.129,.949,.427,'ochre',.014)
        _pin(x,y+s*.138,.949,.204,'iron',.018)
    for i in range(12):
        a=tau*i/12.
        beam((x+.231*cos(a),y-.139,.949+.231*sin(a)),(x+.399*cos(a+.12),y-.139,.949+.399*sin(a+.12)),.011,.084,'tar')
    for s in (-1,1):
        beam((x+s*.266,y-.198,.112),(x,y-.198,.949),.077,.077,'water')
    _pin(x,y,.949,.078,'steel',.492)
    _pin(x,y-.253,.949,.047,'tar')
