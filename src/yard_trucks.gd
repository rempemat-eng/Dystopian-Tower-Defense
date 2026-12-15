extends RefCounted
## Utility pool. The Union keeps the same donor wheelbase as the Board
## pickups, with its own seal, fittings and job-specific loads. Unoccupied
## vehicles are pressed into the existing static surface, including wheels.
const Shop:=preload("res://src/buggy.gd")
const Works:=preload("res://src/coachwork.gd")
const Batch:=preload("res://src/props.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const SERVICE:=Color("43696a")
const CAP:=Color("b7ac91")
const ALLOY:=Color("877d6b")
const RUBBER:=Color("2d302f")
const PRIMER:=Color("7a775f")
const IRON:=Color("454746")
const CLAY:=Color("97513b")
const TRIM:=Color("c99649")
enum {METER,LADDER,SAMPLE,REPAIR}

static func park(ground:Batch,at:Vector3,yaw:float,kit:int,paint:Color=SERVICE):
	var p:=Batch.new()
	Shop.shell(p,true,true)
	for i in p.colors.size():
		if p.colors[i]==Shop.BLUE:p.colors[i]=paint
		elif p.colors[i]==Shop.DEEP:p.colors[i]=paint.darkened(.29)
	for side:float in [-1.,1.]:
		Works.wheel(p,Vector3(-1.405,.388,0),side,.388,.66,.915,ALLOY,12)
		if not (kit==REPAIR and side<0):
			Works.wheel(p,Vector3(1.535,.378,0),side,.378,.66,.915,IRON if kit==REPAIR else ALLOY,12)
	match kit:
		METER:_meter(p,paint)
		LADDER:_ladder(p)
		SAMPLE:_samples(p)
		REPAIR:_stripped(p)
	var basis:=Basis(Y,yaw)
	var pose:=Transform3D(basis.scaled(Vector3.ONE*Shop.UNIT),at)
	ground.verts.append_array(pose*p.verts)
	ground.normals.append_array(Transform3D(basis,Vector3.ZERO)*p.normals)
	ground.colors.append_array(p.colors)

# Hinged instrument doors, exposed latch rails and two vents in the cap.
static func _meter(p:Batch,paint:Color):
	Works.press(p,Vector3(-1.56,1.463,0),Vector3(1.547,.806,1.691),paint,.05)
	Works.press(p,Vector3(-1.555,1.866,0),Vector3(1.594,.092,1.71),CAP,.037)
	for side:float in [-1.,1.]:
		var face:=Z*side
		for x:float in [-1.913,-1.211]:
			var door:=Vector3(x,1.47,.851*side)
			Shop.plate(p,door,X*.345,Y*.324,RUBBER)
			Shop.plate(p,door+face*.007,X*.332,Y*.301,PRIMER if x< -1.5 else paint)
			Shop.plate(p,door+face*.017+Y*.157,X*.093,Y*.028,CAP)
			for h:float in [-.17,.174]:
				Shop.plate(p,door-X*.315+face*.014+Y*h,X*.037,Y*.064,IRON)
		var vent:=Vector3(-1.622,1.931,.486*side)
		Shop.plate(p,vent,X*.424,Z*.087,IRON)
		for i in 6:Shop.plate(p,vent+X*(i-2.5)*.128+Y*.006,X*.028,Z*.083,ALLOY)
	var seam:=Vector3(-2.344,1.464,.011)
	Shop.plate(p,seam,Y*.357,Z*.031,IRON)
	Shop.wear(p,Vector3(-1.841,1.922,.033),X*.646,Z*.24,Shop.RUST)
	Shop.union_stamp(p,seam-X*.01+Z*.408,-X,Y,.236)

# A tied survey ladder supported at the bed head and tail. The front
# part clears the cab, leaving access to the meter case below.
static func _ladder(p:Batch):
	for x:float in [-2.193,-.818]:
		for side:float in [-1.,1.]:
			Shop._tube(p,Vector3(x,1.066,.757*side),Vector3(x,1.972,.603*side),.043,IRON,5)
		Shop._tube(p,Vector3(x,1.965,-.625),Vector3(x,1.965,.625),.044,ALLOY,5)
		Shop._tube(p,Vector3(x,1.937,.543),Vector3(x,2.118,.314),.029,CLAY,5)
	for side:float in [-1.,1.]:
		Works.press(p,Vector3(-.711,2.028,.269*side),Vector3(3.19,.091,.066),CAP,.016)
	for i in 10:
		var point:=Vector3(-2.166+i*.312,2.032,0.)
		Shop._tube(p,point-Z*.253,point+Z*.253,.024,ALLOY,5)
	Works.press(p,Vector3(-1.659,.961,.021),Vector3(.787,.542,1.196),TRIM,.039)

static func _samples(p:Batch):
	for row in 2:
		for col in 2:
			var at:=Vector3(-1.181-.678*row,.967,.334-.657*col)
			Works.press(p,at,Vector3(.635,.548,.594),CLAY if row else PRIMER,.036)
			Works.press(p,at+Y*.282,Vector3(.646,.09,.603),CAP,.026)
			for side:float in [-1.,1.]:
				Shop.plate(p,at+Y*.338+X*.206*side,X*.023,Z*.288,IRON)
	Shop._tube(p,Vector3(-2.158,1.078,-.74),Vector3(-2.158,1.078,.748),.081,RUBBER)

# An empty arch reveals a bare hub and the jack stand under the rail.
static func _stripped(p:Batch):
	var hub:=Vector3(1.535,.378,-.871)
	Shop._tube(p,hub+Z*.286,hub,.098,IRON)
	Shop.disk(p,hub-Z*.011,-Z,.163,CLAY,12)
	Shop.disk(p,hub-Z*.021,-Z,.067,ALLOY,8)
	var block:=Vector3(1.261,0.,-.625)
	for x:float in [-.163,.163]:
		Shop._tube(p,block+X*x,block+Y*.386,.042,TRIM,4)
	p.box(block+Y*.024,Vector3(.471,.056,.214),IRON)
	Works.press(p,Vector3(-1.552,.813,0),Vector3(1.208,.246,1.252),RUBBER,.06)
	for i in 4:
		Shop.plate(p,Vector3(-1.713,1.012,.21*i-.354),X*.532,Z*.078,PRIMER if i%2 else CLAY)
	Shop.wear(p,Vector3(1.04,1.11,.518),Vector3(.777,-.035,.099),-Z*.148,Shop.RUST)
