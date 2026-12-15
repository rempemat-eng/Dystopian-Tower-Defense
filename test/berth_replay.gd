extends SceneTree
const Game=preload("res://src/game.gd")
const Pilot=preload("res://test/defense.gd")
func _initialize():
	var failed:=false
	for i in 3:
		var sample:Array=[]
		for kind in ["water","fuel"]:
			var d:=Pilot.new(Pilot.COAST.Lock,true)
			d.g=Game.new(3,i)
			d.g.reserve_id=kind
			d.run()
			print(d.g.MODES[i]," ",kind," ",d.g.phase," ",d.g.water,"/",d.g.scrap," ",d.logs.size()," waves ")
			var final:Array=[d.g.phase,d.g.run_summary(),d.g.pickups,d.g.ledger,d.logs]
			if kind=="water":sample=final
			elif sample!=final:
				failed=true
				push_error("Divergence in mode "+str(i))
	quit(int(failed))
