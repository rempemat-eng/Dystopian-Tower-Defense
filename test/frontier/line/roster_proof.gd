extends SceneTree
## Export the campaign workshops through the very same camera as the field
## guide. Close plates fit the subject, Play plates preserve pixel density.
const Plate=preload("res://src/regional/line/training_plate.gd")
const Dispatch=preload("res://src/regional/line/book.gd")
const Names=preload("res://src/regional/line/field_cards.gd").CARDS
const Portable=preload("res://src/regional/line/portable.gd")
const Game=preload("res://src/game.gd")
const WATCH:={
	"repeater":"Follows Runners and Gliders. Loses time switching targets.",
	"comb":"Slows a line of traffic with a strip across the lane.",
	"mortar":"Hits a whole queue. Leave room for the blast to land.",
	"winch":"Holds a truck or reels in a wreck. Cannot do both at once.",
	"pitch":"Burns packed riders and scorches loose scrap.",
	"flak":"Catches Gliders and Patch balloons.",
	"sight":"Builds damage with each hit on the same heavy cab.",
	"rack":"Strips plates off armoured trucks and final machines.",
	"watch":"Marks targets through dust so other crews hit harder.",
	"standpipe":"Pushes light traffic back towards the queue.",
	"gang":"Cuts carts off a Chain tractor for scrap.",
	"block":"Brakes light traffic and stops a Pinch cab sprint.",
	"decant":"Drains Skin carts and seals a Bowser tank.",
	"bell":"Shows a hidden cab to a nearby crew.",
	"sorter":"Strips felt from trucks and exposes the cab beneath.",
	"scale":"Opens slings and stops incoming plates on the lift.",
	"capstan":"Folds floats on a Pontoon van and holds the cab.",
	"condenser":"Clears steam around a cab to restore the sight line.",
	"grit":"Strips skis off Ice runners and clears their spray.",
	"blade":"Drops on one truck. Cuts plate, misses aircraft.",
	"nest":"One light vehicle per hand. Plate turns shots aside."}
const FLEET:=[
	{"bike":"Passes a queue on the shoulder.","buggy":"Brakes hard at the first jam from wave 3.","hauler":"Crushes wrecks and leaves salvage when stopped.","scrapper":"Hooks a wreck, then tows the scrap away.","boss":"Crushes a wreck for four plates before a rush."},
	{"kite":"Flies over bends, queues and strips.","crawler":"Dives under wrecks and strips at the chevrons.","tipper":"Dust hides nearby traffic from distant crews for 3 s.","breaker":"Shoves the cab ahead after 1 s in a jam.","rake":"Blows chalk across both grades at once."},
	{"flatbed":"Rebuilds one wreck as a Buggy in 2.5 s.","chief":"Waves one escort past a jam.","jack":"Lifts a loose wreck for eight plates."},
	{"tender":"Skirts a queue on flooded ground.","raft":"Raised floats shield it from direct fire.","tug":"Floods every bank for 10 s."},
	{"chain":"Each attached cart adds four plates and takes 2 more water.","pinch":"Sprints off the far end after a wait at the crossing.","bladder":"Opens spare skins in a jam to take twice the water.","dredger":"Uses a loose load to get a fast tow across the cut."},
	{"dray":"Stays hidden in a closed row until the junction.","service":"Flies over jams. Patches one Bowser in 1.92 s.","carrier":"Covers the next cab for 3 s.","press":"Adds four layers of felt behind closed blinds."},
	{"sling":"Lands with six plates unless the sling is opened.","draw":"Each attached trailer takes 8 diesel. The cab takes 4.","shop":"Bolts on twelve plates during the ferry stop."},
	{"flush":"Opens a grate to steam both ponds for 6.4 s.","sled":"Sprays snow and sprints through steam.","boiler":"Thaws a fast lane for Runners along the south bank."}]
var plate:=Plate.new()
var folder:=""
var total:=0
var count:=0

