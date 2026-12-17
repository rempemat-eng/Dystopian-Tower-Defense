extends RefCounted
## Return line study. Paint is applied to cast and enamel, never the glass,
## officer bodywork, stencil, interface or ground pixels.
const Finish=preload("res://src/district_finish.gd")
const DRAW={ "ball":10,"shutter":10,"salvage":10,"ferry":12,"lineboat":12,"ballast":12,"clearing":14,"bore":14,"cornice":14,"mainhead":16,"manifold":16 }
# Soil, cool fill, sun, source, key, bounce, cab, doors, deposits, accumulation
const BOOK={
	9:["aa906d","d2ccbd","ffecd3",Vector3(-9,16,6),1.04,.45,"e5bb73","267f7b","e2b977",.44],
	10:["957562","b9c3cb","ffebd3",Vector3(-9,12,5),.96,.51,"e3d8af","6d7538","b47454",.39],
	11:["d5d4c5","c0c0b3","faf0ce",Vector3(-15,9,-6),.86,.61,"e6af47","8d4723","fcf9ed",.77],
	12:["827b70","bbcddd","f0efda",Vector3(-13,10,6),.96,.54,"db6832","265481","d7e0cd",.38],
	13:["778168","a8c9ae","edecc5",Vector3(10,11,8),.84,.60,"ccb078","355441","65432e",.57],
	14:["bec3c2","b8cada","fff3d7",Vector3(-15,12,6),.96,.53,"ffb71c","434c59","e6f6ff",.68],
	15:["99664e","b6b1ca","ffbd85",Vector3(-14,6,-5),1.18,.58,"c3d5cc","477183","c15b30",.62],
	16:["6b6575","c5c9ce","ffdbaf",Vector3(-15,7,4),.96,.52,"a05631","3a494d","aa8051",.18]
}

static func light(at:int,camera:Camera3D,sun:DirectionalLight3D):
	var row:Array=BOOK[at]
	camera.environment.ambient_light_color=Color(row[1])
	camera.environment.ambient_light_energy=row[5]
	sun.position=row[3]
	sun.look_at(Vector3.ZERO)
	sun.light_color=Color(row[2])
	sun.light_energy=row[4]

