extends RefCounted
## Static field studies. Keep each moving member on its production pivot.
## The donor shell is replaced as a whole, leaving the blade, lift, drum
## or tank door seats clear. Only the last call carries its full depot kit.
const DepotPlant:=preload("res://src/haul_plant.gd")
const Final:=preload("res://src/final_rigs.gd")
const Truck:=preload("res://src/mainline.gd")
const Roster:=preload("res://test/board/salvage_arrivals.gd")
const ENTRIES:=DepotPlant.ENTRIES
const NOTES:={
	"boss":["A weighbridge booth rides above an exposed pump. The inspector reads the dial from the side step.","Chipped barrier rails protect a bare motor and a cut-down lorry cab.","Long haul carries a full set of inspection doors and the spares for a second shift."],
	"rake":["A brick basket shields the crawler. One riser wears a sleeve from a kiln chimney.","An old cyclone catches ash above the engine. The blower feeds it through a bent elbow.","The works kept a roof screen and a dry cab for the slag run."],
	"jack":["A salvaged winding drum fills the open side of a switcher. The driver sits in the other half.","A raised track hut rides beside the boom. Two short lengths of rail ballast the tail.","The electrician keeps the insulated cabinet shut and the magnet hatch clear."],
	"tug":["A ferry wheelhouse and a signal mast sit on the original rolling hull.","A low open helm leaves room for a line handler. Three tyres hang off the working side.","Flood patrol keeps the cabin sealed and carries a float and a boarding ladder."]
}

static func fit(key:String,variant:int,model:Node3D):
	if variant==2:
		DepotPlant.fit(key,variant,model)
		return
	var rig:=Field.new()
	rig.mark=variant
	match key:
		"boss":
			rig.office()
			Truck.Works.form(rig.p,Truck.Works.BOSS_SIZE)
		"rake":rig.furnace()
		"jack":rig.salvage()
		"tug":rig.gates()
		_:return
	for i in rig.p.colors.size():rig.p.colors[i]=rig.p.colors[i].srgb_to_linear()
	var skin:=rig.p.mesh(true)
	(model.get_node("Paint") as MeshInstance3D).mesh=skin.mesh
	skin.free()

