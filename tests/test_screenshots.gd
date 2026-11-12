extends "res://tests/test_case.gd"
## SCREENSHOTS: the picture on show is a way through the wall it lies
## across; the wall comes back when the viewer moves on.


func _in_shots() -> Node:
	memory().met_archivist = true
	var w := await start_session()
	await go_to(w, "shots", "hatch")
	await frames(3)
	return w


func _reach(w: Node, from: Vector2, to: Vector2) -> bool:
	var grid := NavGrid.new()
	var skip: Array[RID] = [w.player.get_rid()]
	grid.build(w.area.get_world_2d().direct_space_state, w.area.bounds, w.player.collision_mask, skip, OwnerAvatar.RADIUS)
	return not grid.path(from, to, false).is_empty()


func test_the_hatch_opens_with_the_pointer() -> void:
	var w := await start_session()
	await go_to(w, "archive", "west")
	check_eq(w.area.shots_hatch.target_area, "", "no pointer: no hatch")
	await interact_with(w, w.area.archivist)
	await finish_dialogue(w)
	check(not w.flags.get("pointer", false), "the first conversation only requests the page")
	Relationships.add("archivist.page_found")
	await interact_with(w, w.area.archivist)
	await finish_dialogue(w)
	w.hud.cancel_choice()
	await frames(3)
	await frames(3)
	check_eq(w.area.shots_hatch.target_area, "shots", "with the pointer it opens")
	await interact_with(w, w.area.shots_hatch, Vector2(0, 14))
	await wait_until(func() -> bool: return w.area.area_id == "shots", 4.0, "down into the screenshots")
	check_eq(w.area.shown, 0, "the viewer starts on the first picture")


func test_each_picture_opens_its_own_wall_and_nothing_else() -> void:
	var w := await _in_shots()
	var a: Screenshots = w.area
	var mid := Screenshots.STILLS[0].get_center() + Vector2(60, 60)
	var east := Screenshots.CAPTION_POS + Vector2(0, 14)
	check(_reach(w, Screenshots.ENTRY, mid), "IMG_0001 up: through the first wall")
	check(not _reach(w, Screenshots.ENTRY, east), "but not the second")
	a.advance()
	await frames(3)
	check(not _reach(w, Screenshots.ENTRY, mid), "IMG_0002 up: the first wall is back")
	check(_reach(w, mid, east), "and the second is open")
	a.advance()
	await frames(3)
	check(not _reach(w, mid, east) and not _reach(w, Screenshots.ENTRY, mid), "IMG_0003 up: both walls stand")
	a.advance()
	await frames(3)
	check_eq(a.shown, 0, "then round again")
	check(a._props[0].disabled == false and a._props[1].disabled, "what was in frame is solid only in its own picture")


func test_the_viewer_warns_and_only_the_wall_s_place_kills() -> void:
	var w := await _in_shots()
	var a: Screenshots = w.area
	check(Screenshots.WARN >= 0.6, "the warning is longer than the fairness floor")
	w.player.global_position = Screenshots.STILLS[0].position + Vector2(20, 60)  # in the picture, not in the wall's place
	a.area_process(Screenshots.SHOW - Screenshots.WARN - 0.2)
	check_eq(w.hud.warning_text(), "", "quiet until the last seconds")
	a.area_process(0.3)
	check_eq(w.hud.warning_text(), Screenshots.WARN_ALERT, "then it says so to someone standing in the picture")
	a.area_process(Screenshots.WARN)
	check_eq(a.shown, 1, "the viewer moves on")
	check_eq(w.ending, "", "standing in the picture but off the wall's place is safe")
	a.advance()
	a.advance()
	w.player.global_position = Screenshots.wall_piece(0).get_center()
	a.advance()
	check_eq(w.ending, "death", "standing where the wall comes back is not")
	check_eq(w.last_death, "cropped", "by its own name")
	check(Story.death_body("cropped", "shots", 1, false).contains("wall"), "and the death screen says why")
	await wait_for_new_session(w)


func test_the_last_picture_reads_only_while_it_is_up_and_reading_stops_the_viewer() -> void:
	var w := await _in_shots()
	var a: Screenshots = w.area
	check_eq(a._caption_lines(), [Screenshots.CAPTION_CLOSED], "not on show: a grey rectangle")
	a.advance()
	a.advance()
	check_eq(a._caption_lines()[0], Screenshots.CAPTION[0], "on show: the photograph")
	await interact_with(w, a.caption, Vector2(0, 14))
	var before := a.left
	a.area_process(3.0)
	check(absf(a.left - before) < 0.01, "the viewer waits while she reads")
	await finish_dialogue(w)
	await frames(3)
	check(Screenshots.seen(), "and the journal keeps what it showed")
	check(Quests.done("last_picture"), "the errand is done")


func test_phase_goes_through_a_standing_wall() -> void:
	var w := await _in_shots()
	var a: Screenshots = w.area
	a.advance()  # IMG_0002 up: the first wall is standing
	await frames(3)
	var g: GlitchController = w.glitch
	var wall := Screenshots.wall_piece(0)
	w.player.global_position = Vector2(wall.position.x - 7.0, wall.get_center().y)
	w.player._sprite.facing = Vector2.RIGHT
	await frames(2)
	var landing := g.phase_landing()
	check(landing != Vector2.INF and landing.x > wall.end.x, "PHASE lands past the wall (%s)" % str(landing))
	a.area_process(0.1)
	var said: Array = w.hud._queue.map(func(h: Dictionary) -> String: return str(h.text))
	check(said.has(Screenshots.PHASE_HINT) or w.hud.console_history.has(Screenshots.PHASE_HINT), "the wall names the glitch the first time it stops her")
	# The answer without a glitch costs time: at most two pictures' wait.
	check(Screenshots.SHOW * 2.0 >= 10.0, "waiting for its picture is the slow way (up to %.0f s)" % (Screenshots.SHOW * 2.0))
