extends "res://tests/test_case.gd"

func test_new_area_actions_fit_eight_words_without_losing_instructions() -> void:
	for pair in [["cutroom", CutRoom.GOAL], ["cutroom", CutRoom.GOAL_ONE], ["cutroom", CutRoom.GOAL_OPEN], ["cutroom", CutRoom.GOAL_DONE], ["sysmenu", Story.GOAL_SYSMENU], ["sysmenu", Story.GOAL_SYSMENU_LINK]]:
		var full: String = Quests.goal(pair[0], pair[1])
		var compact := Quests.compact_goal(pair[0], full)
		check(compact.split(" ", false).size() <= 8, "short action: " + compact)
		check(not compact.contains("…"), "no cut sentence")
		check(full.contains(pair[1]), "journal retains complete instructions")

func test_checkpoint_return_names_the_place_and_retained_progress() -> void:
	memory().fragments.append_array(["x", "y"])
	var line := World.checkpoint_return_line("THE ARCHIVE")
	check(line.contains("THE ARCHIVE"), "wake names the place")
	check(line.contains("2/5") and line.contains("journal") and line.contains("relationships"), "wake explains retained progress")

func test_compact_goal_displays_without_ellipsis_at_large_text() -> void:
	var w := await start_session()
	settings().large_text = true
	UiStyle.rescale_text(tree)
	for pair in [["cutroom", CutRoom.GOAL], ["sysmenu", Story.GOAL_SYSMENU]]:
		var full := Quests.goal(pair[0], pair[1])
		w.hud.show_objective(Quests.compact_goal(pair[0], full), full)
		await frames(2)
		check(not w.hud._objective.text.contains("…"), "whole short action is visible: " + w.hud._objective.text)
		w.hud.expand_objective()
		check(w.hud._objective_hint.text == full, "goal key reveals original instructions")
