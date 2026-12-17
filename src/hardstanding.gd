extends RefCounted
## Safe centre lines for a full-size crew crib. These are continuous
## shoulder areas, inset by the width of the foundations. The common road,
## structure and spacing tests still cut into them near bends and doors.
## Archived contracts use their original fixed foundations.
const SALT:=[
	# Dry islands between the pan banks and the freight embankment.
	Rect2(-15.15,-4.57,5.48,2.7),Rect2(-4.62,-4.72,2.24,2.5),
	Rect2(2.38,-4.73,3.13,2.58),Rect2(11.47,-4.53,3.41,2.14),
	Rect2(-10.32,1.94,2.57,2.48),Rect2(-3.21,2.22,.83,2.61),
	Rect2(2.38,2.2,1.99,2.52),Rect2(10.23,1.8,1.74,2.41),
	# Beyond the hairpins, short lengths of the approach and exit banks.
	Rect2(-21.27,-10.24,3.48,2.9),Rect2(15.52,-8.66,2.45,3.33),
	Rect2(16.93,-10.2,1.08,1.65),Rect2(11.97,7.93,2.06,2.95)]
const QUAY:=[
	# West, landward of the pile heads. Clear of the repair sheds.
	Rect2(-17.0,-9.28,3.6,1.92),Rect2(-17.06,-3.0,4.29,2.24),
	Rect2(-12.77,-2.28,5.51,1.32),Rect2(-7.25,-2.66,6.19,2.14),
	Rect2(-4.85,-9.07,6.36,2.44),
	# East, on the concrete behind the coping, short of the bollards.
	Rect2(.79,4.41,8.98,1.07),Rect2(6.16,-5.03,5.61,5.05),
	Rect2(11.56,-10.87,7.91,2.59),Rect2(15.78,-4.15,3.48,4.4)]
const CLOSED:=Rect2(2.38,-4.73,3.13,2.58)

static func salt(p:Vector2,closed:bool)->String:
	if closed and CLOSED.has_point(p):return "Upper yard closed"
	if absf(p.x)<2.38:return "Keep the track clear"
	for bank:Rect2 in SALT:
		if bank.has_point(p):return ""
	return "Needs firm salt ground"

static func dock(p:Vector2)->String:
	# The lift pillars and the returning trestle rail stand above the
	# nominal deck. Keep the growing pit off their edges.
	if p.x< -2.25 and p.y>-.9 and p.y<4.38:return "Keep the pier clear"
	if p.x<0 and p.y>=.493:return "Open water"
	for slab:Rect2 in QUAY:
		if slab.has_point(p):return ""
	return "Needs clear quay ground"
