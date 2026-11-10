class_name OutOfBounds
extends Area
## Under the well: the underside of the map, where Rue fell once, years ago.
## The owner's camera has no data here, so awareness cools and nothing hunts
## you. The danger is the floor: there isn't one. Only a few debug platforms
## (anchors) are always there; between them, chunks of floor stream in and
## out on a timer. A chunk flickers before it goes. Step into the void and
## you fall back to where you came in (not a death: nobody saw).
##
## Pip waits on the far ledge, curled up next to the memory of the well.

## Always solid.
const ANCHORS: Array[Rect2] = [
	Rect2(64, 48, 76, 60),     # where you land, with the respawn point
	Rect2(232, 52, 44, 44),
	Rect2(232, 200, 52, 48),
	Rect2(408, 200, 52, 48),
	Rect2(484, 64, 92, 76),    # Pip's ledge
]
## Floor chunks that stream in and out: [rects, phase offset (s)]. A chunk
## made of several rects appears and vanishes as one.
const CHUNKS := [
	[[Rect2(140, 64, 92, 26)], 0.0],
	[[Rect2(242, 96, 26, 104)], 0.8],
	[[Rect2(284, 212, 124, 26)], 1.6],
	[[Rect2(420, 120, 26, 80), Rect2(446, 108, 38, 26)], 2.4],
]
## Every chunk: here for ON seconds of each PERIOD, flickering for the last
## WARN of them.
const PERIOD := 3.2
const ON := 2.2
const WARN := 0.6
## Off the floor this long and you fall.
const FALL_GRACE := 0.12
## Pip's trail (the expansion, docs/production/EXPANSION_2026-11-09.md §6):
## floor that is only there while Pip is with Rue, because Pip is the one
## who remembers it. Two streaming pieces below Pip's ledge, on the same
## clock and rules as CHUNKS, down to the den where it waited three years.
const PIP_TRAIL := [
	[[Rect2(540, 140, 26, 44)], 0.4],
	[[Rect2(488, 184, 78, 24)], 2.0],
]
const PIP_DEN := Rect2(488, 208, 84, 70)
const DEN_FILE_POS := Vector2(530, 234)
const FOX := Color("f0a050")
const DEN_TITLE := "pip.companion"
const DEN_FILE := [
	"pip.companion  ·  OWNER: RUE (SLOT 2)  ·  LV 31",
	"LAST SAVED: the day before the well.",
	"STATE: following.   TARGET: rue.   TARGET LOST: three years.",
	"It never stopped following. There was nobody in front of it, so it waited where she fell.",
	"Around the file: a chewed festival ribbon, a yellow pixel, a dent in the floor the shape of a small fox.",
]
const DEN_SELF := "(three years of 'following', with nothing in front of it.)"
const DEN_ASK := "pip.companion  ·  STATE: following.  The field can be written."
const DEN_CHOICES := ["Leave it: following", "Set it: free"]
const DEN_KEPT_SELF := "(it's what pip is. i'm not rewriting my fox.)"
const DEN_KEPT_PIP := "i'm good at following. i'm better at it when there's somebody."
const DEN_FREE_PIP := ["...i can go anywhere?", "i want to go where you go."]
const DEN_FREE_SELF := "(nothing makes it follow now. it's still here. that's different. that's better.)"
const DEN_FIRST := "(there's floor here that wasn't here before. it's only there when pip is.)"
const ENTRY := Vector2(110, 84)
const PIP_POS := Vector2(512, 100)
const PILLAR_POS := Vector2(84, 66)
const FIRST_SHAPE_POS := Vector2(500, 124)
## Where Rue can keep her place: on the landing, clear of the arrival point
## and the pillar (more than World.INTERACT_DISTANCE from both).
const MARK_POS := Vector2(82, 98)

const VOID := Color(0.01, 0.015, 0.04)
const WIRE := Color(0.55, 0.95, 1.0)
const LABELS := {
	Vector2(300, 300): "kill_plane  y = -999",
	Vector2(150, 160): "chunk_07: streaming...",
	Vector2(330, 150): "TODO: nobody should ever see this",
	Vector2(470, 282): "collision_debug = true",
}

var pip: Companion
var pillar: Passage
var mark: AnchorMark

var _t := 0.0
var _off_floor := 0.0
var _falling := false


