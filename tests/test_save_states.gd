extends "res://tests/test_case.gd"
## SLOT 1 · OLDER SAVES: loading a year changes the square around her, and
## memory 4 is only reachable through the right two loads.


func _in_saves() -> Node:
	memory().met_archivist = true
	var w := await start_session()
	await go_to(w, "saves", "log")
	return w


func test_the_hatch_is_there_only_with_the_pointer() -> void:
	var w := await start_session()
	await go_to(w, "archive", "west")
	check_eq(w.area.saves_hatch.target_area, "", "no pointer: no hatch")
	await interact_with(w, w.area.archivist)
	await finish_dialogue(w)
	check(not w.flags.get("pointer", false), "the first conversation only requests the page")
	Relationships.add("archivist.page_found")
	await interact_with(w, w.area.archivist)
	await finish_dialogue(w)
	w.hud.cancel_choice()
	await frames(3)
	await frames(3)
	check_eq(w.area.saves_hatch.target_area, "saves", "with the pointer, the older saves open")
	await interact_with(w, w.area.saves_hatch, Vector2(0, 14))
	await wait_until(func() -> bool: return w.area.area_id == "saves", 4.0, "down into the older saves")
	check_eq(w.area.year, SaveStates.Year.LAST, "she arrives in last year's save")
	check(w.area.awareness_rate < 0.0, "nobody is playing these: the bar eases")


func test_each_year_blocks_something_different() -> void:
	check_eq(SaveStates.blocked(SaveStates.Year.FESTIVAL), {"crowd": true, "hedge": false, "east": false}, "festival: the crowd, and an east side")
	check_eq(SaveStates.blocked(SaveStates.Year.TWO), {"crowd": false, "hedge": false, "east": true}, "two years ago: empty lane, no east side")
	check_eq(SaveStates.blocked(SaveStates.Year.LAST), {"crowd": false, "hedge": true, "east": true}, "last year: the hedge, no east side")
	check(SaveStates.PEOPLE[0] > SaveStates.PEOPLE[1] and SaveStates.PEOPLE[1] > SaveStates.PEOPLE[2], "fewer people in every save")


func test_standing_still_on_a_point_loads_and_walking_over_it_does_not() -> void:
	var w := await _in_saves()
	var a: SaveStates = w.area
	w.player.global_position = SaveStates.POINT_WEST
	w.player.velocity = Vector2(60, 0)
	a.area_process(0.5)
	a.area_process(0.6)
	check_eq(a.year, SaveStates.Year.LAST, "walking across a point loads nothing")
	w.player.velocity = Vector2.ZERO
	a.area_process(0.5)
	check(a.load_progress() > 0.4 and a.load_progress() < 0.6, "standing still fills the ring (%.2f)" % a.load_progress())
	a.area_process(0.6)
	check_eq(a.year, SaveStates.Year.TWO, "a full second loads that year")
	check(w.player.global_position.distance_to(SaveStates.POINT_WEST) < 1.0, "she stays where she stood")
	a.area_process(2.0)
	check_eq(a.year, SaveStates.Year.TWO, "the same point does nothing more")
	await frames(3)
	check(a._crowd.disabled and a._hedge.disabled and not a._east.disabled, "the walls are that year's")


func test_the_route_is_two_loads_and_cannot_be_walked_straight() -> void:
	var w := await _in_saves()
	var a: SaveStates = w.area
	await frames(3)
	var reach := func(from: Vector2, to: Vector2) -> bool:
		var grid := NavGrid.new()
		var skip: Array[RID] = [w.player.get_rid()]
		grid.build(a.get_world_2d().direct_space_state, a.bounds, w.player.collision_mask, skip, OwnerAvatar.RADIUS)
		return not grid.path(from, to, false).is_empty()
	check(reach.call(SaveStates.ENTRY, SaveStates.POINT_WEST), "the west point is reachable on arrival")
	check(not reach.call(SaveStates.ENTRY, SaveStates.POINT_MIDDLE), "last year: the hedge keeps her from the middle point")
	check(not reach.call(SaveStates.ENTRY, SaveStates.MEMORY_POS), "and from the memory")
	a.load_year(SaveStates.Year.TWO)
	await frames(3)
	check(reach.call(SaveStates.ENTRY, SaveStates.POINT_MIDDLE), "two years ago: the lane is empty and the middle is open")
	check(not reach.call(SaveStates.ENTRY, SaveStates.MEMORY_POS), "but there is no east side")
	a.load_year(SaveStates.Year.FESTIVAL)
	await frames(3)
	check(reach.call(SaveStates.POINT_MIDDLE, SaveStates.MEMORY_POS), "the festival save has the east side")
	check(not reach.call(SaveStates.ENTRY, SaveStates.MEMORY_POS), "which the crowd keeps from the entrance: it has to be loaded from the middle")
	check(reach.call(SaveStates.MEMORY_POS, SaveStates.POINT_SOUTH), "from the memory she can reach the south point")
	check(not reach.call(SaveStates.MEMORY_POS, SaveStates.ENTRY), "the crowd still stands between her and the way out")
	a.load_year(SaveStates.Year.TWO)
	await frames(3)
	check(reach.call(SaveStates.POINT_SOUTH, SaveStates.ENTRY), "loading two years ago there opens the way out")
	# Reverted while north of the hedge: never shut in.
	a.revert()
	await frames(3)
	check(not reach.call(SaveStates.POINT_MIDDLE, SaveStates.ENTRY), "last year: the hedge is back")
	a.load_year(SaveStates.Year.FESTIVAL)
	await frames(3)
	check(reach.call(SaveStates.POINT_MIDDLE, SaveStates.POINT_SOUTH), "but the middle point still loads the festival, and the south point is reachable from there")


