extends RefCounted
## Expression poses only. The combat clock owns each release and the
## remaining wait. All lengths are in rig space before the Play enlargement.

static func progress(left:float,period:float)->float:
	return 1.-clampf(left/maxf(.001,period),0.,1.)

# A short shove followed by one lighter check against the seat.
# Sample the release even if it came in on the last step before a frame.
static func pulse(age:float,fall:float)->float:
	var x:=age/fall
	if x<0. or x>=1.38:return 0.
	return (.72+.28*smoothstep(0.,.13,x))*(1.-smoothstep(.15,.94,x)) \
		-.145*smoothstep(.68,1.,x)*(1.-smoothstep(1.,1.38,x))

static func window(u:float,start:float,land:float,leave:float,end:float)->float:
	return smoothstep(start,land,u)*(1.-smoothstep(leave,end,u))

# X is the current impulse, Y the short carriage travel, Z the tip of
# the whole joint and W the side sweep. Keep every seat on its base.
static func pose(key:String,age:float,u:float,branch:int,echo:bool)->Vector4:
	var force:=.0
	var length:=.0
	var lift:=.0
	var sweep:=.0
	var release:=.0
	if age>=.65 and u>=1.:return Vector4.ZERO
	if not is_finite(age):age=.65 # Saved mid-cycle with no new release.
	match key:
		"repeater":
			force=pulse(age,.092 if branch==0 else .124)
			length=.047 if branch==0 else .075
			lift=.065
			release=.047*window(u,.25,.56,.62,.9)
		"sight":
			force=pulse(age,.19)
			length=.048
			lift=.042
			release=.028*window(u,.16,.42,.54,.87)
		"mortar":
			force=pulse(age,.259)
			length=.071
			lift=.165
			release=.167*window(u,.14,.37,.63,.93)
		"rack":
			# The paired trace starts a quarter of its 320 ms life later.
			force=pulse(age,.139) if echo else pulse(age,.236)
			if echo:force+=.63*pulse(age-.08,.177)
			length=.081
			lift=.09
			release=.172*window(u,.095,.25,.67,.92)
		"flak":
			force=pulse(age,.157)
			length=.052
			lift=.122
			release=.103*window(u,.21,.4,.54,.85)
		"pitch":
			# Follow the short working arc, then let the arm sag at rest.
			force=pulse(age,.38)
			length=.014
			lift=.042
			var arc:=window(age,0.,.072,.258,.37)
			sweep=(.105 if branch==0 else .054)*arc*sin(17.*age-.83)
			release=.066*window(u,.46,.66,.72,.93)
		"standpipe":
			# Pressure holds the joint up before the valve closes.
			force=(.63+.37*smoothstep(0.,.079,age))*(1.-smoothstep(.165,.35,age))
			length=.019
			lift=.071
			release=.078*window(u,.31,.5,.62,.88)
		"watch":
			# A brief search across the mark. The lamp never kicks back.
			sweep=.083*window(age,.039,.109,.167,.309)
	# Heavier posts pass their level line once on the way back up.
	var seat:=.024*window(u,.843,.924,.928,.999) if key in ["mortar","rack","sight"] else .0
	return Vector4(force,-length*force,lift*force-release+seat,sweep)

# Deflection at the near end of the mat dies out against the cable.
# Reset rotation follows the actual amount of strip in the lane.
static func comb(deployed:float,age:float)->float:
	return TAU*deployed+.56*pulse(age,.181)*deployed

static func cable(active:bool,winding:bool,age:float)->float:
	if age<=.093:return 7.4
	if active or winding:return -(5.9 if winding else 7.6)
	return -5.4*window(age,.093,.139,.294,.403)
