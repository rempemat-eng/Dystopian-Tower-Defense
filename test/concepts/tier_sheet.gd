extends RefCounted
## A design docket only. Use the Regional Line's five-purchase arithmetic
## without registering these jobs in a campaign, profile or training screen.
const Refits=preload("res://src/field_refits.gd")
const Plan=preload("res://src/map.gd")
const PAGE:=Vector2i(2288,1840)
const CLOSE:=Vector2i(452,358)
const PLAY:=Vector2i(284,276)
const ZOOM:=1.65
const STOP:={"ball":"10   FIRST DRAW","ferry":"12   CHAIN FERRY","bore":"14   SNOW GALLERY"}
const PAINT:={"ball":Color("628449"),"ferry":Color("bd6a32"),"bore":Color("963d2b")}
const STEPS:=[1,2,3,4,5,6,4,5,6]
const SIDES:=[-1,-1,-1,0,0,0,1,1,1]
const TERMS:={
	"ball":["Lattice jib","Auxiliary winch","Hydraulic reserve",
		"Tooth drum   /   Hit harder, shove less","Hydraulic brake","Split seam   /   Break two plates",
		"Long reach   /   Catch a third cab","Outboard stays","Chain gang   /   Carry the shove to four cabs"],
	"ferry":["Cable cradle","Shore drum","Shore magazine",
		"Quick sling   /   Cross faster","Drum shelter","First ashore   /   Double the first shot on arrival",
		"Landing party   /   Add a loader","Ammunition hoist","Buck and ball   /   Half damage to a second cab"],
	"bore":["Air projector","Loading tray","Shaft rack",
		"Long throw   /   Longer, slower shot","Recoil sleeve","Deep seam   /   Carry the shot through five cabs",
		"Double track   /   Two short lines","Split bearing","Crosscut   /   Hit three cabs in each line"]}
# Ball and ferry are estimates from the early inland contracts. Bore is a
# proposal. Five source rows are Issue, Q1, Q3, E1 and E3 respectively.
const COST:={"ball":[148,108,136],"ferry":[123,92,122],"bore":[154,113,144]}
const STOCK:={
	"ball":[[51,.44,2.56],[83,.44,2.56],[112,.44,2.56],[65,.44,3.05],[77,.44,3.05]],
	"ferry":[[32,1.94,4.95],[37,1.94,4.95],[43,1.94,4.95],[50,1.69,4.95],[62,1.69,4.95]],
	"bore":[[67,.61,5.85],[99,.53,6.65],[132,.56,7.15],[78,.64,5.85],[92,.72,6.05]]}
const SPECIAL:={"ball":"PUSH","ferry":"TRANSIT","bore":"LINES"}
# The middle refit eases damage, rate and reach only. The crane ram
# and ferry cross time retain their fork setting until the last purchase.
const DETAIL:={
	"ball":["1.75 m","1.75 m","1.75 m","1.04 m","1.04 m","1.04 m","1.75 m","1.75 m","1.96 m"],
	"ferry":["1.37 s","1.37 s","1.37 s","0.87 s","0.87 s","0.72 s","1.72 s","1.72 s","1.60 s"],
	"bore":["1 × 3","1 × 3","1 × 3","1 × 4","1 × 4","1 × 5","2 × 2","2 × 2","2 × 3"]}
const NOTE:={
	"ball":"Push shows an unobstructed light cab. A heavy moves about half as far.",
	"ferry":"Transit is time off the gun. Each landing has its own field of fire.",
	"bore":"Lines shows shafts fired × cabs pierced per shaft. A wall ends the shot."}

func tower_spec(job:String)->Dictionary:return {"cost":COST[job][0]}

func _stock_stats(job:String,level:int,branch:int)->Dictionary:
	var index:=0 if level==1 else level-1+branch*2
	var row:Array=STOCK[job][index]
	return {"damage":row[0],"rate":row[1],"range":row[2],"upgrade_cost":COST[job][level] if level<3 else 0}

class Docket extends Node2D:
	const HEAD=preload("res://art/fonts/barlow-900.ttf")
	const BOOK=preload("res://art/fonts/barlow-500.ttf")
	const INK:=Color("142124")
	const TRAY:=Color("263639")
	const PAPER:=Color("f0e4c8")
	const TIN:=Color("c2c7b8")
	const AMBER:=Color("edbb70")
	var cards:=[]
	var id:String
	var title:String
	var valid:=true
	func text(x:int,y:int,w:int,s:String,h:int,c:Color,bold:=false,right:=false):
		var font:Font=HEAD if bold else BOOK
		while h>18 and font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,h).x>w:h-=1
		if font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,h).x>w:
			push_error("Overlong text on "+id+" concept card: "+s)
			valid=false
		draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_RIGHT if right else HORIZONTAL_ALIGNMENT_LEFT,w,h,c)
	func _draw():
		draw_rect(Rect2(Vector2.ZERO,PAGE),INK)
		draw_rect(Rect2(28,28,87,87),PAINT[id])
		text(43,91,65,STOP[id].left(2),48,PAPER,true)
		text(137,54,1000,"WATERWORKS UNION     /     "+STOP[id].substr(5),25,AMBER,true)
		text(135,117,1020,title.to_upper(),67,PAPER,true)
		text(1260,59,998,"FIELD REFITS     /     DESIGN STUDY",31,PAPER,true,true)
		text(1080,106,1178,"Proposed prices in scrap     ·     No training     ·     Choose Q or E after III",27,TIN,false,true)
		for i in cards.size():
			var c:Dictionary=cards[i]
			var x:=28+(i%3)*748
			var y:=146+(i/3)*544
			draw_rect(Rect2(x,y,736,531),TRAY)
			draw_rect(Rect2(x,y,7,55),PAINT[id])
			text(x+22,y+38,118,c.stage.to_upper(),30,PAPER,true)
			text(x+140,y+37,574,TERMS[id][i],26,AMBER,false,true)
			draw_texture(c.close,Vector2(x,y+55))
			draw_texture(c.play,Vector2(x+452,y+96))
			text(x+471,y+84,246,"PLAY    /    165%",20,TIN,true)
			text(x+471,y+397,246,"1920 × 1080",20,TIN,false,true)
			draw_rect(Rect2(x+365,y+432,1,80),Color("56605b"))
			var labels:=["HIT","RATE / S","RANGE",SPECIAL[id],"PRICE","TOTAL","NEXT","SELL"]
			for j in labels.size():
				var left:int=x+[13,82,170,257,380,470,562,654][j]
				var width:int=[57,81,83,102,83,83,82,74][j]
				text(left,y+454,width,labels[j],18,AMBER if j==4 else TIN,true)
				text(left,y+501,width,c.values[j],31,AMBER if j==4 else PAPER,true)
		text(28,1811,1350,NOTE[id],26,TIN)
		text(1380,1811,880,"Price buys this step. Total includes all earlier steps.",24,AMBER,false,true)

