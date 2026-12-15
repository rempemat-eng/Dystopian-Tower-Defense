extends SceneTree
## The seventh card depends on both the route and the transferable crews.
const Route=preload("res://src/route.gd")

class Preview extends "res://src/profile.gd":
	var count:=0
	var transferable:=false
	var no_spare:=false
	func pool(route:int)->Array:
		return Stock.defaults(route) if no_spare else super.pool(route)
	func total_stars()->int:
		return count
	func can_challenge(_route:int)->bool:
		return transferable

var app
var ui
var checks:=0
var failed:=0

func _initialize():
	call_deferred("run")

func check(ok:bool,why:String):
	checks+=1
	if not ok:
		failed+=1
		push_error(why)

func panel():
	ui.queue_redraw()
	await process_frame
	await process_frame

func run():
	app=preload("res://main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	current_scene=app
	app.set_process(false)
	app.sound.mute(true)
	ui=app.overlay
	var preview:=Preview.new("")
	app.profile=preview
	app.modal="shop"
	check(Route.FITS[6]=="CREW VAN" and Route.PRICE[6]==6,"Van must cost six stars")
	for scale in [90,100,115]:
		app.prefs.scale=scale
		app.stop=1
		preview.count=5
		preview.transferable=false
		app.fitting=0
		await panel()
		check(not app.fitting_blocked(6) and "fit6" not in ui.controls,"Van locked until six stars")
		app.action("fit6")
		check(app.fitting==0,"Direct input cannot skip six-star price")
		app.stop=0
		preview.count=6
		preview.no_spare=true
		await panel()
		check(app.fitting_blocked(6) and "fit6" not in ui.controls,"Do not sell a van with no spare crews")
		app.action("fit6")
		check(app.fitting==0,"Direct input cannot bypass empty roster")
		preview.no_spare=false
		await panel()
		check("fit6" in ui.controls,"One local reserve is enough before clearing the Pass")
		preview.transferable=true
		await panel()
		check("fit6" in ui.controls,"Pass accepts van when visiting crews can travel")
		app.action("fit6")
		check(app.fitting==6,"Van fits at six stars")
		preview.count=12
		await panel()
		for i in Route.FITS.size():
			var key:="fit"+str(i)
			var rect:Rect2=ui.controls.get(key,Rect2())
			check(ui.hit(rect.get_center())==key,"Whole card receives click "+key)
			check(Rect2(0,0,1280,720).encloses(rect),"Cards stay on screen at %d%%"%scale)
			for j in i:
				check(not rect.intersects(ui.controls.get("fit"+str(j),Rect2())),"Drawers must not overlap")
		app.action("fit0")
		check(app.fitting==0,"Replace van with stock")
	print("Van workshop: %d checks, %d failed"%[checks,failed])
	quit(int(failed>0))
