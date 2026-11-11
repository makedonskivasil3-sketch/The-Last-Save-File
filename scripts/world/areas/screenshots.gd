class_name Screenshots
extends Area
## SCREENSHOTS · 3 FILES (improvement brief A1; designed in
## docs/production/EXPANSION_2026-11-09.md §6b). The console's screenshots
## folder, reached by a hatch beside the Archive's DELETED ASSETS record.
##
## The mechanic: STILLS. Three screenshots lie across the room, two of them
## across its walls. The viewer shows one at a time, in order, SHOW seconds
## each. While a still is shown, the room inside its frame is the picture:
## the wall that was not in frame is not there, and what was in frame (a
## couch, a television) is solid. So an open still is a way through a wall,
## and the walk is planned around which picture is up.
##
## The threat: when the viewer moves on, the room comes back inside that
## frame. Standing where the wall is then is the one death here ("CROPPED").
## The frame goes red for the last WARN seconds, and the wall's place is
## drawn hatched the whole time a still is open, so where not to be standing
## is never a guess.
##
## What only this place holds: IMG_0003, the last screenshot he took. It can
## only be read while it is the still on show.

const SHOW := 7.0
const WARN := 2.5
const WALL_W := 12.0
const WALL_1_X := 230.0
const WALL_2_X := 390.0
const ENTRY := Vector2(124, 250)
## The stills, in the order the viewer shows them.
const STILLS: Array[Rect2] = [Rect2(176, 64, 132, 84), Rect2(336, 176, 132, 84), Rect2(436, 60, 88, 70)]
const NAMES := ["IMG_0001", "IMG_0002", "IMG_0003"]
## What was in frame (solid while that still is shown).
const IN_FRAME := [Rect2(250, 76, 40, 22), Rect2(352, 228, 44, 18), Rect2()]
const IN_FRAME_NAMES := ["the couch", "the television", ""]
const CAPTION_POS := Vector2(480, 104)
const CAPTION_TITLE := "IMG_0003  ·  THE LAST ONE HE TOOK"
const CAPTION := [
	"A photograph of a screen. LOAD GAME. Two slots.",
	"SLOT 1 · ARIN · LV 7.   SLOT 2 · RUE · LV 7.",
	"The cursor is on SLOT 2. The option under it is DELETE.",
	"He took a picture of it first.",
]
const CAPTION_AFTER := "(he wanted to be able to look at it. he didn't want it to be able to look back.)"
const CAPTION_CLOSED := "(a grey rectangle. the viewer isn't showing this one right now.)"
const FIRST_SELF := "(his screenshots. the viewer shows them one at a time. inside the one that's up, the room is the picture.)"
const WALL_SELF := "(the wall wasn't in the photograph. while that picture's up, it isn't here either.)"
const WARN_ALERT := "NEXT PICTURE"
const PHASE_HINT := "PHASE goes through this wall. So does waiting for its picture, for nothing."
const GOAL := "The picture on show is a way through the wall it lies across. Be out of the wall's place before the next one."
const GOAL_LAST := "IMG_0003 can only be read while it is the picture on show."
const GOAL_DONE := "Go back up to the Archive."

## Which still is on show, and how long it has left.
var shown := 0
var left := SHOW
var _walls: Array[CollisionShape2D] = []
var _props: Array[CollisionShape2D] = []
var _layer: Node2D
var _t := 0.0
var _warned := false
var _wall_said := false
var _phase_named := false
var caption: Readable


func _init() -> void:
	area_id = "shots"
	display_name = "SCREENSHOTS  ·  3 FILES"
	bounds = Rect2(96, 36, 448, 256)
	awareness_rate = -0.4  # a folder; nobody is looking at it: the bar eases
	tint = Color(0.88, 0.9, 0.96)
	entries = {"hatch": ENTRY}
	entry_facings = {"hatch": Vector2.UP}


