class_name GraceRing
extends Node2D
## The beat after an owner reload in which nothing can kill Rue
## (OwnerMoves.GRACE): a ring round her that closes as it runs out, so the
## time left can be read from its size. Frees itself.

var duration := 2.0
var left := -1.0


func _ready() -> void:
	left = duration
	z_index = 5


func _process(delta: float) -> void:
	left -= delta
	if left <= 0.0:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var k := clampf(left / duration, 0.0, 1.0)
	var r := 9.0 + 16.0 * k
	draw_arc(Vector2(0, -6), r, 0.0, TAU, 32, Color(0.55, 0.95, 1.0, 0.35 + 0.4 * k), 1.5)
	# Four ticks, so it reads as a ring even on a pale floor.
	for i in 4:
		var d := Vector2.RIGHT.rotated(TAU * i / 4.0)
		draw_line(Vector2(0, -6) + d * (r - 2.0), Vector2(0, -6) + d * (r + 2.0), Color(0.55, 0.95, 1.0, 0.8), 1.0)
