extends "res://test/frontier/line/upgrade_proof.gd"
## Contact sheets for the actual shield mounts. Use the plate renderer,
## survey projection and installed meshes, with no scaling after render.
const Tag=preload("res://src/stage_plate.gd")
const Hands=preload("res://src/shift_hands.gd")
const Jobs=preload("res://src/regional/line/trade.gd").NAMES
const GROUPS=[
	["repeater","nest","sight"],
	["mortar","flak","rack","pitch"],
	["comb","winch","standpipe"],
	["blade","gang","grit"],
	["sorter","scale","decant"],
	["capstan","watch","condenser"]]
const SHEET=Vector2i(1920,1080)
const AT=Vector2(960,540)
class Stamp extends Node2D:
	var app:Dictionary
	var towers:=[]
	var occupied:Array[Rect2]=[]
	var tag_mode:=0

	func tower_at(id:int)->Dictionary:return towers[id]
	func ui_zoom():return 1.
	func _draw():
		occupied.clear()
		Tag.paint(self,self)
class Header extends Ledger:
	var jobs:Array
	var zoom:float
	var ranks:int
	func _draw():
		draw_rect(Rect2(Vector2.ZERO,SHEET),INK)
		words(36,58,730,"DUSTLINE    /    DEPARTMENT SHIELDS",39,LIGHT,true)
		words(780,54,1100,"STANDARD    /    %d%%    /    1920 × 1080     •     %02d    /    06"%[roundi(zoom*100.),ranks],25,TIN,true,true)
		for i in jobs.size():
			var y:=int(baseline(jobs.size(),i))
			var role:String=jobs[i]
			var c:=Union.tint(role)
			draw_rect(Rect2(22,y-130,1876,203),TRAY.lightened(.024) if i%2 else TRAY)
			draw_rect(Rect2(22,y-130,5,203),c)
			words(44,y-55,180,Jobs[role],27,LIGHT,true)
			words(44,y-22,180,Union.TITLES[Union.DEPTS[role]],18,TIN)
		for i in 9:
			var number:=Tag.Refits.tag(STAGES[i],BRANCHES[i])
			draw_string(HEAVY,Vector2(223+185*i,111),number,HORIZONTAL_ALIGNMENT_CENTER,180,24,GOLD if i in [5,8] else LIGHT)
		words(36,1042,780,"Q    /    LEFT    •    E    /    RIGHT",22,TIN,true)
		words(850,1042,1030,"Brass edge marks a finished post. Stripes beneath the shield show training.",24,LIGHT,false,true)
	static func baseline(count:int,i:int)->float:
		return 253.+(4-count)*102.+i*204.

func _run():
	var args:=OS.get_cmdline_user_args()
	if args.is_empty() or DisplayServer.get_name()=="headless":quit(2);return
	root.size=Vector2i(320,180)
	root.add_child(plate)
	plate.size=SHEET
	plate.camera.basis=axis
	plate.camera.position=axis*(Vector3.BACK*42.)
	plate.camera.far=100.
	var ink:=Stamp.new()
	ink.scale=Vector2.ONE*1.5
	ink.app={"rigs":plate,"overlay":ink}
	plate.add_child(ink)
	var paper:=SubViewport.new()
	paper.disable_3d=true
	paper.size=SHEET
	paper.render_target_update_mode=SubViewport.UPDATE_DISABLED
	root.add_child(paper)
	var header:=Header.new()
	paper.add_child(header)
	var printed:=Sprite2D.new()
	printed.centered=false
	printed.texture=plate.get_texture()
	paper.add_child(printed)
	DirAccess.make_dir_recursive_absolute(args[0])
	for batch in GROUPS.size():
		if args.size()>1 and str(batch+1) not in args:continue
		var jobs:Array=GROUPS[batch]
		var roots:=[]
		var stands:=[]
		for index in jobs.size():
			var job:String=jobs[index]
			var g:=Game.new()
			g.line_contract=0
			var kit:=["repeater","comb","mortar","winch"]
			if job not in kit:kit.append(job)
			if not Portable.apply(g,kit):quit(3);return
			for i in 9:
				var t:Dictionary=g.field_stats(job,STAGES[i],BRANCHES[i])
				t.merge({"type":job,"id":ink.towers.size(),"training":i%4},true)
				ink.towers.append(t)
				var place:=Node3D.new()
				plate.add_child(place)
				var post:=plate.stock.crew(place,job,t.level,t.branch,true)
				if job=="blade":post.rotation.y=1.10 # Fit the long bar in its own column.
				Kit.fit(post,job,t.stage,t.branch)
				roots.append(place)
				var face:Node3D
				for child in [post]+post.find_children("*","Node3D",true,false):
					if child.has_meta(&"shield_face"):face=child;break
				if not face:
					push_error("No shield on "+job)
					quit(3)
					return
				stands.append(face)
		for view in [1.,1.65]:
			var density:float=Plan.pixels(view).x*1.5
			plate.camera.size=SHEET.x/density
			for k in roots.size():
				var floor_y:=Header.baseline(jobs.size(),k/9)
				var spot:=(Vector2(313.+185.*(k%9),floor_y)-AT)/density
				roots[k].position=axis*Vector3(spot.x,-spot.y,0.)
				roots[k].scale=Vector3(1.,1.,Plan.depth(view))*Plan.tower_scale(view)
				Hands.training(stands[k],ink.towers[k])
			ink.queue_redraw()
			plate.render_target_update_mode=SubViewport.UPDATE_ONCE
			await RenderingServer.frame_post_draw
			if ink.occupied.size()!=stands.size():
				push_error("Sheet %d at %s showed %d of %d tags"%[batch+1,view,ink.occupied.size(),stands.size()])
				quit(4)
				return
			header.ranks=batch+1
			header.jobs=jobs
			header.zoom=view
			header.queue_redraw()
			paper.render_target_update_mode=SubViewport.UPDATE_ONCE
			await RenderingServer.frame_post_draw
			var file:="Mount-%02d-%d.png"%[batch+1,roundi(view*100)]
			if paper.get_texture().get_image().save_png(args[0].path_join(file))!=OK:quit(1);return
			print(file," / ",ink.occupied.size()," plates")
		for node in roots:node.free()
		ink.towers.clear()
	ink.app.clear()
	paper.free()
	plate.free()
	quit(0)
