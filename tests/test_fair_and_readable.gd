extends "res://tests/test_case.gd"
## Milestone M1 of the improvement prompt (2026-11-10): the purge's two
## modes, the checkpoint before the system menu, the menu's safe first
## press, the cut room's help, and the smallest text.


# --- A4: the purge, Kind and Full ---------------------------------------------------

func _a_played_save() -> void:
	var m := memory()
	m.begin_session()
	m.record_win("escape")
	m.begin_session()
	m.found_pip = true
	m.fragments.append("controller")
	Relationships.add("tobben.fireworks_lit")
	m.festival_seen = true
	m.festival_choice = "lit"
	m.save_memory()


func test_a_kind_purge_keeps_the_records_and_nothing_else() -> void:
	_a_played_save()
	var m := memory()
	m.wipe_kind()
	check("escape" in m.endings_seen, "the ending she saw is still in the Records")
	check(Story.secrets().any(func(s: Array) -> bool: return s[0] == "Pip" and s[2]), "a secret she found is still found")
	check(Story.secrets().any(func(s: Array) -> bool: return s[0] == "Three years late" and s[2]), "and so is one that came from an event")
	check(not m.found_pip, "but Pip is not with her: the save started over")
	check(m.fragments.is_empty(), "her memories are gone")
	check(not m.has_event("tobben.fireworks_lit"), "the people start over")
	check_eq(m.purge, 0, "and the purge is back to nothing")
	check(m.festival_seen, "she isn't made to replay the festival")
	m.save_memory()
	m.load_memory()
	check("Pip" in m.kept_secrets, "the kept secrets are in the save")


func test_a_full_purge_forgets_the_records_too() -> void:
	_a_played_save()
	var m := memory()
	m.wipe()
	check(m.endings_seen.is_empty(), "no endings")
	check(not Story.secrets().any(func(s: Array) -> bool: return s[2]), "no secrets")
	check(m.kept_secrets.is_empty(), "nothing kept")


func test_kind_is_the_default_and_the_question_says_what_is_kept() -> void:
	check_eq(settings().purge_mode, 0, "Kind unless the player chooses Full")
	check("kept" in Story.PURGED_CONFIRM_KIND, "the Kind question names what is kept")
	check("forgotten" in Story.PURGED_CONFIRM, "the Full question names what is lost")


# --- A4: the checkpoint before the system menu -------------------------------------

func test_a_death_in_the_menu_wakes_her_at_slot_two_not_in_the_room() -> void:
	var m := memory()
	m.knows_truth = true
	m.sessions = 1
	m.begin_session()
	for id: String in ["wren", "mira", "tobben"]:
		m.fray(id, "archive")
	m.record_quit()
	var w := await start_session()
	w.debug("slot2")
	await wait_until(func() -> bool: return w.area.area_id == "edge" and not w._transitioning, 3.0, "at the Edge")
	w._leave_for_console()
	await wait_until(func() -> bool: return w.area.area_id == "sysmenu" and not w._transitioning, 6.0, "in the menu")
	check_eq(m.anchor.get("id", ""), "edge:slot", "stepping through set the checkpoint")
	check(World.anchor_valid(), "and it is a place the game knows")
	check_eq(World.anchor_start("death"), ["edge", "slot"], "a death starts the next session at Slot 2")
	check_eq(World.anchor_start("quit"), [], "a quit still starts in the room: the checkpoint is for failure")
	check("slot 2" in str(World.ANCHOR_WAKES["edge:slot"]), "the death card can say where she'll wake")
	m.record_win("out")
	check(m.anchor.is_empty(), "an ending clears it")


# --- A8: the menu's first press is a lesson ---------------------------------------

func _menu() -> Node:
	var w := await start_session()
	await go_to(w, "sysmenu", "slot")
	return w


func test_the_frame_waits_until_she_has_left_a_tile() -> void:
	var w := await _menu()
	var a: SystemMenu = w.area
	for i in 40:
		a.area_process(0.25)
	check_eq(a.phase, SystemMenu.Phase.GRACE, "ten seconds standing where she arrived: it still hasn't looked")
	check(not a.first_aimed, "the first press hasn't been aimed")


