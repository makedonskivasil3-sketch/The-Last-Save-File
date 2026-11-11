class_name ArinsHouse
extends Area
## Arin's house, behind the locked door in the square (UNLOCK opens it).
## The couch faces a TV that's showing this game. Upstairs, through the
## doorway on the right, is Player 2's room: emptied, the outlines of
## furniture still on the floor. The second controller is under the couch.
##
## Every so often Arin comes home: the door chimes, Arin walks a loop
## through the house and leaves. Get into a closet (they hide you).

const FRONT_GAP := Vector2(300, 340)
const COUCH := Rect2(150, 186, 96, 22)
const TV := Rect2(172, 104, 52, 14)
const TABLE := Rect2(176, 146, 44, 16)
## The wall between the living room and Player 2's room, with a doorway.
const WALL_X := 380.0
const DOORWAY := Vector2(196, 236)  # y range of the gap in that wall
## Closets: step inside and Arin can't see you.
const CLOSETS: Array[Rect2] = [Rect2(104, 44, 26, 34), Rect2(508, 248, 26, 34)]
## Where Player 2's furniture used to be (drawn as outlines).
const OUTLINES: Array[Rect2] = [Rect2(420, 60, 70, 34), Rect2(500, 120, 30, 40), Rect2(410, 150, 40, 20)]
const FIRST_VISIT := 8.0
const VISIT_EVERY := 24.0
const VISIT_TIME := 15.0
## Arin's loop: the living room, then through the doorway (never through the
## wall) into Player 2's room and back out the same way.
const ARIN_ROUTE: Array[Vector2] = [
	Vector2(320, 250), Vector2(260, 140), Vector2(330, 90), Vector2(345, 216),
	Vector2(420, 216), Vector2(460, 110), Vector2(470, 220), Vector2(400, 216), Vector2(320, 260),
]
## The chime comes this long before Arin walks in: from the front door the
## nearest closet is about 190 px (2.1 s at Rue's 90 px/s), plus time to react.
const CHIME_LEAD := 4.0
## Within this distance of a closet's open side, a small "step in" cue shows.
const CLOSET_CUE := 36.0

const FLOOR := Color("2b2420")
const WOOD := Color("4f3a2c")

var arin: OwnerAvatar
var _tv_light: PointLight2D
## Seconds until Arin comes home (counts down; the chime is a warning).
var next_visit := FIRST_VISIT
var _visit_left := 0.0
var _chimed := false


func _init() -> void:
	area_id = "house"
	display_name = "ARIN'S HOUSE"
	bounds = Rect2(96, 36, 448, 256)
	awareness_rate = 1.1
	tint = Color(1.0, 0.95, 0.9)
	entries = {"front": Vector2(320, 270)}


func build() -> void:
	setup_common()
	set_backdrop(_paint)
	var sunlight := SunBeam.new()
	sunlight.window = Rect2(112, 38, 54, 5)
	sunlight.throw = Vector2(64, 138)
	sunlight.spread = 26.0
	add_child(sunlight)
	add_boundary([{"side": "bottom", "from": FRONT_GAP.x, "to": FRONT_GAP.y}])
	for r in [COUCH, TV, TABLE]:
		add_solid(r)
	# The wall to Player 2's room, with its doorway.
	add_solid(Rect2(WALL_X - 3, bounds.position.y, 6, DOORWAY.x - bounds.position.y))
	add_solid(Rect2(WALL_X - 3, DOORWAY.y, 6, bounds.end.y - DOORWAY.y))
	add_exit(Rect2(FRONT_GAP.x, bounds.end.y, FRONT_GAP.y - FRONT_GAP.x, 8), "square", "house")
	# Lit by the TV (this game, glowing) and one lamp; Player 2's room gets
	# only cold light through the doorway.
	light_surfaces(0.42, 1.6)
	_tv_light = add_light(TV.get_center() + Vector2(0, 14), Color(0.6, 0.85, 1.0), 1.5, 120.0, true)
	add_light(Vector2(130, 200), Color(1.0, 0.72, 0.45), 1.3, 110.0, true)
	add_light(Vector2(460, 150), Color(0.55, 0.65, 0.9), 0.7, 130.0)
	add_sign(Vector2((FRONT_GAP.x + FRONT_GAP.y) * 0.5, bounds.end.y - 12), "ASHVALE", Vector2.DOWN)

	add_readable("THE TV", Vector2(198, 124), Readable.Look.TERMINAL, _tv)
	add_readable("PHOTO", Vector2(300, 44), Readable.Look.SIGN, _photo)
	var couch := add_readable("THE COUCH", Vector2(198, 214), Readable.Look.SIGN, _couch)
	couch.prompt = "look under"
	var closets := ClosetView.new()
	closets.house = self
	add_child(closets)
	add_readable("PLAYER 2", Vector2(WALL_X + 20, DOORWAY.x - 8), Readable.Look.SIGN, _player_two)