func _init() -> void:
	area_id = "oob"
	display_name = "OUT OF BOUNDS · BELOW ASHVALE"
	bounds = Rect2(56, 40, 528, 252)
	# The owner can't see down here at all.
	awareness_rate = -0.8
	tint = Color(0.85, 0.9, 1.05)
	# "anchor": where the well keeps you (World.ANCHORS): the landing beside
	# the pillar, an anchor that never streams away.
	entries = {"well": ENTRY, "anchor": ENTRY, "workshop": ENTRY}
	entry_facings = {"workshop": Vector2.DOWN}


func build() -> void:
	setup_common()
	Keepsake.place_in(self)  # for Mira's sill, once she has asked
	add_boundary()

	pillar = Passage.new()
	pillar.look = Passage.Look.PILLAR
	pillar.prompt = "climb up"
	pillar.object_name = "the way up"
	pillar.target_area = "square"
	pillar.arrival = "well"
	pillar.position = PILLAR_POS
	add_sign(Vector2(102, 118), "UP TO ASHVALE", Vector2.UP)
	pillar.taken.connect(func(p: Passage) -> void: world.change_area(p.target_area, p.arrival))
	pillar.lit = not OwnerMemory.anchor.is_empty()  # the well keeps your answer here
	add_child(pillar)
	interactables.append(pillar)
	if LanternRoute.repaired() or World.demo_endpoint() == "workshop":
		var service := Passage.new()
		service.position = Vector2(130, 94)
		service.object_name = "LIT SERVICE HATCH" if LanternRoute.repaired() else "DARK SERVICE LADDER"
		service.prompt = "climb to the lantern workshop" if LanternRoute.repaired() else "climb up into the dark"
		service.target_area = "workshop"
		service.arrival = "well"
		service.taken.connect(func(p: Passage) -> void: world.change_area(p.target_area, p.arrival))
		add_child(service)
		interactables.append(service)
		add_light(service.position, Color("ffd392"), 0.8, 50)
		add_sign(Vector2(150, 60), "WORKSHOP / ARCHIVE", Vector2.RIGHT)
	mark = AnchorMark.new()
	mark.position = MARK_POS
	mark.offered = WellSequence.anchor_offered()
	mark.is_kept = World.anchor_valid()
	mark.kept.connect(_on_keep_place)
	add_child(mark)
	interactables.append(mark)

	# Once Pip is yours and every memory is back: the shape slot 2 was made
	# with, outlined on Pip's ledge (docs/DARK_TRUTH_DESIGN.md).
	if OwnerMemory.found_pip and OwnerMemory.fragments.size() >= Story.FRAGMENTS.size():
		add_readable(Story.FIRST_SHAPE_TITLE, FIRST_SHAPE_POS, Readable.Look.TERMINAL, _first_shape)

	if not OwnerMemory.found_pip:
		pip = Companion.new()
		pip.world = world
		pip.position = PIP_POS
		pip.z_index = 9
		add_child(pip)
		interactables.append(pip)


func catch_up() -> void:
	pass  # the eraser can't reach out of bounds either


## Pip's trail and den are there only while Pip is with her.
func trail_open() -> bool:
	return OwnerMemory.found_pip and world != null and world.pip != null and is_instance_valid(world.pip)


static func den_decided() -> bool:
	return OwnerMemory.has_event("pip.kept_following") or OwnerMemory.has_event("pip.set_free")


var _den_file: Readable
var _den_read := false


func _den_process() -> void:
	if _den_file != null or not trail_open():
		return
	_den_file = add_readable(DEN_TITLE, DEN_FILE_POS, Readable.Look.TERMINAL, func() -> Array:
		_den_read = true
		return DEN_FILE.duplicate())
	_den_file.emphasis = func() -> bool: return not den_decided()
	if not world.conversation_completed.is_connected(_on_den_read):
		world.conversation_completed.connect(_on_den_read)
	if not OwnerMemory.has_event("pip.trail"):
		Relationships.add("pip.trail")
		world.hud.say(DEN_FIRST, "self")


func _on_den_read(node: Node) -> void:
	if node != _den_file or not _den_read:
		return
	_den_read = false
	if Relationships.add("pip.record"):
		world.hud.say(DEN_SELF, "self")
	if den_decided():
		return
	var pick: int = await world.choose_safely(DEN_ASK, DEN_CHOICES)
	if not is_inside_tree() or pick < 0:
		return
	if pick == 0:
		Relationships.add("pip.kept_following")
		world.hud.say(DEN_KEPT_SELF, "self")
		world.hud.say(DEN_KEPT_PIP, "npc", "PIP")
	else:
		Relationships.add("pip.set_free")
		Sfx.play("fragment", -6.0, 1.5, 0.0)
		for line: String in DEN_FREE_PIP:
			world.hud.say(line, "npc", "PIP")
		world.hud.say(DEN_FREE_SELF, "self")
	if world.pip:
		world.pip.greet()


