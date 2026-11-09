class_name SystemLink
extends Node2D
## The way off the console (SystemMenu): a port, shut until the menu's
## three files are taken. Pressing it shut says why; open, the area asks.

signal pressed(link: SystemLink)

var open := false
var _t := 0.0


func can_interact() -> bool:
	return true


func interact_prompt() -> String:
	return "go out" if open else "look"


func interact_name() -> String:
	return "SYSTEM LINK"


func interact() -> String:
	if not open:
		return Story.OUT_LINK_SHUT
	pressed.emit(self)
	return ""


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var on := Color("ff40a0") if open else Color("3a4660")
	draw_rect(Rect2(-9, -6, 18, 12), Color("0a0d16"))
	draw_rect(Rect2(-9, -6, 18, 12), on, false, 1.0)
	for i in 4:
		draw_rect(Rect2(-6 + i * 3.5, -2, 2, 4), Color(on, 0.9 if open else 0.5))
	if open:
		var k := 0.5 if Settings.reduce_flashing else 0.5 + 0.5 * sin(_t * 3.0)
		draw_arc(Vector2.ZERO, 14.0 + 2.0 * k, 0.0, TAU, 24, Color(on, 0.25 + 0.35 * k), 1.0)
