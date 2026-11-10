class_name Keepsake
extends Node2D
## Something small from a place Mira will never stand in (her arc, the
## expansion: docs/production/EXPANSION_2026-11-09.md §6). Each lies in its
## place only once she has asked (mira.asked_beyond) and until Rue takes it;
## given to her, it goes on her windowsill for good.

const ORDER: Array[String] = ["wick", "page", "dark"]
const ITEMS := {
	"wick": {"area": "workshop", "pos": Vector2(236, 122), "name": "A WICK END", "what": "a wick end",
		"self": "(she watched the festival through glass. this is what it smelled like.)", "colour": Color("f3cd83")},
	"page": {"area": "archive", "pos": Vector2(152, 238), "name": "A BLANK PAGE", "what": "a blank page",
		"self": "(the archivist won't miss one page with nothing on it.)", "colour": Color("efe6d6")},
	"dark": {"area": "oob", "pos": Vector2(446, 236), "name": "A PIECE OF NO FLOOR", "what": "a piece of where the floor isn't",
		"self": "(it's cold. she should know what's under her.)", "colour": Color("6a5a9a")},
}
const TAKEN := "TAKEN FOR MIRA: %s."

var id := ""
var _t := 0.0


static func asked() -> bool:
	return OwnerMemory.has_event("mira.asked_beyond")


static func taken(item: String) -> bool:
	return OwnerMemory.has_event("mira.keep_" + item)


static func given(item: String) -> bool:
	return OwnerMemory.has_event("mira.gave_" + item)


## The keepsake Rue is carrying that Mira hasn't been given ("" for none).
static func carried() -> String:
	for item in ORDER:
		if taken(item) and not given(item):
			return item
	return ""


static func all_given() -> bool:
	return ORDER.all(func(item: String) -> bool: return given(item))


## Puts this place's keepsake in `area`, if Mira has asked and it's still there.
static func place_in(area: Area) -> Keepsake:
	for item in ORDER:
		if ITEMS[item].area == area.area_id and asked() and not taken(item):
			var k := Keepsake.new()
			k.id = item
			k.position = ITEMS[item].pos
			area.add_child(k)
			area.interactables.append(k)
			return k
	return null


func can_interact() -> bool:
	return visible


func interact_prompt() -> String:
	return "take"


func interact_name() -> String:
	return str(ITEMS[id].name)


func interact() -> String:
	visible = false
	OwnerMemory.add_event("mira.keep_" + id)
	Sfx.play("fragment", -8.0, 1.4, 0.0)
	var world := get_tree().current_scene
	if world and world.get("hud"):
		world.hud.say(TAKEN % ITEMS[id].what, "system")
		world.hud.say(str(ITEMS[id].self), "self")
	return ""


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	paint(self, Vector2.ZERO, id)
	var k := 0.5 if Settings.reduce_flashing else 0.5 + 0.5 * sin(_t * 2.4)
	draw_arc(Vector2(0, -1), 6.0 + k, 0.0, TAU, 16, Color(1, 1, 1, 0.18 + 0.2 * k), 0.8)


## The thing itself, a few pixels (also drawn on Mira's sill).
static func paint(ci: CanvasItem, at: Vector2, item: String) -> void:
	var c: Color = ITEMS[item].colour
	match item:
		"wick":
			ci.draw_line(at + Vector2(-2, 1), at + Vector2(2, -2), c, 1.2)
			ci.draw_rect(Rect2(at + Vector2(1.5, -3), Vector2(1.2, 1.2)), Color("3a2a1a"))
		"page":
			ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-2.5, -2), at + Vector2(2, -2.6), at + Vector2(2.6, 1.6), at + Vector2(-2, 2)]), c)
		_:
			ci.draw_rect(Rect2(at + Vector2(-2, -2), Vector2(4, 4)), Color("0a0812"))
			ci.draw_rect(Rect2(at + Vector2(-2, -2), Vector2(4, 4)), c, false, 0.8)