func _first_shape() -> Array:
	return Story.FIRST_SHAPE.duplicate()  # counted on its last line (World._on_line_revealed)


## Where Pip (once found) would lead you: the ledge, then back to the pillar.
func guide_point() -> Vector2:
	return PILLAR_POS


func area_process(delta: float) -> void:
	_t += delta
	if _falling or world.is_talking():
		return
	_well_tune()
	_den_process()
	if floor_at(world.player.global_position):
		_off_floor = 0.0
		return
	_off_floor += delta
	if _off_floor >= FALL_GRACE:
		_fall()


## Is there floor under this point right now? (PHASE uses it too.)
func floor_at(p: Vector2) -> bool:
	for r in ANCHORS:
		if r.grow(3.0).has_point(p):
			return true
	for c in CHUNKS:
		if chunk_present(c[1], _t):
			for r: Rect2 in c[0]:
				if r.grow(3.0).has_point(p):
					return true
	if trail_open():
		if PIP_DEN.grow(3.0).has_point(p):
			return true
		for c in PIP_TRAIL:
			if chunk_present(c[1], _t):
				for r: Rect2 in c[0]:
					if r.grow(3.0).has_point(p):
						return true
	return false


## Whether a chunk with this phase offset is there at time t.
static func chunk_present(offset: float, t: float) -> bool:
	return fmod(t + offset, PERIOD) < ON


## Seconds this chunk has left before it goes (0 when it isn't there): the
## same clock as floor_at(), so what's drawn is what holds you.
static func chunk_time_left(offset: float, t: float) -> float:
	var phase := fmod(t + offset, PERIOD)
	return maxf(0.0, ON - phase) if phase < ON else 0.0


## Seconds until a missing chunk comes back (0 when it's there).
static func chunk_time_until(offset: float, t: float) -> float:
	var phase := fmod(t + offset, PERIOD)
	return 0.0 if phase < ON else PERIOD - phase


## 0 = steady, 1 = about to vanish (for the flicker).
static func chunk_warning(offset: float, t: float) -> float:
	var phase := fmod(t + offset, PERIOD)
	if phase >= ON or phase < ON - WARN:
		return 0.0
	return (phase - (ON - WARN)) / WARN


