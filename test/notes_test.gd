extends SceneTree
const G=preload("res://src/game.gd")
const Map=preload("res://src/map.gd")
const Notes=preload("res://src/field_notes.gd")
const Tide=preload("res://src/tide_signs.gd")
var failed:=0
var n:=0
func check(ok:bool,detail:String):
	n+=1
	if not ok:
		failed+=1
		push_error(detail)

func _initialize():
	for game in [G.new(2),preload("res://test/frontier/dock/definition.gd").make()]:
		check(Notes.numbered(game) and Notes.order(game)=="Choose a numbered pad","Crew requires a footing and the prompt names it")
		for tilt in Map.TILTS:
			Map.pitch=tilt
			for mag in [1.,1.65,3.]:
				Map.magnification=mag
				for at:Vector2 in game.map.sites:
					Map.translation=Vector2(629,319)-Map.screen(at)+Map.translation
					var box:=Notes.pad_box(at)
					check(box.size==Vector2(34,22) and Notes.AREA.encloses(box),"Fixed native tag")
					check(Notes.foot(game,Map.screen(at))==at,"Base remains a target")
					if not Notes.occupied(game,at):
						for corner in [box.get_center(),box.position+Vector2.ONE,box.end-Vector2.ONE]:
							check(Notes.foot(game,corner)==at,"Screen tag targets the same site at each tilt")
					Map.translation+=Vector2(0,449)
					check(not Notes.pad_box(at).has_area(),"No offscreen targets")
		Map.magnification=1.
		Map.translation=Vector2.ZERO
		Map.pitch=Map.PITCH
	for i in [0,1,3]:
		var g:=G.new(i)
		check(not Notes.numbered(g) and Notes.order(g)=="Choose a chalk mark","Free ground has a different order")
		for q:Vector2 in g.map.sites:
			var p:=Map.screen(q)+Vector2(7,-22)
			check(Map.ground(p)==Notes.foot(g,p),"Unconstrained placement preserved")
	check(not Tide.shown(Tide.DRY,false,false,false),"No dry chip on the road")
	for ink in [Tide.DRY,Tide.WARN,Tide.RUN,Tide.WET]:
		check(Tide.shown(ink,true,false,false) and Tide.shown(ink,false,true,false),"Selecting or inspecting reveals bank")
		check(not Tide.shown(ink,false,false,true),"Nothing over the placement ghost")
		if ink!=Tide.DRY:check(Tide.shown(ink,false,false,false),"Warnings remain present")
	print("Field notes: %d checks, %d failed"%[n,failed])
	quit(1 if failed else 0)
