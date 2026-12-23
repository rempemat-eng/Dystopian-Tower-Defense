extends "res://test/frontier/desk_test.gd"
## Check the words *before* CanvasItem clips a row. Exercise the regional
## drivers, including the replacement contracts and their added guide rows.
const Dock=preload("res://test/frontier/dock/play.gd")
const Thaw=preload("res://test/frontier/thaw/play.gd")

func _initialize():
	var probe:=Reader.new()
	root.add_child(probe)
	probe.call_deferred("run")

class Reader extends Desk:
	func fits(s:String,width:int,px:int=13):
		var measure:=roundi(port.Face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x)
		check(not s.is_empty() and s==s.strip_edges() and measure<=width,"%d px in %d · %s"%[measure,width,s])
	func contract():
		var g:Game=port.g
		var pages:Dictionary=port.entries()
		if site=="dock":check(("Unavailable" in pages["Spillway"])==g.challenge,"Ferry flood instruction follows the contract")
		if site=="mill":
			# The guide now teaches a lamp or close cover in every contract.
			var dray:String=pages["Covered dray"]
			check("Night watch" in dray and "4 m" in dray and "reveal" in dray,"Both ways to reveal a dray")
			check("wash" not in dray.to_lower() and "spillway" not in dray.to_lower(),"No obsolete wash prompt")
		if port.relief:pages.merge(port.Relief.CARDS[site])
		elif port.back:pages.merge(port.Duty.CARDS[site])
		check(pages.size()<=14,"Guide rows clear the objective and controls")
		for title in pages:
			fits(title,160)
			fits(pages[title],743)
		for job in g.tower_types():
			var spec:Dictionary=g.tower_spec(job)
			fits(spec.name+"  /  Strongest  /  Tab changes target     ·     "+spec.description,860)
		var last:int=g.wave
		for i in g.waves.size():
			g.wave=i+1
			var brief:String=port.dispatch_note()
			var initial:=i==0
			var room:=465 if initial else 568
			if initial and (port.back or port.relief):room=606
			fits(brief,room)
			fits(Books.preview(g),860)
			fits(port.local_status(g),int(port.LOCAL_TOOL.size.x)-44,12)
		g.wave=last
	func run()->void:
		port=get_tree()
		var shared:Array=port.root.get_children()
		for script in [Mill,Canal,Dock,Thaw]:
			port.set_script(script)
			port._boot()
			site=port.g.map.id
			await redraw()
			contract()
			key(KEY_C)
			contract()
			key(KEY_C)
			contract()
			if script in [Mill,Canal]:
				key(KEY_N)
				contract()
			key(KEY_K)
			contract()
			await release(shared)
		print("Regional copy: %d checks, %d failed"%[checks,failed])
		port.quit(1 if failed else 0)
