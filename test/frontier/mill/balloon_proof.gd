extends "res://test/frontier/mill/play.gd"
## Run the commissioned court order up to the first repair window.
## Capture from the same clock as normal duty, without repositioning actors.
func samples():
	var seq:=0
	var subject:={}
	while g.phase=="build":
		g.clear_yard()
		Order.issue(g,1)
		if not g.start_wave():break
		while g.phase=="wave":
			Order.attend(g)
			g.step(.1)
			elapsed+=.1
			if not subject:
				for e in g.enemies:
					if e.get("service_left",0.)>1.75 and absf(e.x)<21.:
						subject=e
						goto(Vector2(e.x+1.,e.z-1.72),2.31)
						tick(0.)
						await process_frame
						await RenderingServer.frame_post_draw
						break
			if subject:
				show_step(.1)
				await shot("Patch-%02d.png"%seq)
				seq+=1
				if seq==29:return
			g.events.clear()
	push_error("No repair recorded")
	quit(1)