func build() -> void:
	setup_common()
	_layer = Node2D.new()
	_layer.z_index = -1
	_layer.draw.connect(func() -> void: _paint(_layer))
	add_child(_layer)
	light_surfaces(0.85, 1.1)
	add_light(Vector2(320, 164), Color(0.8, 0.9, 1.0), 0.5, 230.0)
	add_boundary([{"side": "bottom", "from": 108.0, "to": 140.0}])
	add_exit(Rect2(108, bounds.end.y, 32, 8), "archive", "shots")
	add_sign(Vector2(160, bounds.end.y - 22), "THE ARCHIVE", Vector2.DOWN)
	# Each wall: solid above and below its still for good, and a piece inside
	# the still's frame that is only there while that still is not shown.
	for i in 2:
		var x: float = [WALL_1_X, WALL_2_X][i]
		var s := STILLS[i]
		add_solid(Rect2(x, bounds.position.y, WALL_W, s.position.y - bounds.position.y))
		add_solid(Rect2(x, s.end.y, WALL_W, bounds.end.y - s.end.y))
		_walls.append(_switchable(wall_piece(i)))
		_props.append(_switchable(IN_FRAME[i]))
	caption = add_readable(CAPTION_TITLE, CAPTION_POS, Readable.Look.NONE, _caption_lines)
	caption.emphasis = func() -> bool: return shown == 2 and not seen()
	world.conversation_completed.connect(func(node: Node) -> void:
		if node == caption and shown == 2 and not seen():
			Relationships.add("owner.screenshot")
			world.hud.say(CAPTION_AFTER, "self"))
	_apply()


## The part of wall `i` that lies inside its still.
static func wall_piece(i: int) -> Rect2:
	return Rect2([WALL_1_X, WALL_2_X][i], STILLS[i].position.y, WALL_W, STILLS[i].size.y)


static func seen() -> bool:
	return Relationships.has("owner.screenshot")


func _switchable(r: Rect2) -> CollisionShape2D:
	var shape := RectangleShape2D.new()
	shape.size = r.size
	var col := CollisionShape2D.new()
	col.shape = shape
	col.position = r.get_center()
	_body.add_child(col)
	return col


func _apply() -> void:
	for i in 2:
		_walls[i].set_deferred("disabled", shown == i)
		_props[i].set_deferred("disabled", shown != i)
	geometry_changed()


func _caption_lines() -> Array:
	return CAPTION.duplicate() if shown == 2 else [CAPTION_CLOSED]


## The viewer moves on. The room comes back inside the frame it leaves.
func advance() -> void:
	var was := shown
	shown = (shown + 1) % STILLS.size()
	left = SHOW
	_warned = false
	_apply()
	Sfx.play("ui_move", -5.0, 0.8, 0.0)
	if was < 2 and wall_piece(was).grow(4.0).has_point(world.player.global_position):
		world.kill("erased", "cropped")


func _busy() -> bool:
	return world.is_talking() or world.hud.is_cinematic() or world.hud.is_dialogue_open()


func catch_up() -> void:
	pass


func on_arrival(first: bool) -> Array:
	if first:
		world.hud.say(FIRST_SELF, "self")
	return []


func goal_text() -> String:
	if seen():
		return GOAL_DONE
	return GOAL_LAST if world.player.global_position.x > WALL_2_X + WALL_W else GOAL


func guide_point() -> Vector2:
	var x := world.player.global_position.x
	if seen():
		return ENTRY if x < WALL_1_X else (STILLS[0].get_center() if x < WALL_2_X else STILLS[1].get_center())
	if x < WALL_1_X:
		return STILLS[0].get_center()
	return STILLS[1].get_center() if x < WALL_2_X else CAPTION_POS + Vector2(0, 14)