## You stepped into the void: down, and back to where you came in.
func _fall() -> void:
	_falling = true
	world.player.frozen = true
	Sfx.play("unload", -6.0, 1.3)
	world.fx.spike(0.4, 0.5)
	world.voice("oob_fell")
	await world.hud.fade(true, 0.2).finished
	if not is_inside_tree():
		return
	world.player.global_position = ENTRY
	world.player.velocity = Vector2.ZERO
	if world.pip:
		world.pip.arrive(ENTRY)
	await world.hud.fade(false, 0.3).finished
	if not is_inside_tree():
		return
	world.player.frozen = false
	_off_floor = 0.0
	_falling = false


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var r := bounds
	draw_rect(r.grow(8), VOID)
	_draw_upside_down_square()
	# A faint debug grid over everything.
	var grid := Color(WIRE, 0.035)
	for x in range(int(r.position.x), int(r.end.x) + 1, 16):
		draw_line(Vector2(x, r.position.y), Vector2(x, r.end.y), grid)
	for y in range(int(r.position.y), int(r.end.y) + 1, 16):
		draw_line(Vector2(r.position.x, y), Vector2(r.end.x, y), grid)
	# Dust of data falling upward.
	for i in 24:
		var h := fmod(sin(float(i) * 12.9898) * 43758.5453, 1.0)
		var x := r.position.x + absf(h) * r.size.x
		var y := r.end.y - fmod(_t * (8.0 + i % 5 * 4.0) + i * 37.0, r.size.y)
		draw_rect(Rect2(x, y, 1, 1), Color(WIRE, 0.25))
	for pos: Vector2 in LABELS:
		draw_string(UiStyle.system_font(), pos, LABELS[pos], HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(WIRE, 0.22 + 0.06 * sin(_t * 1.3 + pos.x)))
	# Chunks, in three states told apart by pattern, not colour or sound:
	#   there:          a grid, with a bar along its edge draining to empty;
	#   about to go:    diagonal hatching over the grid, the bar nearly gone
	#                   (and, unless Reduce flashing, a slow pulse);
	#   gone:           a dotted outline that fills back in as it returns.
	for c in CHUNKS:
		var present := chunk_present(c[1], _t)
		var warn := chunk_warning(c[1], _t)
		for rect: Rect2 in c[0]:
			if present:
				var pulse := 0.0 if Settings.reduce_flashing or warn <= 0.0 else 0.5 + 0.5 * sin(_t * TAU * 2.5)
				var col := WIRE.lerp(Color(1.0, 0.45, 0.5), warn * (0.5 + 0.5 * pulse))
				_draw_tiles(rect, col, 0.55 - 0.15 * warn)
				if warn > 0.0:
					_draw_hatch(rect, Color(col, 0.55))
				_draw_timer(rect, chunk_time_left(c[1], _t) / ON, col)
			else:
				_draw_dotted(rect, Color(WIRE, 0.18))
				var back := 1.0 - chunk_time_until(c[1], _t) / (PERIOD - ON)
				_draw_timer(rect, back, Color(WIRE, 0.35))
	# Pip's trail and den: the same three states, in fox orange, and only
	# drawn at all while Pip is here to remember them.
	if trail_open():
		for c in PIP_TRAIL:
			var there := chunk_present(c[1], _t)
			var going := chunk_warning(c[1], _t)
			for rect: Rect2 in c[0]:
				if there:
					_draw_tiles(rect, FOX, 0.55 - 0.15 * going)
					if going > 0.0:
						_draw_hatch(rect, Color(FOX, 0.55))
					_draw_timer(rect, chunk_time_left(c[1], _t) / ON, FOX)
				else:
					_draw_dotted(rect, Color(FOX, 0.25))
					_draw_timer(rect, 1.0 - chunk_time_until(c[1], _t) / (PERIOD - ON), Color(FOX, 0.4))
		draw_rect(PIP_DEN, Color(0.14, 0.09, 0.05))
		draw_rect(PIP_DEN, Color(FOX, 0.7), false, 1.0)
		draw_string(UiStyle.system_font(), PIP_DEN.position + Vector2(3, 8), "den", HORIZONTAL_ALIGNMENT_LEFT, -1, 6, Color(FOX, 0.5))
		# The dent it slept in, and what it kept.
		draw_set_transform(PIP_DEN.position + Vector2(20, 48), 0.0, Vector2(1.0, 0.5))
		draw_circle(Vector2.ZERO, 8.0, Color(0, 0, 0, 0.35))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_line(PIP_DEN.position + Vector2(34, 52), PIP_DEN.position + Vector2(44, 49), Color("c84a3a"), 1.2)
		draw_rect(Rect2(PIP_DEN.position + Vector2(50, 54), Vector2(2, 2)), Color("f5d76e"))
	# Anchors: solid debug platforms.
	for a in ANCHORS:
		draw_rect(a, Color(0.05, 0.12, 0.14))
		draw_rect(a, Color(WIRE, 0.7), false, 1.0)
		draw_string(UiStyle.system_font(), a.position + Vector2(3, 8), "anchor", HORIZONTAL_ALIGNMENT_LEFT, -1, 6, Color(WIRE, 0.35))
	draw_rect(r, Color(WIRE, 0.25), false, 1.0)
	if LanternRoute.repaired() or World.demo_endpoint() == "workshop":
		# The same brass rungs as the workshop hatch, on the solid landing.
		var hatch := Rect2(122, 86, 16, 16)
		draw_rect(hatch, Color("302b27"))
		draw_rect(hatch, Color("efcd8c"), false, 1)
		for y in range(90, 101, 4):
			draw_line(Vector2(125, y), Vector2(135, y), Color("b18a50"), 1)


