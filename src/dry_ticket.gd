extends RefCounted
## A proving run borrows the Pass. Neither the route register nor the
## Day and Night rosters own a slot in this book.
const Game=preload("res://src/game.gd")
const Shift=preload("res://src/shift.gd")
const DEFAULT:=["repeater","mortar","winch","sight","standpipe"]
const JOBS:={
	"bike":["Runner","Slips outside a queue.","Ratchet at the exit"],
	"breaker":["Breaker","Shoves the next cab after 1 s.","Spillway stops the shove"],
	"scrapper":["Picker","Hooks a wreck from behind.","Spillway cuts the line"],
	"crawler":["Auger","Dives at the gallery marks.","Cover its exit"],
	"hauler":["Bowser","Crushes loose salvage.","Long sight on the approach"],
	"chief":["Road boss","Waves one escort past a jam.","Spillway cancels the flag"],
	"boss":["Last Draw","Each trailer carries eight.","Hit the rear tank or the cab"],
	"kite":["Glider","Cuts across both bends.","Cloudburst or Ratchet"],
}
const SHORT:={"boss":"DRAW","chief":"CHIEF"}
var order:=DEFAULT.duplicate()
var mode:=1

static func active(game)->bool:
	return game!=null and game.has_method("is_field_trial")

func available()->bool:
	return Shift.valid(0,order,true)

func press(app,key:String)->bool:
	if key=="trial" and app.modal=="menu" and app.prefs.dry_road:
		app.modal="trial"
		return true
	if app.modal=="trial":
		if key=="resume" or key=="menu":app.modal="menu"
		elif key in ["test0","test1","test2"]:mode=int(key.right(1))
		elif key=="issue_reset":order=DEFAULT.duplicate()
		elif key.begins_with("trial_crew_") and key.trim_prefix("trial_crew_").is_valid_int():
			var index:=int(key.trim_prefix("trial_crew_"))
			if index in range(Game.TYPES.size()):
				var slot:String=Game.TYPES.keys()[index]
				if slot in order:order.erase(slot)
				elif order.size()<5:order.append(slot)
				else:
					app.sound.play("error")
					return true
		elif key in ["depart","launch"] and available() and app.prefs.dry_road:
			app.new_run(false,[0,mode,0,false,order.duplicate()],true)
		return true
	if not active(app.game) or app.modal not in ["","pause","lost","won","help"]:return false
	if key=="catalog" or (key=="help" and app.modal=="pause"):
		if app.modal=="help":app.modal=app.return_to
		elif app.modal in ["","pause"]:
			app.return_to=app.modal
			app.surveyor.stop()
			app.dragging=false
			app.modal="help"
		return true
	if app.modal not in ["pause","lost","won"]:return false
	if key=="restart":
		if app.prefs.dry_road:
			app.new_run(false,[0,app.game.mode,0,false,app.game.loadout.duplicate()],true)
		else:app.show_title()
		return true
	if key=="route":
		app.show_title()
		if app.prefs.dry_road:app.modal="trial"
		return true
	return false

# Ledger silhouettes. Buffer, pennant and twin tanks stay distinct even
# when the top bar has only 20 logical pixels for the portrait.
static func bespoke(spec:Dictionary)->bool:
	return spec.has("trial") and spec.type in ["breaker","chief","boss"]

