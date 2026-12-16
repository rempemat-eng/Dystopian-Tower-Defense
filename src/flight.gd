extends RefCounted
## A wing crosses the ridge on its own spline. A windborne support unit
## follows a dispatch row above the road. Both are out of ground contact.
static func airborne(e:Dictionary)->bool:
	return e.type=="kite" or e.get("windborne",false)
