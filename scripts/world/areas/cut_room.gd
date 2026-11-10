class_name CutRoom
extends Area
## The room the Archivist was cut from, behind the Archive's untextured
## door (docs/production/EXPANSION_2026-11-09.md §3). Nobody finished it:
## no textures, no music, and two placeholder guards with no behaviour of
## their own, so they run on the nearest input, which is Rue's, mirrored.
##
##   placeholder_01   copies her steps with left and right swapped
##   placeholder_02   copies her steps with up and down swapped
##
## Each stands on a track that is longer than the pen Rue can walk in. A
## guard that has stepped into a notch can't be walked back out of it the
## way it came, so she can step back for another run-up while it holds its
## place: a ratchet. A guard that reaches its plate finally has something
## to do, and stays. Both plates open the locker with the Archivist's page.
##
## Nothing in here can hurt her and the owner can't see in (cut content):
## it is a place to think. The layout is a 16 px lattice so its solution can
## be searched (tests/test_cut_room.gd proves one exists from the start).

const CELL := 16.0
const COLS := 28
const ROWS := 16
## The pen Rue can walk in (cells, inclusive), and its door gap below.
const PEN := Rect2i(11, 9, 6, 6)
const DOOR_CELLS: Array[Vector2i] = [Vector2i(13, 15), Vector2i(14, 15)]
## placeholder_01: a vertical track, notches on its right.
const TRACK_A_COL := 22
const TRACK_A_ROWS := Vector2i(2, 14)
const NOTCH_A: Array[Vector2i] = [Vector2i(23, 8), Vector2i(23, 9), Vector2i(23, 3), Vector2i(23, 4)]
const START_A := Vector2i(22, 14)
const PLATE_A := Vector2i(22, 2)
## placeholder_02: a horizontal track, notches below it.
const TRACK_B_ROW := 3
const TRACK_B_COLS := Vector2i(2, 14)
const NOTCH_B: Array[Vector2i] = [Vector2i(7, 4), Vector2i(8, 4), Vector2i(12, 4), Vector2i(13, 4)]
const START_B := Vector2i(2, 3)
const PLATE_B := Vector2i(14, 3)
## A guard's body, as half its size (it has to fit a 16 px track).
const GUARD_HALF := Vector2(5, 5)
## Steps longer than this in one frame aren't walking (PHASE, a reload).
const MAX_STEP := 8.0
## A guard this close to lining up with a gap is nudged into line (A7: the
## puzzle is the ratchet, never the pixels).
const SNAP := 4.0
## Help that arrives with time in the unsolved room (seconds): the note
## glows, Rue thinks the idea aloud, and a lever to start over appears.
const HINT_NOTE := 90.0
const HINT_THOUGHT := 180.0
const HINT_LEVER := 360.0
const HINT_SELF := "(if one's in a notch it can't follow me back. so i walk back without it. then forward again, and it goes further.)"
const LEVER_POS := Vector2(352, 186)
const LEVER_TITLE := "RELOAD ROOM"
const LEVER_LINES := ["RELOAD ROOM  ·  placeholders returned to their starts.", "(back where they began. so am i.)"]
## The smallest text drawn in here, in world pixels (C3).
const SMALL := 8
## Where she comes in (cell 14,14 of the pen).
const DOOR_ENTRY := Vector2(320, 262)
const LOCKER_POS := Vector2(320, 174)
const NOTE_POS := Vector2(288, 186)

const VOID := Color("090a10")
const FLOOR := Color("2a2f3f")
const TRACK := Color("1c2130")
const WIRE := Color(0.62, 0.78, 1.0)
const MAGENTA := Color(1.0, 0.0, 0.86)

