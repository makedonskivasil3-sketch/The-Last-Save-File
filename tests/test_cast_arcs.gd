extends "res://tests/test_case.gd"
## The expansion's cast arcs in existing places
## (docs/production/EXPANSION_2026-11-09.md §6): Tobben's fireworks.


func _choices(w: Node) -> Array:
	var out: Array = []
	for b in w.hud._choice_list.get_children():
		out.append(b.text)
	return out


## Tobben has his book back and has mentioned the fireworks.
func _book_back() -> void:
	var m := memory()
	m.meet("tobben", "square")
	m.found_guestbook = true
	m.guestbook_restored = true
	Relationships.add("tobben.guestbook")
	Relationships.add("tobben.fireworks")
	m.complete_conversation("tobben.after_guestbook")
	m.truth_pieces.append("tobben")  # what he noticed about the handwriting: already said


func test_tobben_offers_the_fireworks_only_with_both_names_in_the_book() -> void:
	memory().meet("tobben", "square")
	Relationships.add("tobben.fireworks")
	check(Relationships.tobben().get("offer", "") != "fireworks", "no book, no audience: no offer")
	_book_back()
	var told := Relationships.tobben()
	check_eq(told.get("offer", ""), "fireworks", "with the book back he offers")
	check_eq(told.lines, Relationships.TOBBEN_FIREWORKS_OFFER, "in his own words")
	check("tobben.fireworks_offered" in told.commit, "and it is remembered once heard")


func test_saying_not_now_stops_him_asking_for_the_session() -> void:
	_book_back()
	var w := await start_session()
	await go_to(w, "square", "house")
	var a: VillageSquare = w.area
	a._tobben_offer = true
	w.hud.dialogue_finished = true
	a._offer_fireworks()
	await wait_until(func() -> bool: return w.hud.is_choosing(), 3.0, "the question")
	check("+%d" % int(VillageSquare.FIREWORKS_COST) in w.hud._choice_question.text, "the price is in the question")
	w.hud._chosen.emit(1)
	await frames(3)
	check(not a.fireworks_armed, "not now")
	check(Relationships.tobben().get("offer", "") != "fireworks", "he doesn't ask again this session")
	check(not memory().has_event("tobben.fireworks_lit"), "nothing was lit")


func test_the_show_starts_at_the_well_holds_arin_and_costs_what_it_said() -> void:
	_book_back()
	var w := await start_session()
	await go_to(w, "square", "house")
	var a: VillageSquare = w.area
	a.fireworks_armed = true
	w.player.global_position = Vector2(120, 250)
	a._fireworks_process()
	check(a.fireworks == null, "away from the well nothing starts")
	var before: float = w.director.awareness
	w.player.global_position = VillageSquare.WELL.get_center() + Vector2(0, 30)
	a._fireworks_process()
	check(a.fireworks != null, "by the well, he lights them")
	check(not a.fireworks_armed, "once")
	check(memory().has_event("tobben.fireworks_lit"), "it is remembered")
	check(absf(w.director.awareness - before - VillageSquare.FIREWORKS_COST) < 1.0, "it cost what the question said (%.1f)" % (w.director.awareness - before))
	check(a.arin.held >= Fireworks.DURATION - 0.5, "Arin stops to watch for the whole show")
	a._fireworks_process()
	check_eq(a.get_children().filter(func(c: Node) -> bool: return c is Fireworks).size(), 1, "never two shows")
	await wait(2.5)
	check(a.fireworks.bursts.size() >= 1, "there are fireworks in the sky")
	check(Story.secrets().any(func(s: Array) -> bool: return s[0] == "Three years late" and s[2]), "it is one of the secrets")
	check(Story.epilogue("escape", 0, false).any(func(l: String) -> bool: return "fireworks" in l), "the epilogue remembers")
	check(not Story.epilogue("overwrite", 0, false).any(func(l: String) -> bool: return "fireworks" in l), "but not when she took everything")
	check_eq(Relationships.tobben().lines, Relationships.TOBBEN_AFTER_FIREWORKS, "and Tobben has something to say afterwards")


func test_the_show_ends_by_itself() -> void:
	var f := Fireworks.new()
	tree.root.add_child(f)
	var done := [false]
	f.finished.connect(func() -> void: done[0] = true)
	f.t = Fireworks.DURATION - 0.05
	await wait(0.3)
	check(done[0], "it finishes")
	await frames(2)
	check(not is_instance_valid(f), "and clears itself away")


