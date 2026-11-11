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
	await frames(3)
	check_eq(w.area.saves_hatch.target_area, "saves", "with the pointer, the older saves open")
	await interact_with(w, w.area.saves_hatch, Vector2(0, 14))
	await wait_until(func() -> bool: return w.area.area_id == "saves", 4.0, "down into the older saves")
	check_eq(w.area.year, SaveStates.Year.LAST, "she arrives in last year's save")
	check_eq(w.area.awareness_rate, 0.0, "nobody is playing these")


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
	check(reach.call(SaveStates.MEMORY_POS, SaveStates.POINT_MIDDLE), "and she can come back")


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
