extends SceneTree
## Default controls, no workshop cards or practice grants.
const Defense=preload("res://test/defense.gd")
class Observed extends "res://src/trial_game.gd":
	var marks:={"passes":0,"shoves":0,"tanks":0,"hooks":0}
	func _signal(kind:String,item:Dictionary,value:=0)->void:
		super._signal(kind,item,value)
		if kind=="shunt":
			marks["passes" if item.get("passing",false) else "shoves"]+=1
		if kind=="drop" and item.has("tank"):marks.tanks+=1
		if kind=="hook":marks.hooks+=1

const ACTIVE:=["Tow","Air","Glass","Yard"]
const BUY_ONLY:=["Legacy","Twin"]
func _initialize():
	quit(1)
	var args:=OS.get_cmdline_user_args()
	if args.size()<1:return
	var mode:=int(args[0])
	var names=ACTIVE+BUY_ONLY if args.size()==1 else args.slice(1)
	var passed:=0
	for label in names:
		var order:=Defense.new(label,label not in BUY_ONLY)
		var trial:=Observed.new(mode)
		order.g=trial
		order.run()
		print("TRIAL ",JSON.stringify({"mode":mode,"plan":label,"active":order.active,"waves":order.logs,"ledger":trial.ledger,"phase":trial.phase,"order":trial.loadout,"signed":order.signed_out,"moves":trial.marks,"spills":order.spills}))
		if not order.signed_out or trial.phase not in ["won","lost"] or trial.enemies and trial.phase=="won" or order.logs.any(func(row):return row[7]>=150.):return
		passed+=1
	print("Verified dry orders ",passed)
	quit(0)
