extends "res://test/frontier/field201/orders.gd"
## Position and purchase-order follow-up. Keep the first-visit rules intact.
## Row fields are substitutes (in order), placement variant and opening refit.
const YARDS:={
	"salt":[["mortar sight",0,1],["sight sight",0,1],["sight flak",1,0],["sight mortar",1,1],
		["mortar sight",1,0],["mortar flak",1,0],["mortar sight",2,0],["sight flak",2,0],
		["mortar sight",3,0],["mortar sight",3,1],["sight mortar",3,0],["sight sight",1,0]],
	"mill":[["sight flak",1,0],["sight pitch",1,0],["sight mortar",1,0],["sight flak",1,1],
		["sight flak",2,0],["sight pitch",2,0],["sight mortar",2,0],["sight flak",2,1],
		["flak sight",3,0],["sight pitch",3,0],["sight mortar",3,0],["sight flak",3,0],
		["mortar sight",4,0],["sight pitch",4,0],["sight mortar",4,0],["sight flak",4,0],
		["sight sight",5,0],["sight flak",5,0],["mortar sight",5,0],["pitch sight",5,0]],
	"dock":[["blade sight",1,0],["pitch sight",1,0],["standpipe sight",1,0],["sight pitch",1,0],
		["blade sight",2,0],["pitch sight",2,0],["standpipe sight",2,0],["sight pitch",2,0],
		["blade sight",3,0],["pitch sight",3,0],["standpipe sight",3,0],["sight pitch",3,0]]}

## Final Salt replay and placement variants for earlier contact at Rag mill.
## At the mill, move a first rifle toward the fork, then vary the cover of the
## second rifle and Cloudburst independently. Keep every purchase unchanged.
const SPACING:={
	"salt":[["mortar sight",3,0],["mortar sight",0,1],["mortar sight",1,0],["mortar sight",2,0]],
	"mill":[["sight flak",1,0,-17.0,0,4],["sight flak",1,0,-17.0,3,4],
		["sight flak",1,0,-17.0,4,5],["sight flak",1,0,-17.0,4,7],
		["sight flak",1,0,-17.0,4,6],["sight flak",1,0,-17.0,6,4],
		["sight flak",1,0,-17.0,6,7],["sight flak",1,0,-17.0,5,4],
		["sight flak",1,0,-18.5,0,4],["sight flak",1,0,-18.5,3,4],
		["sight flak",1,0,-18.5,4,5],["sight flak",1,0,-18.5,4,7],
		["sight flak",1,0,-18.5,4,6],["sight flak",1,0,-18.5,6,4],
		["sight flak",1,0,-18.5,6,7],["sight flak",1,0,-18.5,5,4],
		["sight flak",1,0,-17.0,4,6,-12.0,0.5],["sight flak",1,0,-17.0,4,6,-12.0,3.5],
		["sight flak",1,0,-17.0,4,6,-6.0,3.5],["sight flak",1,0,-17.0,4,6,-6.0,5.8],
		["sight flak",1,0,-16.0,4,6,-9.0,2.0],["sight flak",1,0,-16.0,4,6,-12.0,4.0],
		["sight flak",1,0,-17.0,4,6,-3.0,2.0],["sight flak",1,0,-17.0,4,6,3.5,-3.0]]}

var pattern:Array
func _order(index:int)->Dictionary:
	var p:=super(index).duplicate(true)
	var variant:int=pattern[1]
	p.side[0]=pattern[2]
	match p.site:
		"mill":
			var sites=preload("res://src/regional/mill/register.gd").SITES
			var plots:Array={
				1:[0,2,10,4,6,1,3,8,9],
				2:[0,2,4,5,6,1,3,8,9],
				3:[0,2,3,4,6,1,7,8,9],
				4:[0,4,2,3,6,1,7,8,9],
				5:[0,2,4,7,6,1,3,8,9]}[variant]
			for slot in plots.size():p.sites[slot]=sites[plots[slot]]
			if pattern.size()>=6:
				var chosen:=[2,pattern[4],pattern[5]]
				for spare in [6,1,3,8,9,7,4,5,0]:
					if spare not in chosen:chosen.append(spare)
				p.sites[0]=Vector2(pattern[3],-6.08)
				for k in range(1,p.sites.size()):p.sites[k]=sites[chosen[k-1]]
				if pattern.size()==8:
					p.sites[1]=Vector2(pattern[6],-6.0)
					p.sites[2]=Vector2(pattern[7],-6.0)
			if variant in [3,4]:
				p.posts[1]="repeater"
				p.posts[3]="watch"
			if variant==5:
				p.moves=[[1,true],[0,false],[2,true],[0,false],[3,true],[2,false],[3,false],[2,false],[3,false]]+p.moves.slice(9)
		"salt":
			var sites=preload("res://src/maps/salt.gd").SITES
			if variant in [1,2]:
				p.sites[4]=sites[5]
				if variant==2:
					p.sites[1]=sites[0]
					p.sites[0]=sites[3]
				p.moves=[[1,true],[2,true],[0,false],[0,false],[2,false],[1,false],[3,true],[2,false],[1,false],[3,false],[3,false],[4,true],[4,false],[4,false],[5,true],[5,false],[5,false],[6,true],[6,false],[6,false],[7,true],[7,false],[7,false]]
			if variant==3:
				p.sites=[sites[3],sites[0],sites[1],sites[5],sites[2],sites[4]]
				p.posts=["repeater","sight","flak","sight","winch","sight"]
				p.side=[pattern[2],1,0,1,0,0]
				p.moves=[[1,true],[0,false],[0,false],[1,false],[2,true],[1,false],[2,false],[2,false],[3,true],[3,false],[3,false],[4,true],[4,false],[4,false],[5,true],[5,false],[5,false]]
		"dock":
			var sites=preload("res://src/regional/dock/definition.gd").PLOTS
			if variant==1:p.sites[2]=sites[9]
			if variant==2:
				p.sites[2]=sites[2]
				p.sites[3]=sites[6]
			if variant==3:
				p.sites[0]=sites[1]
				p.sites[1]=sites[0]
	return p

func _initialize():
	var args:=OS.get_cmdline_user_args()
	var spacing:=OS.get_environment("SURVEY")=="spacing"
	var plans:=SPACING if spacing else YARDS
	if args.size()<1 or args[0] not in plans:
		quit(2)
		return
	var site:String=args[0]
	if args.size()>=3:cut=int(args[2])
	var count:=0
	for i in plans[site].size():
		if args.size()>1:
			var part:=args[1].split("/")
			if i%int(part[1])!=int(part[0]):continue
		pattern=plans[site][i]
		trial(Book.FIRST_EIGHT.find(site),site+("-s" if spacing else "-g")+str(i+1),pattern[0])
		if error:
			push_error(site+" "+str(i+1)+": "+error)
			quit(1)
			return
		print("EARLY ",JSON.stringify(row))
		count+=1
	quit(int(count==0))
