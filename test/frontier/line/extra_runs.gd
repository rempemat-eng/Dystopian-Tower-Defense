extends SceneTree
## Alternative orders at the two unlocks. No training, hidden funds or
## earlier clearances other than those required to start this stop.
const Issue=preload("res://src/regional/line/commission.gd")
const West=preload("res://test/frontier/line/west_matrix.gd")
const East=preload("res://test/frontier/line/east_runs.gd")
const Book=Issue.Book
const Driver=West.Driver

static func assign_crew(g,short:bool)->bool:
	var record:=Book.new(false)
	var index:=1 if g.map.id=="limekiln" else 4
	for i in index:record.results[Book.IDS[i]]={"Standard":Vector2i(2,8)}
	var team:=record.loadout(index)
	var extra:="nest" if index==1 else "blade"
	if extra not in team:team[team.find("pitch" if index==1 else "block")]=extra
	return record.assign(index,team) and Issue.issue(g,record,index,short)

static func cut(g,side:int):
	var script:=West.ORDERS[1].replace("p11 u5","j11 "+("u" if side==0 else "v")+"5")
	var d:=Driver.new(script,true)
	d.g=g
	d.signed_out=true
	return d

static func rope(g,side:int):
	var pilot:=East.Canal.new(0,true)
	pilot.queue=[["gang",1],["repeater",6],["decant",3],[1,0],[2,0],[1,0],[2,0],[3,1],[3,1],
		["mortar",2],[5,0],[5,0],["blade",5],[6,side],["sight",9],[7,0],[6,side],[7,0],
		["repeater",11],[8,1],[8,1],[4,1],[4,1],["sight",4],[9,0],[9,0]]
	return pilot

func _initialize():
	var args:=OS.get_cmdline_user_args()
	var site:=args[0]
	var mode:=int(args[1])
	var side:=int(args[2])
	var g=East.Route.canal.make(mode) if site=="canal" else Driver.Game.new(1,mode)
	if not assign_crew(g,false):
		push_error("Order refused")
		quit(1)
		return
	var receipts:=[]
	if site=="canal":
		var pilot=rope(g,side)
		print("Order ",pilot.queue)
		while g.phase=="build" and g.wave<=10:
			pilot.buy(g)
			if not g.start_wave():break
			var j:=0
			while g.phase=="wave" and j<2000:
				if g.wave==10 and j%40==0:
					pilot.buy(g)
					if j>=240 and g.can_repair():g.repair()
				pilot.act(g)
				g.step(.1)
				g.events.clear()
				j+=1
			receipts.append("%d/%d"%[g.water,g.scrap])
	else:
		var pilot=cut(g,side)
		print("Order ",pilot.orders)
		pilot.run()
		for w in pilot.logs:receipts.append("%d/%d"%[w[1],w[2]])
	var good:=false
	for t in g.towers:
		print(t.type," Lv",t.level," ",t.x,"/",t.z," dealt ",t.dealt)
		if t.type in ["blade","nest"] and t.branch==side and t.level==3 and t.dealt>0:good=true
	print("| ",site," | ",Book.MODES[mode]," | ","E" if side else "Q"," | "," | ".join(receipts)," | ",g.phase," |")
	quit(int(not good or g.phase!="won"))
