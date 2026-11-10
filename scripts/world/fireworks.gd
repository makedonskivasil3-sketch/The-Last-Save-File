class_name Fireworks
extends Node2D
## Tobben's festival fireworks, three years late (the square, his arc:
## docs/production/EXPANSION_2026-11-09.md §6). A sky of bursts for DURATION
## seconds. Deterministic (seeded), so the same show plays every time and
## tests can count it. With reduced flashing the bursts bloom and hold
## instead of flickering, and nothing flashes the screen.

signal finished

const DURATION := 20.0
## Seconds between bursts, and how long one hangs in the sky.
const EVERY := 0.4
const HANG := 1.8
const COLOURS := [Color("f3cd83"), Color("8cf2ff"), Color("ff6a7a"), Color("b89cf0"), Color("7fdca0")]

## The patch of sky they open in (area coordinates).
var sky := Rect2(70, 46, 820, 96)
var t := 0.0
## [at, born, colour index, size]
var bursts: Array = []
var _next := 0.3
var _n := 0
var _rng := RandomNumberGenerator.new()
var _done := false


func _ready() -> void:
	_rng.seed = 5  # the fifth lantern
	z_index = 20


func _process(delta: float) -> void:
	if _done:
		return
	t += delta
	if t < DURATION - HANG and t >= _next:
		_next += EVERY * _rng.randf_range(0.7, 1.2)
		_burst()
	bursts = bursts.filter(func(b: Array) -> bool: return t - float(b[1]) <= HANG)
	queue_redraw()
	if t >= DURATION:
		_done = true
		finished.emit()
		queue_free()


func _burst() -> void:
	var at := Vector2(_rng.randf_range(sky.position.x, sky.end.x), _rng.randf_range(sky.position.y, sky.end.y))
	bursts.append([at, t, _n % COLOURS.size(), _rng.randf_range(26.0, 46.0)])
	_n += 1
	Sfx.play("pop", -2.0, 0.45 + 0.1 * (_n % 3), 0.0)
	Sfx.play("seal", -10.0, 0.6, 0.0)


func _draw() -> void:
	for b: Array in bursts:
		var age := (t - float(b[1])) / HANG
		var col: Color = COLOURS[int(b[2])]
		var r := float(b[3]) * (1.0 - pow(1.0 - minf(age * 2.2, 1.0), 2.0))
		var a := 1.0 - age if Settings.reduce_flashing else (1.0 - age) * (0.75 + 0.25 * sin(t * 30.0 + float(b[1])))
		for i in 18:
			var dir := Vector2.RIGHT.rotated(TAU * i / 18.0)
			var tip: Vector2 = b[0] + dir * r + Vector2(0, age * age * 10.0)  # they fall a little
			draw_line(b[0] + dir * r * 0.35, tip, Color(col, a * 0.85), 1.5)
			draw_rect(Rect2(tip - Vector2(1.5, 1.5), Vector2(3, 3)), Color(col, a))
		draw_circle(b[0], r * 0.9, Color(col, a * 0.07))  # its glow on the square below
		draw_circle(b[0], 2.0 * (1.0 - age), Color(1, 1, 1, a))