const LOCKER_TITLE := "LOCKER · cut_content/"
const LOCKER_SHUT := [
	"locker_01  ·  state: shut.  opens when: 2 guards stand where they were told.",
	"Nobody ever told them where. The two plates out there are still waiting.",
]
const PAGE_TITLE := "DESIGN PAGE"
const PAGE := [
	"archivist.npc  ·  DESIGN PAGE  ·  STATUS: CUT",
	"ROLE: keeps the records. Tells the player what the owner has done.  NOTE: 'talks too much, breaks the mood'.",
	"PORTRAIT: unfinished.   REASON TO LEAVE THE DESK: none written.",
	"LAST LINE, for when the player has read everything:  ______",
	"The line is ruled and empty. Nobody wrote how he ends.",
]
const PAGE_SELF := "(he's been waiting on a line that doesn't exist. he should see this.)"
const NOTE_TITLE := "A NOTE ON THE RAIL"
const NOTE := [
	"placeholder_01, placeholder_02  ·  behaviour: none.  input: nearest.",
	"Someone has added, in pencil: nearest is you. one of them gets left and right wrong. the other gets up and down wrong.",
	"And under that, smaller: they can't back out of a notch the way they went in. you can.",
]
const FIRST_MOVE := "(they move when i move. not the way i move.)"
const FIRST_NOTCH := "(it's caught in the notch. i can step back and it stays.)"
const LOCKED_LINE := "placeholder_%02d  ·  behaviour: stand here.  (it finally has something to do.)"
const OPEN_LINE := "locker_01  ·  open."
const GOAL := "Walk the two placeholders onto their plates: they copy your steps, mirrored. The note on the rail says how."
const GOAL_ONE := "One placeholder is standing where it was told. Now the other."
const GOAL_OPEN := "The locker in the pen's north wall is open."
const GOAL_DONE := "Take the page back to the Archivist."
const DOOR_SELF := "(a door with no texture. it isn't locked. it just isn't finished.)"

## Guard positions (area coordinates) and whether each has reached its plate.
var guards: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var locked: Array[bool] = [false, false]
var locker: Readable
var _last := Vector2.INF
var _t := 0.0
var _moved_said := false
var _notch_said := false
var _page_shown := false
## Seconds spent in the unsolved room this visit, and the help given so far.
var stuck := 0.0
var _thought_said := false
var lever: Readable
var note: Readable
## The way each guard would step for the way Rue is moving now (ZERO: still).
var _intent: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]


func _init() -> void:
	area_id = "cutroom"
	display_name = "CUT ROOM · NEVER FINISHED"
	bounds = Rect2(96, 36, 448, 256)
	awareness_rate = -0.6  # cut content: the owner has never seen it
	tint = Color(0.86, 0.9, 1.0)
	entries = {"door": DOOR_ENTRY}
	entry_facings = {"door": Vector2.UP}


static func cell_centre(c: Vector2i) -> Vector2:
	return Vector2(96.0 + c.x * CELL + CELL * 0.5, 36.0 + c.y * CELL + CELL * 0.5)


static func cell_rect(c: Vector2i) -> Rect2:
	return Rect2(96.0 + c.x * CELL, 36.0 + c.y * CELL, CELL, CELL)


static func cell_of(p: Vector2) -> Vector2i:
	return Vector2i(floori((p.x - 96.0) / CELL), floori((p.y - 36.0) / CELL))


## The cells guard `i` (0 or 1) may stand in.
static func track(i: int) -> Dictionary:
	var out := {}
	if i == 0:
		for r in range(TRACK_A_ROWS.x, TRACK_A_ROWS.y + 1):
			out[Vector2i(TRACK_A_COL, r)] = true
		for n in NOTCH_A:
			out[n] = true
	else:
		for c in range(TRACK_B_COLS.x, TRACK_B_COLS.y + 1):
			out[Vector2i(c, TRACK_B_ROW)] = true
		for n in NOTCH_B:
			out[n] = true
	return out


## The cells Rue can stand in.
static func pen_cells() -> Dictionary:
	var out := {}
	for r in range(PEN.position.y, PEN.end.y):
		for c in range(PEN.position.x, PEN.end.x):
			out[Vector2i(c, r)] = true
	for d in DOOR_CELLS:
		out[d] = true
	return out


## Rue's step as guard `i` copies it.
static func mirrored(i: int, d: Vector2) -> Vector2:
	return Vector2(-d.x, d.y) if i == 0 else Vector2(d.x, -d.y)


static func _fits(at: Vector2, cells: Dictionary) -> bool:
	var r := Rect2(at - GUARD_HALF, GUARD_HALF * 2.0)
	var a := cell_of(r.position)
	var b := cell_of(r.end - Vector2(0.01, 0.01))
	for y in range(a.y, b.y + 1):
		for x in range(a.x, b.x + 1):
			if not cells.has(Vector2i(x, y)):
				return false
	return true


