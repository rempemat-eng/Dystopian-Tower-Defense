extends SceneTree

const Ending := preload("res://src/ending.gd")
var checks := 0
var fails := 0
var completions := 0


func check(ok:bool,label:String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error(label)


func _initialize() -> void:
	call_deferred("_run")


func _mount() -> Ending:
	var cut := Ending.new()
	root.add_child(cut)
	cut.set_process(false)
	cut.finished.connect(func(): completions += 1)
	return cut


func _run() -> void:
	check(Ending.stub_face(.1)==-1 and Ending.stub_face(1.88)==0 and Ending.stub_face(2.28)==1,"Driver turns over the ticket after the harbour comes on")
	check(Ending.RETURN_TIME=="05.40" and Ending.PAGE_SECONDS>5.4,"Next inland draw is visible for three seconds")
	var cut := _mount()
	check(cut.mouse_filter==Control.MOUSE_FILTER_IGNORE and cut.focus_mode==Control.FOCUS_NONE,"Main owns advancing the ending")
	check(cut.size==Vector2(1280,720) and cut.z_index>0,"Illustration covers the board")
	check(cut.page==0 and cut.age==0.,"Open at the Pass")
	for i in 3:
		check(cut.page==i and cut.age==0.,"Each cut resets its own animation")
		check(Ending.HEAVY.get_string_size(Ending.RADIO[i],HORIZONTAL_ALIGNMENT_LEFT,-1,45).x<938,"Call clear of navigation")
		# Exercise the dark and lit states of every plate.
		for elapsed in [.19,.87,1.02,2.2,4.6,5.59]:
			cut._process(elapsed-cut.age)
			await process_frame
		check(cut.page==i,"No early advance")
		cut._process(.02)
	check(cut.page==Ending.CREDITS and completions==0,"After all three calls, hold on credits")
	cut._process(810.)
	await process_frame
	check(cut.page==Ending.CREDITS and completions==0,"Credits stay up while unattended")
	cut.advance()
	cut.advance()
	cut.show_credits()
	check(completions==1,"Exit emits once even if inputs arrive together")
	cut.free()
	cut = _mount()
	for i in 3:
		cut._process(.51)
		cut.advance()
		check(cut.page==i+1 and cut.age==0. and completions==1,"Manual advance is one plate")
	cut.advance()
	check(completions==2,"Manual advance exits after credits")
	cut.free()
	cut = _mount()
	cut.show_credits()
	check(cut.page==Ending.CREDITS and cut.age==0.,"Direct credits access starts with a lit harbour")
	cut.advance()
	check(completions==3,"Credits shortcut closes the same way")
	cut.free()
	print("Ending sequence: %d checks, %d failed"%[checks,fails])
	quit(int(fails>0))
