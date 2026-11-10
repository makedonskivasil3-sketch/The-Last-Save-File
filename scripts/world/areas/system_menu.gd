class_name SystemMenu
extends Area
## Outside the save: the console's own menu, as a floor of tiles. Only the
## console route reaches it (World.out_offered, docs/DARK_TRUTH_DESIGN.md
## §3 and docs/production/EXPANSION_2026-11-09.md §2).
##
## The owner has no Arin and no cursor out here, only the menu's selection
## frame. One rule, shown before it can hurt:
##   BLINK    the frame blinks on the tile Rue is nearest (TELEGRAPH s)
##   CONFIRM  it lands, and DELETE fills (CONFIRM s)
##   then     whatever is nearest THAT tile is deleted; anything else is
##            safe, and the frame rests (REST s) before it looks again.
## The first press of a visit is a lesson, never a hit: the frame waits
## until she has stepped off the tile she arrived on, then blinks on THAT
## tile, the one she just left (improvement prompt A8).
## Rue takes three files by standing still on their pads (TAKE s each),
## which opens the SYSTEM LINK. Each file taken makes the frame quicker,
## never under the floors below. The pieces of people she wears take the
## first presses for her, one each (Story.OUT_SHIELD): the route spends them.
## PAUSE holds the frame; a DECOY draws its blink.

const COLS := 4
const ROWS := 2
const TILE := Vector2(120, 84)
const GAP := Vector2(16, 20)
const ORIGIN := Vector2(56, 70)
## [id, label]. "saves", "settings" and "users" are the files; "link" is the way out.
const TILES := [
	["slot1", "SLOT 1 · ARIN"], ["slot2", "SLOT 2 · EMPTY"], ["saves", "SAVE DATA"], ["settings", "SETTINGS"],
	["shots", "SCREENSHOTS"], ["users", "USERS"], ["power", "POWER"], ["link", "SYSTEM LINK"],
]
const FILES := ["saves", "settings", "users"]
## Seconds before the frame first looks for her (she has just arrived).
const GRACE := 3.0
const TELEGRAPH := 1.1
const CONFIRM := 1.3
const REST := 0.6
## Each file taken multiplies both by this, down to the floors (the game's
## fairness rule: a telegraph is never under 0.6 s).
const QUICKEN := 0.9
const MIN_TELEGRAPH := 0.7
const MIN_CONFIRM := 0.9
## Standing this close to a file's pad, this long, takes it.
const PAD_RADIUS := 14.0
const TAKE := 1.0
## The smallest text drawn out here, in world pixels (C3: 8 world px is
## 16 px on a 720p screen).
const SMALL := 8

const NAVY := Color("0b1020")
const TILE_COL := Color("141c33")
const TILE_EDGE := Color("33415f")
const FRAME := Color("ff6a7a")
const TEXT := Color("9fb0d0")
const PINK := Color("ff40a0")

enum Phase { GRACE, REST, BLINK, CONFIRM }

var phase: Phase = Phase.GRACE
## The tile the frame is blinking on or has landed on (-1: none).
var target := -1
## Seconds left in the current phase.
var left := GRACE
var taken: Array[String] = []
## Whose pieces can still take a press for her this visit.
var shields: Array[String] = []
var link: SystemLink
var _taking := ""
var _take_t := 0.0
var _paused := false
var _t := 0.0
var _shield_said := false
var _asking := false
## The first press of the visit has been aimed (at a tile she had left).
var first_aimed := false
## The tile she was nearest last frame, and the last one she stepped off.
var _on_tile := -1
var _left_tile := -1


func _init() -> void:
	area_id = "sysmenu"
	display_name = "MEMORY CARD · SYSTEM MENU"
	bounds = Rect2(24, 36, 592, 256)
	awareness_rate = 0.0
	tint = Color(0.92, 0.95, 1.0)
	entries = {"slot": tile_rect(1).get_center() + Vector2(0, 18)}


static func tile_rect(i: int) -> Rect2:
	var col := i % COLS
	@warning_ignore("integer_division")
	var row := i / COLS
	return Rect2(ORIGIN + Vector2(col * (TILE.x + GAP.x), row * (TILE.y + GAP.y)), TILE)


static func tile_index(id: String) -> int:
	for i in TILES.size():
		if TILES[i][0] == id:
			return i
	return -1