# --- Mira: the windowsill ----------------------------------------------------------

func _note_pinned() -> void:
	var m := memory()
	m.meet("mira", "room")
	m.mira_quest = "pinned"
	Relationships.add("mira.pinned")
	m.complete_conversation("mira.after_pinned")


func test_mira_asks_for_the_rest_of_the_world_once_her_note_is_up() -> void:
	memory().meet("mira", "room")
	check(Relationships.mira(false, false, false).get("id", "") != "mira.beyond", "before the note is up she doesn't ask")
	_note_pinned()
	var told := Relationships.mira(false, false, false)
	check_eq(told.get("id", ""), "mira.beyond", "with the note up, she asks")
	check_eq(told.lines[0], Relationships.MIRA_BEYOND[0], "she saw the square herself")
	check("mira.asked_beyond" in told.commit, "and the ask is remembered")


func test_a_carried_note_starts_it_too_in_different_words() -> void:
	var m := memory()
	m.meet("mira", "room")
	m.mira_quest = "pinned"  # Rue carried it: Mira never left
	var told := Relationships.mira(false, false, false)
	check_eq(told.get("id", ""), "mira.beyond", "she asks")
	check_eq(told.lines[0], Relationships.MIRA_BEYOND_CARRIED, "without claiming she saw the square")


func test_keepsakes_lie_in_their_places_only_after_she_asks() -> void:
	_note_pinned()
	var w := await start_session()
	await go_to(w, "workshop", "stairs")
	check(w.area.get_children().filter(func(c: Node) -> bool: return c is Keepsake).is_empty(), "before she asks: nothing to take")
	Relationships.add("mira.asked_beyond")
	await go_to(w, "archive", "west")
	var found: Array = w.area.get_children().filter(func(c: Node) -> bool: return c is Keepsake)
	check_eq(found.size(), 1, "after: the Archive has its page")
	var k: Keepsake = found[0]
	check_eq(k.id, "page", "the blank page")
	k.interact()
	check(Keepsake.taken("page") and not k.can_interact(), "taken once")
	check_eq(Keepsake.carried(), "page", "and carried")
	await go_to(w, "oob", "anchor")
	await go_to(w, "archive", "west")
	check(w.area.get_children().filter(func(c: Node) -> bool: return c is Keepsake).is_empty(), "it isn't there a second time")


func test_every_keepsake_stands_on_floor_she_can_reach() -> void:
	_note_pinned()
	Relationships.add("mira.asked_beyond")
	var w := await start_session()
	for item: String in Keepsake.ORDER:
		var info: Dictionary = Keepsake.ITEMS[item]
		await go_to(w, info.area, {"workshop": "stairs", "archive": "west", "oob": "anchor"}[info.area])
		var a: Area = w.area
		check(a.bounds.has_point(info.pos), "%s is inside %s" % [item, info.area])
		var space: PhysicsDirectSpaceState2D = w.get_world_2d().direct_space_state
		var q := PhysicsPointQueryParameters2D.new()
		q.position = info.pos + Vector2(0, 10)
		check(space.intersect_point(q).is_empty(), "%s: the floor in front of it is open" % item)


func test_each_one_given_goes_on_the_sill_and_three_fill_it() -> void:
	_note_pinned()
	Relationships.add("mira.asked_beyond")
	check(Relationships.mira(false, false, false).get("id", "") != "mira.gave_wick", "nothing carried: nothing to give")
	for i in Keepsake.ORDER.size():
		var item: String = Keepsake.ORDER[i]
		Relationships.add("mira.keep_" + item)
		var told := Relationships.mira(false, false, false)
		check_eq(told.get("id", ""), "mira.gave_" + item, "she is given the %s" % item)
		check_eq(told.lines[0], Relationships.MIRA_GIVEN[item][0], "and says what it is to her")
		check_eq("mira.sill_full" in told.commit, i == Keepsake.ORDER.size() - 1, "the sill is full only with the third")
		for e: String in told.commit:
			Relationships.add(e)
	check(Keepsake.all_given(), "all three are hers")
	check(Story.secrets().any(func(s: Array) -> bool: return s[0] == "The windowsill" and s[2]), "it is one of the secrets")
	check(Story.epilogue("escape", 0, false).any(func(l: String) -> bool: return "windowsill" in l), "the epilogue shows her sill")
	check(Story.epilogue("message", 0, false).any(func(l: String) -> bool: return "he never put in the game" in l), "and the owner sees it, in the message ending")
	check(not Story.epilogue("out", 0, false).any(func(l: String) -> bool: return "sill" in l), "never in an ending where Rue took")


