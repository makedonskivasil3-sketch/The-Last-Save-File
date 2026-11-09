extends "res://tests/test_case.gd"
## The cut room and the Archivist's last line
## (docs/production/EXPANSION_2026-11-09.md §3).

const MOVES: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]


func _met_archivist() -> Node:
	var m := memory()
	m.met_archivist = true
	var w := await start_session()
	w.flags["pointer"] = true
	Relationships.add("archivist.pointer")
	Relationships.add("archivist.introduced")
	return w


## Fewest lattice steps of Rue's that walk guard `i` from `from` onto its
## plate, with her starting at `rue` (-1: none). Also returns where she ends.
func _solve(i: int, rue: Vector2i, from: Vector2i) -> Array:
	var pen := CutRoom.pen_cells()
	var cells := CutRoom.track(i)
	var goal := CutRoom.plate(i)
	var start := [rue, from]
	var seen := {start: 0}
	var queue: Array = [start]
	var head := 0
	while head < queue.size():
		var s: Array = queue[head]
		head += 1
		if s[1] == goal:
			return [seen[s], s[0]]
		for mv in MOVES:
			var nr: Vector2i = s[0] + mv
			if not pen.has(nr):
				continue
			var gd := Vector2i(-mv.x, mv.y) if i == 0 else Vector2i(mv.x, -mv.y)
			var ng: Vector2i = s[1] + gd
			if not cells.has(ng):
				ng = s[1]
			var t := [nr, ng]
			if not seen.has(t):
				seen[t] = int(seen[s]) + 1
				queue.append(t)
	return [-1, rue]


func test_the_room_can_be_solved_and_not_by_walking_straight() -> void:
	var rue := CutRoom.cell_of(CutRoom.DOOR_ENTRY)
	var a := _solve(0, rue, CutRoom.START_A)
	check(int(a[0]) > 0, "placeholder_01 can be walked onto its plate")
	var b := _solve(1, a[1], CutRoom.START_B)
	check(int(b[0]) > 0, "then placeholder_02 onto its own")
	var straight_a := absi(CutRoom.START_A.x - CutRoom.PLATE_A.x) + absi(CutRoom.START_A.y - CutRoom.PLATE_A.y)
	check(int(a[0]) > straight_a + 6, "the track is longer than her pen: it needs the notches (%d steps for %d cells)" % [a[0], straight_a])
	check(straight_a > CutRoom.PEN.size.y, "one run-up is not enough")


func test_each_guard_gets_one_axis_wrong() -> void:
	check_eq(CutRoom.mirrored(0, Vector2(3, 2)), Vector2(-3, 2), "the first swaps left and right")
	check_eq(CutRoom.mirrored(1, Vector2(3, 2)), Vector2(3, -2), "the second swaps up and down")


func test_a_guard_stays_on_its_track_and_slides_along_it() -> void:
	var cells := CutRoom.track(0)
	var at := CutRoom.cell_centre(CutRoom.START_A)
	check_eq(CutRoom.slide(at, Vector2(4, 0), cells), at, "sideways off the track: it doesn't move")
	check_eq(CutRoom.slide(at, Vector2(4, -4), cells), at + Vector2(0, -4), "a diagonal keeps the part that fits")
	check_eq(CutRoom.slide(at, Vector2(0, 6), cells), at, "nor past the end of the track")


func test_a_notch_holds_a_guard_while_she_steps_back() -> void:
	var cells := CutRoom.track(0)
	var in_notch := CutRoom.cell_centre(CutRoom.NOTCH_A[1])
	check_eq(CutRoom.slide(in_notch, Vector2(0, 16), cells), in_notch, "it can't go down out of the notch")
	check(CutRoom.slide(in_notch, Vector2(-16, 0), cells) != in_notch, "only back out sideways")


func test_the_door_appears_once_she_has_met_him() -> void:
	var w := await start_session()
	await go_to(w, "archive", "west")
	check(not w.area.cut_door.can_interact(), "before the Archivist: just a patch of wall")
	var w2 := await _met_archivist()
	await go_to(w2, "archive", "west")
	check(w2.area.cut_door.can_interact(), "after: a door with no texture")
	w2.area.cut_door.interact()
	await wait_until(func() -> bool: return w2.area.area_id == "cutroom" and not w2._transitioning, 5.0, "going through")
	check(w2.area.goal_text() == CutRoom.GOAL, "the room says what to do")
	check(memory().has_event("archivist.cut_room"), "and going in is remembered")
	check(w2.area.awareness_rate < 0.0, "the owner can't see in")