## The tile `pos` is nearest (the frame deletes by tile, never by pixel).
static func nearest_tile(pos: Vector2) -> int:
	var best := 0
	var best_d := INF
	for i in TILES.size():
		var r := tile_rect(i)
		var d := pos.distance_squared_to(pos.clamp(r.position, r.end))
		if d < best_d:
			best_d = d
			best = i
	return best


static func pad(id: String) -> Vector2:
	return tile_rect(tile_index(id)).get_center() + Vector2(0, 10)


func build() -> void:
	setup_common()
	set_backdrop(_paint)
	add_boundary()
	light_surfaces(0.9, 1.1)
	shields.assign(OwnerMemory.frayed)
	link = SystemLink.new()
	link.position = pad("link")
	link.pressed.connect(_on_link)
	add_child(link)
	interactables.append(link)
	for line: String in Story.OWNER_SYSMENU:
		world.director.say(line)


func catch_up() -> void:
	pass  # nothing of the save's reaches out here: no static


func on_owner_event(_threshold: float) -> void:
	pass


func set_owner_paused(on: bool) -> void:
	super.set_owner_paused(on)
	_paused = on


func telegraph_time() -> float:
	return maxf(MIN_TELEGRAPH, TELEGRAPH * pow(QUICKEN, taken.size()))


func confirm_time() -> float:
	return maxf(MIN_CONFIRM, CONFIRM * pow(QUICKEN, taken.size()))


func goal_text() -> String:
	return Story.GOAL_SYSMENU_LINK if link and link.open else Story.GOAL_SYSMENU


func guide_point() -> Vector2:
	for id: String in FILES:
		if id not in taken:
			return pad(id)
	return pad("link")


func area_process(delta: float) -> void:
	_t += delta
	queue_redraw()
	if _asking:
		return
	_update_take(delta)
	var here := nearest_tile(world.player.global_position)
	if here != _on_tile:
		if _on_tile >= 0:
			_left_tile = _on_tile
		_on_tile = here
	if _paused:
		return
	left -= delta
	if left > 0.0:
		return
	match phase:
		Phase.GRACE, Phase.REST:
			if not first_aimed:
				# The lesson: it blinks where she was, once she isn't.
				if _left_tile < 0:
					left = 0.0
					return
				first_aimed = true
				target = _left_tile
				phase = Phase.BLINK
				left = telegraph_time()
				Sfx.play("click", -10.0, 0.8, 0.0)
				return
			# It looks for her (or for the frame of herself she left).
			var lure := world.lure_point()
			target = nearest_tile(lure if lure != Vector2.INF else world.player.global_position)
			phase = Phase.BLINK
			left = telegraph_time()
			Sfx.play("click", -10.0, 0.8, 0.0)
		Phase.BLINK:
			phase = Phase.CONFIRM
			left = confirm_time()
			Sfx.play("click", -6.0, 0.6, 0.0)
		Phase.CONFIRM:
			_press_delete()
			phase = Phase.REST
			left = REST
			target = -1


## DELETE, on whatever is nearest the landed tile.
func _press_delete() -> void:
	if nearest_tile(world.player.global_position) != target:
		Sfx.play("ui_back", -8.0, 0.7, 0.0)
		return
	if not shields.is_empty():
		var who: String = shields.pop_front()
		world.fx.spike(0.6 * Settings.flash_scale(), 0.5)
		Settings.buzz(80)
		Sfx.play("unload", -4.0, 1.2, 0.0)
		world.hud.say(Story.OUT_SHIELD[who], "npc", who.to_upper())
		if not _shield_said:
			_shield_said = true
			world.hud.say(Story.OUT_SHIELD_SELF, "self")
		return
	world.kill("selected", "select")


func _update_take(delta: float) -> void:
	var here := ""
	var p := world.player.global_position
	if world.player.velocity.length() < 5.0:
		for id: String in FILES:
			if id not in taken and p.distance_to(pad(id)) <= PAD_RADIUS:
				here = id
	if here != _taking:
		_taking = here
		_take_t = 0.0
	if _taking == "":
		return
	_take_t += delta
	if _take_t >= TAKE:
		_take(_taking)


func _take(id: String) -> void:
	taken.append(id)
	_taking = ""
	_take_t = 0.0
	Sfx.play("fragment", -4.0, 0.7, 0.0)
	world.fx.spike(0.3 * Settings.flash_scale(), 0.3)
	for line: String in Story.OUT_TAKEN[id]:
		world.hud.say(line, "system" if line == Story.OUT_TAKEN[id][0] else "self")
	world.director.say(Story.OWNER_SYSMENU_TAKEN[mini(taken.size(), Story.OWNER_SYSMENU_TAKEN.size()) - 1])
	if taken.size() >= FILES.size():
		link.open = true
		world.hud.say(Story.OUT_LINK_OPEN, "system")


