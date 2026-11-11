class_name SaveStates
extends Area
## SLOT 1 · OLDER SAVES (improvement brief A1 / A5; designed in
## docs/production/EXPANSION_2026-11-09.md §6b). The owner's earlier saves of
## Ashvale's square, one per year, kept under the Archive's session log. The
## same square three times, each with fewer people in it.
##
## The mechanic: LOADING. Standing still on a save point for LOAD_TIME loads
## that year around Rue. She stays where she is; the square changes:
##   3 YEARS AGO (the festival)  the crowd fills the west lane; the east side
##                               of the square is there
##   2 YEARS AGO                 the crowd is gone; the east side was not
##                               kept in this save (no floor)
##   LAST YEAR                   the crowd is gone; a hedge nobody trimmed
##                               has closed the middle; no east side
## She arrives in LAST YEAR. The way to the memory is: load 2 YEARS AGO (west
## point), walk the empty lane and round to the middle point, load the
## festival there, and cross the east side, which only that save has.
##
## What only this place holds: memory 4, THE LAST TIME (moved here from the
## Edge so a first run can hold four memories before it).
## No threat yet (the next step of the brief adds one): the owner is not
## playing these saves, so nothing here raises awareness.

enum Year { FESTIVAL, TWO, LAST }

const YEAR_NAMES := ["3 YEARS AGO  ·  THE FESTIVAL", "2 YEARS AGO", "LAST YEAR"]
const YEAR_FILES := ["slot1_y1.sav", "slot1_y2.sav", "slot1_y3.sav"]
## People standing in the square in each save.
const PEOPLE := [7, 3, 1]
const LOAD_TIME := 1.0
const STILL := 6.0  # px/s: slower than this is standing still

const ENTRY := Vector2(124, 250)
## The west lane (x < LANE_X) and the middle are joined only through the gap
## at the lane's south end, where the crowd stands in the festival save.
const LANE_X := 228.0
const CROWD := Rect2(228, 212, 12, 80)
const LANE_WALL := Rect2(228, 36, 12, 176)
## The hedge: across the middle, grown shut by LAST YEAR.
const HEDGE := Rect2(240, 150, 140, 12)
## The east side: floor only in the festival save.
const EAST := Rect2(380, 36, 164, 256)
const EAST_EDGE := Rect2(380, 36, 10, 256)
const POINT_WEST := Vector2(160, 110)
const POINT_MIDDLE := Vector2(310, 90)
const POINT_R := 14.0
const MEMORY_POS := Vector2(470, 160)

const FIRST_SELF := "(his saves. the square, three times. every year there are fewer of us in it.)"
const LOAD_LINE := "LOADED  ·  %s  ·  %s"
const SAME_LINE := "(this is that save already.)"
const CROWD_SELF := "(the festival crowd. they don't move. nobody was playing them.)"
const HEDGE_SELF := "(nobody trimmed it. nobody was here to.)"
const EAST_SELF := "(there's no east side in this save. he stopped walking that far.)"
const POINT_TITLES := ["SAVE POINT  ·  2 YEARS AGO", "SAVE POINT  ·  3 YEARS AGO"]
const GOAL := "Stand still on a save point to load that year. The square is not the same in each."
const GOAL_FESTIVAL := "The east side of the square only exists in the festival save."
const GOAL_DONE := "Go back up to the Archive."

var year: Year = Year.LAST
var _crowd: CollisionShape2D
var _hedge: CollisionShape2D
var _east: CollisionShape2D
var _backdrop: Node2D
var _still := 0.0
var _on_point := -1
var _t := 0.0
var _bumped := {}
var _flash := 0.0


func _init() -> void:
	area_id = "saves"
	display_name = "SLOT 1  ·  OLDER SAVES"
	bounds = Rect2(96, 36, 448, 256)
	awareness_rate = 0.0  # nobody is playing these
	tint = Color(0.9, 0.86, 0.78)
	entries = {"log": ENTRY}
	entry_facings = {"log": Vector2.UP}


