extends "res://tests/test_case.gd"
## Reproduce the RUE return failure without changing the game's threats.

func test_intended_edge_exit_is_not_rejected_by_the_accidental_exit_guard() -> void:
	memory().met_archivist = true
	var w := await start_session()
	await go_to(w, "edge", "south")
	w.director.paused = true
	w.area.cursor.paused = true
	w.area.cursor.global_position = Vector2(580, 64)
	w.area.erasure.active = false
	w.player.global_position = Vector2(320, 270)
	var bot = load("res://tests/bot_playthrough.gd").new()
	bot.tree = tree
	bot._t0 = float(Time.get_ticks_msec()) / 1000.0
	check(bot._avoid(w, Vector2.DOWN).y < 0.0, "ordinary dodging still avoids an accidental south exit")
	bot._leaving_edge = true
	check(bot._avoid(w, Vector2.DOWN).y > 0.0, "a deliberate return may walk south")
	w.area.cursor.global_position = w.player.global_position + Vector2(0, 20)
	w.area.cursor.blinded = 4.0
	check(bot._avoid(w, Vector2.DOWN).y > 0.0, "a blinded cursor is not an active barrier")
	w.area.cursor.blinded = 0.0
	check(bot._avoid(w, Vector2.DOWN).y < 0.0, "an active cursor still makes the bot retreat")
	w.area.cursor.global_position = Vector2(580, 64)
	bot._leaving_edge = false
	check(await bot._leave_edge_south(w), "real movement carries the intentional return into the square")
	check_eq(w.area.area_id, "square", "the road itself is open")
	check(not bot._leaving_edge, "the exception ends with the deliberate crossing")


func test_bot_grid_finds_a_static_detour_without_editing_the_game_grid() -> void:
	var w := await start_session()
	await go_to(w, "square", "house")
	var e: Erasure = w.area.erasure
	e.active = true
	e.seed_at(Vector2(760, 270))
	var bot = load("res://tests/bot_playthrough.gd").new()
	bot.tree = tree
	w.player.global_position = Vector2(700, 270)
	w.area.arin.global_position = Vector2(720, 270)
	w.area.arin.stunned = 3.0
	check(bot._avoid(w, Vector2.RIGHT).x > 0.0, "a frozen Arin is not an active barrier")
	w.area.arin.stunned = 0.0
	check(bot._avoid(w, Vector2.RIGHT).x < 0.0, "an active Arin is still avoided")
	w.area.arin.global_position = Vector2(800, 80)
	var grid: NavGrid = bot._grid(w)
	var route := grid.path(Vector2(700, 270), Vector2(820, 270), false)
	check(route.size() > 2, "the bot finds a route around the visible hazard")
	check(not bot._through_static(w, route), "every route point clears the static")
	check(route.size() > 0 and route[-1].distance_to(Vector2(820, 270)) < 5.0, "it reaches the requested destination, not a partial dead end")
	check(grid != w.area.get_meta("nav_grid", null), "the bot never edits the owner's shared grid")


func test_bot_can_interact_from_a_safe_side_when_the_old_well_waypoint_is_erased() -> void:
	var w := await start_session()
	await go_to(w, "square", "house")
	w.director.paused = true
	w.area.arin.paused = true
	w.area.arin.global_position = Vector2(800, 80)
	w.player.global_position = Vector2(260, 230)
	var e: Erasure = w.area.erasure
	e.active = true
	e.seed_at(Vector2(320, 200))
	e.hold = 30.0
	var bot = load("res://tests/bot_playthrough.gd").new()
	bot.tree = tree
	bot._t0 = float(Time.get_ticks_msec()) / 1000.0
	var point: Vector2 = await bot._approach_interactable(w, w.area.well)
	check(point != Vector2.INF, "an erased southern waypoint does not mean the well is unreachable")
	check(w.player.global_position.distance_to(w.area.well.global_position) < World.INTERACT_DISTANCE, "actual movement reaches the normal interaction range")
	check(e.nearest_cell(w.player.global_position, 16.0) == Vector2.INF, "the chosen side avoids the static")
	# The actual return route starts by Wren. A goal near the outer edge of
	# interaction range must account for the walker's arrival tolerance too.
	e.scrub(Vector2(320, 200), 500.0)
	e.active = false
	w.player.global_position = Vector2(140, 246)
	point = await bot._approach_interactable(w, w.area.well)
	check(point != Vector2.INF and w.player.global_position.distance_to(w.area.well.global_position) < World.INTERACT_DISTANCE, "the Wren return settles inside the real interaction radius")
	await press("interact")
	await wait_until(func() -> bool: return w.area.area_id == "oob", 4.0, "taking the well from its safe side")