func test_the_first_press_lands_where_she_was() -> void:
	var w := await _menu()
	var a: SystemMenu = w.area
	a.area_process(SystemMenu.GRACE + 0.1)
	var home := SystemMenu.nearest_tile(w.player.global_position)
	w.player.global_position = SystemMenu.tile_rect(2).get_center()
	a.area_process(0.05)
	a.area_process(0.05)
	check(a.first_aimed, "once she steps off, it aims")
	check_eq(a.target, home, "at the tile she just left")
	check(a.target != SystemMenu.nearest_tile(w.player.global_position), "which is not the one she is on")
	a.left = 0.0
	a.area_process(0.016)
	a.left = 0.0
	a.area_process(0.016)
	check_eq(w.ending, "", "so the first DELETE of a visit hits nobody")


## A plain player: walk to the next pad, stand still, step across the
## nearest gutter while DELETE is on her tile, come back.
func test_a_careful_player_takes_all_three_files_and_reaches_the_link() -> void:
	var w := await _menu()
	var a: SystemMenu = w.area
	var speed := 90.0
	var dt := 0.05
	var t := 0.0
	while t < 120.0 and w.ending == "" and not a.link.open:
		t += dt
		var pos: Vector2 = w.player.global_position
		var goal := a.guide_point()
		var mine := SystemMenu.nearest_tile(pos)
		var want := goal
		# Seconds until DELETE lands on the tile it has chosen, and how long
		# she needs to be nearer the next tile along the row.
		var lands := INF
		if a.phase == SystemMenu.Phase.CONFIRM:
			lands = a.left
		elif a.phase == SystemMenu.Phase.BLINK:
			lands = a.left + a.confirm_time()
		var other := mine + (1 if mine % SystemMenu.COLS < SystemMenu.COLS - 1 else -1)
		var r := SystemMenu.tile_rect(mine)
		var edge := r.end.x if other > mine else r.position.x
		var escape := (absf(edge - pos.x) + SystemMenu.GAP.x * 0.5 + 3.0) / speed
		if a.target == mine and lands <= escape + 0.2:
			want = Vector2(SystemMenu.tile_rect(other).get_center().x, pos.y)
		elif a.target >= 0 and a.target == SystemMenu.nearest_tile(goal) and mine != a.target and lands < 1.5:
			want = pos  # wait beside it until the press has landed
		var step: Vector2 = (want - pos).limit_length(speed * dt)
		w.player.global_position = pos + step
		w.player.velocity = step / dt
		a.area_process(dt)
	check_eq(w.ending, "", "she was never deleted")
	check(a.link.open, "and the link is open after %.0f s (files: %s)" % [t, a.taken])


func test_the_whole_cycle_leaves_time_to_take_a_file_even_at_its_quickest() -> void:
	var a := SystemMenu.new()
	a.taken.assign(["saves", "settings"])  # the third file: the quickest it gets before the link
	var cycle := SystemMenu.REST + a.telegraph_time() + a.confirm_time()
	var back := (SystemMenu.TILE.x * 0.5 + SystemMenu.GAP.x) / 90.0  # from across the gutter to the pad
	check(cycle - back - SystemMenu.TAKE >= 0.5, "half a second to spare on the third file (%.2f s)" % (cycle - back - SystemMenu.TAKE))
	a.free()


# --- A7: the cut room's help -------------------------------------------------------

func test_a_guard_nearly_lined_up_with_a_notch_is_nudged_in() -> void:
	var cells := CutRoom.track(0)
	var beside := CutRoom.cell_centre(Vector2i(22, 9))
	var off := beside + Vector2(0, 7)  # straddling the row below: more than its slack
	check(not CutRoom._fits(off + Vector2(4, 0), cells), "off the row, the plain step doesn't fit")
	var near := beside + Vector2(0, 4)
	var moved := CutRoom.slide(Vector2(near.x, beside.y + 4.0), Vector2(4, 0), cells)
	check(moved.x > near.x, "within the snap distance it goes in")
	var far := CutRoom.slide(off + Vector2(0, 3), Vector2(4, 0), cells)
	check_eq(far.x, off.x, "further off than the snap, it doesn't")


func _room() -> Node:
	memory().met_archivist = true
	var w := await start_session()
	await go_to(w, "cutroom", "door")
	return w


