extends "res://tests/test_case.gd"

func test_a_new_save_cannot_inherit_the_previous_saves_long_break() -> void:
	memory().away_seconds = World.RECAP_AFTER + 60.0
	memory().wipe()
	check_eq(memory().away_seconds, 0.0, "reset forgets the old save's absence")
	var w: World = await start_session()
	memory().sessions = 2
	memory().record_read("new:page", "note", "A new page", "archive", ["New progress."])
	check(w.previously().is_empty(), "later progress does not conjure an old long-break recap")

func test_the_page_request_keeps_a_specific_destination_outside_the_archive() -> void:
	Relationships.add("archivist.asked")
	check_eq(Quests.story_mission(), "last_line", "unfinished request is the mission")
	check_eq(Quests.active("archive"), "last_line", "Archive title matches its request")
	for id in ["square", "archive"]:
		check(Quests.line(id).contains("untextured door"), "find the page, not the old lantern question: " + id)
	Relationships.add("archivist.page_found")
	for id in ["square", "archive", "cutroom"]:
		check_eq(Quests.line(id), Quests.RETURN_PAGE, "found page has a return destination: " + id)
	check(Quests.log_text("archive").contains(Quests.RETURN_PAGE), "journal agrees with return objective")

func test_a_legacy_pointer_still_opens_the_north_mission() -> void:
	Relationships.add("archivist.asked")
	memory().met_archivist = true
	check_eq(Quests.story_mission(), "slot2", "old persisted pointer wins over a request")
	check_eq(Quests.line("square"), Quests.NORTH, "no compulsory repeat of the fetch")
	memory().met_archivist = false
	check_eq(Quests.story_mission(true), "slot2", "live pointer is respected too")

func test_new_rooms_have_actionable_journal_instructions() -> void:
	for id in ["cutroom", "sysmenu", "saves", "shots"]:
		check(Quests.line(id).strip_edges() != "", "journal has an action for " + id)
		check(Quests.log_text(id).strip_edges().split("\n").size() >= 3, "mission has title, reason and action")
	Relationships.add("owner.screenshot")
	check_eq(Quests.line("shots"), Screenshots.GOAL_DONE, "finished pictures send her back upstairs")

func test_archivist_people_entry_tracks_only_the_known_unfinished_request() -> void:
	check(Relationships.open_item("archivist")[1] == "", "no unencountered request is revealed")
	Relationships.add("archivist.asked")
	check_eq(Relationships.open_item("archivist")[0], "archivist.find_page", "find stage")
	Relationships.add("archivist.page_found")
	check_eq(Relationships.open_item("archivist")[0], "archivist.return_page", "return stage")
	Relationships.add("archivist.page_read")
	check_eq(Relationships.open_item("archivist")[0], "archivist.last_line", "choice still unresolved")
	Relationships.add("archivist.line_left")
	memory().save_memory()
	memory().load_memory()
	check_eq(Relationships.unresolved("archivist"), "", "resolved choice survives reload")

func _decided(written: bool) -> World:
	var w: World = await start_session()
	memory().met_archivist = true
	w.flags["pointer"] = true
	Relationships.add("archivist.introduced")
	Relationships.add("archivist.line_written" if written else "archivist.line_left")
	await go_to(w, "archive", "west")
	return w

func test_written_line_has_a_personal_reply_only_after_reading_it_whole() -> void:
	var w := await _decided(true)
	var a: ArchiveArea = w.area
	await interact_with(w, a.archivist, Vector2(0,16))
	check_eq(w.hud._dialogue_text.text, ArchiveArea.ARCHIVIST_AFTER_WRITTEN[0], "reply reflects writing the line")
	check(not memory().has_conversation("archivist.after_written"), "opening is not reading")
	w.player.position = Vector2(120,250)
	await frames(5)
	check(not memory().has_conversation("archivist.after_written"), "interruption keeps the reply unread")
	await interact_with(w, a.archivist, Vector2(0,16))
	await finish_dialogue(w)
	check(memory().has_conversation("archivist.after_written"), "whole reply remembered")
	memory().save_memory()
	memory().load_memory()
	check(a._arc_lines().is_empty(), "no replay after storage reload in this session")

func test_leaving_the_line_blank_has_a_different_reply() -> void:
	var w := await _decided(false)
	var a: ArchiveArea = w.area
	var told := a._arc_lines()
	check_eq(told.id, "archivist.after_left", "correct branch")
	check_eq(told.lines, ArchiveArea.ARCHIVIST_AFTER_LEFT, "does not pretend Rue wrote him a line")
	check(not ArchiveArea.ARCHIVIST_AFTER_WRITTEN[0] in told.lines, "other attitude is not mixed in")
	# A later session has an existing, stronger consequence: he leaves the desk.
	memory().sessions += 1
	var later := a._arc_lines()
	check(later.lines.has(ArchiveArea.ARCHIVIST_OWN_LINE), "window scene takes precedence next session")
	check("archivist.walked" in later.commit, "walking is still recorded only after reading")
