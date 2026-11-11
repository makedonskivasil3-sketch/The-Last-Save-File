class_name RollingLadder
extends AnimatableBody2D
## The Archive's library ladder: it stands on a rail across the mouth of the
## alcove that holds the third memory, and it rolls when Rue leans on it
## (improvement brief A1: a thing to move before the memory). Walk into its
## end and keep walking; it goes as far as the rail does. Nothing else moves
## it, and it cannot trap her: it only ever moves away from her.

const SIZE := Vector2(12, 40)
const SPEED := 34.0
const REACH := 9.0  # how close to an end her feet must be to be leaning on it

## The rail: the ladder's centre runs between these y values.
var rail := Vector2(56, 97)
var rolled := 0.0
var _squeak := 0.0


func _ready() -> void:
	sync_to_physics = false
	var shape := RectangleShape2D.new()
	shape.size = SIZE
	var col := CollisionShape2D.new()
	col.shape = shape
	add_child(col)
	z_index = 0


## Is the alcove's mouth clear (the ladder rolled all the way north)?
func is_clear() -> bool:
	return position.y <= rail.x + 1.0


## Called every frame with Rue's position and the way she is walking.
func lean(p: Vector2, walking: Vector2, delta: float) -> bool:
	if absf(p.x - position.x) > SIZE.x * 0.5 + 5.0 or absf(walking.y) < 0.3:
		return false
	var south := position.y + SIZE.y * 0.5
	var north := position.y - SIZE.y * 0.5
	var dir := 0.0
	if walking.y < 0.0 and p.y >= south and p.y <= south + REACH:
		dir = -1.0
	elif walking.y > 0.0 and p.y <= north and p.y >= north - REACH:
		dir = 1.0
	if dir == 0.0:
		return false
	var before := position.y
	position.y = clampf(position.y + dir * SPEED * delta, rail.x, rail.y)
	rolled += absf(position.y - before)
	_squeak -= delta
	if position.y != before and _squeak <= 0.0:
		_squeak = 0.35
		Sfx.play("ui_move", -12.0, 0.6, 0.0)
	queue_redraw()
	return position.y != before


func _draw() -> void:
	var r := Rect2(-SIZE * 0.5, SIZE)
	# The rail it stands on, the whole way.
	draw_line(Vector2(-7, rail.x - position.y - SIZE.y * 0.5), Vector2(-7, rail.y - position.y + SIZE.y * 0.5), Color(0.75, 0.7, 0.6, 0.35), 1.0)
	draw_rect(Rect2(r.position.x + 1, r.position.y, 2, r.size.y), Color("8a6a48"))
	draw_rect(Rect2(r.end.x - 3, r.position.y, 2, r.size.y), Color("8a6a48"))
	for i in 6:
		var y := r.position.y + 4 + i * 6.5
		draw_line(Vector2(r.position.x + 2, y), Vector2(r.end.x - 2, y), Color("b08a5c"), 1.5)
	for wy: float in [r.position.y + 1.0, r.end.y - 1.0]:
		draw_circle(Vector2(0, wy), 2.0, Color("2a2420"))