## Where a guard at `at` ends up after trying to move by `d` inside `cells`:
## each axis on its own, so it slides along a wall instead of sticking.
static func slide(at: Vector2, d: Vector2, cells: Dictionary) -> Vector2:
	var out := at
	if d.x != 0.0:
		if _fits(out + Vector2(d.x, 0), cells):
			out.x += d.x
		else:
			# Nearly lined up with a gap beside it: line it up and go.
			var row := cell_centre(cell_of(out)).y
			if absf(out.y - row) <= SNAP and _fits(Vector2(out.x + d.x, row), cells):
				out = Vector2(out.x + d.x, row)
	if d.y != 0.0:
		if _fits(out + Vector2(0, d.y), cells):
			out.y += d.y
		else:
			var col := cell_centre(cell_of(out)).x
			if absf(out.x - col) <= SNAP and _fits(Vector2(col, out.y + d.y), cells):
				out = Vector2(col, out.y + d.y)
	return out


static func plate(i: int) -> Vector2i:
	return PLATE_A if i == 0 else PLATE_B


static func page_found() -> bool:
	return OwnerMemory.has_event("archivist.page_found")


func build() -> void:
	setup_common()
	Relationships.add("archivist.cut_room")
	set_backdrop(_paint)
	light_surfaces(0.82, 1.15)
	add_light(cell_centre(Vector2i(14, 11)), Color(0.75, 0.85, 1.0), 0.6, 150.0)
	_add_walls()
	add_exit(Rect2(cell_rect(DOOR_CELLS[0]).position.x, bounds.end.y, CELL * 2.0, 8), "archive", "cutroom")
	add_sign(Vector2(360, bounds.end.y - 22), "THE ARCHIVE", Vector2.DOWN)
	guards[0] = cell_centre(START_A)
	guards[1] = cell_centre(START_B)
	if page_found():
		# Solved in an earlier visit: they are still standing where they were told.
		for i in 2:
			guards[i] = cell_centre(plate(i))
			locked[i] = true
	locker = add_readable(LOCKER_TITLE, LOCKER_POS, Readable.Look.TERMINAL, _locker_lines)
	locker.emphasis = func() -> bool: return is_open() and not page_found()
	note = add_readable(NOTE_TITLE, NOTE_POS, Readable.Look.SIGN, func() -> Array: return NOTE.duplicate())
	note.emphasis = func() -> bool: return stuck >= HINT_NOTE and not is_open()
	world.conversation_completed.connect(_on_completed)


## Everything that isn't the pen is solid to Rue (she can't PHASE out into
## a room that was never built); the guards aren't physics, so the tracks
## need no holes. No light occluders: the tracks stay readable.
func _add_walls() -> void:
	var pen := Rect2(96.0 + PEN.position.x * CELL, 36.0 + PEN.position.y * CELL, PEN.size.x * CELL, PEN.size.y * CELL)
	var gap := cell_rect(DOOR_CELLS[0]).merge(cell_rect(DOOR_CELLS[1]))
	var b := bounds.grow(WALL)
	for r: Rect2 in [
			Rect2(b.position.x, b.position.y, b.size.x, pen.position.y - b.position.y),  # everything north
			Rect2(b.position.x, pen.position.y, pen.position.x - b.position.x, b.end.y - pen.position.y),  # west
			Rect2(pen.end.x, pen.position.y, b.end.x - pen.end.x, b.end.y - pen.position.y),  # east
			Rect2(pen.position.x, pen.end.y, gap.position.x - pen.position.x, b.end.y - pen.end.y),  # south, left of the door
			Rect2(gap.end.x, pen.end.y, pen.end.x - gap.end.x, b.end.y - pen.end.y)]:  # south, right of it
		var shape := RectangleShape2D.new()
		shape.size = r.size
		var col := CollisionShape2D.new()
		col.shape = shape
		col.position = r.get_center()
		_body.add_child(col)


func catch_up() -> void:
	pass  # the eraser was never told about this room


func is_open() -> bool:
	return locked[0] and locked[1]


func goal_text() -> String:
	if page_found():
		return GOAL_DONE
	if is_open():
		return GOAL_OPEN
	return GOAL_ONE if locked[0] or locked[1] else GOAL


func guide_point() -> Vector2:
	return LOCKER_POS + Vector2(0, 12) if is_open() and not page_found() else Vector2.INF


func _locker_lines() -> Array:
	_page_shown = is_open()
	return PAGE.duplicate() if _page_shown else LOCKER_SHUT.duplicate()


## The page counts once it's read to its last line.
func _on_completed(node: Node) -> void:
	if node == locker and _page_shown and not page_found():
		OwnerMemory.commit_step(["archivist.page_found"], "cutroom:page", "The Archivist's design page", "cutroom", PAGE)
		Sfx.play("fragment", -6.0, 1.1, 0.0)
		world.hud.say("TAKEN: archivist_design_page.txt  (journal: Objects)", "system")
		world.hud.say(PAGE_SELF, "self")
	_page_shown = false


