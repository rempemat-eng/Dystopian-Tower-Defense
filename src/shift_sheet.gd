extends RefCounted
## One crew member signs out a slot, then a replacement or another slot.
## A full rack stays valid through every click, including rapid double taps.
const Stock=preload("res://src/shift.gd")
const Cards=Stock.Cards
static func draw(h):
	var app=h.app
	var pool:Array=app.profile.pool(app.stop)
	var slots:Array=app.profile.shift(app.stop)
	var cell:int=clampi(app.crew_slot,0,slots.size()-1)
	var names:=Cards.TYPES.keys()
	h.box(0,0,1280,720,Color("080e12df"))
	h._space(h.CENTER,h.ui_zoom())
	h.slab(Rect2(94,67,1092,586),h.DARK)
	h.slab(Rect2(97,70,1086,580),h.EDGE)
	h.slab(Rect2(99,72,1082,576),h.INK)
	h._enamel(Rect2(108,83,1064,55),Color("203b3b"))
	h._stud(121,109)
	h.label(144,121,"SHIFT REGISTER",34,h.PAPER,-1,h.heavy)
	h.label(435,117,"%02d  /  %s"%[app.stop+1,app.profile.stop_name(app.stop).to_upper()],21,h.AQUA,-1,h.heavy)
	h.label(805,117,"%d SLOTS     •     %d CREWS ON SITE"%[slots.size(),pool.size()],18,h.PAPER,340)
	h.label(135,168,"01    SELECT A DOCK KEY",19,h.IVORY,-1,h.heavy)
	h.label(475,168,"02    ASSIGN A CREW    /    PICK A CREW ON DUTY TO SWAP KEYS",19,h.IVORY,-1,h.heavy)
	h.box(456,152,1,379,h.EDGE)
	for i in slots.size():
		var key:String=slots[i]
		var selected:bool=i==cell
		var y:=181+i*58
		h._key("slot%d"%i,Rect2(126,y,314,52),h.IRON,selected)
		var ink:Color=h.STAMP if selected else h.CHALK
		h.label(141,y+33,"0%d"%(i+1),20,ink,-1,h.heavy)
		h.portrait(h.tower_slot(names.find(key)),185,y+1,49)
		h.label(245,y+34,Cards.TYPES[key].name.to_upper(),22,ink,-1,h.heavy)
	for i in names.size():
		var key:String=names[i]
		var desc:Dictionary=Cards.TYPES[key]
		var assigned:=slots.find(key)
		var x:=474+340*(i%2)
		var y:=181+70*floori(i/2.)
		var r:=Rect2(x,y,331,65)
		var active:=assigned==cell
		var ink:Color=h.STAMP if active else h.CHALK
		var second:Color=h.STAMP if active else h.SUB
		if key in pool:
			h._key("issue%d"%i,r,h.IRON if assigned>=0 else h.BASE,active)
			h.portrait(h.tower_slot(i),x+4,y+2,60)
			h.label(x+71,y+26,desc.name.to_upper(),20,ink,-1,h.heavy)
			h.label(x+71,y+49,"%s    /    %d scrap"%[Stock.JOBS[i],desc.cost],17,second,-1,h.book)
			h.label(x+246,y+39,"0%d"%(assigned+1) if assigned>=0 else "ADD",19,ink if assigned>=0 else h.AQUA,75,h.heavy)
		else:
			h.slab(r,h.WELL)
			h.label(x+18,y+27,"HELD AT THE "+Stock.SOURCE[i].to_upper(),18,h.SUB,-1,h.heavy)
			h.label(x+18,y+49,"Clear both stops to transfer",16,h.SUB,-1,h.book)
	var helper:String=Cards.TYPES[slots[cell]].description
	var key:String=h.hit(app.cursor)
	if key.begins_with("issue"):helper=Cards.TYPES[names[int(key.substr(5))]].description
	h.label(136,558,helper,19,h.CHALK,-1,h.book)
	h.label(136,591,"Ratchet stands the first watch even without a slot." if Stock.relief(slots) else "NO AIR COVER after the starter. Assign Ratchet or Cloudburst.",17,h.SUB if Stock.relief(slots) else h.GOLD,-1,h.book)
	h.label(136,616,"Changes save immediately. Continue keeps its original crew.",17,h.SUB,-1,h.book)
	h._key("reset_shift",Rect2(729,576,176,48),h.IRON)
	h.label(729,607,"LOCAL SHIFT",18,h.CHALK,176,h.heavy)
	h._key("resume",Rect2(916,576,235,48),h.ICE)
	h.label(916,607,"ESC    /    BACK TO LINE",18,h.STAMP,235,h.heavy)