func test_help_arrives_with_time_and_stops_when_solved() -> void:
	var w := await _room()
	var a: CutRoom = w.area
	check(not a.note.emphasis.call(), "at first the note is just a note")
	a._hints(CutRoom.HINT_NOTE + 1.0)
	check(a.note.emphasis.call(), "after a minute and a half it glows")
	check(not a._thought_said and a.lever == null, "nothing more yet")
	a._hints(CutRoom.HINT_THOUGHT - CutRoom.HINT_NOTE)
	check(a._thought_said, "after three minutes she thinks the idea aloud")
	a._hints(CutRoom.HINT_LEVER - CutRoom.HINT_THOUGHT)
	check(a.lever != null, "after six a lever appears")
	a.guards[0] = CutRoom.cell_centre(Vector2i(22, 6))
	a.locked[1] = true
	a.guards[1] = CutRoom.cell_centre(CutRoom.PLATE_B)
	check_eq(a.lever.lines_provider.call(), CutRoom.LEVER_LINES, "pulling it says what it did")
	check_eq(a.guards[0], CutRoom.cell_centre(CutRoom.START_A), "the unlocked guard is back at its start")
	check_eq(a.guards[1], CutRoom.cell_centre(CutRoom.PLATE_B), "a guard on its plate stays there")
	a.locked[0] = true
	var before := a.stuck
	a._hints(10.0)
	check_eq(a.stuck, before, "a solved room stops counting")


# --- C3: the smallest text ---------------------------------------------------------

const TEXT_FLOOR := 8
## Files written for the expansion: nothing in them may draw under the floor.
const STRICT := ["system_menu.gd", "cut_room.gd", "system_link.gd", "cut_door.gd", "keepsake.gd", "fireworks.gd"]
## Older draw sites under the floor, counted on 2026-11-10. This may only go
## down: enlarging one means lowering this number in the same commit.
const OLDER_UNDER_FLOOR := 23


func _sizes_under_floor() -> Array:
	var found: Array = []
	var stack := ["res://scripts"]
	var rx := RegEx.new()
	rx.compile("draw_(?:multiline_)?string\\(.*,\\s*(?:-1|[\\w.\\s*+\\-()]+),\\s*(\\d+)\\s*(?:,|\\))")
	while not stack.is_empty():
		var dir: String = stack.pop_back()
		for sub in DirAccess.get_directories_at(dir):
			stack.append(dir.path_join(sub))
		for f in DirAccess.get_files_at(dir):
			if not f.ends_with(".gd"):
				continue
			var n := 0
			for line in FileAccess.get_file_as_string(dir.path_join(f)).split("\n"):
				n += 1
				var m := rx.search(line)
				if m and int(m.get_string(1)) < TEXT_FLOOR and int(m.get_string(1)) > 1:
					found.append([f, n, int(m.get_string(1))])
	return found


func test_no_text_under_the_floor_in_the_expansion_and_no_more_elsewhere() -> void:
	var under := _sizes_under_floor()
	var strict := under.filter(func(e: Array) -> bool: return e[0] in STRICT)
	check(strict.is_empty(), "the expansion's files draw nothing under %d px: %s" % [TEXT_FLOOR, strict])
	var older := under.filter(func(e: Array) -> bool: return e[0] not in STRICT)
	check(older.size() <= OLDER_UNDER_FLOOR, "older small text may only shrink in number (%d, was %d): %s" % [older.size(), OLDER_UNDER_FLOOR, older])


# --- A6: after a reload, and the static at a late purge ---------------------------

func test_the_static_stops_getting_quicker_at_the_cap() -> void:
	check(Area.static_interval(4) < Area.static_interval(0), "it is quicker at purge 4 than at none")
	check_eq(Area.static_interval(5), Area.static_interval(4), "and no quicker at 5")
	check_eq(Area.static_interval(6), Area.static_interval(Area.STATIC_PURGE_CAP), "nor at 6")
	for purge in OwnerMemory.MAX_PURGE + 1:
		var rate := Area.static_burst(purge) / Area.static_interval(purge)
		check(rate <= Area.STATIC_MAX_RATE + 0.01, "purge %d: %.1f cells a second, never over the cap" % [purge, rate])
		check(rate * Erasure.CELL <= 45.0, "which is under half her walking speed (%.0f px/s)" % (rate * Erasure.CELL))


func test_the_static_waits_while_it_is_held() -> void:
	var w := await start_session()
	await go_to(w, "square", "house")
	var e: Erasure = w.area.erasure
	e.active = true
	e.seed_at(w.player.global_position + Vector2(60, 0))
	await wait(0.3)
	var before := e.cell_count()
	e.hold = 2.0
	await wait(1.0)
	check_eq(e.cell_count(), before, "held: not one cell in a second")
	check(e.hold > 0.0 and e.hold < 2.0, "and the hold counts down by itself")
	e.hold = 0.0
	await wait(1.2)
	check(e.cell_count() > before, "released: it grows again")


