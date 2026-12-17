extends RefCounted
## The survey keeps its 1280-wide coordinate system. A tall window exposes
## the same extra strip above and below it. The Window transform also maps
## pointer/gesture events back, including points with negative logical Y.
const DESIGN:=Vector2i(1280,720)
static var extra:=0.

static func native_size(output:Vector2i)->Vector2i:
	if output.x<1 or output.y<1:return DESIGN
	# KEEP_WIDTH only trims pillar boxes on screens wider than 16:9.
	return Vector2i(mini(output.x, maxi(1,roundi(output.y*1280./720.))),output.y)

static func fit(window:Window)->Vector2i:
	# A headless Godot runner starts with a small square dummy window.
	var pixels:=native_size(window.size)
	if DisplayServer.get_name()=="headless" and window.size.x<=100 and window.size.y<=100:
		extra=0.
		return DESIGN
	var density:=pixels.x/1280.
	extra=maxf(0.,(pixels.y/density-720.)*.5)
	# Godot rounds the root's logical height to a whole point. Cancel
	# this rounding so a world texel covers exactly one display pixel.
	var extent:=window.get_visible_rect().size
	var zoom:=extent.y/(720.+2.*extra)
	var view:=Transform2D(0.,Vector2(1.,zoom),0.,Vector2(0.,extra*zoom))
	if not window.global_canvas_transform.is_equal_approx(view):
		window.global_canvas_transform=view
	return pixels

static func place(sprite:Sprite2D,pixels:Vector2i):
	# Keep sprite.position for camera recoil and world-space attachments.
	sprite.scale=Vector2.ONE*(1280./pixels.x)
	sprite.offset=Vector2(0.,-extra/sprite.scale.y)

static func bounds()->Rect2:
	return Rect2(0.,-extra,1280.,720.+2.*extra)