func guide_point() -> Vector2:
	if not OwnerMemory.found_controller:
		return Vector2(198, 214)
	return Vector2((FRONT_GAP.x + FRONT_GAP.y) * 0.5, bounds.end.y)


## The y of a closet's open side: the side facing the middle of the room.
func threshold_y(c: Rect2) -> float:
	return c.end.y - 1.5 if c.get_center().y < bounds.get_center().y else c.position.y + 1.5


## What the status line says while a closet hides you.
func hide_label() -> String:
	return "the closet hides you"


## The closets hide you (World.is_player_hidden asks).
func hides_player(pos: Vector2) -> bool:
	for c in CLOSETS:
		if c.has_point(pos):
			return true
	return false


func area_process(delta: float) -> void:
	if _tv_light:
		# The TV flickers with the game on it.
		_tv_light.energy = 1.35 + 0.2 * sin(Time.get_ticks_msec() * 0.004) + randf() * 0.12 * Settings.flash_scale()
	if world.is_owner_paused():
		if arin:
			arin.paused = true
		return  # PAUSE: Arin holds still, and nobody comes home
	if arin:
		arin.paused = world.is_talking()
		_visit_left -= delta
		if _visit_left <= 0.0:
			arin.queue_free()
			arin = null
			world.hud.say("arin left.", "self")
		return
	next_visit -= delta
	if next_visit <= CHIME_LEAD and not _chimed:
		_chimed = true
		if FirstUse.take("house"):
			next_visit += CHIME_LEAD  # the first chime ever: twice the time to find a closet
		Sfx.play("ui_confirm", 0.0, 0.6)  # the door chime
		# At once, whatever the console is still typing; and seen, not only
		# heard (the door's light, the closets' open sides: _ClosetCue).
		world.hud.alert(CHIME_ALERT)
	if next_visit <= 0.0:
		_arin_comes_home()


## The chime's alert belongs to this house: leaving takes it down (it must
## not say "someone's coming in" somewhere else).
const CHIME_ALERT := "(the door. someone's coming in.)"


func _exit_tree() -> void:
	if world and world.hud and world.hud.warning_text() == CHIME_ALERT:
		world.hud.cancel_warning()


func _arin_comes_home() -> void:
	next_visit = VISIT_EVERY
	_chimed = false
	_visit_left = VISIT_TIME
	arin = OwnerAvatar.new()
	arin.route = ARIN_ROUTE.duplicate()
	arin.position = Vector2(320, bounds.end.y - 4)
	arin.speed = 40.0
	arin.player = world.player
	arin.is_hidden = world.is_player_hidden.bind("arin")
	arin.touched_player.connect(func() -> void: world.kill("overwritten", "arin"))
	arin.sees_player.connect(func(d: float) -> void:
		world.director.add_awareness(20.0 * d)
		world.flags["seen_by_arin"] = true)
	arin.lure = world.lure_point
	add_child(arin)
	world.director.say("arin's home.")


func _tv() -> Array:
	world.director.notice(4.0, "the tv")
	return [
		"the TV is on. it's showing this game.",
		"on the screen: a little house, a little room, a little someone standing in front of a TV.",
		"when you raise your hand, the little someone raises theirs.",
	]


func _photo() -> Array:
	return [
		"a photo, half corrupted: two kids on a couch, two controllers, crisps everywhere.",
		"one face has been pixelated out. carefully. square by square.",
	]


