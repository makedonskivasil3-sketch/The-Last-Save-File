extends "res://tests/test_case.gd"
## The virus route (docs/DARK_TRUTH_DESIGN.md §3, built 2026-11-09): what
## Rue keeps of other people is counted, the save flinches, Slot 2 offers
## the console, and the system menu is where the seventh ending is decided.


func _choices(w: Node) -> Array:
	var out: Array = []
	for b in w.hud._choice_list.get_children():
		out.append(b.text)
	return out


## A Rue who knows what she is and wears `who`'s pieces, in an open session.
func _consumed_rue(who: Array) -> void:
	var m := memory()
	m.knows_truth = true
	m.sessions = 1
	m.begin_session()
	for id: String in who:
		m.fray(id, "archive")
	m.record_quit()


func _at_slot() -> Node:
	var w := await start_session()
	w.debug("slot2")
	await wait_until(func() -> bool: return w.area.area_id == "edge" and not w._transitioning, 3.0, "at the Edge")
	w.flags["seen_by_arin"] = true
	return w


func _in_menu() -> Node:
	var w := await start_session()
	await go_to(w, "sysmenu", "slot")
	return w


func _finish(w: Node) -> void:
	for i in 60:
		if w._win_card_shown:
			return
		await press("interact")
		await wait(0.2)


func test_taking_counts_and_giving_back_uncounts() -> void:
	var m := memory()
	m.begin_session()
	m.fray("wren", "archive")
	m.fray("mira", "archive")
	check_eq(m.consumed, 2, "two pieces taken")
	m.fray("wren", "archive")
	check_eq(m.consumed, 2, "the same piece twice is still one piece")
	m.return_piece("wren")
	check_eq(m.consumed, 1, "a piece given back counts against it")
	m.note_restored("tobben")
	check_eq(m.consumed, 0, "so does bringing someone back")
	m.note_restored("tobben")
	check_eq(m.consumed, 0, "never below nothing")
	m.fray("tobben", "archive")
	m.save_memory()
	m.load_memory()
	check_eq(m.consumed, 1, "it is in the save")


func test_a_message_clears_it_and_an_overwrite_adds_to_it() -> void:
	var m := memory()
	m.begin_session()
	m.fray("wren", "archive")
	m.record_win("overwrite")
	check_eq(m.consumed, 2, "taking his save is taking, too")
	m.begin_session()
	m.record_win("message")
	check_eq(m.consumed, 0, "the message gives everything back")


