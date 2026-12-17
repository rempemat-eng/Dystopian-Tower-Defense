extends SceneTree
## No shipped translations required. Synthetic replacement strings exercise
## lookup, lexer-sensitive identifiers, reordering and field-guide search.
const Words=preload("res://src/access/words.gd")
const Desk=preload("res://src/regional/line/training_desk.gd")
const Book=preload("res://src/regional/line/book.gd")
const Cards=preload("res://src/regional/line/field_cards.gd")
var checked:=0
var failures:=0

func check(ok:bool,label:String):
	checked+=1
	if not ok:
		push_error(label)
		failures+=1

func key(page,code:int,unicode:=0,back:=false):
	var event:=InputEventKey.new()
	event.keycode=code
	event.unicode=unicode
	event.shift_pressed=back
	event.pressed=true
	page._input(event)

func _initialize():call_deferred("_run")

func _run():
	var previous:=TranslationServer.get_locale()
	TranslationServer.set_locale("ar")
	var legend:="R3   ENTER  /  F11    215 scrap  6.25 m"
	check(Words.text(legend)==legend,"No catalogue keeps the original typography")
	var digits:=TextServerManager.get_primary_interface().format_number("6.25","ar")
	var price:=TextServerManager.get_primary_interface().format_number("215","ar")
	check(Words.local_numbers(legend,"ar")=="R3   ENTER  /  F11    "+price+" scrap  "+digits+" m","Shape numbers only")
	check(Words.count("{count} stamp","{count} stamps",1)=="1 stamp","Singular")
	check(Words.count("{count} stamp","{count} stamps",0)=="0 stamps","Plural zero")
	var sample:=Translation.new()
	sample.locale="fr"
	sample.add_message("Ratchet","ÉCHO")
	sample.add_message("Take {amount} {resource}","{resource} / {amount}")
	sample.add_message("Use {cost} stamps","Missing count")
	sample.add_message("NEW","TESTING A MUCH LONGER TITLE THAT MUST WRAP BEFORE PAINTING")
	TranslationServer.add_translation(sample)
	TranslationServer.set_locale("fr_FR")
	check(Words.text("Ratchet")=="ÉCHO","Language fallback from regional locale")
	check(Words.line("Take {amount} {resource}",{"amount":5,"resource":"oil"})=="oil / 5","Reorder placeholders")
	check(Words.line("Use {cost} stamps",{"cost":2})=="Use 2 stamps","Protect missing costs")
	check(Words.fill("B {cost}","{bad} {cost}",{"cost":7})=="B 7","Ignore broken substitutions")
	check(Cards.lines("NEW",21,145).size()>2,"Measure localised glyphs before wrapping")
	var cards:=Cards.new()
	root.add_child(cards)
	cards.show_cards(["t:nest","t:repeater","v:bike"],true)
	for i in 2:await process_frame
	key(cards,KEY_E,0xe9)
	check(cards.listing[cards.current]=="t:repeater","Type a non-ASCII character to find a translated card")
	key(cards,KEY_TAB)
	check(cards.menu_cursor.current=="section0","Tab focuses the section header")
	key(cards,KEY_TAB,0,true)
	check(cards.menu_cursor.current=="close","Reverse Tab focuses the footer")
	key(cards,KEY_ESCAPE)
	check(not cards.visible and not cards.menu_cursor.current,"Leave Guide without stale focus")
	cards.queue_free()
	TranslationServer.remove_translation(sample)
	Words.refresh()
	check(Words.text("Ratchet")=="Ratchet","No stale entry after unloading a language")
	TranslationServer.set_locale(previous)
	var desk:=Desk.new()
	root.add_child(desk)
	var record:=Book.new(false)
	desk.open(record)
	for i in 2:await process_frame
	key(desk,KEY_1)
	key(desk,KEY_LEFT)
	check(desk.focus==4,"Visit the last capstone")
	key(desk,KEY_RIGHT)
	check(desk.focus==0,"Return to rank 1")
	key(desk,KEY_S)
	key(desk,KEY_1)
	key(desk,KEY_LEFT)
	check(desk.spell_slot==8,"Inspect spell upgrades by keyboard")
	key(desk,KEY_RIGHT)
	check(desk.spell_slot==0 and not record.ranks and not record.spell_levels,"Inspect only, no purchase")
	for i in 2:await process_frame
	key(desk,KEY_TAB)
	check(desk.menu_cursor.current in desk.controls,"Training keyboard focus on a real key")
	key(desk,KEY_ESCAPE)
	check(not desk.visible and not desk.menu_cursor.current,"No lingering Training focus")
	desk.queue_free()
	await process_frame
	print("Ledger access   ",checked," checks, ",failures," failures")
	quit(int(failures>0))
