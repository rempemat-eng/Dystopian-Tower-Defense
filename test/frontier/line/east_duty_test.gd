extends SceneTree
## Check the signed dispatch tickets without loading presentation scenes.
const Duty=preload("res://src/regional/line/east_duty.gd")
const Route=preload("res://test/frontier/relief/order.gd").DESKS
const Dry=preload("res://src/dry_freight.gd")
const NEW:={"canal":"tpn","mill":"dvln","dock":"lnD","thaw":"vn"}
const FINISH:={"canal":"X","mill":"f","dock":"w","thaw":"B"}
var passed:=0
var failed:=0
func expect(ok:bool,why:String):
	if not ok:
		push_error(why)
		failed+=1
	passed+=1

func _initialize():
	quit(1)
	for key:String in NEW:
		var base:Array=Route[key].make(1).waves.duplicate(true)
		for mode in 3:
			var game=Route[key].make(mode)
			Dry.apply(game)
			preload("res://src/regional/line/local_freight.gd").apply(game)
			var pristine:Array=game.waves
			var snapshot:=pristine.duplicate(true)
			Duty.apply(game)
			expect(pristine==snapshot and not is_same(game.waves,pristine),key+" original contract isolated")
			expect(game.waves.size()==10 and is_same(game.waves,game.map.waves),key+" same tickets as the map")
			var copy:Array=game.waves.duplicate(true)
			var funds:int=game.scrap
			Duty.apply(game)
			expect(game.waves==copy and game.scrap==funds,key+" revisit unchanged")
			var seen:={}
			var train:=""
			for j in 10:
				var row:Dictionary=game.waves[j]
				expect(row.get("bounty_cut",0)==(0 if j<8 else 1 if j==8 else 3),key+" late bounty only")
				var formation:String=row.formation
				expect(not seen.has(row.name),key+" unique dispatch name")
				seen[row.name]=true
				train+=formation
				expect(not "  " in formation and formation.strip_edges()==formation,key+" spacing")
				if key in ["mill","dock"]:expect(row.grades.length()==formation.length(),key+" grade coverage")
				var collisions:=false
				for pos in formation.length():
					var code:=formation[pos]
					if code==" ":continue
					expect(game.convoy.has(code),key+" unknown job "+code)
					var grade:int=game.map.traffic.grade(row,pos)
					if key=="dock":
						if code in ["l","n","w"] and grade!=0:collisions=true
						if code in ["D","h","s","o","z"] and grade!=1:collisions=true
						if code=="D" and j!=8:collisions=true
				expect(not collisions,key+" quay and lift assignments "+str(j+1))
				if mode==2 and "h" in formation:expect("hh" in formation,key+" Drought escort")
			for c in NEW[key]+"hozr":expect(c in train,key+" missing traffic "+c)
			var last:String=FINISH[key]
			expect(train.count(last)==1 and last in game.waves[9].formation,key+" one local final")
			if key=="dock":expect(train.count("D")==1,key+" one articulated tanker")
			for flag in ["challenge","overtime"]:
				var alt=Route[key].make(mode)
				alt.set(flag,true)
				var other:Array=alt.waves
				Duty.apply(alt)
				expect(is_same(other,alt.waves),key+" alternate kept")
		expect(base==Route[key].make(1).waves,key+" authored local duty preserved")
	print("East tickets: %d checks, %d failed"%[passed,failed])
	quit(int(failed>0))