# A paint shop for the detached previews. Keep the issued vertex deformation,
# texture, bake, moving joints and impacts. Extend only the paint and deposits,
# before the same flaking/rust and damage passes as the road-going fleet.
static var workshop:Shader
# A dry tide line forms on the tank seam below the frost line.
const ACCUMULATION="""
	if(field_shop==11){
		float line=1.-smoothstep(.011,.025+edge_y,abs(height-.15+.045*(grain-.46)));
		float salt=clamp(line*.56+flakes*.49*(.24+.42*running)+.54*cap*crust+.14*wear,0.,.89);
		metal=mix(metal,fallout*vec3(.75,.77,.81),salt*enamel_mask*(1.-damage*.4));
	}
	if(field_shop==12){
		metal=mix(metal,fallout*.56,flakes*wear*enamel_mask*.48);
	}
	if(field_shop==13){
		float moss=smoothstep(.4,.66,grain)*smoothstep(.1,.4,height);
		metal=mix(metal,vec3(.086,.145,.039),moss*enamel_mask*.56);
	}
	if(field_shop==14){
		metal=mix(metal,fallout*.7,cap*crust*enamel_mask*.51);
	}
"""
const GARAGE="""
	// Each yard stamps a different recognition stripe into a donor panel.
	// Chassis-space marks stay put while the body rolls. On hand-built parts
	// use workshop metres, since their individual pivots are in part space.
	vec3 cab=fabricated ? local*vec3(.21,.3,.37) : (local-shell_center)*shell_scale;
	float enamel_mask=smoothstep(.14,.3,v)*(1.-smoothstep(.62,.81,v));
	float cap=smoothstep(.37,.92,upper);
	float grain=grains.r*.4+patina*.34+tooth*.26;
	float flakes=smoothstep(.48,.7,grain+wear*.06);
	float band=0.;
	float delta=max(fwidth(cab.x),.006);
	float edge_y=max(fwidth(cab.y),.006);
	float sweep=cab.x+cab.y*.23;
	float score=smoothstep(.2,.45,patina)*(1.-.49*flakes);
	float height=cab.y+.155;
	vec3 enamel=shop_blue;
	if (field_shop==9){
		band=1.-smoothstep(.039,.039+delta,abs(abs(sweep)-.18));
		enamel=mix(enamel,shop_red,.25*cap);
	} else if (field_shop==10){
		band=1.-smoothstep(.052,.052+edge_y,abs(height-.29));
		enamel=mix(enamel,shop_red,cap*.77);
	} else if (field_shop==11){
		band=1.-smoothstep(.057,.057+delta,abs(abs(cab.x)-.27));
		enamel=mix(enamel,shop_red,.46+.14*cap);
	} else if (field_shop==12){
		band=1.-smoothstep(.055,.055+edge_y,abs(height-.08));
		enamel=mix(enamel,shop_red,cap*.52);
	} else if (field_shop==13){
		band=1.-smoothstep(.044,.044+delta,abs(abs(sweep)-.34));
		enamel=mix(enamel,shop_red,.065+.48*cap);
	} else if (field_shop==14){
		band=1.-smoothstep(.085,.085+delta,abs(abs(sweep)-.21));
	} else if (field_shop==15){
		band=1.-smoothstep(.038,.038+edge_y,abs(height-.32));
		enamel=mix(enamel,shop_red,.35*cap);
	} else {
		band=1.-smoothstep(.042,.042+delta,abs(abs(cab.x+abs(cab.y)*.36)-.22));
		enamel=mix(enamel,shop_red,cap*.39);
	}
	enamel=mix(enamel,shop_red,band*(.49+.49*score));
	if(field_shop==16){
		// Tap street's repair shop puts oxide chevrons on the cab doors.
		// Steel, copper, the crew and blackened wheel skirts retain the
		// original cast colours under the same amber street light.
		float chroma=max(coat.r,max(coat.g,coat.b))-min(coat.r,min(coat.g,coat.b));
		float coverage=fabricated ? .035+.24*band : .17+.34*smoothstep(.025,.16,chroma)+.29*band;
		float brightness=v/max(.12,dot(enamel,vec3(.26,.64,.10)));
		coat=mix(coat,enamel*clamp(brightness,.6,1.43),coverage*enamel_mask);
	}else{
		coat=mix(coat,enamel*clamp(.61+v*1.05,.68,1.32),enamel_mask*(.97-float(issue)*.045));
	}
	// Runoff gathers lower on doors. Deposits on the upper faces follow grain,
	// panel lips and cavities. Keep lamp glass, windscreen and tyres dark.
	float running=1.-smoothstep(.0,.33,height+.18*(grains.r-.5));
	float crust=clamp(flakes*.71+wear*.31+.23,0.,1.);
	float caked=crust*cap;
	vec3 soil=fallout;
	float mass=.24*caked+.58*running*crust;
	if(field_shop==11)mass=crust*(1.13*cap+.65*running+.38*wear);
	if(field_shop==12){
		soil=mix(vec3(.71,.30,.12),fallout,cap);
		mass=crust*(.6*cap+.8*running+.52*wear);
	}
	if(field_shop==13){
		soil=mix(vec3(.36,.46,.12),fallout,running);
		mass=crust*(.56*cap+.78*running+.48*flakes);
	}
	if(field_shop==14){
		soil=mix(vec3(.12,.14,.17),fallout,cap);
		mass=(.43+.57*crust)*(.97*cap+.53*running);
	}
	if(field_shop==15)mass=crust*(.53*cap+.99*running+.24);
	if(field_shop==16)mass=(.9*wear+.17*flakes)*cap;
	coat=mix(coat,soil,clamp(deposit*mass,0.,.83)*enamel_mask);
"""

static func _paint_shop()->Shader:
	if not workshop:
		workshop=Shader.new()
		var source:=Finish.ENAMEL.code
		var start:=source.find("if(deposit>0.){")
		var end:=source.find("float flake=",start)
		assert(start>0 and end>start)
		source=source.left(start)+GARAGE+source.substr(end)
		source=source.replace("ALBEDO=metal*ao;",ACCUMULATION+"ALBEDO=metal*ao;")
		workshop.code=source.replace("uniform vec3 trade_paint;","uniform int field_shop;\nuniform vec3 trade_paint;")
	return workshop

static func finish(truck:Node3D,at:int,job:="survey"):
	if job=="chief":return
	var row:Array=BOOK[at]
	# District-owned plate and cloth isolate the static parts. Donor enamel
	# stays on the same material instance the suspension and damage code use.
	# Keep the blackened draw train on its own shared material. Otherwise
	# painting a single intake would also soot every waiting car in town.
	var train:=at==16 and job=="mainhead"
	Finish.dress(truck,job,"survey_"+str(at)+("_train" if train else ""))
	var paint:=_paint_shop()
	for piece:MeshInstance3D in truck.find_children("*","MeshInstance3D",true,false):
		var mat:=piece.material_override as ShaderMaterial
		if not mat or mat.shader!=Finish.ENAMEL:continue
		if mat.get_shader_parameter("depot_staff"):continue
		mat.shader=paint
		for i in 3:mat.set_shader_parameter(["shop_red","shop_blue","fallout"][i],Finish._pigment(row[i+6]))
		mat.set_shader_parameter("field_shop",at)
		mat.set_shader_parameter("deposit",row[9])
		mat.set_shader_parameter("frozen",at==14)
		mat.set_shader_parameter("brine",at in [11,12])
		if train:mat.set_shader_parameter("char_level",.68)