func test_a_reload_gives_two_seconds_and_shows_them() -> void:
	check(OwnerMoves.GRACE >= 2.0, "two seconds in which nothing can kill")
	var w := await start_session()
	await go_to(w, "square", "house")
	w.owner_moves._hold_threats(OwnerMoves.GRACE)
	check(w.area.erasure.hold >= OwnerMoves.GRACE - 0.1, "the static is held with Arin and the cursor")
	w.owner_moves._grace()
	var rings: Array = w.player.get_children().filter(func(c: Node) -> bool: return c is GraceRing)
	check_eq(rings.size(), 1, "a ring is drawn round her")
	await wait(0.5)
	check(rings[0].left < OwnerMoves.GRACE and rings[0].left > 0.0, "and it is closing")


func test_a_reload_takes_back_the_static_grown_since_the_autosave() -> void:
	var w := await start_session()
	await go_to(w, "square", "house")
	var e: Erasure = w.area.erasure
	e.seed_at(w.player.global_position + Vector2(120, 0))
	e._t += 30.0  # that cell is old: it was in the autosave
	var old := e.cell_count()
	e.seed_at(w.player.global_position + Vector2(40, 0))
	e.seed_at(w.player.global_position + Vector2(48, 0))
	check_eq(e.cell_count(), old + 2, "two cells grew since")
	check_eq(e.rewind(10.0), 2, "the reload takes exactly those back")
	check_eq(e.cell_count(), old, "and leaves what was already there")
	check(not e.is_void(w.player.global_position + Vector2(40, 0)), "the ground she is dragged back over is floor again")


func test_the_static_never_starts_beside_her() -> void:
	var w := await start_session()
	await go_to(w, "square", "house")
	var e: Erasure = w.area.erasure
	# Stand in a corner, where two edges are within reach, and seed many times.
	w.player.global_position = e.bounds.position + Vector2(10, 10)
	for i in 200:
		e.rng.seed = i
		e.seed_on_edge()
	check_eq(e.nearest_cell(w.player.global_position, Erasure.SEED_CLEARANCE - Erasure.CELL), Vector2.INF, "200 seeds, none within the clearance of where she stands")
	check(e.cell_count() > 20, "and it does still seed (%d cells)" % e.cell_count())


# --- A4: place checkpoints (the author's decision of 2026-11-11) ------------------

func test_nothing_done_earns_no_checkpoint() -> void:
	var w := await start_session()
	await go_to(w, "square", "house")
	check(memory().anchor.is_empty(), "walking out of the room with nothing found sets no checkpoint")
	check_eq(World.anchor_start("death"), [], "so a death there still wakes her in the room")


func test_getting_further_sets_a_checkpoint_at_the_next_door() -> void:
	var m := memory()
	var w := await start_session()
	m.fragments.append("controller")
	w.director.awareness = 40.0
	await go_to(w, "square", "house")
	check_eq(m.anchor.get("id", ""), World.CHECKPOINT, "one memory, one door: a checkpoint")
	check_eq([m.anchor.area, m.anchor.arrival], ["square", "house"], "at the door she came through")
	check(World.anchor_valid(), "a place the game knows")
	check_eq(World.anchor_start("death"), ["square", "house"], "a death wakes her there")
	check_eq(World.anchor_start("quit"), [], "a quit still starts in the room")
	check("square" in World.anchor_wake_text(), "the death card can say where: %s" % World.anchor_wake_text())
	var said: Array = (w.hud.history + w.hud._queue).map(func(h: Dictionary) -> String: return str(h.text))
	check(said.any(func(t: String) -> bool: return t.begins_with("CHECKPOINT")), "and the game says so when it is set")


func test_walking_back_and_forth_never_moves_it() -> void:
	var m := memory()
	var w := await start_session()
	m.fragments.append("controller")
	await go_to(w, "square", "house")
	await go_to(w, "archive", "west")
	check_eq(m.anchor.area, "square", "no further in the story: the checkpoint stays")
	m.met_archivist = true
	await go_to(w, "square", "east")
	check_eq([m.anchor.area, m.anchor.arrival], ["square", "east"], "further along: it moves to the door she just used")