class Field extends Roster.Conversion:
	func hose(points:Array,r:float,c:Color):
		line(points,r,c)
		for j in range(1,points.size()-1):
			var joint:Vector3=points[j]
			Steel._shaft(p,joint.lerp(points[j-1],.21),joint,r*1.19,TIN,-1,8)

	# Rolled battens support both ends of each patch, including the overhang.
	func awning(c:Vector3,u:Vector3,v:Vector3,ink:Color):
		_strip(c,u,v,ink)
		for s:float in [-1.,1.]:
			_rod(c-u*.88+v*s-Y*.032,c+u*.88+v*s-Y*.032,.031,IRON)
			_rod(c+u*s-v*.898-Y*.032,c+u*s+v*.898-Y*.032,.036,RUST)
		for j in 7:_strip(c+u*(j-3)*.285+Y*.009,u*.03,v*.986,TIN)

	func door(center:Vector3,half:float,ink:Color,number:int):
		DepotPlant._plate(p,center,X*half,Y*.146,ink)
		_strip(center+Y*.082-X*half*.61+Z*.007,X*.044,Y*.013,TAR)
		Ticket.ticket(p,center+X*half*.339+Z*.014,-X*half*.42,Y*.077,number)

	func office():
		Truck._chassis(p)
		Truck._pump(p)
		if mark==0:
			# A redundant gate booth has a narrow counter and an overhanging
			# ticket window. The exposed pump occupies the lower half.
			_box(.69,.718,0,.804,.144,1.086,IRON)
			_box(.559,1.224,-.321,.587,.911,.412,PINE)
			var start:=p.verts.size()
			engine(Vector3(.693,.947,.211))
			for i in range(start,p.verts.size()):
				var hub:=Vector3(.693,.947,.211)
				p.verts[i]=hub+(p.verts[i]-hub)*.71
			for s:float in [-1.,1.]:
				for x in [.311,1.044]:
					_rod(Vector3(x,.71,.523*s),Vector3(x,1.979,.531*s),.046,RUST)
			_box(.686,1.207,0,.871,.117,1.18,IRON)
			Body.press(p,Vector3(.673,1.373,0),Vector3(.812,.282,1.073),PINE,.034)
			Body.screen(p,Vector3(.673,1.702,0),Vector3(.781,.42,1.054),.041,TIN)
			visor(Vector3(1.071,1.681,0),Z*.478,Y*.184-X*.021,PRIMER)
			door(Vector3(.689,1.365,.562),.31,CHALK,1)
			_box(.673,1.519,.656,.788,.057,.311,IRON)
			for x in [.354,.732]:_rod(Vector3(x,1.517,.538),Vector3(x,1.945,.553),.027,TIN)
			awning(Vector3(.673,1.939,.081),X*.541+Y*.041,Z*.713,RED)
			var meter:=Vector3(1.061,1.125,.533)
			_rod(meter-Z*.129,meter+Z*.079,.157,TAR,10)
			Shop.disk(p,meter+Z*.082,Z,.138,BONE,12)
			_strip(meter+Z*.093+Y*.032-X*.026,X*.012,Y*.087-X*.058,RED)
			for i in 3:
				var base:=Vector3(.31,.828+.149*i,.58)
				_rod(base,base+X*.215,.024,TIN)
			_rod(Vector3(.523,.638,.578),Vector3(.523,1.211,.58),.03,IRON)
			stack(Vector3(.426,.752,-.627),1.343,.069)
			bars(Vector3(1.235,.623,0),.708,.26,RUST)
		else:
			Body.press(p,Vector3(.568,.798,0),Vector3(.623,.293,1.13),OXIDE,.044)
			Body.screen(p,Vector3(.582,1.083,0),Vector3(.617,.324,1.094),.092,BLUE)
			visor(Vector3(.864,1.084,0),Z*.466,Y*.155-X*.047,TIN)
			Body.press(p,Vector3(.565,1.248,0),Vector3(.687,.09,1.175),BLUE,.027)
			door(Vector3(.585,.819,.582),.268,OCHRE,4)
			DepotPlant._screen(p,Vector3(.54,1.085,.571),X*.252,Y*.128)
			var hub:=Vector3(1.057,.867,0)
			var start:=p.verts.size()
			engine(hub)
			for i in range(start,p.verts.size()):p.verts[i]=hub+(p.verts[i]-hub)*.592
			_box(1.168,.655,0,.654,.132,.787,IRON)
			for z:float in [-.526,.526]:
				_rod(Vector3(.863,.621,z),Vector3(1.579,.441,z),.088,TAR)
				_rod(Vector3(1.476,.383,z),Vector3(1.553,1.052,z),.064,RUST)
			for j in 2:
				var at:=Vector3(1.514+.033*j,.492+.371*j,0)
				var axis:=Z*.786+Y*(.042 if j else -.047)
				_rod(at-axis,at+axis,.091,OXIDE if j else TIN)
				_rod(at-axis+Y*.096,at+axis+Y*.096,.026,IRON)
				for k in 4:_strip(at+X*.067+Z*(.125*k-.423),Z*.028,Y*.048-Z*.031,BONE)
			DepotPlant._chain(p,Vector3(1.586,.716,-.518),Vector3(1.586,.686,.501),.371)
			_rack(Vector3(.526,1.302,0),.672,.93,.139)
			_spare(Vector3(.556,1.351,0),Y,.282)
			strap(Vector3(.466,1.314,0),.429,.258,RED)
			stack(Vector3(.328,.729,-.612),.922,.063)

	func furnace():
		var bricks:=mark==0
		_box(-.11,.611,0,2.037,.611,1.116,IRON)
		for s:float in [-1.,1.]:
			var out:=Z*s
			var rail:=Vector3(-.167,.319,.594*s)
			_box(rail.x,rail.y,rail.z,1.901,.564,.386,TAR)
			for i in 5:
				var a:=rail+X*(i-2)*.452
				var start:=p.verts.size()
				Steel._shaft(p,a-Z*.193,a+Z*.193,.298,TAR,-1,12)
				Shop.disk(p,a+out*.203,out,.206,IRON,10)
				Shop.disk(p,a+out*.216,out,.144,TIN if i%2 else RUST,9)
				Shop.disk(p,a+out*.22,out,.081,TAR,7)
				Body.turning_radius(p,start,a,Body.BOSS_SIZE.y)
			for i in 12:_box(-1.086+i*.167,.075,s*.617,.121,.077,.401,IRON)
			_box(-.169,.652,.537*s,2.077,.179,.516,OXIDE if bricks else PINE)
			var root:=Vector3(-.84,.727,.36*s)
			Body.collar(p,root,.641,.265,RUST,11,.213)
			Body.collar(p,root+Y*.468,.126,.237,TIN)
			var tip:=root+Y*1.092
			_rod(root+Y*.593,tip,.159,IRON,10)
			if bricks and s>0:
				Body.collar(p,root+Y*.748,.322,.192,RED)
				Body.collar(p,root+Y*.811,.062,.218,CHALK)
			Body.collar(p,tip-Y*.142,.169,.157,TIN,10,.233)
			Shop.disk(p,tip+Y*.035,Y,.19,TAR,12)
			for i in 3:_strip(tip+Y*.046+X*(i-1)*.096,Z*.151,X*.018,RUST)
		var cab:=Vector3(.467,1.176,0)
		_box(.482,.982,0,.632,.264,.858,RED if bricks else BLUE)
		Body.screen(p,cab,Vector3(.612,.322,.812),.07,IRON)
		visor(cab+X*.358,Z*.377,Y*.153-X*.032,PRIMER)
		Body.press(p,cab+Y*.224,Vector3(.723,.127,.898),TIN,.023)
		door(Vector3(.487,.924,.454),.255,BLUE if bricks else OCHRE,8)
		_box(-.198,1.072,0,.718,.408,.947,TAR)
		for j in 5:_box(-.439+.121*j,1.288,0,.062,.048,.736,OXIDE)
		if bricks:
			# Offset firebricks shield the removable side. Braces run back
			# into the track bed and keep the service inspection cut clear.
			for i in 5:
				for j in 3:
					var at:=Vector3(-1.014+.288*i+.067*(j%2),.834+.166*j,.756)
					Body.press(p,at,Vector3(.277,.162,.211),[RUST,OXIDE,CHALK,RED][(j+2*i)%4],.013)
			_box(-.416,1.274,.753,1.614,.072,.232,IRON)
			for x:float in [-1.064,-.361,.251]:
				_rod(Vector3(x,.654,.796),Vector3(x,1.363,.842),.051,TAR)
			for s:float in [-1.,1.]:
				_rod(Vector3(.247,1.356,.38*s),Vector3(.132,1.826,.552*s),.046,RUST)
				_rod(Vector3(.679,1.313,.362*s),Vector3(.799,1.821,.491*s),.045,IRON)
			awning(Vector3(.453,1.815,0),X*.5-Y*.032,Z*.647,TIN)
			hose([Vector3(-.699,1.214,-.483),Vector3(-.491,1.105,-.709),Vector3(.395,1.014,-.71),Vector3(.511,.712,-.668)],.087,BLUE)
		else:
			# One cyclone bolted to an old boiler saddle, inboard of the
			# near flue. Its header takes the high path back to the blower.
			var s:=Vector3(-.27,.749,.515)
			Body.collar(p,s,.987,.128,PRIMER,11,.251)
			Body.collar(p,s+Y*.987,.462,.252,PINE)
			Body.collar(p,s+Y*1.441,.104,.258,TIN,11,.127)
			Body.collar(p,s+Y*1.523,.143,.127,IRON)
			for h in [1.,1.344]:Body.collar(p,s+Y*h,.054,.27,RUST)
			hose([s+Y*1.228,s+Y*1.228+X*.351,s+Y*.873+X*.453+Z*.139,s+Y*.185+X*.453+Z*.139,s+Y*.124+X*.134],.084,RED)
			hose([Vector3(-.656,1.084,.371),s+Y*.406+Z*.252,s+Y*.213+Z*.233,s+Y*.138],.073,TAR)
			DepotPlant._screen(p,cab+Z*.449,X*.236,Y*.147)
			_box(.605,.845,.647,.511,.17,.228,CHALK)
			tally(Vector3(.601,.838,.769),.078)

	func wheels(centres:Array):
		for s:float in [-1.,1.]:
			for x:float in centres:
				var hub:=Vector3(x,.297,0)
				var start:=p.verts.size()
				Body.wheel(p,hub,s,.297,.367,.685,OXIDE if x<-.34 else TIN,14)
				Body.turning_radius(p,start,hub,Body.BOSS_SIZE.y)

	func salvage():
		# The old switcher's near half now carries service tools. The open
		# central slot is wider than the boom and its counterweight.
		var coil:=mark==0
		_box(-.025,.352,0,2.352,.309,1.021,TAR)
		wheels([-.923,0.,.93])
		_box(.008,.652,0,2.508,.236,1.474,BLUE if coil else PRIMER)
		_box(0,.771,0,2.426,.063,1.407,OCHRE)
		_box(-.739,.973,0,.596,.473,.562,IRON)
		Body.collar(p,Vector3(-.729,1.145,0),.156,.303,TAR,10)
		# Recessed magnet tray, with grab rails for the inspector.
		_box(.717,.823,0,.973,.045,1.038,IRON)
		for s:float in [-1.,1.]:
			_box(.725,.859,.334*s,.846,.041,.042,TIN)
			_box(.743,.891,.636*s,.954,.214,.187,OCHRE if coil else BLUE)
			for x:float in [.424,.991]:
				_rod(Vector3(x,.977,.621*s),Vector3(x,1.134,.621*s),.031,IRON)
			_rod(Vector3(.403,1.134,.621*s),Vector3(1.009,1.134,.621*s),.034,TIN)
			_box(1.228,.687,.485*s,.133,.1,.272,LENS)
			_box(-1.24,.691,.541*s,.135,.083,.184,RED)
		for j in 4:_box(.415+j*.196,.853,0,.053,.027,.616,TAR)
		if coil:
			# Twin independently reeled lines, both fed from the same
			# cradle. One lift wheel sits much higher on the visible flank.
			var post:=Vector3(-.153,1.115,-.452)
			_box(-.151,.929,-.46,.718,.31,.553,PINE)
			Body.screen(p,post+Y*.146,Vector3(.703,.399,.486),.084,IRON)
			visor(post+Vector3(.346,.163,0),Z*.197,Y*.178-X*.039,RED)
			awning(post+Y*.404,X*.414,Z*.288,CHALK)
			for i in 2:
				var offset:=Vector3(-.857+i*.765,0,.56)
				var r:=.423 if i==0 else .271
				var pin:=offset+Y*(r+1.013)
				for x in [-.71,.71]:
					var shoe:Vector3=offset+X*x*r+Y*.797
					_rod(shoe,pin,.079,OXIDE)
					_rod(shoe-Z*.224,pin-Z*.189,.07,IRON)
				var start:=p.verts.size()
				Steel._shaft(p,pin-Z*.182,pin+Z*.143,r*.838,RUST,-1,16)
				for j in 5:
					var b:=pin+Z*(.054*j-.131)
					_rod(b,b+Z*.022,r*.867,OCHRE,14)
				for s:float in [-1.,1.]:
					var hub:=pin+Z*s*.174
					Steel._shaft(p,hub,hub+Z*s*.031,r,BLUE if i else RED,-1,14)
					Shop.disk(p,hub+Z*.035*s,Z*s,r*.767,IRON,12)
					Shop.disk(p,hub+Z*.04*s,Z*s,r*.273,TIN,8)
				Body.turning_radius(p,start,pin,Body.BOSS_SIZE.y)
				_rod(pin+Z*.122,pin+Z*.291,.037,TIN)
			DepotPlant._chain(p,Vector3(-.867,1.442,.846),Vector3(-.092,1.287,.843),.218)
			door(Vector3(-.554,.877,.758),.394,RED,2)
			stack(Vector3(-1.134,.784,-.343),1.127,.081)
		else:
			# Half a signal hut leaves the other half of the deck open
			# to take short rails off the failed siding.
			_box(-.36,1.001,.451,1.03,.449,.663,BLUE)
			Body.screen(p,Vector3(-.298,1.454,.502),Vector3(.844,.485,.492),.106,TIN)
			visor(Vector3(.084,1.442,.514),Z*.209,Y*.218-X*.053,IRON)
			door(Vector3(-.373,.993,.792),.446,OXIDE,6)
			DepotPlant._screen(p,Vector3(-.317,1.438,.769),X*.376,Y*.218)
			awning(Vector3(-.366,1.748,.557),X*.543+Y*.03,Z*.277,CHALK)
			for j in 4:
				var beam:=Vector3(-.673,.871+.11*j,-.507)
				_box(beam.x,beam.y,beam.z,1.586,.099,.27,IRON if j%2 else RUST)
				_box(beam.x,beam.y+.043,beam.z,1.611,.034,.36,TIN)
			for x:float in [-1.009,-.199]:
				strap(Vector3(x,.774,-.505),.186,.508,TAR)
			stack(Vector3(-1.044,.773,.555),1.079,.073)
			_rod(Vector3(-1.169,.798,.616),Vector3(-.813,1.39,.618),.041,OXIDE)
			DepotPlant._chain(p,Vector3(-1.116,1.277,.692),Vector3(-.66,1.206,.791),.181)

	func gates():
		var high:=mark==0
		var hull:=BLUE if high else RUST
		var keel:=Final._chine(Y*.166,1.142,.453,.149)
		var boot:=Final._chine(Y*.468,1.22,.627,.101)
		var band:=Final._chine(Y*.604,1.246,.682,.082)
		var deck:=Final._chine(Y*.796,1.25,.71,.034)
		p.band(keel,boot,TAR)
		p.band(boot,band,OXIDE)
		p.band(band,deck,hull)
		p.cap(deck,GLASS)
		wheels([-.847,-.022,.803])
		for s:float in [-1.,1.]:
			_box(-.094,.669,.692*s,1.994,.071,.096,TIN)
			_box(-.177,.841,.659*s,1.681,.117,.075,IRON)
			var eye:=Vector3(1.079,.89,.265*s)
			Steel._drum(p,eye-Y*.091,.234,.09,TIN)
			Steel._drum(p,eye+Y*.125,.067,.119,TAR)
			_rod(eye+Y*.048,Vector3(.816,.94,.253*s),.037,TIN)
			_rod(eye+Y*.046,Vector3(1.282,.939,.28*s),.036,TIN)
			_rod(Vector3(.411,.817,.638*s),Vector3(1.141,.854,.45*s),.058,RUST)
			_rod(Vector3(-.717,.821,.716*s),Vector3(-.717,1.126,.715*s),.046,TIN)
			_rod(Vector3(.293,.78,.701*s),Vector3(.293,1.12,.707*s),.044,TIN)
			_rod(Vector3(-.716,1.122,.715*s),Vector3(.298,1.113,.707*s),.039,IRON)
		# Searchlight on its original swivelling pedestal above both cabins.
		Body.collar(p,Vector3(-.034,.787,0),1.064,.137,IRON,9)
		Body.collar(p,Vector3(-.034,1.764,0),.071,.169,TIN,9)
		if high:
			Body.press(p,Vector3(-.251,.973,-.053),Vector3(1.057,.411,1.061),PINE,.057)
			Body.screen(p,Vector3(-.256,1.37,-.047),Vector3(1.012,.488,.972),-.059,IRON)
			visor(Vector3(.305,1.379,-.047),Z*.436,Y*.229+X*.034,OXIDE)
			door(Vector3(-.203,1.081,.553),.407,CHALK,3)
			awning(Vector3(-.201,1.664,-.028),X*.625,Z*.677,BLUE)
			for x:float in [-.731,-.257,.239]:
				_rod(Vector3(x,.918,.527),Vector3(x,1.657,.514),.039,RUST)
			stack(Vector3(-.975,.829,-.372),1.073,.117)
			var mast:=Vector3(-.992,.788,.339)
			_rod(mast,mast+Y*1.574,.047,TIN)
			_rod(mast+Z*.243,mast+Y*.86,.044,IRON)
			_rod(mast-Z*.312,mast+Y*.725,.038,IRON)
			_rod(mast+Y*1.257-Z*.384,mast+Y*1.257+Z*.338,.033,IRON)
			var pin:=mast+Y*1.216+Z*.228
			p.quad(pin,pin-X*.369+Z*.037,pin-X*.328-Y*.244+Z*.079,pin-Y*.284,OXIDE)
			_beacon(mast+Y*1.475)
			Body.rim(p,Vector3(-.697,.868,.814),Z,.274,.147,TAR)
			_rod(Vector3(-.699,1.104,.814),Vector3(-.711,1.115,.704),.032,CHALK)
		else:
			_box(-.21,.951,-.277,.967,.361,.759,RED)
			Body.screen(p,Vector3(-.239,1.271,-.349),Vector3(.781,.317,.541),.081,PINE)
			awning(Vector3(-.228,1.48,-.369),X*.449,Z*.347,PRIMER)
			for j in 2:stack(Vector3(-1.009,.781,-.331+j*.418),.72+j*.36,.111)
			_box(-.277,.871,.349,.792,.189,.361,IRON)
			# A deckhand braces against the inboard bench. Scale the body
			# in the builder's metre space, leaving the searchlight clear.
			var seat:=Vector3(-.311,.986,.326)
			var first:=p.verts.size()
			fitter(seat,OCHRE)
			for i in range(first,p.verts.size()):p.verts[i]=seat+(p.verts[i]-seat)*.607
			_dry_bag(Vector3(-.921,.786,.431))
			for j in 3:
				var hub:=Vector3(-.691+.471*j,.807+.026*(j%2),.878)
				var start:=p.verts.size()
				Body.rim(p,hub,Z,.211,.112,TAR)
				Body.rim(p,hub+Z*.012,Z,.169,.025,TIN)
				Body.turning_radius(p,start,hub,Body.BOSS_SIZE.y)
				line([hub+Y*.181,hub+Y*.347,hub+Y*.343-Z*.172],.031,CHALK)
			DepotPlant._chain(p,Vector3(-.719,1.108,.839),Vector3(.242,1.125,.863),.119)
			door(Vector3(-.248,1.079,-.667),.239,TIN,3)

	func _dry_bag(at:Vector3):
		Body.press(p,at+Y*.147,Vector3(.313,.312,.387),BLUE,.062)
		strap(at,.219,.311,LEATHER)
