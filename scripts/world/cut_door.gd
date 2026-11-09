class_name CutDoor
extends Passage
## The Archive's door to the cut room: a door nobody textured. It shows the
## engine's missing-texture check where its wood should be, and it is never
## locked, only unfinished (CutRoom). Not there at all until Rue has met
## the Archivist (target_area "" hides it: an untextured wall is just wall).

const SIZE := Vector2(14, 22)
const MAGENTA := Color(1.0, 0.0, 0.86)


func _process(delta: float) -> void:
	_t += delta
	if target_area != "":
		queue_redraw()


func _draw() -> void:
	if target_area == "":
		return
	var r := Rect2(Vector2(-SIZE.x * 0.5, -SIZE.y + 6.0), SIZE)
	draw_rect(r.grow(1), Color("120812"))
	# The check, 2 x 3, slowly flickering like every untextured thing here.
	var on := 0.7 if Settings.reduce_flashing else 0.6 + 0.2 * sin(_t * 1.3)
	var cell := Vector2(SIZE.x * 0.5, SIZE.y / 3.0)
	for y in 3:
		for x in 2:
			if (x + y) % 2 == 0:
				draw_rect(Rect2(r.position + Vector2(x * cell.x, y * cell.y), cell), Color(MAGENTA, on))
	draw_rect(r, Color(0.7, 0.85, 1.0, 0.7), false, 1.0)
	draw_rect(Rect2(r.end.x - 4, r.get_center().y, 2, 2), Color("e8dcc4"))  # a handle somebody did finish
