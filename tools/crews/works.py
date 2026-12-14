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