# --- Pip: the den ------------------------------------------------------------------

func _with_pip() -> Node:
	memory().found_pip = true
	var w := await start_session()
	await go_to(w, "oob", "anchor")
	return w


func test_the_trail_is_floor_only_while_pip_is_there() -> void:
	var w := await start_session()
	await go_to(w, "oob", "anchor")
	var a: OutOfBounds = w.area
	check(not a.trail_open(), "without Pip there is no trail")
	check(not a.floor_at(OutOfBounds.PIP_DEN.get_center()), "and no den to stand in")
	var w2 := await _with_pip()
	var b: OutOfBounds = w2.area
	check(w2.pip != null, "Pip is with her")
	check(b.trail_open(), "with Pip, the trail is open")
	check(b.floor_at(OutOfBounds.PIP_DEN.get_center()), "and the den is floor")


func test_the_trail_streams_on_the_same_clock_and_connects_ledge_to_den() -> void:
	var w := await _with_pip()
	var a: OutOfBounds = w.area
	var first: Rect2 = OutOfBounds.PIP_TRAIL[0][0][0]
	var second: Rect2 = OutOfBounds.PIP_TRAIL[1][0][0]
	check(OutOfBounds.ANCHORS[4].grow(3.0).intersects(first.grow(3.0)), "the first piece touches Pip's ledge")
	check(first.grow(3.0).intersects(second.grow(3.0)), "the pieces touch each other")
	check(second.grow(3.0).intersects(OutOfBounds.PIP_DEN.grow(3.0)), "and the second touches the den")
	a._t = 0.0
	var on_now := a.floor_at(first.get_center())
	check_eq(on_now, OutOfBounds.chunk_present(OutOfBounds.PIP_TRAIL[0][1], 0.0), "a piece is floor exactly when its chunk is present")
	# There is a moment when both are there (she can cross without a glitch).
	var both := false
	for i in 64:
		var t := i * 0.05
		if OutOfBounds.chunk_present(OutOfBounds.PIP_TRAIL[0][1], t) and OutOfBounds.chunk_present(OutOfBounds.PIP_TRAIL[1][1], t):
			both = true
	check(both, "both pieces are present together at some point in the cycle")
	check(OutOfBounds.WARN >= 0.6, "and a piece warns for the fairness floor before it goes")


func test_reading_pips_record_asks_once_and_either_answer_is_kept() -> void:
	var w := await _with_pip()
	var a: OutOfBounds = w.area
	a._den_process()
	check(a._den_file != null, "the record is in the den")
	check(memory().has_event("pip.trail"), "finding the trail is remembered")
	w.player.global_position = OutOfBounds.DEN_FILE_POS + Vector2(0, 14)
	await interact_with(w, a._den_file, Vector2(0, 14))
	check(w.hud.is_dialogue_open(), "it opens")
	await finish_dialogue(w)
	await wait_until(func() -> bool: return w.hud.is_choosing(), 3.0, "the writable field")
	check(memory().has_event("pip.record"), "read to the end")
	w.hud._chosen.emit(1)
	await frames(4)
	check(memory().has_event("pip.set_free"), "she set it free")
	check(OutOfBounds.den_decided(), "decided")
	check(Story.epilogue("escape", 0, true).has(Story.EPILOGUE_PIP_FREE), "the epilogue says nothing made it follow")
	check(not Story.epilogue("escape", 0, true).has(Story.EPILOGUE_PIP), "in place of the usual line")
	check(Story.secrets().any(func(s: Array) -> bool: return s[0] == "The den" and s[2]), "it is one of the secrets")


func test_leaving_the_record_alone_is_also_an_answer() -> void:
	var w := await _with_pip()
	var a: OutOfBounds = w.area
	a._den_process()
	w.player.global_position = OutOfBounds.DEN_FILE_POS + Vector2(0, 14)
	await interact_with(w, a._den_file, Vector2(0, 14))
	await finish_dialogue(w)
	await wait_until(func() -> bool: return w.hud.is_choosing(), 3.0, "the writable field")
	w.hud._chosen.emit(0)
	await frames(4)
	check(memory().has_event("pip.kept_following"), "she left it")
	check(Story.epilogue("escape", 0, true).has(Story.EPILOGUE_PIP), "Pip's usual line stays")