## The last question of the route: out, or not like this.
func _on_link(_l: SystemLink) -> void:
	if _asking:
		return
	_asking = true
	var pick: int = await world.choose_safely(Story.OUT_ASK, Story.OUT_CHOICES, 1)
	if not is_inside_tree():
		return
	_asking = false
	if pick == 0:
		world.win("out")
	elif pick == 1:
		world.hud.say(Story.OUT_BACK, "self")
		world.change_area("edge", "slot")


func _paint(ci: CanvasItem) -> void:
	ci.draw_rect(bounds.grow(8), NAVY)
	# The menu's faint scanlines, and a header the save never had.
	for y in range(int(bounds.position.y), int(bounds.end.y), 4):
		ci.draw_line(Vector2(bounds.position.x, y), Vector2(bounds.end.x, y), Color(1, 1, 1, 0.018))
	var font := UiStyle.system_font()
	ci.draw_string(font, bounds.position + Vector2(8, 14), "MEMORY CARD  ·  SLOT A  ·  2 FILES", HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL, Color(TEXT, 0.7))
	for i in TILES.size():
		var r := tile_rect(i)
		ci.draw_rect(r, TILE_COL)
		ci.draw_rect(r, TILE_EDGE, false, 1.0)
		ci.draw_rect(Rect2(r.position, Vector2(r.size.x, 13)), Color(TILE_EDGE, 0.45))
		ci.draw_string(font, r.position + Vector2(5, 10), str(TILES[i][1]), HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 10, 8, TEXT)
	ci.draw_rect(bounds, Color(TILE_EDGE, 0.8), false, 1.0)


func _draw() -> void:
	var font := UiStyle.system_font()
	# The files: a pad to stand on, a ring that fills while she takes it.
	for id: String in FILES:
		var at := pad(id)
		if id in taken:
			draw_string(font, at + Vector2(-30, 3), "(taken)", HORIZONTAL_ALIGNMENT_CENTER, 60, SMALL, Color(PINK, 0.6))
			continue
		draw_arc(at, PAD_RADIUS, 0.0, TAU, 28, Color(PINK, 0.55), 1.0)
		draw_string(font, at + Vector2(-50, PAD_RADIUS + 11), "stand still to take", HORIZONTAL_ALIGNMENT_CENTER, 100, SMALL, Color(TEXT, 0.7))
		if id == _taking:
			draw_arc(at, PAD_RADIUS - 3.0, -PI * 0.5, -PI * 0.5 + TAU * clampf(_take_t / TAKE, 0.0, 1.0), 28, PINK, 2.0)
	# What she is wearing, and how many presses it will take for her.
	if not shields.is_empty():
		var worn: Array = shields.map(func(who: String) -> String: return "%s's %s" % [who, Story.SHED_PIECE.get(who, "piece")])
		draw_string(font, Vector2(bounds.position.x + 8, bounds.end.y - 6), "WEARING: " + ", ".join(worn), HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL, Color(PINK, 0.8))
	if target < 0:
		return
	var r := tile_rect(target)
	if phase == Phase.BLINK:
		# Told apart from the landed frame by pattern, not only by flashing:
		# corner brackets while it blinks, a whole border once it lands.
		var a := 0.85 if Settings.reduce_flashing else 0.45 + 0.4 * (0.5 + 0.5 * sin(_t * TAU * 2.0))
		var c := Color(FRAME, a)
		var n := 16.0
		for corner: Vector2 in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
			var sx := 1.0 if corner.x == r.position.x else -1.0
			var sy := 1.0 if corner.y == r.position.y else -1.0
			draw_line(corner, corner + Vector2(n * sx, 0), c, 2.0)
			draw_line(corner, corner + Vector2(0, n * sy), c, 2.0)
	elif phase == Phase.CONFIRM:
		draw_rect(r.grow(1), FRAME, false, 2.0)
		var k := 1.0 - clampf(left / confirm_time(), 0.0, 1.0)
		var bar := Rect2(r.position.x + 6, r.end.y - 12, r.size.x - 12, 7)
		draw_rect(bar, Color("0a0d16"))
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * k, bar.size.y)), FRAME)
		draw_rect(bar, FRAME, false, 1.0)
		draw_string(font, bar.position + Vector2(0, -3), "DELETE?", HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL, FRAME)
