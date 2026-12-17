extends "res://src/regional/site.gd"
## Survey pass. The deck has the exact length, offset and pitch of the
## cover block. Retain its footprint for the finished galleries.
const B=preload("res://src/fieldworks.gd")
var skids:=[]
func build_site(map):
	var b:=B.new()
	b.block(Vector3(0,-.12,0),Vector3(78,.18,52),0.,Color("a6b3b9"))
	for row in map.SCENERY:
		var h:=1.98 if row[0]=="gallery" else 1.5
		var depth:=.14 if row[0]=="gallery" else h
		b.block(Vector3(row[1].x,h-depth*.5,row[1].y),Vector3(2.*row[2].x,depth,2.*row[2].y),.034,Color("505c64"),row[3])
	add_child(b.finish("Cover"))