func _couch() -> Array:
	if OwnerMemory.found_controller:
		return ["just dust now. you have what was under there."]
	OwnerMemory.found_controller = true
	OwnerMemory.save_memory()
	world.director.notice(10.0, "under the couch")
	get_tree().create_timer(1.0).timeout.connect(func() -> void:
		if is_inside_tree() and world.ending == "":
			world.director.say("...don't touch that."))
	world.hud.say("FOUND: controller_p2", "system")
	return [
		"you reach under the couch. dust. a crisp. a cable, taped where the dog chewed it.",
		"the second controller. PLAYER 2.",
		"(it's warm. it can't be warm. it's data.)",
	]


func _player_two() -> Array:
	return [
		"a door sign in felt-tip: PLAYER 2. KNOCK FIRST.",
		"the room behind it is empty. the wallpaper is brighter where a poster used to be.",
		"someone moved out of this room in a hurry, and nobody moved in.",
	]


func _paint(ci: CanvasItem) -> void:
	# Arin's house, illustrated: a lived-in living room, and through the
	# doorway Player 2's room: the same boards, gone cold and bare, with the
	# pale outlines of furniture that isn't there any more.
	var r := bounds
	Decor.planks(ci, Rect2(r.position, Vector2(WALL_X - r.position.x, r.size.y)), FLOOR.lightened(0.12), 11.0, 6.0)
	var cold := Rect2(WALL_X, r.position.y, r.end.x - WALL_X, r.size.y)
	Decor.planks(ci, cold, Color("3a3d45"), 11.0, 7.0)
	ci.draw_rect(cold, Color(0.1, 0.12, 0.18, 0.35))
	for o in OUTLINES:
		ci.draw_rect(o, Color(1, 1, 1, 0.05))
		ci.draw_rect(o, Color(1, 1, 1, 0.16), false, 1.0)
	ci.draw_rect(Rect2(440, 40, 40, 24), Color(1, 1, 1, 0.05))  # where the poster was
	# The living room: rug, couch with cushions, the low table, the TV.
	Decor.rug(ci, Rect2(150, 120, 96, 64), Color("4a3030"), Color("b08a5a"))
	var couch := Decor.furniture(ci, COUCH, Color("6a5a7a"), 5.0)
	ci.draw_rect(Rect2(COUCH.position + Vector2(0, -6), Vector2(COUCH.size.x, 6)), Color("4a3a5a"))
	for k in 3:
		ci.draw_rect(Rect2(couch.position + Vector2(3 + k * 31, 2), Vector2(28, couch.size.y - 4)), Color("7a6a8a"))
	Decor.furniture(ci, TABLE, WOOD.lightened(0.15), 4.0)
	ci.draw_circle(TABLE.get_center() + Vector2(-8, -3), 2.2, Color("e8dcc4"))
	ci.draw_rect(Rect2(TV.position + Vector2(-1, -1), TV.size + Vector2(2, 2)), Decor.INK)
	ci.draw_rect(TV, Color("101014"))
	# The TV glows with the game.
	ci.draw_rect(TV.grow(-2), Color(0.55, 0.95, 1.0, 0.3))
	# Closets you walk into: a dark recess with its doors swung open toward
	# the room and a lit threshold. They're not solid, and they don't look it.
	# (The doors closing around Rue are drawn live, by ClosetView.)
	for c in CLOSETS:
		ci.draw_rect(c.grow(2.0), Decor.INK)
		ci.draw_rect(c, WOOD.darkened(0.2))
		ci.draw_rect(c.grow(-2.0), Color("140e0a"))  # the dark inside
		ci.draw_rect(Rect2(c.position + Vector2(2, 2), Vector2(c.size.x - 4, 4)), Color("3a2a1e"))  # the rail and shelf
		for k in 3:
			ci.draw_line(Vector2(c.position.x + 7 + k * 6, c.position.y + 6), Vector2(c.position.x + 7 + k * 6, c.position.y + 13), Color("6a5a7a", 0.8), 2.0)  # hanging coats
		# Open doors, swung out flat against the wall on either side.
		ci.draw_rect(Rect2(c.position.x - 9, c.position.y + 2, 7, c.size.y - 4), WOOD.lightened(0.12))
		ci.draw_rect(Rect2(c.end.x + 2, c.position.y + 2, 7, c.size.y - 4), WOOD.lightened(0.12))
		ci.draw_rect(Rect2(c.position.x - 9, c.position.y + 2, 7, c.size.y - 4), Decor.INK, false, 0.8)
		ci.draw_rect(Rect2(c.end.x + 2, c.position.y + 2, 7, c.size.y - 4), Decor.INK, false, 0.8)
		# The threshold: a strip of warm light on the floor at the open side,
		# the side that faces the room.
		ci.draw_rect(Rect2(c.position.x, threshold_y(c) - 1.5, c.size.x, 3), Color(1.0, 0.85, 0.6, 0.18))
	# The inner wall, with its doorway.
	for seg in [Rect2(WALL_X - 3, r.position.y, 6, DOORWAY.x - r.position.y), Rect2(WALL_X - 3, DOORWAY.y, 6, r.end.y - DOORWAY.y)]:
		ci.draw_rect(seg, Color("2e2620"))
		ci.draw_rect(seg, Decor.INK, false, 0.8)
	Decor.wall_shadow(ci, bounds, 12.0, 0.3)
	Decor.walls(ci, bounds, WALL, Color("6a5848"), Color("2e2620"), [{"side": "bottom", "from": FRONT_GAP.x, "to": FRONT_GAP.y}])