func build() -> void:
	setup_common()
	# Drawn live, not baked like other places' backdrops: the ground itself
	# changes with the year, and the load ring fills.
	_backdrop = Node2D.new()
	_backdrop.z_index = -1
	_backdrop.draw.connect(func() -> void: _paint(_backdrop))
	add_child(_backdrop)
	light_surfaces(0.8, 1.1)
	add_light(Vector2(320, 164), Color(1.0, 0.86, 0.6), 0.5, 220.0)
	add_boundary([{"side": "bottom", "from": 108.0, "to": 140.0}])
	add_solid(LANE_WALL)
	_crowd = _switchable(CROWD)
	_hedge = _switchable(HEDGE)
	_east = _switchable(EAST_EDGE)
	add_exit(Rect2(108, bounds.end.y, 32, 8), "archive", "saves")
	add_sign(Vector2(160, bounds.end.y - 22), "THE ARCHIVE", Vector2.DOWN)
	_apply()


func _switchable(r: Rect2) -> CollisionShape2D:
	var shape := RectangleShape2D.new()
	shape.size = r.size
	var col := CollisionShape2D.new()
	col.shape = shape
	col.position = r.get_center()
	_body.add_child(col)
	return col


## What is solid in a year (also used by tests and the bot).
static func blocked(y: Year) -> Dictionary:
	return {"crowd": y == Year.FESTIVAL, "hedge": y == Year.LAST, "east": y != Year.FESTIVAL}


func _apply() -> void:
	var b := blocked(year)
	_crowd.set_deferred("disabled", not b.crowd)
	_hedge.set_deferred("disabled", not b.hedge)
	_east.set_deferred("disabled", not b.east)
	geometry_changed()
	if _backdrop:
		_backdrop.queue_redraw()


func load_year(y: Year) -> void:
	if y == year:
		world.hud.say(SAME_LINE, "self")
		return
	year = y
	_flash = 1.0
	_apply()
	Sfx.play("ui_confirm", -4.0, 0.7 + 0.15 * int(y), 0.0)
	world.fx.spike(0.25 * Settings.flash_scale(), 0.3)
	world.hud.say(LOAD_LINE % [YEAR_FILES[y], YEAR_NAMES[y]], "system")
	PlaytestLog.mark("older saves: loaded", YEAR_NAMES[y])


func catch_up() -> void:
	pass  # the eraser was never run on these


func on_arrival(first: bool) -> Array:
	if first:
		world.hud.say(FIRST_SELF, "self")
	return []


func goal_text() -> String:
	if OwnerMemory.has_fragment("argument"):
		return GOAL_DONE
	return GOAL_FESTIVAL if year == Year.FESTIVAL else GOAL


func guide_point() -> Vector2:
	if OwnerMemory.has_fragment("argument"):
		return ENTRY
	if year == Year.FESTIVAL and world.player.global_position.x > LANE_X:
		return MEMORY_POS
	return POINT_MIDDLE if year == Year.TWO else POINT_WEST


## Which save point she is standing on (-1: none): 0 west, 1 middle.
func point_at(p: Vector2) -> int:
	if p.distance_to(POINT_WEST) <= POINT_R:
		return 0
	if p.distance_to(POINT_MIDDLE) <= POINT_R:
		return 1
	return -1


func load_progress() -> float:
	return clampf(_still / LOAD_TIME, 0.0, 1.0) if _on_point >= 0 else 0.0


func area_process(delta: float) -> void:
	_t += delta
	_flash = maxf(0.0, _flash - delta * 2.5)
	var p := world.player.global_position
	var at := point_at(p)
	var target: Year = Year.TWO if at == 0 else Year.FESTIVAL
	if at >= 0 and target != year and world.player.velocity.length() < STILL and not world.is_talking():
		_on_point = at
		_still += delta
		if _still >= LOAD_TIME:
			_still = 0.0
			load_year(target)
	else:
		_on_point = at if at >= 0 and target != year else -1
		_still = 0.0
	# What stops her says why, once each.
	var b := blocked(year)
	for what: Array in [["crowd", CROWD, CROWD_SELF, b.crowd], ["hedge", HEDGE, HEDGE_SELF, b.hedge], ["east", EAST_EDGE, EAST_SELF, b.east]]:
		if what[3] and not _bumped.has(what[0]) and (what[1] as Rect2).grow(9.0).has_point(p):
			_bumped[what[0]] = true
			world.hud.say(what[2], "self")
	if _backdrop:
		_backdrop.queue_redraw()


