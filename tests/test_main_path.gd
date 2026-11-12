extends "res://tests/test_case.gd"
## The cut room is on the main path (improvement brief A1): on a first run
## the Archivist asks for his page and gives the pointer to Slot 2 for it.


func before_each() -> void:
	super.before_each()
	ArchiveArea.page_first = true


func test_first_meeting_asks_for_the_page_and_gives_no_pointer() -> void:
	var w := await start_session()
	await go_to(w, "archive", "west")
	check_eq(w.area.cut_door.target_area, "", "the door is only a wall before he has spoken")
	await interact_with(w, w.area.archivist)
	check_eq(str(w.hud._dialogue_lines[0]), ArchiveArea.ARCHIVIST_ASKS[0], "he greets her")
	await finish_dialogue(w)
	await frames(3)
	check(not w.flags.get("pointer", false), "no pointer yet")
	check(not memory().met_archivist, "nor in the save")
	check(ArchiveArea.asked_for_page(), "he has asked for his page")
	check(Relationships.has("archivist.introduced"), "and said who he is")
	check_eq(w.area.cut_door.target_area, "cutroom", "the door behind him opens")
	check(w.map_state().closed.has("edge"), "the north road is still not loaded")
	await wait(0.8)
	check(w.current_goal().contains(Quests.FIND_PAGE), "the goal names the design page and door (%s)" % w.current_goal().get_slice("\n", 0))
	check_eq(Quests.active("archive"), "last_line", "the journal names his active request")
	await interact_with(w, w.area.archivist)
	check_eq(str(w.hud._dialogue_lines[0]), ArchiveArea.ARCHIVIST_WAITING, "asked again, he waits")
	await finish_dialogue(w)


func test_the_page_buys_the_pointer_even_if_she_walks_from_the_question() -> void:
	var w := await start_session()
	Relationships.add("archivist.asked")
	Relationships.add("archivist.introduced")
	memory().discover_place("cutroom")
	Relationships.add("archivist.page_found")
	await go_to(w, "archive", "west")
	check(not w.flags.get("pointer", false), "page in hand, no pointer yet")
	await interact_with(w, w.area.archivist)
	check_eq(str(w.hud._dialogue_lines[0]), ArchiveArea.ARCHIVIST_PAGE[0], "he reads his page")
	await finish_dialogue(w)
	await frames(4)
	check(w.flags.get("pointer", false), "the pointer is hers")
	check(memory().met_archivist, "and kept in the save")
	check(Relationships.has("archivist.pointer"), "the journal has it")
	check(not w.map_state().closed.has("edge"), "the north road loads")
	var said: Array = (w.hud.history + w.hud._queue).map(func(h: Dictionary) -> String: return str(h.text))
	check(said.has(ArchiveArea.ARCHIVIST_PAYS[0]) and said.has("RECEIVED: slot_2.ptr"), "he says so")
	check(w.hud.is_choosing(), "then the question about his last line")
	w.hud.cancel_choice()
	await frames(3)
	check(w.flags.get("pointer", false), "walking away from the question loses nothing")


func test_a_save_that_holds_the_pointer_skips_it() -> void:
	memory().met_archivist = true
	var w := await start_session()
	await go_to(w, "archive", "west")
	check(w.flags.get("pointer", false), "a returning player still has the pointer")
	check(not ArchiveArea.asked_for_page(), "and is not asked for anything")
	check_eq(w.area.cut_door.target_area, "cutroom", "the door is open to them as before")
	await interact_with(w, w.area.archivist)
	check(str(w.hud._dialogue_lines[0]) != ArchiveArea.ARCHIVIST_ASKS[0], "he does not start over")
	await finish_dialogue(w)


# --- a thing to move before the third memory (brief A1) ----------------------

func _reach(w: Node, from: Vector2, to: Vector2) -> bool:
	var grid := NavGrid.new()
	var skip: Array[RID] = [w.player.get_rid()]
	grid.build(w.area.get_world_2d().direct_space_state, w.area.bounds, w.player.collision_mask, skip, OwnerAvatar.RADIUS)
	return not grid.path(from, to, false).is_empty()


func test_the_ladder_closes_the_alcove_until_she_leans_on_it() -> void:
	var w := await start_session()
	await go_to(w, "archive", "west")
	await frames(3)
	var a: ArchiveArea = w.area
	var memory_pos: Vector2 = Story.fragments_in("archive")[0].pos
	check(not a.ladder.is_clear(), "the ladder starts across the alcove's mouth")
	check(not _reach(w, a.entry_point("west"), memory_pos), "the third memory cannot be walked to")
	# Standing beside it does nothing; walking into its end rolls it.
	w.player.global_position = Vector2(ArchiveArea.LADDER_X, a.ladder.position.y + RollingLadder.SIZE.y * 0.5 + 4.0)
	check(not a.ladder.lean(w.player.global_position, Vector2.ZERO, 0.5), "standing still does not move it")
	check(not a.ladder.lean(w.player.global_position, Vector2.RIGHT, 0.5), "nor walking past it")
	var steps := 0
	while not a.ladder.is_clear() and steps < 200:
		steps += 1
		a.ladder.lean(Vector2(ArchiveArea.LADDER_X, a.ladder.position.y + RollingLadder.SIZE.y * 0.5 + 4.0), Vector2.UP, 0.05)
	check(a.ladder.is_clear(), "leaning on its south end rolls it north to the end of the rail")
	check(steps * 0.05 < 2.5, "in a couple of seconds (%.1f)" % (steps * 0.05))
	a.geometry_changed()
	await frames(4)
	check(_reach(w, a.entry_point("west"), memory_pos), "and the alcove is open")
	check(_reach(w, a.entry_point("west"), ArchiveArea.RECORD_SPOTS[3] + Vector2(0, 14)), "the record of THE OWNER with it")


func test_the_ladder_stays_open_for_someone_who_has_the_memory() -> void:
	memory().fragments.append("new_game")
	var w := await start_session()
	await go_to(w, "archive", "west")
	check(w.area.ladder.is_clear(), "already rolled clear")


func test_interrupted_introduction_cannot_lock_out_a_found_page() -> void:
	var w := await start_session()
	await go_to(w, "archive", "west")
	await interact_with(w, w.area.archivist)
	w.hud.close_dialogue()
	await frames(3)
	check(ArchiveArea.asked_for_page(), "the door request is already kept")
	check(not Relationships.has("archivist.introduced"), "the unread introduction is not invented")
	Relationships.add("archivist.page_found")
	await interact_with(w, w.area.archivist)
	await finish_dialogue(w)
	check(Relationships.has("archivist.introduced"), "returning with the page can finish the introduction")
	await interact_with(w, w.area.archivist)
	await finish_dialogue(w)
	check(w.flags.get("pointer", false), "the page exchange still opens the road")
	w.hud.cancel_choice()
	await frames(3)