func render(bench)->bool:
	var id:String=bench.id
	if not COST.has(id):return false
	# A repeated kit label cannot be excused by a different stage code or tip.
	var names:={}
	for term:String in TERMS[id]:
		var fitting:=term.get_slice("/",0).strip_edges().to_lower()
		if fitting=="" or names.has(fitting):
			push_error("Missing or duplicate "+id+" fitting: "+fitting)
			return false
		names[fitting]=true
	if names.size()!=9:return false
	var ledger:=FileAccess.open(bench.output.path_join(id+"-prices.csv"),FileAccess.WRITE)
	if not ledger:return false
	ledger.store_csv_line(["concept","stage","fitting","hit","rate","range",SPECIAL[id].to_lower(),"price","total","next","sell"])
	var paper:=Docket.new()
	paper.title=bench.data.TITLE
	paper.id=id
	# Render under exactly the peer sheet light and use a common crop for
	# each series. No zoom-to-fit or differential resizing within a series.
	bench.setup(-1,false)
	bench.actor.free()
	bench.actor=null
	var posts:=[]
	for i in 9:
		var stage:int=STEPS[i]
		var side:int=SIDES[i]
		var t:=Refits.panel(self,id,stage,side)
		var actor:Node3D=bench.model.new(side,stage)
		actor.set_meta("action",false)
		bench.rig.add_child(actor)
		actor.pose(bench.data.get("STILL",0.),bench.data.get("TARGET",Vector3(bench.data.REACH,.52,0.)))
		posts.append(actor)
		var label:=Refits.label(stage,side)
		var values:=[str(t.damage),String.num(t.rate,2),String.num(t.range,2)+" m",DETAIL[id][i],str(t.stage_cost),str(t.paid),str(t.upgrade_cost) if t.upgrade_cost else "—",str(t.refund)]
		paper.cards.append({"stage":label,"values":values})
		ledger.store_csv_line([id,label,TERMS[id][i],str(t.damage),String.num(t.rate,4),String.num(t.range,4),DETAIL[id][i],str(t.stage_cost),str(t.paid),str(t.upgrade_cost),str(t.refund)])
	ledger.close()
	var axis:=Basis(Vector3.UP,.37)*Basis.looking_at(-Plan.EYE,Vector3.UP)
	for play in [false,true]:
		var size:=PLAY if play else CLOSE
		bench.view.size=size
		bench.world.scale.z=Plan.depth(ZOOM) if play else 1.
		bench.rig.scale=Vector3.ONE*Plan.tower_scale(ZOOM) if play else Vector3.ONE
		for actor in posts:actor.show()
		var box:AABB=bench.bounds(bench.rig,axis)
		var span:=maxf(box.size.x,box.size.y*float(size.x)/size.y)
		bench.cam.basis=axis
		bench.cam.position=axis*box.get_center()+axis.z*18.
		bench.cam.size=size.x/(Plan.pixels(ZOOM).x*1.5) if play else span*1.06
		if bench.cam.size<span:
			push_error("Framing too tight for %s at Play: %s vs %s"%[id,bench.cam.size,span])
			paper.valid=false
		var field:="play" if play else "close"
		var seen:={}
		for actor in posts:actor.hide()
		for i in 9:
			posts[i].show()
			bench.view.render_target_update_mode=SubViewport.UPDATE_ONCE
			await RenderingServer.frame_post_draw
			var img:Image=bench.view.get_texture().get_image()
			var fingerprint:=hash(img.get_data())
			if img.get_size()!=size or seen.has(fingerprint):
				push_error("Invalid or duplicate "+id+" "+field+" "+paper.cards[i].stage)
				paper.valid=false
			seen[fingerprint]=i
			paper.cards[i][field]=ImageTexture.create_from_image(img)
			posts[i].hide()
	for post in posts:post.free()
	var page:=SubViewport.new()
	page.size=PAGE
	page.disable_3d=true
	page.render_target_update_mode=SubViewport.UPDATE_ONCE
	bench.root.add_child(page)
	page.add_child(paper)
	await RenderingServer.frame_post_draw
	var pic:=page.get_texture().get_image()
	var ok:=paper.valid and pic.get_size()==PAGE and pic.save_png(bench.output.path_join(id+"-refits.png"))==OK
	page.free()
	return ok
