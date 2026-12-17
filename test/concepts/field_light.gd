extends RefCounted
## Return line study. Paint is applied to cast and enamel, never the glass,
## officer bodywork, stencil, interface or ground pixels.
const Finish=preload("res://src/district_finish.gd")
const DRAW={ "ball":10,"shutter":10,"salvage":10,"ferry":12,"lineboat":12,"ballast":12,"clearing":14,"bore":14,"cornice":14,"mainhead":16,"manifold":16 }
# Soil, cool fill, sun, source, key, bounce, cab, doors, deposits, accumulation
const BOOK={
	9:["aa906d","d2ccbd","ffecd3",Vector3(-9,16,6),1.04,.45,"b28b46","395654","c4a469",.45],
	10:["957562","b9c3cb","ffebd3",Vector3(-9,12,5),.96,.51,"8c4f39","565940","bdae8c",.42],
	11:["d5d4c5","c0c0b3","faf0ce",Vector3(-15,9,-6),.86,.61,"a57035","694034","f2ecda",.65],
	12:["827b70","bbcddd","f0efda",Vector3(-13,10,6),.96,.54,"b56839","344e63","d4d6c3",.37],
	13:["778168","a8c9ae","edecc5",Vector3(10,11,8),.84,.60,"ab8748","574433","98895c",.28],
	14:["bec3c2","b8cada","fff3d7",Vector3(-15,12,6),.96,.53,"bb601f","414b53","e6f0f2",.58],
	15:["99664e","b6b1ca","ffbd85",Vector3(-14,6,-5),1.18,.58,"af6746","385461","d89370",.49],
	16:["6b6575","b6bfdc","ffc88d",Vector3(-15,7,4),1.01,.57,"845332","3f3746","b3b9ae",.28]
}

static func light(at:int,camera:Camera3D,sun:DirectionalLight3D):
	var row:Array=BOOK[at]
	camera.environment.ambient_light_color=Color(row[1])
	camera.environment.ambient_light_energy=row[5]
	sun.position=row[3]
	sun.look_at(Vector3.ZERO)
	sun.light_color=Color(row[2])
	sun.light_energy=row[4]

static func finish(truck:Node3D,at:int):
	var row:Array=BOOK[at]
	var seen:={}
	for piece:MeshInstance3D in truck.find_children("*","MeshInstance3D",true,false):
		var mat:=piece.material_override as ShaderMaterial
		if not mat or mat.shader!=Finish.ENAMEL:continue
		if not seen.has(mat):
			var coat:ShaderMaterial=mat.duplicate()
			for i in 3:coat.set_shader_parameter(["shop_red","shop_blue","fallout"][i],Finish._pigment(row[i+6]))
			coat.set_shader_parameter("deposit",row[9])
			coat.set_shader_parameter("frozen",at==14)
			coat.set_shader_parameter("brine",at in [11,12])
			seen[mat]=coat
		piece.material_override=seen[mat]