class Print extends Node2D:
	const INK:=Color("172326")
	const TITLE:=Color("ece2c8")
	const CARD:=Color("c3b69c")
	const ALT:=Color("acaa97")
	const ORANGE:=Color("e4a962")
	const HEAD=preload("res://art/fonts/barlow-900.ttf")
	const TEXT=preload("res://art/fonts/barlow-500.ttf")
	const TALL=preload("res://art/fonts/barlow-condensed.ttf")
	var page:=0
	var size:Vector2i
	var entries:=[]
	var valid:=true
	func line(x:int,y:int,w:int,caption:String,face:Font,n:int,c:Color,center:=false):
		while face.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>w and n>21:n-=1
		if face.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,n).x>w:
			push_error("Print width "+caption)
			valid=false
		draw_string(face,Vector2(x,y),caption,HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT,w,n,c)
	func _draw():
		draw_rect(Rect2(Vector2.ZERO,size),INK)
		draw_rect(Rect2(0,0,size.x,10),ORANGE)
		line(50,64,880,"MAIN 06     /     UNION DISPATCH     +     FIELD REGISTER",HEAD,32,ORANGE)
		line(50,144,1220,["CREW ISSUE & REFITS","HAUL BOARD    /    01 – 04","HAUL BOARD    /    05 – 08"][page],HEAD,70,TITLE)
		line(size.x-820,67,758,["21 CREWS     /     63 ASSEMBLIES","16 VEHICLES     /     WEST","14 VEHICLES     /     EAST"][page],HEAD,33,TITLE)
		line(size.x-820,133,765,"ISSUE     •     Q AND E SHOW THE FINAL REFITS" if page==0 else "STANDARD    /    35°      •      PLAY AT 1920 × 1080",TEXT,25,ORANGE)
		for i in entries.size():
			var e:Dictionary=entries[i]
			var x:=46+1800*(i/11) if page==0 else 46
			var y:=190+(i%11)*388 if page==0 else 190+i*310
			var w:=1768 if not page else 2056
			draw_rect(Rect2(x,y,w,367 if not page else 294),CARD if (i+(i/11 if not page else page))%2==0 else ALT)
			draw_rect(Rect2(x,y,10,367 if not page else 294),Color("814b32") if e.end else Color("355d59"))
			line(x+35,y+53,550,"%02d    /    %s"%[e.stop+1,e.stop_name.to_upper()],HEAD,26,Color("324d4b"))
			line(x+35,y+128,713 if page else 530,e.title.to_upper(),HEAD,62,INK)
			if page:
				line(x+35,y+187,890,e.rule,TEXT,32,INK)
				line(x+35,y+259,845,"FINAL MACHINE" if e.end else "ROAD TRAIN" if e.id=="draw" else "CONVOY",HEAD,23,Color("713d29"))
			else:
				line(x+35,y+185,582,e.rule,TEXT,30,INK)
				line(x+35,y+299,550,"POST   /   %02d"%[i+1],HEAD,23,Color("70503a"))
			for k in e.photos.size():
				var tx:int=x+(626+378*k if not page else 950+480*k)
				var tw:int=368 if not page else 460 if k==0 else 604
				var th:=367 if not page else 294
				draw_rect(Rect2(tx,y+23,2,th-46),Color("897e68"))
				var image:Texture2D=e.photos[k]
				draw_texture(image,Vector2(tx+tw/2, y+th/2-18)-image.get_size()*.5)
				line(tx+6,y+th-21,tw-12,e.labels[k],HEAD,24,INK,true)
		if not page:
			line(1930,4276,1500,"IN THE FIELD",HEAD,46,ORANGE)
			line(1930,4341,1500,"Spend scrap on one refit path during a shift. Each path ends in different hardware.",TEXT,31,TITLE)
			line(1930,4395,1500,"Training carries over to either path. Switch training branches between shifts.",TEXT,31,TITLE)

func _initialize():call_deferred("run")

func snap(id:String,box:Vector2i,path:=-1,play:=false)->Texture2D:
	plate.pose(id,box,path,play)
	await RenderingServer.frame_post_draw
	var pic:=plate.get_texture().get_image()
	var used:=pic.get_used_rect()
	if used.size.x<18 or used.size.y<10 or not Rect2i(Vector2i.ONE,box-2*Vector2i.ONE).encloses(used):
		push_error(id+" missing or clipped "+str(used))
		quit(1)
		return null
	total+=1
	return ImageTexture.create_from_image(pic)

func run():
	var args:=OS.get_cmdline_user_args()
	if not args or DirAccess.make_dir_recursive_absolute(args[0])!=OK:quit(1);return
	folder=args[0]
	root.add_child(plate)
	for i in range(1 if "vehicles" in args else 0,3):
		if "posts" in args and i>0:break
		var paper:=SubViewport.new()
		paper.size=[Vector2i(3660,4480),Vector2i(2148,5170),Vector2i(2148,4550)][i]
		paper.render_target_update_mode=SubViewport.UPDATE_DISABLED
		var sheet:=Print.new()
		sheet.size=paper.size
		sheet.page=i
		root.add_child(paper)
		if i==0:
			for job in Dispatch.ISSUE:
				var g:=Game.new()
				var roster:=["repeater","mortar","comb","winch"]
				if not job in roster:roster.append(job)
				if not Portable.apply(g,roster):quit(1);return
				var paths:=g.tower_paths(job)
				var labels:=["ISSUE   /   1","Q   /   "+paths[0].cap_name.to_upper(),"E   /   "+paths[1].cap_name.to_upper()]
				var stop:int=Dispatch.ISSUE[job]
				var e:={"id":job,"title":Names["t:"+job][0],"stop":stop,"stop_name":Dispatch.NAMES[stop],"rule":WATCH[job],"end":false,"photos":[],"labels":labels}
				for branch in [-1,0,1]:e.photos.append(await snap("t:"+job,Vector2i(356,286),branch))
				sheet.entries.append(e)
		else:
			for stop in range((i-1)*4,i*4):
				for job in FLEET[stop]:
					var e:={"id":job,"title":Names["v:"+job][0],"stop":stop,"stop_name":Dispatch.NAMES[stop],"rule":FLEET[stop][job],"end":job in Dispatch.Fields.ENDS,"photos":[],"labels":["PLAY    /    165%","CLOSE"]}
					e.photos.append(await snap("v:"+job,Vector2i(448,230),-1,true))
					e.photos.append(await snap("v:"+job,Vector2i(590,230)))
					sheet.entries.append(e)
		paper.add_child(sheet)
		paper.render_target_update_mode=SubViewport.UPDATE_ONCE
		await process_frame
		await RenderingServer.frame_post_draw
		var page:=paper.get_texture().get_image()
		print(sheet.entries.size()," entries, ",total," renders / ",paper.size)
		if not sheet.valid or page.save_png(folder.path_join(["Crews","West","East"][i]+".png"))!=OK:quit(1);return
		paper.free()
	quit(int(total!=(63 if "posts" in args else 60 if "vehicles" in args else 123)))