func area_process(delta: float) -> void:
	_t += delta
	if not _busy() and world.ending == "":
		left -= delta
		if left <= WARN and not _warned:
			_warned = true
			if shown < 2 and STILLS[shown].has_point(world.player.global_position):
				world.hud.alert(WARN_ALERT)
				Sfx.play("ui_move", -8.0, 1.4, 0.0)
		if left <= 0.0:
			advance()
			return
	# A wall that is standing stops her: say once that PHASE goes through,
	# and so does waiting for the picture (improvement brief A2).
	if not _phase_named:
		for i in 2:
			if shown != i and wall_piece(i).grow(9.0).has_point(world.player.global_position):
				_phase_named = true
				world.hud.say(PHASE_HINT, "system")
	if not _wall_said and shown < 2 and wall_piece(shown).grow(2.0).has_point(world.player.global_position):
		_wall_said = true
		world.hud.say(WALL_SELF, "self")
	_layer.queue_redraw()


func _paint(ci: CanvasItem) -> void:
	ci.draw_rect(bounds.grow(8), Color("0b0c10"))
	ci.draw_rect(bounds, Color("2a2d36"))
	# A contact sheet's grid on the floor.
	for i in range(1, 14):
		ci.draw_line(Vector2(bounds.position.x + i * 32, bounds.position.y), Vector2(bounds.position.x + i * 32, bounds.end.y), Color(1, 1, 1, 0.03), 1.0)
	for i in 2:
		var x: float = [WALL_1_X, WALL_2_X][i]
		ci.draw_rect(Rect2(x, bounds.position.y, WALL_W, bounds.size.y), Color("565b6b"))
		ci.draw_rect(Rect2(x, bounds.position.y, WALL_W, 3), Color("2e3140"))
	var font := UiStyle.system_font()
	for i in STILLS.size():
		var s := STILLS[i]
		var up := shown == i
		if up:
			# The picture: a warm room, lit by a television.
			ci.draw_rect(s, [Color("6b4a35"), Color("4a3b52"), Color("10131c")][i])
			if i < 2:
				var prop: Rect2 = IN_FRAME[i]
				ci.draw_rect(prop, [Color("a8553c"), Color("1c2430")][i])
				ci.draw_rect(prop, Color(0, 0, 0, 0.5), false, 1.0)
				if i == 1:
					ci.draw_rect(prop.grow(-3), Color(0.55, 0.85, 1.0, 0.8))
				# Where the wall will be again: hatched, the whole time.
				var w := wall_piece(i)
				var hot := left <= WARN
				var hatch := Color(1.0, 0.3, 0.3, 0.85) if hot else Color(1.0, 0.9, 0.7, 0.35)
				var y := w.position.y
				while y < w.end.y:
					ci.draw_line(Vector2(w.position.x, y), Vector2(w.end.x, minf(y + 6.0, w.end.y)), hatch, 1.0)
					y += 5.0
			else:
				# IMG_0003: a photograph of the load screen.
				ci.draw_string(font, s.position + Vector2(8, 16), "LOAD GAME", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.8, 0.85, 1.0, 0.9))
				ci.draw_string(font, s.position + Vector2(8, 34), "SLOT 1  ARIN", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.8, 0.85, 1.0, 0.6))
				ci.draw_rect(Rect2(s.position + Vector2(5, 41), Vector2(70, 12)), Color(0.55, 0.95, 1.0, 0.25))
				ci.draw_string(font, s.position + Vector2(8, 50), "SLOT 2  RUE", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.55, 0.95, 1.0))
				ci.draw_string(font, s.position + Vector2(8, 64), "> DELETE", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1.0, 0.45, 0.4))
		else:
			ci.draw_rect(s, Color(0.5, 0.52, 0.6, 0.10))
		var edge := Color(1.0, 0.35, 0.3) if up and left <= WARN else (Color(1, 1, 1, 0.9) if up else Color(1, 1, 1, 0.25))
		ci.draw_rect(s, edge, false, 2.0 if up else 1.0)
		ci.draw_string(font, s.position + Vector2(2, -3), "%s%s" % [NAMES[i], ("  ·  %d" % ceili(left)) if up else ""], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, edge)
	# The viewer's strip: which of the three is up.
	for i in STILLS.size():
		ci.draw_rect(Rect2(bounds.position + Vector2(8 + i * 14, 8), Vector2(10, 7)), Color(1, 1, 1, 0.9 if shown == i else 0.25), shown == i)