func test_memory_four_lives_here_now() -> void:
	var here := Story.fragments_in("saves")
	check(here.size() == 1 and here[0].id == "argument", "THE LAST TIME is in the older saves")
	check(Story.fragments_in("edge").size() == 1 and Story.fragments_in("edge")[0].id == "delete", "only the last memory stays at the Edge")
	var w := await _in_saves()
	await frames(3)
	var found := false
	for c in w.area.get_children():
		found = found or (c is MemoryFragment and c.global_position.distance_to(SaveStates.MEMORY_POS) < 2.0)
	check(found, "and stands on the east side")
	check_eq(w.current_goal().get_slice(Quests.SEP, 1).get_slice("\n", 0), SaveStates.GOAL, "the goal names the mechanic")


func test_the_newest_save_reloads_itself_with_a_warning() -> void:
	var w := await _in_saves()
	var a: SaveStates = w.area
	check(SaveStates.REVERT_WARN >= 0.6, "the warning is longer than the fairness floor")
	w.player.global_position = SaveStates.ENTRY
	a.area_process(5.0)
	check_eq(a.year, SaveStates.Year.LAST, "nothing counts down in the newest save")
	a.load_year(SaveStates.Year.TWO)
	check(absf(a.revert_in - SaveStates.REVERT_TIME) < 0.01, "a load starts the console's clock")
	a.area_process(SaveStates.REVERT_TIME - SaveStates.REVERT_WARN - 0.5)
	check_eq(w.hud.warning_text(), "", "quiet until the last seconds")
	a.area_process(0.6)
	check_eq(w.hud.warning_text(), SaveStates.REVERT_ALERT, "then it says so")
	check_eq(a.year, SaveStates.Year.TWO, "and has not happened yet")
	a.area_process(SaveStates.REVERT_WARN)
	check_eq(a.year, SaveStates.Year.LAST, "then the newest save is back")
	check_eq(w.ending, "", "on ground that save has, she is fine")


func test_standing_on_the_east_side_when_it_reloads_is_the_only_death() -> void:
	var w := await _in_saves()
	var a: SaveStates = w.area
	a.load_year(SaveStates.Year.FESTIVAL)
	# In the hedge's row when it comes back: set down beside it.
	w.player.global_position = SaveStates.HEDGE.get_center() + Vector2(0, 2)
	a.revert()
	check_eq(w.ending, "", "the hedge never grows through her")
	check(not SaveStates.HEDGE.grow(6.0).has_point(w.player.global_position), "she is set down beside it")
	a.load_year(SaveStates.Year.FESTIVAL)
	w.player.global_position = SaveStates.MEMORY_POS
	a.revert()
	check_eq(w.ending, "death", "the east side goes, and she with it")
	check_eq(w.last_death, "unloaded", "by its own name")
	check(Story.DEATHS.has("unloaded") and Story.death_body("unloaded", "saves", 1, false).contains("east side"), "and the death screen says why")
	await wait_for_new_session(w)


func test_the_clock_waits_while_she_reads() -> void:
	var w := await _in_saves()
	var a: SaveStates = w.area
	a.load_year(SaveStates.Year.FESTIVAL)
	w.hud.show_dialogue("TEST", Color.WHITE, ["a line"])
	await frames(2)
	var before := a.revert_in
	a.area_process(3.0)
	check(absf(a.revert_in - before) < 0.01, "reading stops the console's clock")
	await finish_dialogue(w)


# --- one clean glitch answer, one costly one without (brief A2) --------------

func test_phase_goes_through_the_hedge_and_never_onto_missing_floor() -> void:
	var w := await _in_saves()
	var a: SaveStates = w.area
	await frames(3)
	var g: GlitchController = w.glitch
	# South of the hedge in LAST YEAR, facing it.
	w.player.global_position = Vector2(300, SaveStates.HEDGE.end.y + 7.0)
	w.player._sprite.facing = Vector2.UP
	await frames(2)
	var landing := g.phase_landing()
	check(landing != Vector2.INF and landing.y < SaveStates.HEDGE.position.y, "PHASE lands north of the hedge (%s)" % str(landing))
	check_eq(Glitch.cost("phase"), 8.0, "for its usual price")
	# The costly answer without a glitch is the two loads (proved above).
	# The east side with no floor is not somewhere PHASE will put her.
	w.player.global_position = Vector2(SaveStates.EAST.position.x - 7.0, 200)
	w.player._sprite.facing = Vector2.RIGHT
	await frames(2)
	check_eq(g.phase_landing(), Vector2.INF, "no landing on a side this save does not have")
	check(not a.floor_at(SaveStates.MEMORY_POS) , "which is not floor")
	a.load_year(SaveStates.Year.FESTIVAL)
	check(a.floor_at(SaveStates.MEMORY_POS), "until the festival save is loaded")
	# The obstacle names the glitch the first time it stops her.
	a.load_year(SaveStates.Year.LAST)
	w.player.global_position = Vector2(300, SaveStates.HEDGE.end.y + 5.0)
	a.area_process(0.1)
	var said: Array = w.hud._queue.map(func(h: Dictionary) -> String: return str(h.text))
	check(said.has(SaveStates.PHASE_HINT) or w.hud.console_history.has(SaveStates.PHASE_HINT), "and it says PHASE would do it")
