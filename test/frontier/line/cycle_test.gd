extends SceneTree
const Bench=preload("res://test/frontier/line/cycle_review.gd")
const Hands=preload("res://src/shift_hands.gd")
var checks:=0
var failed:=0
var n:=0

func check(ok:bool,label:String):
	checks+=1
	if ok:return
	failed+=1
	if failed<10:push_error(label)

func _initialize():call_deferred("run")

func run():
	for key in Bench.R.WATCH:
		for option:int in [-1,0,1]:
			var model:=Bench.Stand.new()
			root.add_child(model)
			model.arrange(key,option)
			model.advance(0)
			var label:String=key+"/"+str(option)
			var gloves:=[]
			for part in model.body.find_children("*","Node3D",true,false):
				if part is Hands and part.worker:gloves.append(part)
			var heads:={}
			for hand in gloves:
				heads[hand]=[hand.coat.transform*Vector3.UP*.274,0.]
			var auto:bool=key in Hands.AUTOMATIC
			check((gloves.is_empty()==auto),label+" staffing")
			var trigger:Node3D=model.body.get_node("Watch").trigger if auto else null
			var first:Transform3D=trigger.transform if trigger else Transform3D.IDENTITY
			var moved:=false
			var flash_seen:=false
			var spark:=false
			for frame in range(1,Bench.STRIKE+ceili(model.period*Bench.RATE)+12):
				model.advance(frame)
				if trigger:
					if frame<Bench.STRIKE:check(trigger.transform==first,label+" idle trigger")
					if not trigger.transform.is_equal_approx(first):moved=true
				if key=="blade":
					for chip in model.body.sparks:
						if not chip.visible:continue
						spark=true
						check(frame>=Bench.STRIKE and chip.position.y>.0,label+" no early cut")
				if key=="nest":
					for i in model.body.flashes.size():
						if not model.body.flashes[i].visible:continue
						flash_seen=true
						check(frame>=Bench.STRIKE and model.body.tools[i].position.x<=0.,label+" seat recoil")
						var hand=model.body.people[i]
						check(hand.coat.position.x<=.001,label+" operator follows seat")
				for hand in gloves:
					var head:Vector3=hand.coat.transform*Vector3.UP*.274
					heads[hand][1]=maxf(heads[hand][1],head.distance_to(heads[hand][0]))
					if hand.prone:check(head.y<.171,label+" cheek remains low")
					for arm in hand.wrists:
						var at:Vector3=arm[2].global_transform*Vector3.RIGHT
						check(at.is_finite() and at.distance_to(arm[3].global_position)<.0001,label+" cuff joins glove")
						if arm[5]:check((arm[5].global_transform*Vector3.RIGHT).distance_to(at)<.0001,label+" lever meets glove")
			for hand in gloves:
				check(heads[hand][1]>(.038 if hand.prone else .072),label+" visible weight transfer "+str(heads[hand][1]))
			if auto:check(moved and first.is_equal_approx(trigger.transform),label+" returns to rest")
			if key=="blade":check(spark and not model.body.sparks[0].visible,label+" filings finish")
			if key=="nest":check(flash_seen and not model.body.flashes[0].visible,label+" volley finishes")
			n+=1
			model.free()
	check(n==63,"All 21 watches in three configurations")
	print("Watch cycles: ",n," poses, ",checks," checks, ",failed," failed")
	quit(int(failed>0))
