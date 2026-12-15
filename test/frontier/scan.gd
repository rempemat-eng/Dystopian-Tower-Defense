extends SceneTree
func _initialize():
	var args:=OS.get_cmdline_user_args()
	var site:=args[0]
	var observer=preload("res://test/frontier/exposure.gd").new(site,int(args[1]))
	var g=load("res://test/frontier/"+site+("/definition.gd" if site in ["canal","dock"] else "/register.gd")).make(1)
	var ok=observer.drive(g)
	print("FRAME ",JSON.stringify(observer.best))
	quit(int(not ok))