func test_a_checkpoint_survives_the_save_and_a_bad_one_is_dropped() -> void:
	var m := memory()
	var w := await start_session()
	m.fragments.append("controller")
	w.director.awareness = 90.0
	await go_to(w, "square", "house")
	m.save_memory()
	m.load_memory()
	check_eq([m.anchor.get("area", ""), m.anchor.get("arrival", "")], ["square", "house"], "it is in the save")
	check(World.checkpoint_awareness(m.anchor) < OwnerDirector.HUNT, "she never wakes already hunted (%.0f kept as %.0f)" % [float(m.anchor.aw), World.checkpoint_awareness(m.anchor)])
	m.anchor["arrival"] = "nowhere"
	check(not World.anchor_valid(), "an arrival that doesn't exist is not a checkpoint")
	check_eq(World.anchor_start("death"), [], "and the room is used")
	check(m.anchor.is_empty(), "the bad one is dropped")


func test_she_wakes_at_the_checkpoint_after_a_death() -> void:
	var m := memory()
	var w := await start_session()
	m.fragments.append("controller")
	w.director.awareness = 30.0
	await go_to(w, "square", "house")
	var purge: int = m.purge
	m.record_death("square", Vector2(300, 200), "eraser")
	var w2 := await start_session()
	check_eq(w2.area.area_id, "square", "the next session opens in the square")
	check(w2.woke_at_anchor, "at the checkpoint")
	check(m.purge > purge, "the purge still counted the death (%d -> %d)" % [purge, m.purge])
	check(w2.director.awareness >= 29.0, "awareness is what it was there (%.0f)" % w2.director.awareness)


func test_an_ending_clears_the_checkpoint() -> void:
	var m := memory()
	var w := await start_session()
	m.fragments.append("controller")
	await go_to(w, "square", "house")
	m.record_win("escape")
	check(m.anchor.is_empty(), "an ending is a new start")


# --- a smaller HUD (improvement brief C4) ------------------------------------

func test_the_goal_is_one_row_until_asked_for() -> void:
	var w := await start_session()
	var goal := "Explore the village and ask who kept the fifth lantern burning, then follow the road east to the Archive before the light goes."
	w.hud.show_objective(goal, Progression.HINT_INVESTIGATE)
	await frames(3)
	var o: Label = w.hud._objective
	check(o.visible, "the goal shows when it changes")
	check(o.get_line_count() == 1, "as one row (%d)" % o.get_line_count())
	check(o.size.x <= Hud.OBJECTIVE_W + 0.5, "inside its band (%.0f)" % o.size.x)
	check(o.text.contains("…") and o.text.ends_with("[Q]"), "cut on a word, with the key that opens it (%s)" % o.text)
	check(not w.hud._objective_hint.visible, "the hint waits with the rest")
	check(w.hud.objective_has_more(), "and it knows there is more")
	var ev := InputEventAction.new()
	ev.action = "goal"
	ev.pressed = true
	Input.parse_input_event(ev)
	await frames(3)
	check(w.hud.is_objective_expanded(), "the goal key opens it")
	check(o.text == "· " + goal, "every word of it")
	check(w.hud._objective_hint.visible and w.hud._objective_hint.text == Progression.HINT_INVESTIGATE, "with the hint under it")
	check(o.position.y + o.size.y + w.hud._objective_hint.size.y <= 360.0 - Hud.SAFE.y + 1.0, "still on screen")
	# A short goal with nothing under it needs no key.
	w.hud.show_objective("Find the well.")
	await frames(2)
	check_eq(o.text, "· Find the well.", "a short goal is shown whole")
	check(not w.hud.objective_has_more(), "with nothing more behind it")


func test_the_goal_key_has_a_touch_button_and_a_how_to_play_row() -> void:
	check(TouchControls.BUTTONS.has("goal") and "goal" in TouchControls.BUTTONS.goal.actions, "a ? button on touch")
	var p: Dictionary = TouchControls.BUTTONS.pause
	var g: Dictionary = TouchControls.BUTTONS.goal
	check(p.center.distance_to(g.center) >= p.radius + g.radius + 6.0, "clear of the pause button")
	check(InputMap.has_action("goal"), "the action exists")
	var rows := HowToPlayPanel.controls()
	var found := false
	for r in rows:
		found = found or r[0] == "Goal"
	check(found, "and How to Play names it")