func _paint(ci: CanvasItem) -> void:
	var b := blocked(year)
	var ground: Color = [Color("4a3d2c"), Color("3d3a33"), Color("33363a")][year]
	ci.draw_rect(bounds.grow(8), Color("0b0c10"))
	ci.draw_rect(Rect2(bounds.position, Vector2(EAST.position.x - bounds.position.x, bounds.size.y)), ground)
	if not b.east:
		ci.draw_rect(EAST, ground.lightened(0.04))
		# The festival's lantern line, only on the side this save still has.
		for i in 5:
			var lp := Vector2(400 + i * 30, 70 + 6 * sin(i * 1.3))
			ci.draw_line(lp + Vector2(-15, -2), lp + Vector2(15, 2), Color(0.2, 0.16, 0.12), 1.0)
			ci.draw_circle(lp, 3.0, Color(1.0, 0.78, 0.35, 0.9))
	else:
		# No floor: the save simply stops.
		for i in 14:
			var y := EAST.position.y + i * 19.0
			ci.draw_line(Vector2(EAST.position.x, y), Vector2(EAST.position.x + 26 + 8 * sin(i * 2.1 + _t * 0.4), y), Color(0.55, 0.7, 1.0, 0.16), 1.0)
		ci.draw_string(UiStyle.system_font(), Vector2(404, 170), "not in this save", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.55, 0.7, 1.0, 0.4))
	# The well, in every year.
	ci.draw_circle(Vector2(310, 200), 13.0, Color("23262d"))
	ci.draw_arc(Vector2(310, 200), 13.0, 0.0, TAU, 24, Color("6f6a60"), 2.0)
	ci.draw_rect(LANE_WALL, Color("5a4a3a"))
	ci.draw_rect(Rect2(LANE_WALL.position, Vector2(LANE_WALL.size.x, 3)), Color("2e2620"))
	if b.hedge:
		ci.draw_rect(HEDGE, Color("23402a"))
		for i in 14:
			ci.draw_circle(HEDGE.position + Vector2(5 + i * 10, 3 + 3 * sin(i * 1.7)), 6.0, Color("2f5a36"))
	# People: fewer in every save. They stand; nobody was playing them.
	var spots := [Vector2(234, 224), Vector2(233, 244), Vector2(235, 264), Vector2(234, 282), Vector2(280, 230), Vector2(340, 236), Vector2(300, 120)]
	var coats := [Color("b0563c"), Color("c9a24a"), Color("6b7fb5"), Color("7a9a62"), Color("c97a9a"), Color("8a6ab0"), Color("d8c8a0")]
	var here: Array = [range(7), [4, 5, 6], [6]][year]
	for i: int in here:
		var s: Vector2 = spots[i]
		ci.draw_rect(Rect2(s + Vector2(-3, -9), Vector2(6, 9)), coats[i])
		ci.draw_circle(s + Vector2(0, -12), 3.0, Color("e2c4a4"))
	# Save points: a ring, filling while she stands still on it.
	for i in 2:
		var at: Vector2 = POINT_WEST if i == 0 else POINT_MIDDLE
		var target: Year = Year.TWO if i == 0 else Year.FESTIVAL
		var live := target != year
		var col := Color(0.55, 0.95, 1.0, 0.85 if live else 0.3)
		ci.draw_arc(at, POINT_R - 2.0, 0.0, TAU, 28, col, 1.5)
		ci.draw_string(UiStyle.system_font(), at + Vector2(-34, -POINT_R - 4), "LOAD  %s" % ["2 YEARS AGO", "FESTIVAL"][i], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, col)
		if _on_point == i and live:
			ci.draw_arc(at, POINT_R - 6.0, -PI * 0.5, -PI * 0.5 + TAU * load_progress(), 28, Color(1, 1, 1, 0.95), 3.0)
	# Which save this is, always on screen.
	ci.draw_string(UiStyle.system_font(), bounds.position + Vector2(8, 14), "SLOT 1  ·  %s  ·  people: %d" % [YEAR_NAMES[year], PEOPLE[year]], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1.0, 0.9, 0.7, 0.8))
	if _flash > 0.0 and not Settings.reduce_flashing:
		ci.draw_rect(bounds, Color(1, 1, 1, 0.18 * _flash))
