extends "res://test/frontier/mill/play.gd"
func samples():
	goto(Vector2(-28.,-16.),1.65)
	await shot("WestBuild.png",true)
	action(g)
	tick(.35)
	await shot("WestSwitch.png",true)