func test_the_console_steps_back_after_four_quiet_seconds() -> void:
	# A HUD of its own: in a session the world keeps talking.
	var hud := Hud.new()
	tree.root.add_child(hud)
	await frames(2)
	hud.say("(one line, then quiet.)", "self")
	await wait_until(func() -> bool: return hud._console.get_child_count() > 0 and not hud.is_console_busy() and hud._pause <= 0.0, 20.0, "the line is typed and read")
	check(hud._console_box.visible and hud._console_box.modulate.a > 0.95, "it stays while it is being read")
	await wait(Hud.CONSOLE_FADE - 0.6)
	check(hud._console_box.visible and hud._console_box.modulate.a > 0.95, "and for four seconds after")
	await wait(0.6 + Hud.CONSOLE_FADE_TIME + 0.4)
	check(not hud._console_box.visible, "then it is gone")
	check_eq(hud._console.get_child_count(), 0, "lines and all")
	check(hud.console_history.has("(one line, then quiet.)"), "the History keeps it")
	hud.say("(and a new one.)", "self")
	await wait_until(func() -> bool: return hud._console.get_child_count() > 0, 10.0, "a new line")
	await frames(2)
	check(hud._console_box.visible and hud._console_box.modulate.a > 0.95, "a new line brings it straight back")
	hud.queue_free()
	await frames(2)


## The share of the 640 x 360 screen the HUD draws on: boxes with a backing
## count whole, bare labels count as their words (a label's own rect is
## mostly empty air).
func _hud_share(hud: Hud) -> float:
	var area := 0.0
	for c: Control in [hud._slot, hud._save_mark, hud._meter, hud._status, hud._objective, hud._objective_hint, hud._console_box, hud._prompt, hud._glitch_prompt, hud._tip, hud._warning]:
		if not c.is_visible_in_tree() or c.modulate.a <= 0.05:
			continue
		var size := c.get_global_rect().size
		if c is Label:
			var l := c as Label
			if l.text == "":
				continue
			if not l.has_theme_stylebox_override("normal"):
				var words := l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
				size = Vector2(minf(words, size.x), l.get_line_count() * l.get_line_height())
		area += size.x * size.y
		if OS.get_environment("HUD_PARTS") != "":
			print("   part %s %s" % [str(size), (c as Label).text.left(30) if c is Label else c.name])
	return area / (640.0 * 360.0)


func test_ordinary_play_leaves_four_fifths_of_the_screen_to_the_world() -> void:
	var w := await start_session()
	await go_to(w, "square", "house")
	# The busiest ordinary moment: a full console, a new goal, a prompt.
	for i in Hud.MAX_LINES:
		w.hud.say("(a thought long enough to run most of the way across the console box.)", "self")
	w.hud.show_objective("Explore the village and ask who kept the fifth lantern burning, then follow the road east.", Progression.HINT_INVESTIGATE)
	await wait_until(func() -> bool: return w.hud._console.get_child_count() >= Hud.MAX_LINES - 1, 60.0, "a full console")
	await frames(3)
	var busy := _hud_share(w.hud)
	check(busy <= 0.2, "at its busiest the HUD takes %.0f%% of the screen (at most 20)" % (busy * 100.0))
	print("HUD SHARE  busiest %.1f%%" % (busy * 100.0))
	# ...and with the whole goal open on top of that.
	w.hud.expand_objective()
	await frames(3)
	var open := _hud_share(w.hud)
	check(open <= 0.25, "with the whole goal open, %.0f%% (at most 25, and only while it is read)" % (open * 100.0))
	print("HUD SHARE  goal open %.1f%%" % (open * 100.0))


# --- the save mark (improvement brief D4) ------------------------------------

