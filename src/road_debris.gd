extends RefCounted
## Detached panels are measured in map metres. The centre of an incident
## never changes with Fit, pan, crowding or the available particle slots.
const GRAVITY:=40.
const LIFE:=.75
const SMOKE:=2.0

static func duration(kind:String)->float:
	return SMOKE if kind=="mortar" else .38

static func seed_for(x:float,z:float)->float:
	return fposmod(x*2.035+z*4.193,TAU)

# First contact, second contact and initial vertical speed. Higher pieces
# spend longer in the air. Thick plate loses more energy than thin sheet.
static func flight(height:float,i:int,plate:bool)->Vector3:
	var rise:=(4.5+.52*float(i%5))*(.82 if plate else 1.)
	var speed:=sqrt(rise*rise+2.*GRAVITY*height)
	var land:=(rise+speed)/GRAVITY
	var bounce:=speed*(.144 if plate else .228)
	return Vector3(land,land+2.*bounce/GRAVITY,rise)

# Position above the support plane and the angle of the loose piece.
# Time is normalized to the whole event, including the slide to rest.
static func pose(seed:float,i:int,t:float,height:float,plate:bool,times:Vector3)->Vector4:
	var seconds:=clampf(t,0.,1.)*LIFE
	var land:=times.x
	var settle:=times.y
	var h:=0.
	if seconds<land:
		h=maxf(0.,height+seconds*(times.z-.5*GRAVITY*seconds))
	elif seconds<settle:
		h=.5*GRAVITY*(seconds-land)*(settle-seconds)
	var release:=minf(seconds,land)
	var skip:=clampf(seconds-land,0.,settle-land)
	var slide:=clampf((seconds-settle)/.127,0.,1.)
	var drag:=slide*(2.-slide)
	var transfer:=release+.48*skip+.026*drag
	# Never divide the fan by the current particle count. Under load the
	# same first three chips must stay on the same tracks as on High.
	var heading:=seed+float(i)*2.401
	var speed:=(2.81+.72*cos(heading*3.4))*(.739 if plate else 1.)
	var run:=Vector2.from_angle(heading)*speed*transfer
	var turn:=heading+(1. if i%2 else -1.)*(10.+float(i%3)*4.6)*(release+.48*skip+.012*drag)
	return Vector4(run.x,h,run.y,turn)