## The square above, seen from underneath: flat grey undersides, mirrored.
func _draw_upside_down_square() -> void:
	var r := bounds
	var c := Color(0.5, 0.55, 0.65, 0.07)
	var flip := func(rect: Rect2) -> Rect2:
		return Rect2(rect.position.x, r.position.y + r.end.y - rect.end.y, rect.size.x, rect.size.y)
	for rect in [VillageSquare.HOUSE, VillageSquare.WELL, VillageSquare.STALL, VillageSquare.CRATES]:
		draw_rect(flip.call(rect), c)
	# Arin's patrol loop, as the engine stores it: a dotted path.
	var route := VillageSquare.ROUTE
	for i in route.size():
		var a := Vector2(route[i].x, r.position.y + r.end.y - route[i].y)
		var b := Vector2(route[(i + 1) % route.size()].x, r.position.y + r.end.y - route[(i + 1) % route.size()].y)
		_dotted_line(a, b, Color(0.9, 0.6, 0.5, 0.12))


func _draw_tiles(rect: Rect2, col: Color, alpha: float) -> void:
	draw_rect(rect, Color(col, alpha * 0.25))
	var x := rect.position.x
	while x < rect.end.x:
		draw_line(Vector2(x, rect.position.y), Vector2(x, rect.end.y), Color(col, alpha * 0.5))
		x += 8.0
	var y := rect.position.y
	while y < rect.end.y:
		draw_line(Vector2(rect.position.x, y), Vector2(rect.end.x, y), Color(col, alpha * 0.5))
		y += 8.0
	draw_rect(rect, Color(col, alpha), false, 1.0)


## Diagonal lines across a chunk that is about to go (a pattern, readable
## without colour).
func _draw_hatch(rect: Rect2, col: Color) -> void:
	var step := 6.0
	var d := -rect.size.y
	while d < rect.size.x:
		var a := Vector2(rect.position.x + maxf(d, 0.0), rect.position.y + maxf(-d, 0.0))
		var len := minf(rect.end.x - a.x, rect.end.y - a.y)
		draw_line(a, a + Vector2(len, len), col, 1.0)
		d += step


## A bar along the chunk's bottom edge: how much of its time is left (or,
## for a missing chunk, how close it is to coming back).
func _draw_timer(rect: Rect2, fraction: float, col: Color) -> void:
	var bar := Rect2(rect.position.x + 2, rect.end.y - 3, rect.size.x - 4, 2)
	draw_rect(bar, Color(0, 0, 0, 0.5))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(fraction, 0.0, 1.0), bar.size.y)), Color(col, 0.9))


func _draw_dotted(rect: Rect2, col: Color) -> void:
	var pts := [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y), rect.position]
	for i in 4:
		_dotted_line(pts[i], pts[i + 1], col)


func _dotted_line(a: Vector2, b: Vector2, col: Color) -> void:
	var length := a.distance_to(b)
	var d := 0.0
	while d < length:
		var p := a.lerp(b, d / length)
		draw_rect(Rect2(p, Vector2(1, 1)), col)
		d += 4.0


## The second step of the well (WellSequence): at the pillar, with the
## memory of the well back, the tune comes down from the room, one note short.
func _well_tune() -> void:
	if WellSequence.done("tune") or not WellSequence.done("click") or not OwnerMemory.has_fragment("well") or world.in_cutscene():
		return
	if world.player.global_position.distance_to(PILLAR_POS) > 48.0:
		return
	WellSequence.record("tune")
	var tune := AudioStreamPlayer.new()
	tune.stream = MusicBox.stream(MusicBox.MAX_LEVEL - 1)
	tune.bus = "Music"
	tune.volume_db = -14.0
	add_child(tune)
	tune.play()
	# A bound method, not a lambda capturing the player: if the area (and the
	# player with it) is freed first, the connection goes with it.
	tune.finished.connect(tune.queue_free)
	world.hud.say(WellSequence.TUNE_LINE, "self")
	world.hud.say(WellSequence.ANCHOR_OFFER, "self")
	mark.offered = true


## Rue chooses to keep her place here (World.set_anchor refuses mid-scene,
## mid-conversation, mid-move or with someone to escort).
func _on_keep_place(_m: AnchorMark) -> void:
	if mark.is_kept and World.anchor_valid():
		world.hud.say(WellSequence.ANCHOR_AGAIN, "self")
		return
	if not world.set_anchor("oob:pillar"):
		world.hud.say(WellSequence.ANCHOR_NOT_ESCORTING if world.escort else WellSequence.ANCHOR_NOT_NOW, "self")
		return
	mark.is_kept = true
	pillar.lit = true
	Sfx.play("seal", -6.0, 0.9)
	world.hud.say(WellSequence.ANCHOR_SYSTEM, "system")
	world.hud.say(WellSequence.ANCHOR_KEPT, "self")
