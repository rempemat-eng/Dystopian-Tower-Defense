extends "res://src/regional/yard.gd"
## Haven, a design for the grand finale. Not yet part of the campaign.
const Haven=preload("res://src/regional/haven/register.gd")

func make_game()->Game:return Haven.make(difficulty)

func entries()->Dictionary:
	return {
		"Two gates":"Raiders split between the north and south gates and meet at Fountain cross.",
		"City wall":"The wall blocks sight. Crews on the flats fire first. Crews inside cover the streets.",
		"Lantern park":"Plots between the two streets reach both. The pond and trees take no crews.",
		"Seed vault":"The last seed stock on earth. Each raider at the vault door takes seed.",
		"Toll collector":"The warlord's ram rig comes in waves 6, 10, 11 and 12. Stop it before the boulevard."}

func instructions(game:Game)->String:
	var notes:=[
		"Raiders are crossing the ash flats. Cover both gates.",
		"Scouts split between the gates. A crew in Lantern park reaches both streets.",
		"Haulers are slow but heavy. Meet them on the flats before the wall.",
		"Kites fly straight over the wall. Keep an air crew near the boulevard.",
		"Crawlers shrug off light fire. Use a Stovepipe at Fountain cross.",
		"The warlord's ram rig comes through the south gate. Stop it before the canal.",
		"Both gates at once. Hold Fountain cross.",
		"Ash storm. Fast traffic on both streets.",
		"A siege train. Tow hooks keep the heavies apart.",
		"The warlord's column. The ram rig hides in the middle.",
		"Nightfall. A ram rig on each street.",
		"Last light. Hold the vault."]
	return notes[game.wave-1] if game.wave>=1 and game.wave<=notes.size() else "Hold both gates. The vault is the last of it."

func local_status(game:Game)->String:
	var north:=0
	var south:=0
	for e in game.enemies:
		if e.distance>=game.map.merge:continue
		if e.get("grade",0)==1:south+=1
		else:north+=1
	return "North gate %d   /   South gate %d"%[north,south]