func test_saved_is_only_said_once_the_copy_is_confirmed() -> void:
	var w := await start_session()
	var landed := [false, false]  # [done, late]
	SaveSync.reset()
	SaveSync.probe = func(_serial: int) -> Dictionary: return {"done": landed[0], "late": landed[1]}
	OwnerMemory.save_memory()
	await wait(0.4)
	check_eq(SaveSync.state(), SaveSync.SAVING, "written, not yet confirmed")
	check_eq(w.hud.save_mark_text(), "saving...", "the HUD says saving")
	check(SaveSync.pending(), "and the save counts as pending (the leave guard)")
	await wait(1.0)
	check_eq(w.hud.save_mark_text(), "saving...", "for as long as it takes: never 'saved' early")
	landed[1] = true
	await wait(0.6)
	check(w.hud.save_mark_text().begins_with("not saved yet"), "a slow one says so (%s)" % w.hud.save_mark_text())
	landed[0] = true
	await wait(0.6)
	check_eq(w.hud.save_mark_text(), "saved", "confirmed: saved")
	check(not SaveSync.pending(), "nothing pending")
	await wait(Hud.SAVE_MARK_HOLD + 0.3)
	check_eq(w.hud.save_mark_text(), "", "and the mark goes")
	# A second write while the first is unconfirmed: only the newest counts.
	landed[0] = false
	landed[1] = false
	OwnerMemory.save_memory()
	OwnerMemory.save_memory()
	await wait(0.4)
	check_eq(w.hud.save_mark_text(), "saving...", "a new write is saving again")
	SaveSync.reset()
	await wait(0.4)
	check_eq(w.hud.save_mark_text(), "", "desktop builds show no mark")


func test_a_failed_write_never_starts_a_saved_mark() -> void:
	await start_session()
	SaveSync.reset()
	SaveSync.probe = func(_serial: int) -> Dictionary: return {"done": true}
	SafeFile.fail_at = "open"
	OwnerMemory.save_memory()
	SafeFile.fail_at = ""
	check_eq(SaveSync.serial, 0, "nothing was written, nothing to confirm")
	check_eq(SaveSync.state(), SaveSync.IDLE, "so no mark at all (NOT SAVED is said by the world)")
	OwnerMemory.save_memory()
	SaveSync.reset()


# --- a rule's first use is safe (improvement brief D2) -----------------------

func test_tips_only_name_controls() -> void:
	check_eq(Tutorial.TIPS.keys(), ["move", "interact", "crack", "glitch"], "four tips, each for a control")
	for id in Tutorial.TIPS:
		var body: String = Tutorial.TIPS[id][1]
		check(body.contains("{move}") or body.contains("{interact}"), "%s names its control" % id)
		check(body.length() <= 80, "%s is one short line (%d)" % [id, body.length()])


func test_the_first_touch_sweep_and_click_do_not_kill() -> void:
	for reason in World.SPARED:
		settings().tutorial_tips = true
		settings().tips_seen.clear()
		var w := await start_session()
		await go_to(w, "square", "house")
		var door: Vector2 = w.area.entry_point(w.area.arrival)
		w.player.global_position = door + Vector2(120, 40)
		w.kill("overwritten", reason)
		await frames(2)
		check_eq(w.ending, "", "%s: the first one ever does not kill" % reason)
		check(w.player.global_position.distance_to(door) < 2.0, "%s: she is back at the door she came in by" % reason)
		check_eq(w.hud.warning_text(), World.SPARED[reason], "%s: and says what happened" % reason)
		w.kill("overwritten", reason)
		check_eq(w.ending, "", "%s: two safe seconds follow" % reason)
		await wait(World.SPARE_GRACE + 0.2)
		w.kill("overwritten", reason)
		check_eq(w.ending, "death", "%s: the second one does" % reason)
		await wait_for_new_session(w)
	# Tips off (a returning player): no free pass.
	settings().tutorial_tips = false
	var w2 := await start_session()
	w2.kill("overwritten", "arin")
	check_eq(w2.ending, "death", "tips off: the rule applies from the start")
	await wait_for_new_session(w2)


func test_other_deaths_are_never_spared() -> void:
	settings().tutorial_tips = true
	settings().tips_seen.clear()
	var w := await start_session()
	w.kill("erased", "eraser")
	check_eq(w.ending, "death", "the static is not a first-use rule")
	await wait_for_new_session(w)
	settings().tutorial_tips = false


func test_the_first_chime_gives_twice_the_time() -> void:
	settings().tutorial_tips = true
	settings().tips_seen.clear()
	var w := await start_session()
	await go_to(w, "house", "front")
	w.area.next_visit = ArinsHouse.CHIME_LEAD + 0.1
	await wait_until(func() -> bool: return w.area._chimed, 3.0, "the chime")
	check(w.area.next_visit > ArinsHouse.CHIME_LEAD * 1.8, "first ever: %.1f s to find a closet" % w.area.next_visit)
	check(not FirstUse.fresh("house"), "used up")
	settings().tutorial_tips = false