func test_walking_moves_the_guards_and_plates_open_the_locker() -> void:
	var w := await _met_archivist()
	await go_to(w, "cutroom", "door")
	var a: CutRoom = w.area
	var before := a.guards[0]
	a.step_guards(Vector2(0, -4))
	check_eq(a.guards[0], before + Vector2(0, -4), "placeholder_01 walks up with her")
	check_eq(a.locker.lines_provider.call(), CutRoom.LOCKER_SHUT, "the locker is shut")
	check(not a.is_open(), "nothing is standing on a plate")
	a.guards[0] = CutRoom.cell_centre(CutRoom.PLATE_A) + Vector2(0, 3)
	a.step_guards(Vector2(0, -1))
	check(a.locked[0], "a guard that reaches its plate stays")
	check_eq(a.goal_text(), CutRoom.GOAL_ONE, "the goal says one is done")
	var held := a.guards[0]
	a.step_guards(Vector2(0, 5))
	check_eq(a.guards[0], held, "and stops copying her")
	a.guards[1] = CutRoom.cell_centre(CutRoom.PLATE_B) + Vector2(-3, 0)
	a.step_guards(Vector2(1, 0))
	check(a.is_open(), "both plates: the locker opens")
	check_eq(a.locker.lines_provider.call(), CutRoom.PAGE, "and the page is inside")


func test_reading_the_page_to_the_end_is_what_finds_it() -> void:
	var w := await _met_archivist()
	await go_to(w, "cutroom", "door")
	var a: CutRoom = w.area
	a.locked = [true, true] as Array[bool]
	await interact_with(w, a.locker, Vector2(0, 14))
	check(w.hud.is_dialogue_open(), "the page opens")
	check(not CutRoom.page_found(), "not found until it's read")
	await finish_dialogue(w)
	await frames(3)
	check(CutRoom.page_found(), "read to its last line: found")
	check_eq(a.goal_text(), CutRoom.GOAL_DONE, "and the goal sends her back to him")


func _bring_page(w: Node) -> void:
	memory().discover_place("cutroom")
	Relationships.add("archivist.cut_room")
	Relationships.add("archivist.page_found")
	await go_to(w, "archive", "west")


func test_he_reads_his_page_and_she_can_write_his_last_line() -> void:
	var w := await _met_archivist()
	await _bring_page(w)
	var a: ArchiveArea = w.area
	await interact_with(w, a.archivist, Vector2(0, 16))
	check(w.hud.is_dialogue_open(), "he reads it")
	await finish_dialogue(w)
	await wait_until(func() -> bool: return w.hud.is_choosing(), 3.0, "the blank line")
	check(memory().has_event("archivist.page_read"), "he has read it")
	w.hud._chosen.emit(0)
	await frames(4)
	check(memory().has_event("archivist.line_written"), "she wrote him one")
	check(ArchiveArea.line_decided(), "it is settled")
	check(not ArchiveArea.archivist_at_window(), "he is still at his desk this session")
	check(Story.secrets().any(func(s: Array) -> bool: return s[0] == "A last line" and s[2]), "and it is one of the secrets")


func test_she_can_leave_it_for_him_and_he_walks_next_session() -> void:
	var w := await _met_archivist()
	await _bring_page(w)
	var a: ArchiveArea = w.area
	await interact_with(w, a.archivist, Vector2(0, 16))
	await finish_dialogue(w)
	await wait_until(func() -> bool: return w.hud.is_choosing(), 3.0, "the blank line")
	w.hud._chosen.emit(1)
	await frames(4)
	check(memory().has_event("archivist.line_left"), "she left it for him")
	# The next session: he has left the desk.
	memory().record_quit()
	var w2 := await start_session()
	w2.flags["pointer"] = true
	await go_to(w2, "archive", "west")
	var b: ArchiveArea = w2.area
	check(ArchiveArea.archivist_at_window(), "a session later he has a reason to leave the desk")
	check_eq(b.archivist.position, ArchiveArea.WINDOW_SPOT, "he is at the window")
	var told: Dictionary = b._archivist_lines()
	check_eq(told.lines[0], ArchiveArea.ARCHIVIST_WALKED[0], "and says so")
	check(ArchiveArea.ARCHIVIST_OWN_LINE in told.lines, "he wrote his own last line")
	check("archivist.walked" in told.commit, "heard to the end, it is remembered")
	Relationships.add("archivist.walked")
	check(Story.epilogue("escape", 0, false).any(func(l: String) -> bool: return "eleven steps" in l), "the epilogue remembers where he stands")
	check(not Story.epilogue("out", 0, false).any(func(l: String) -> bool: return "eleven steps" in l), "but not after she took everyone")