## Help by the clock, never by failure count: nothing in here can be failed.
func _hints(delta: float) -> void:
	if is_open():
		return
	stuck += delta
	if stuck >= HINT_THOUGHT and not _thought_said:
		_thought_said = true
		world.hud.say(HINT_SELF, "self")
	if stuck >= HINT_LEVER and lever == null:
		lever = add_readable(LEVER_TITLE, LEVER_POS, Readable.Look.TERMINAL, func() -> Array:
			reset_guards()
			return LEVER_LINES.duplicate())
		world.hud.say("A lever has been added to the rail: RELOAD ROOM.", "system")


## The unlocked guards go back to where they started.
func reset_guards() -> void:
	if not locked[0]:
		guards[0] = cell_centre(START_A)
	if not locked[1]:
		guards[1] = cell_centre(START_B)


func area_process(delta: float) -> void:
	_t += delta
	_hints(delta)
	queue_redraw()
	var v := world.player.velocity
	for i in 2:
		_intent[i] = mirrored(i, v.normalized()) if v.length() > 5.0 and not locked[i] else Vector2.ZERO
	var p := world.player.global_position
	if _last == Vector2.INF:
		_last = p
		return
	var d := p - _last
	_last = p
	if d == Vector2.ZERO or d.length() > MAX_STEP:
		return
	step_guards(d)


## Both guards copy one step of Rue's (tests drive this directly).
func step_guards(d: Vector2) -> void:
	for i in 2:
		if locked[i]:
			continue
		var cells := track(i)
		var before := guards[i]
		guards[i] = slide(before, mirrored(i, d), cells)
		if guards[i] != before and not _moved_said and world:
			_moved_said = true
			world.hud.say(FIRST_MOVE, "self")
		var c := cell_of(guards[i])
		if not _notch_said and world and (c in NOTCH_A or c in NOTCH_B) and guards[i] != before:
			_notch_said = true
			world.hud.say(FIRST_NOTCH, "self")
		if guards[i].distance_to(cell_centre(plate(i))) <= 5.0:
			_lock(i)


func _lock(i: int) -> void:
	locked[i] = true
	guards[i] = cell_centre(plate(i))
	if world:
		Sfx.play("ui_confirm", -4.0, 0.8 if i == 0 else 1.0, 0.0)
		world.hud.say(LOCKED_LINE % (i + 1), "system")
		if is_open():
			Sfx.play("fragment", -8.0, 1.3, 0.0)
			world.hud.say(OPEN_LINE, "system")