## The closets, live: a "step in" cue when Rue is near one, and the doors
## pulled to around her once she's inside (she can still see out, and so can
## you). Drawn above the floor, below people.
class ClosetView:
	extends Node2D
	var house: ArinsHouse
	var _open := {}

	func _process(delta: float) -> void:
		if house == null or house.world == null:
			return
		var p: Vector2 = house.world.player.global_position
		for i in CLOSETS.size():
			var inside := CLOSETS[i].has_point(p)
			_open[i] = move_toward(float(_open.get(i, 0.0)), 1.0 if inside else 0.0, delta * 6.0)
		queue_redraw()

	func _draw() -> void:
		if house == null or house.world == null:
			return
		var p: Vector2 = house.world.player.global_position
		# Between the chime and Arin walking in: light spills in from the
		# front door, and every closet's open side is marked (until he's in).
		var coming := house.arin == null and house.next_visit <= CHIME_LEAD
		if coming:
			var k := 1.0 - house.next_visit / CHIME_LEAD
			var door := Vector2((FRONT_GAP.x + FRONT_GAP.y) * 0.5, house.bounds.end.y)
			draw_colored_polygon(PackedVector2Array([door + Vector2(-20, 0), door + Vector2(20, 0), door + Vector2(34 + 30 * k, -40 - 50 * k), door + Vector2(-34 - 30 * k, -40 - 50 * k)]),
				Color(1.0, 0.85, 0.55, 0.12 + 0.12 * k))
		for i in CLOSETS.size():
			var c: Rect2 = CLOSETS[i]
			var k: float = _open.get(i, 0.0)
			if k > 0.01:
				# Doors swing in from the sides, leaving a gap to see through.
				var w := (c.size.x * 0.5 - 3.0) * k
				draw_rect(Rect2(c.position.x, c.position.y + 2, w, c.size.y - 4), Color(WOOD.lightened(0.12), 0.85))
				draw_rect(Rect2(c.end.x - w, c.position.y + 2, w, c.size.y - 4), Color(WOOD.lightened(0.12), 0.85))
			var ty := house.threshold_y(c)
			if coming and k < 0.5:
				draw_line(Vector2(c.position.x + 2, ty), Vector2(c.end.x - 2, ty), Color(1.0, 0.92, 0.8, 0.85), 2.0)
			var near := Vector2(c.get_center().x, ty).distance_to(p)
			if k < 0.5 and near < CLOSET_CUE:
				var a := 0.8 * (1.0 - near / CLOSET_CUE) + 0.2
				var font := ThemeDB.fallback_font
				var text := "step in to hide"
				var tw := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 7).x
				var ly := ty + 3.0 if ty > c.get_center().y else ty - 13.0  # on the room side
				draw_rect(Rect2(c.get_center().x - tw * 0.5 - 3, ly, tw + 6, 10), Color(0, 0, 0, 0.55 * a))
				draw_string(font, Vector2(c.get_center().x - tw * 0.5, ly + 8), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(1.0, 0.92, 0.8, a))
