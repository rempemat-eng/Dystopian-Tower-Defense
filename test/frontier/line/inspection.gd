extends SceneTree
## Run this script against the two source revisions before assembling plates.
const Index=preload("res://test/frontier/line/roster_proof.gd")
const Plate=Index.Plate
var plate:=Plate.new()
var base:=""
func _initialize():call_deferred("run")
func snap(key:String,branch:int,play:bool):
	var label:=key.replace(":","-")+str(branch)
	var size:=Vector2i(540,270) if play else Vector2i(670,328)
	plate.pose(key,size,branch,play)
	await RenderingServer.frame_post_draw
	var image:=plate.get_texture().get_image()
	var box:=image.get_used_rect()
	if not Rect2i(Vector2i.ONE,size-Vector2i.ONE*2).encloses(box) or box.size.x<9:
		printerr("Clip ",label,box)
		quit(1)
		return
	if image.save_png(base.path_join(label+("-field" if play else "-close")+".png"))!=OK:quit(2)
	if play:return
	var top:=0.
	var lows:=77.
	var lo:=77.
	var hi:=-77.
	var body:=plate.mount.get_child(0) as Node3D
	var axis:=body.global_transform.affine_inverse()
	for child:MeshInstance3D in body.find_children("*","MeshInstance3D",true,false):
		if child.name in ["StackHeat","Contact","Shadow","Underside","Fall"] or not child.is_visible_in_tree() or not child.mesh:continue
		var bounds:AABB=(axis*child.global_transform)*child.get_aabb()
		top=maxf(top,bounds.end.y)
		lows=minf(lows,bounds.position.y)
		lo=minf(lo,bounds.position.x)
		hi=maxf(hi,bounds.end.x)
	print("DIM ",label," ",snappedf(hi-lo,.01)," ",snappedf(top,.01)," ",snappedf(lows,.01))

func run():
	var args:=OS.get_cmdline_user_args()
	base=args[0]
	DirAccess.make_dir_recursive_absolute(base)
	root.add_child(plate)
	for group in Index.FLEET+[Index.WATCH]:
		var tower:bool=group==Index.WATCH
		for id in group:
			if args.size()>1 and not id in args:continue
			for branch in ([-1,0,1] if tower else [-1]):
				for field in [true,false]:await snap(("t:" if tower else "v:")+id,branch,field)
	quit()