func _paint(ci: CanvasItem) -> void:
	ci.draw_rect(bounds.grow(8), VOID)
	# The unbuilt room: a faint construction grid, and what was meant to be here.
	var grid := Color(WIRE, 0.045)
	for x in range(int(bounds.position.x), int(bounds.end.x) + 1, int(CELL)):
		ci.draw_line(Vector2(x, bounds.position.y), Vector2(x, bounds.end.y), grid)
	for y in range(int(bounds.position.y), int(bounds.end.y) + 1, int(CELL)):
		ci.draw_line(Vector2(bounds.position.x, y), Vector2(bounds.end.x, y), grid)
	var font := UiStyle.system_font()
	for tag: Array in [[Vector2(112, 150), "keeper's hall · floor: not built"], [Vector2(388, 250), "boss door · cut"],
			[Vector2(250, 60), "music: none assigned"], [Vector2(112, 250), "reward chest · cut"]]:
		ci.draw_string(font, tag[0], str(tag[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL, Color(WIRE, 0.28))
	# The tracks the guards can stand on.
	for i in 2:
		for c: Vector2i in track(i):
			var r := cell_rect(c)
			ci.draw_rect(r, TRACK)
			ci.draw_rect(r, Color(WIRE, 0.10), false, 1.0)
	# The pen: the only floor anybody finished.
	var pen := Rect2(96.0 + PEN.position.x * CELL, 36.0 + PEN.position.y * CELL, PEN.size.x * CELL, PEN.size.y * CELL)
	var gap := cell_rect(DOOR_CELLS[0]).merge(cell_rect(DOOR_CELLS[1]))
	ci.draw_rect(pen, FLOOR)
	ci.draw_rect(gap, FLOOR)
	for y in range(int(pen.position.y), int(pen.end.y), int(CELL)):
		for x in range(int(pen.position.x), int(pen.end.x), int(CELL)):
			if (int(x / CELL) + int(y / CELL)) % 2 == 0:
				ci.draw_rect(Rect2(x, y, CELL, CELL), Color(1, 1, 1, 0.025))
	# A rail round it, open at the door.
	var rail := Color(WIRE, 0.6)
	ci.draw_polyline(PackedVector2Array([Vector2(gap.position.x, pen.end.y), Vector2(pen.position.x, pen.end.y), pen.position,
		Vector2(pen.end.x, pen.position.y), pen.end, Vector2(gap.end.x, pen.end.y)]), rail, 1.0)
	ci.draw_line(Vector2(gap.position.x, pen.end.y), Vector2(gap.position.x, gap.end.y), rail, 1.0)
	ci.draw_line(Vector2(gap.end.x, pen.end.y), Vector2(gap.end.x, gap.end.y), rail, 1.0)
	# The locker, set in the pen's north rail.
	Decor.greybox(ci, Rect2(LOCKER_POS + Vector2(-18, -16), Vector2(36, 14)), 0.0, 3.0)


func _draw() -> void:
	var font := UiStyle.system_font()
	# Plates: an outline that waits, filled once its guard is standing on it.
	for i in 2:
		var r := cell_rect(plate(i)).grow(-2)
		var k := 0.5 if Settings.reduce_flashing else 0.5 + 0.5 * sin(_t * 2.0 + i)
		if locked[i]:
			draw_rect(r, Color(WIRE, 0.35))
			draw_rect(r, Color(WIRE, 0.9), false, 1.0)
		else:
			draw_rect(r, Color(MAGENTA, 0.10 + 0.10 * k))
			draw_rect(r, Color(MAGENTA, 0.8), false, 1.0)
		draw_string(font, r.position + (Vector2(18, 9) if i == 0 else Vector2(-6, -5)), "plate_%02d" % (i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, SMALL, Color(WIRE, 0.6))
	# The guards: untextured figures, a magenta check where a face would go.
	for i in 2:
		var g := guards[i]
		draw_rect(Rect2(g + Vector2(-4, -1), Vector2(8, 7)), Color(0, 0, 0, 0.35))  # shadow
		draw_rect(Rect2(g + Vector2(-4, -12), Vector2(8, 15)), Color("3a4156") if not locked[i] else Color("55607e"))
		draw_rect(Rect2(g + Vector2(-4, -12), Vector2(8, 15)), Color(WIRE, 0.7), false, 1.0)
		draw_rect(Rect2(g + Vector2(-2, -10), Vector2(2, 2)), MAGENTA)
		draw_rect(Rect2(g + Vector2(0, -8), Vector2(2, 2)), MAGENTA)
		# Which way it gets wrong, drawn on it: a double arrow on the swapped axis.
		var axis := Vector2(6, 0) if i == 0 else Vector2(0, 6)
		if not locked[i]:
			draw_line(g + Vector2(0, -18) - axis, g + Vector2(0, -18) + axis, Color(MAGENTA, 0.9), 1.0)
			for s: float in [-1.0, 1.0]:
				var tip: Vector2 = g + Vector2(0, -18) + axis * s
				var back: Vector2 = axis.normalized() * -2.0 * s
				var side: Vector2 = Vector2(axis.y, axis.x).normalized() * 2.0
				draw_line(tip, tip + back + side, Color(MAGENTA, 0.9), 1.0)
				draw_line(tip, tip + back - side, Color(MAGENTA, 0.9), 1.0)
	# Which way each guard is about to step, for the way she is walking now.
	for i in 2:
		if _intent[i] != Vector2.ZERO:
			var from := guards[i] + _intent[i] * 9.0
			var tip := from + _intent[i] * 8.0
			var side := Vector2(-_intent[i].y, _intent[i].x) * 3.0
			draw_line(from, tip, Color(WIRE, 0.9), 1.5)
			draw_line(tip, tip - _intent[i] * 3.5 + side, Color(WIRE, 0.9), 1.5)
			draw_line(tip, tip - _intent[i] * 3.5 - side, Color(WIRE, 0.9), 1.5)
	if is_open() and not page_found():
		draw_rect(Rect2(LOCKER_POS + Vector2(-18, -16), Vector2(36, 14)).grow(1), Color(WIRE, 0.9), false, 1.0)
