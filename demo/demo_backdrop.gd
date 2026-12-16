@tool
extends Control
## Procedural patterned backdrop for the demo scene.
##
## Draws a crisp architectural gradient + grid + soft glowing orbs in both the
## 2D editor and running game so translucent panels show opacity changes clearly.

@export var top_color := Color(0.082, 0.125, 0.188):
	set(value):
		top_color = value
		queue_redraw()

@export var bottom_color := Color(0.165, 0.118, 0.192):
	set(value):
		bottom_color = value
		queue_redraw()

@export var grid_color := Color(1.0, 1.0, 1.0, 0.08):
	set(value):
		grid_color = value
		queue_redraw()

@export var orb_primary := Color(0.24, 0.65, 0.68, 0.28):
	set(value):
		orb_primary = value
		queue_redraw()

@export var orb_secondary := Color(0.95, 0.64, 0.28, 0.25):
	set(value):
		orb_secondary = value
		queue_redraw()


func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	if rect.size.x <= 0.0 or rect.size.y <= 0.0:
		return

	# Vertical gradient bands
	var bands := 32
	var band_h := rect.size.y / float(bands)
	for i in bands:
		var t := float(i) / float(bands - 1)
		var c := top_color.lerp(bottom_color, t)
		draw_rect(Rect2(0.0, i * band_h, rect.size.x, band_h + 1.0), c, true)

	# Large soft geometric glow circles behind panels so opacity changes pop visually
	draw_circle(Vector2(rect.size.x * 0.22, rect.size.y * 0.30), rect.size.y * 0.34, orb_primary)
	draw_circle(Vector2(rect.size.x * 0.76, rect.size.y * 0.68), rect.size.y * 0.38, orb_secondary)
	draw_circle(Vector2(rect.size.x * 0.56, rect.size.y * 0.18), rect.size.y * 0.22, Color(0.55, 0.42, 0.85, 0.20))

	# Crisp architectural grid + diagonal accent lines
	var step := 48.0
	var x := 0.0
	while x < rect.size.x:
		draw_line(Vector2(x, 0.0), Vector2(x, rect.size.y), grid_color, 1.0)
		x += step
	var y := 0.0
	while y < rect.size.y:
		draw_line(Vector2(0.0, y), Vector2(rect.size.x, y), grid_color, 1.0)
		y += step

	# Bold accent stripes at diagonal angle to make panel transparency unmistakable
	var stripe_color := Color(1.0, 1.0, 1.0, 0.06)
	for offset in range(-4, 14):
		var start := Vector2(offset * 140.0, 0.0)
		var finish := Vector2(offset * 140.0 - rect.size.y * 0.45, rect.size.y)
		draw_line(start, finish, stripe_color, 18.0)
