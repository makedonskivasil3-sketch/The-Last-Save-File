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
	check(w.current_goal().contains(ArchiveArea.GOAL_PAGE), "the goal says what he wants (%s)" % w.current_goal().get_slice("\n", 0))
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
