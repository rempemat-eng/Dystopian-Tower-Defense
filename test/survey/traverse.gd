extends SceneTree
## Long sight. Exercise legal target acquisition at every bearing. The film
## runs the production joints and effects against three inspection boards.
const Review=preload("res://test/frontier/line/cycle_review.gd")
const Depot=preload("res://src/depots.gd")
const Game=preload("res://src/game.gd")
const Boards=[.24,2.66,5.55]
var failures:=0
var count:=0
func check(ok:bool,note:String):
	count+=1
	if ok:return
	if failures<5:push_error(note)
	failures+=1

func _initialize():call_deferred("run")

func verify():
	var g:=Game.new()
	g.towers.clear()
	var centre:=Vector2.ZERO
	var found:=false
	for p:Vector2 in g.map.sites:
		if not g.site_reason(p,"sight").is_empty():continue
		var clear:=true
		for n in 72:
			if not g.map.line_clear(p,p+Vector2.from_angle(n*TAU/72.)*2.):clear=false
		if clear and absf(p.x)<14.:
			found=true
			centre=p
			break
	check(found,"Need an open 2 m test bay")
	var depot:=Depot.new()
	var e:=g._make_enemy(g.convoy.h,999999)
	for rev in 5:
		var level:int=[1,2,3,2,3][rev]
		var branch:int=[-1,0,0,1,1][rev]
		g.towers.clear()
		g._place(centre,"sight")
		var t:Dictionary=g.towers[0]
		g.scrap=3000
		for j in level-1:check(g.upgrade(t.id,branch),"Missing refit")
		var body:=depot.spawn("sight"+str(level),root,branch)
		var head:=body.get_node("Head") as MeshInstance3D
		var plinth:=body.get_node("Plinth") as MeshInstance3D
		Depot.lay_out(body,"sight")
		for high in [true,false]:
			Depot.detail(plinth,high)
			Depot.detail(head,high)
			var top:=plinth.position.y+plinth.get_aabb().end.y
			check(top<head.position.y-.025,"Tall stationary furniture on "+str(rev)+" at "+str(top))
			var mesh:=head.mesh
			var forward:=Depot.origin("sight",level,branch,.0)-head.position
			var blocked:=false
			for f in mesh.get_faces():
				if f.x>forward.x+.002 and absf(f.z)<.032 and f.y>=forward.y-.015:blocked=true
			check(not blocked,"Cover projects ahead of working face")
		for n in 360:
			var a:=n*TAU/360.
			var p:=centre+Vector2.from_angle(a)*2.
			e.x=p.x
			e.z=p.y
			t.cooldown=0.
			var hp:int=e.hp
			g._shoot(t)
			check(t.lock==e.id and e.hp<hp and absf(angle_difference(t.angle,a))<.0005,"Lost target at "+str(n))
			g.events.clear()
		body.free()
	for level in [2,3]:
		var model:=depot.spawn("repeater"+str(level),root,0)
		var insert:=model.get_node("Head/Drum") as MeshInstance3D
		var at:Vector3=insert.position/insert.get_meta("assembly").size
		var expected:=Vector3(.0,.926,0.) if level==3 else Vector3(-.536,.952,.333)
		check(at.distance_to(expected)<.0001,"Rotating joint did not inherit the lift")
		model.free()
	print("Bearing check ",centre," · ",count," checks · ",failures," failed")

func run():
	verify()
	if failures or not OS.get_cmdline_user_args():
		quit(mini(failures,1))
		return
	# Inspection cameras use the uncompressed ground plane, as in the release reels.
	Review.R.Plate.Plan.magnification=3.
	var output:=OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(output)
	var film:=FileAccess.open(output.path_join("Turn.rgb"),FileAccess.WRITE)
	var lens:=Review.Stand.new()
	root.add_child(lens)
	lens.arrange("sight",0)
	lens.size=Vector2i(896,600)
	lens.transparent_bg=false
	lens.camera.environment.background_color=Color("a39b85")
	lens.camera.size=5.54
	lens.camera.position=lens.camera.basis*Vector3(0.,.32,14.)
	var paper:=lens.targets[0]
	var rig=paper.get_parent()
	var floor_board:MeshInstance3D
	for tile in rig.get_children():
		if tile.get_meta("component","").begins_with("Track"):floor_board=tile
	if floor_board:floor_board.hide()
	var yard:=Review.Hands.Kit.new()
	var boards:=[]
	for i in 3:
		var board:=paper if i==0 else paper.duplicate() as Node3D
		if i:rig.add_child(board)
		var loc:=Vector2.from_angle(Boards[i])*2.08
		board.position=Vector3(loc.x,.0,loc.y)
		boards.append(board)
		yard.block(board.position+Vector3.UP*.044,Vector3(.498,.087,.261),.018,Color("6d6156"))
		for side:float in [-1.,1.]:
			var axle:Vector3=board.position+Vector3(side*.15,.086,0.)
			yard.pipe(axle-Vector3.BACK*.145,axle+Vector3.BACK*.145,.049,Color("383132"))
	Review.Hands.piece(rig,yard,"ThreeBays")
	var turn:=maxi(37,ceili(25.*lens.period)+9)
	for f in turn*3:
		var i:=int(f/turn)
		var local:=f%turn
		var old:float=Boards[i-1] if i else -.53
		var yaw:=lerp_angle(old,Boards[i],smoothstep(1.,17.,local))
		var board:Node3D=boards[i]
		if local==0:boards[i-1].rotation.x=0.
		lens.targets[0]=board
		lens.square=Vector2(board.position.x,board.position.z)
		lens.advance(local)
		if local<Review.STRIKE:
			lens.pitch.rotation.y=-yaw
			Review.Hands.attend(lens.body,"sight",3,0,lens.t,f/25.)
		await RenderingServer.frame_post_draw
		var im:=lens.get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		film.store_buffer(im.get_data())
		if local==21:im.save_png(output.path_join("Visit%d.png"%i))
	film.close()
	print("Fired on three boards in ",turn*3," frames.")
	quit()
