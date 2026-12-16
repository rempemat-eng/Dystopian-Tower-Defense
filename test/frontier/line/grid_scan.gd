extends SceneTree
const Test=preload("res://test/frontier/line/east_runs.gd")
const Proof=preload("res://test/frontier/exposure.gd")
func _initialize():
	var site:=OS.get_cmdline_user_args()[0]
	var g=Test.Route[site].make(1)
	var proof:=Proof.new(site,2 if site=="dock" else 1)
	if proof.issue_line(g,false) and proof.drive(g):
		print("WINDOW ",JSON.stringify(proof.best))
		quit()
	else:
		print(g.wave," ",g.phase," ",g.water," ",g.towers.size())
		push_error("No firing window at "+site)
		quit(1)