func test_an_old_save_counts_what_she_already_holds() -> void:
	var m := memory()
	m.begin_session()
	m.fray("wren", "archive")
	m.fray("mira", "archive")
	m.consumed = 0
	m.save_memory()
	var text := FileAccess.get_file_as_string(m._path)
	var data: Dictionary = JSON.parse_string(text)
	data.erase("consumed")
	var f := FileAccess.open(m._path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	m.load_memory()
	check_eq(m.consumed, 2, "a save from before the counter starts from the pieces she wears")


func test_slot_two_does_not_offer_the_console_to_an_ordinary_rue() -> void:
	var w := await _at_slot()
	check(not w.out_offered(), "nothing taken: no console")
	w.reach_slot2()
	await until_choosing(w)
	check(Story.SLOT2_OUT not in _choices(w), "the option isn't there")


func test_two_pieces_are_not_enough() -> void:
	_consumed_rue(["wren", "mira"])
	var w := await _at_slot()
	check(not w.out_offered(), "two pieces: the tone shifts, the console stays shut")


func test_slot_two_offers_the_console_to_a_rue_made_of_others() -> void:
	_consumed_rue(["wren", "mira", "tobben"])
	var w := await _at_slot()
	check(w.out_offered(), "three pieces, knowing what she is")
	w.reach_slot2()
	await until_choosing(w)
	var options := _choices(w)
	check(Story.SLOT2_OUT in options, "Slot 2 offers the console (%s)" % [options])
	w.hud._chosen.emit(options.find(Story.SLOT2_OUT))
	await wait_until(func() -> bool: return w.area.area_id == "sysmenu" and not w._transitioning, 6.0, "stepping through into the system menu")
	check_eq(w.ending, "", "it isn't an ending yet")
	check(not w.player.frozen, "and she can move")
	check_eq(w.area.shields.size(), 3, "she arrives wearing three pieces")


func test_the_frame_blinks_first_and_misses_whoever_stepped_away() -> void:
	var w := await _in_menu()
	var a: SystemMenu = w.area
	check_eq(a.phase, SystemMenu.Phase.GRACE, "it doesn't look for her the moment she arrives")
	a.first_aimed = true  # past the first, harmless press (test_fair_and_readable covers that one)
	w.player.global_position = SystemMenu.tile_rect(1).get_center()
	a.left = 0.0
	a.area_process(0.016)
	check_eq(a.phase, SystemMenu.Phase.BLINK, "it blinks first")
	check_eq(a.target, 1, "on the tile she is nearest")
	check(a.left >= SystemMenu.MIN_TELEGRAPH, "for at least the fairness floor (%.2f s)" % a.left)
	a.left = 0.0
	a.area_process(0.016)
	check_eq(a.phase, SystemMenu.Phase.CONFIRM, "then DELETE fills")
	w.player.global_position = SystemMenu.tile_rect(5).get_center()
	a.left = 0.0
	a.area_process(0.016)
	check_eq(w.ending, "", "she stepped to another tile: it deleted nothing")
	check_eq(a.phase, SystemMenu.Phase.REST, "and it rests before it looks again")


func test_delete_on_her_tile_kills_a_rue_wearing_nothing() -> void:
	var w := await _in_menu()
	var a: SystemMenu = w.area
	check(a.shields.is_empty(), "nothing worn")
	a.first_aimed = true
	w.player.global_position = SystemMenu.tile_rect(2).get_center()
	a.left = 0.0
	a.area_process(0.016)
	a.left = 0.0
	a.area_process(0.016)
	a.left = 0.0
	a.area_process(0.016)
	check_eq(w.ending, "death", "DELETE took her")
	check_eq(w.last_death, "select", "and the card can say how")
	check(Story.DEATHS.has("select"), "with advice for next time")


func test_the_pieces_she_wears_take_the_first_presses() -> void:
	_consumed_rue(["wren", "tobben"])
	var w := await _in_menu()
	var a: SystemMenu = w.area
	check_eq(a.shields.size(), 2, "two pieces worn")
	a.first_aimed = true
	w.player.global_position = SystemMenu.tile_rect(0).get_center()
	for press_n in 2:
		for step in 3:
			a.left = 0.0
			a.area_process(0.016)
		check_eq(w.ending, "", "press %d was taken by a piece" % (press_n + 1))
	check(a.shields.is_empty(), "both are spent")
	for step in 3:
		a.left = 0.0
		a.area_process(0.016)
	check_eq(w.ending, "death", "the third press is hers")


func test_a_pause_holds_the_frame() -> void:
	var w := await _in_menu()
	var a: SystemMenu = w.area
	a.left = 0.5
	a.set_owner_paused(true)
	a.area_process(1.0)
	check_eq(a.left, 0.5, "nothing counts down while the owner's world is paused")
	a.set_owner_paused(false)
	a.area_process(0.1)
	check(a.left < 0.5, "and it resumes")


func test_standing_still_on_a_pad_takes_the_file_and_quickens_the_frame() -> void:
	var w := await _in_menu()
	var a: SystemMenu = w.area
	a.set_owner_paused(true)  # the frame held: this is about the files
	var slow := a.telegraph_time()
	w.player.global_position = SystemMenu.pad("saves")
	w.player.velocity = Vector2.ZERO
	a.area_process(SystemMenu.TAKE * 0.5)
	check(a.taken.is_empty(), "half the time: not yet")
	a.area_process(SystemMenu.TAKE * 0.6)
	check_eq(a.taken, ["saves"] as Array[String], "the file is taken")
	check(a.telegraph_time() < slow, "and the frame is quicker")
	check(not a.link.open, "one file doesn't open the link")
	check_eq(a.link.interact(), Story.OUT_LINK_SHUT, "the shut link says why")
	for id: String in ["settings", "users"]:
		w.player.global_position = SystemMenu.pad(id)
		a.area_process(0.01)
		a.area_process(SystemMenu.TAKE + 0.1)
	check(a.link.open, "three files open the link")
	check(a.telegraph_time() >= SystemMenu.MIN_TELEGRAPH and a.confirm_time() >= SystemMenu.MIN_CONFIRM, "never quicker than the floors")


func test_the_link_lets_her_turn_back() -> void:
	_consumed_rue(["wren", "mira", "tobben"])
	var w := await _in_menu()
	var a: SystemMenu = w.area
	a.link.open = true
	a.link.interact()
	await wait_until(func() -> bool: return w.hud.is_choosing(), 3.0, "the last question")
	check_eq(_choices(w), Story.OUT_CHOICES, "out, or not like this")
	w.hud._chosen.emit(1)
	await wait_until(func() -> bool: return w.area.area_id == "edge" and not w._transitioning, 6.0, "back at Slot 2")
	check_eq(w.ending, "", "turning back ends nothing")
	check_eq(memory().consumed, 3, "and gives nothing back by itself")


func test_going_out_is_the_seventh_ending() -> void:
	_consumed_rue(["wren", "mira", "tobben"])
	var w := await _in_menu()
	var a: SystemMenu = w.area
	a.link.open = true
	a.link.interact()
	await wait_until(func() -> bool: return w.hud.is_choosing(), 3.0, "the last question")
	w.hud._chosen.emit(0)
	await _finish(w)
	check_eq(memory().last_ending, "out", "she went out")
	check("out" in memory().endings_seen, "it is in the Records")
	check_eq(w.hud._overlay_title.text, Story.ENDING_TITLES["out"], "its own end card")
	var epilogue: Array = Story.epilogue("out", 0, true)
	for who: String in Story.SHED_TARGETS:
		check(Story.OUT_WEARING[who] in epilogue, "the epilogue shows %s's piece out there" % who)
	check(not epilogue.has(Story.EPILOGUE_PIP), "Pip didn't come")


func test_every_ending_is_complete_including_the_seventh() -> void:
	check_eq(Story.ENDINGS_RECORD.size(), 7, "seven endings in the Records")
	for e: Array in Story.ENDINGS_RECORD:
		var id: String = e[0]
		check(Story.ENDING_TITLES.has(id) and Story.ENDING_COLORS.has(id), "%s has a card" % id)
		check(Story.FINAL_EXCHANGE.has(id) and Story.TITLE_AFTER.has(id) and Story.ENDING_RETURN.has(id), "%s has an exchange, a title and a return" % id)
		check(Story.ending_text(id, 0) != "", "%s has end text" % id)
		check(not Story.epilogue(id, 0, false).is_empty(), "%s has an epilogue" % id)


func test_the_save_flinches_from_a_rue_made_of_others() -> void:
	_consumed_rue(["wren", "mira"])
	memory().meet("wren", "square")
	var w := await start_session()
	await go_to(w, "square", "house")
	var said: Array = (w.hud.history + w.hud._queue).map(func(h: Dictionary) -> String: return str(h.text))
	check(said.any(func(t: String) -> bool: return t == Story.TONE_OWNER), "the owner says who they're scared of now")
	check(w.flags.get("tone_said", false), "and Rue notices how they look at her")
