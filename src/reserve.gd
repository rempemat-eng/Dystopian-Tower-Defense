extends RefCounted
## The simulation counts allocations. Local crews identify the actual stock
## on the store, the ticket, and every receipt. Only water and fuel have runs.
const STOCK:={
	"water":["water","WATER",Color("73bfae")],
	"fuel":["diesel","DIESEL",Color("e2aa58")],
	"oil":["heating oil","OIL",Color("b4c7ec")],
	"medicine":["medicine","MEDS",Color("ed836a")],
	"seeds":["seed","SEEDS",Color("9bcf6e")]
}

static func unit(kind:String)->String:
	return STOCK[kind][0]

static func short_name(kind:String)->String:
	return STOCK[kind][1]

static func ink(kind:String)->Color:
	return STOCK[kind][2]

static func stamp(where:CanvasItem,center:Vector2,kind:String,paint:Color):
	# One-colour stencils also work when the low-stock warning is lit.
	var x:=center.x
	var y:=center.y
	match kind:
		"water":
			where.draw_circle(center+Vector2(0,2),9,paint,true,-1.,true)
			where.draw_colored_polygon([center+Vector2(0,-14),center+Vector2(8,-1),center+Vector2(-8,-1)],paint)
		"fuel":
			# Square drum with rolled hoops and a filler on the right.
			where.draw_rect(Rect2(x+1,y-13,6,3),paint)
			for dy in [-9,-2,5]:
				where.draw_rect(Rect2(x-8,y+dy,16,5),paint)
			for dy in [-4,3]:
				where.draw_rect(Rect2(x-10,y+dy,20,1),paint)
		"oil":
			# Bent boiler tubes with a stand at either end.
			where.draw_rect(Rect2(x-11,y-5,22,3),paint)
			where.draw_rect(Rect2(x-11,y+4,22,3),paint)
			for dx in [-9,-4,1,6]:
				where.draw_rect(Rect2(x+dx,y-9,3,19),paint)
		"seeds":
			# A sprout: one stem and two leaves.
			where.draw_rect(Rect2(x-1,y-4,3,14),paint)
			where.draw_colored_polygon([center+Vector2(1,-3),center+Vector2(11,-11),center+Vector2(10,-2),center+Vector2(2,1)],paint)
			where.draw_colored_polygon([center+Vector2(0,2),center+Vector2(-10,-5),center+Vector2(-10,3),center+Vector2(-1,5)],paint)
		"medicine":
			# Clinic satchel, with the handle left open.
			where.draw_rect(Rect2(x-10,y-5,20,15),paint)
			where.draw_polyline([center+Vector2(-5,-4),center+Vector2(-5,-10),center+Vector2(5,-10),center+Vector2(5,-4)],paint,2.,true)
