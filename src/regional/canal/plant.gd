extends RefCounted
## One set of rope, enamel and strap fittings on the Union winch and Board tow.
const Batch=preload("res://src/fieldworks.gd")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
const CAST=Color("4b413b")
const TIMBER=Color("714d34")
const PINE=Color("ae8057")
const ZINC=Color("88877d")
const CLOTH=Color("c1a274")

static func drum(b:Batch,o:Vector3,r:float,axis:Vector3,half:float,c:Color):
	b.pipe(o-axis*half,o+axis*half,r*.81,TIMBER,18)
	for j in 11:
		var at:=o+axis*(half*(j-5)*.172)
		b.pipe(at-axis*half*.069,at+axis*half*.069,r*.847,CLOTH if j%3 else PINE,16)
	for side:float in [-1.,1.]:
		var face:=o+axis*half*side
		var d:=axis*side
		b.pipe(face-d*.042,face+d*.033,r,c,20)
		b.pipe(face+d*.032,face+d*.05,r*.79,CAST,20)
		for i in 6:
			var ray:=(X if absf(axis.x)<.7 else Z).rotated(axis,i*PI/3.)
			b.beam(face+.058*d,face+.058*d+ray*r*.755,r*.108,r*.115,c)
		b.pipe(face+d*.047,face+d*.092,r*.247,ZINC,10)
