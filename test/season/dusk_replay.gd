extends "res://test/season/live_field.gd"
## Photograph the same moments within waves 1, 15 and 30 as 1.10.0.
## Use the live campaign and the legal GOOD order throughout. The old
## receipt supplies timestamps only. Nothing is injected into the shift.

func _initialize():
	var director:=Select.new()
	root.add_child.call_deferred(director)
	director.record.call_deferred()

class Select extends Director:
	func measure()->bool:
		const receipt:="res://review/pass/1.10.0/frames/taps/Proof.json"
		if site!="taps" or shot!="stills" or not FileAccess.file_exists(receipt):return false
		var record:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(receipt))
		var frame:=0
		for row in record.ledger:
			spans[int(row.wave)]=frame
			frame+=roundi(row.seconds*60.)
		for shot in record.stills:
			marks[int(shot.wave)]=spans[int(shot.wave)]+roundi(shot.second*60.)
		mid=15
		last=30
		return true

	func begin()->bool:
		if game.phase=="build":spans[game.wave]=now
		return super()

	func advance_to(target:int)->bool:
		# Follow this run's wave boundaries. Match the original in-wave positions.
		var n:=1 if target==marks[1]-144 else 15 if target==marks[15]-144 else 30
		var offset:int=target-spans[n]
		while game.wave<n:
			if not begin():return false
			var num:=6-tick%6
			game.step(num/60.)
			game.events.clear()
			tree.elapsed+=num/60.
			tick+=num
			now+=num
		print("Follow wave ",n," at ",now," ticks, photo at ",(offset+144)/60.," s")
		return super(now+offset)