static func ink(h,spec:Dictionary,p:Vector2,span:int,opacity:=1.):
	var type:String=spec.type
	if not bespoke(spec):
		h._register_icon(h.vehicle_slot(spec)+5,p,span,opacity)
		return
	var steel:Color=h.IVORY
	var mark:Color=h.GOLD
	steel.a=opacity
	mark.a=opacity
	h.draw_set_transform_matrix(h._zone*Transform2D(0,Vector2.ONE*span/32.,0,p))
	if type=="boss":
		for x in [-14,-4]:h.slab(Rect2(x,-4,9,8),mark,2)
		h.slab(Rect2(6,-6,9,10),steel,2)
		h.box(-14,4,29,1,steel)
		for x in [-11,-1,11]:h.draw_circle(Vector2(x,7),2.,steel,true,-1.,true)
	else:
		h.slab(Rect2(-13,-2,26,6),steel,2)
		h.draw_colored_polygon([Vector2(-11,-1),Vector2(-8,-6),Vector2(1,-6),Vector2(7,-1)],steel)
		for x in [-8,8]:h.draw_circle(Vector2(x,5),3.,steel,true,-1.,true)
		if type=="breaker":
			h.box(13,-3,2,9,mark)
			h.box(10,1,5,3,mark)
		else:
			h.box(-3,-13,1.5,8,steel)
			h.draw_colored_polygon([Vector2(-2,-13),Vector2(-2,-8),Vector2(8,-11)],mark)
	h.draw_set_transform_matrix(h._zone)

func draw(h):
	h._fascia(Rect2(158,62,964,596),"THE DRY ROAD","FIELD TRIAL     /     PASS    01")
	h.label(191,159,"HOLD THE WATER FOR TEN WAVES",23,h.CHALK,-1,h.heavy)
	h.label(191,184,"Each arrival takes the listed amount. Lose the last unit and the shift ends.",18,h.SUB,-1,h.book)
	h.box(190,203,900,1,h.EDGE)
	h.label(192,231,"HAUL BOARD    /    LOAD",16,h.GOLD)
	h.label(414,231,"WHAT TO WATCH",16,h.SUB)
	h.label(689,231,"FIVE CREWS    /    %d SIGNED"%order.size(),16,h.AQUA)
	h.box(665,216,1,317,h.RULE)
	var i:=0
	var printed:Array=h.trial_specs()
	for spec in printed:
		var y:=241+37*i
		if i%2==0:h.box(188,y,460,36,h.WELL)
		var row:Array=JOBS[spec.type]
		ink(h,spec,Vector2(210,y+18),32)
		h.label(237,y+24,row[0],19,h.CHALK)
		h.label(343,y+24,"−%d"%spec.damage,19,h.AQUA,48,h.heavy)
		h.label(414,y+23,row[1],17,h.PAPER,-1,h.book)
		i+=1
	for j in Game.TYPES.size():
		var key:String=Game.TYPES.keys()[j]
		var index:=order.find(key)
		var x:=686+204*(j%2)
		var y:=243+51*(j/2)
		var r:=Rect2(x,y,199,46)
		h._key("trial_crew_"+str(j),r,h.ENAMEL if index>=0 else h.WELL)
		h._register_icon(j,Vector2(x+22,y+23),33)
		h.label(x+47,y+19,Game.TYPES[key].name.to_upper(),16,h.CHALK,-1,h.heavy)
		h.label(x+47,y+37,Shift.JOBS[j],16,h.IVORY,-1,h.book)
		if index>=0:h.label(x+163,y+30,str(index+1),19,h.AQUA,28,h.heavy)
	h.label(690,514,"Remove a crew to open a slot." if available() else "Choose %d more."%(5-order.size()),16,h.SUB)
	h.button("issue_reset",950,500,138,"RESET")
	h.box(188,547,900,1,h.EDGE)
	for j in 3:
		h.button("test"+str(j),190+j*147,560,142,Game.MODES[j].to_upper(),j==mode)
	h.button("resume",685,560,153,"ESC   BACK")
	if available():h.button("depart",846,560,242,"ENTER   /   DISPATCH",true)
	else:
		h._enamel(Rect2(846,560,242,40),h.WELL)
		h.label(846,586,"SIGN FIVE CREWS",17,h.SUB,242)
	h.label(192,631,["20 water. First spill free.","20 water. Spills cost water.","15 water. More Bowsers."][mode],17,h.CHALK,-1,h.book)
	h.label(687,631,"One sitting. Your campaign save stays in place.",17,h.GOLD,-1,h.book)
