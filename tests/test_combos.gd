extends "res://tests/test_case.gd"
## The three named combinations (improvement brief A2): each says its name
## on the prompt before it is paid for, and does something that can be seen.


func _session_in(area: String, arrival: String) -> Node:
	var w := await start_session()
	w.glitch.unlock_all = true
	await go_to(w, area, arrival)
	await frames(3)
	return w


func test_names() -> void:
	check_eq(Glitch.combo_name("freeze", "phase"), "GHOST STEP", "FREEZE then PHASE")
	check_eq(Glitch.combo_name("decoy", "blind"), "WRONG HALF", "DECOY then BLIND")
	check_eq(Glitch.combo_name("restore", "pause"), "KEPT STILL", "RESTORE then PAUSE")
	check_eq(Glitch.combo_name("phase", "freeze"), "", "the other way round is only a chain")
	for n in Glitch.COMBOS.values():
		check(Glitch.COMBO_LINES.has(n), "%s has its line" % n)


func test_ghost_step_goes_through_frozen_arin() -> void:
	var w := await _session_in("square", "house")
	var g: GlitchController = w.glitch
	var arin: OwnerAvatar = w.area.arin
	arin.global_position = Vector2(320, 240)
	w.player.global_position = Vector2(296, 240)
	w.player.face(Vector2.RIGHT) if w.player.has_method("face") else null
	await frames(2)
	check_eq(g.combo("phase"), "", "no freeze yet: nothing to combine")
	g._fire({"id": "freeze", "node": arin, "pos": arin.global_position})
	await frames(2)
	check(arin.stunned > 0.0, "Arin is frozen")
	check_eq(g.combo("phase"), "GHOST STEP", "PHASE straight after is GHOST STEP")
	var t: Dictionary = g.find_target()
	check(t.get("id", "") == "phase" and t.get("through", false), "the hold now means: through him")
	check(t.pos.x > arin.global_position.x, "landing on his far side (%s)" % str(t.get("pos")))
	var p := ActionPreview.describe(t, w)
	check("GHOST STEP" in ActionPreview.prompt(p, "E"), "the prompt names it before it is paid: %s" % ActionPreview.prompt(p, "E"))
	g._cooldown = 0.0
	g._fire(t)
	await frames(2)
	check(w.player.global_position.x > arin.global_position.x, "she is past him")
	check(w.ghost_t > 0.0 and w.player.modulate.a < 0.9, "and half there, visibly")
	w.kill("overwritten", "arin")
	check_eq(w.ending, "", "his touch does nothing while it lasts")
	await wait(Glitch.GHOST_TIME + 0.3)
	check(w.player.modulate.a > 0.95, "then she is solid again")
	w.kill("overwritten", "arin")
	check_eq(w.ending, "death", "and his touch is his touch")
	await wait_for_new_session(w)


func test_ghost_step_needs_him_frozen_and_close() -> void:
	var w := await _session_in("square", "house")
	var g: GlitchController = w.glitch
	var arin: OwnerAvatar = w.area.arin
	arin.global_position = Vector2(320, 240)
	w.player.global_position = Vector2(296, 240)
	g._pay("freeze")  # the price paid, but Arin was not the one frozen
	check_eq(g.combo("phase"), "", "freezing someone else is only a chain")
	arin.stun(2.0)
	w.player.global_position = Vector2(200, 240)
	check_eq(g.combo("phase"), "", "too far from him: only a chain")


func test_wrong_half_sends_the_cursor_to_the_other_side() -> void:
	memory().met_archivist = true
	var w := await _session_in("edge", "south")
	var g: GlitchController = w.glitch
	var cursor: OwnerCursor = w.area.cursor
	w.player.global_position = Vector2(w.area.bounds.position.x + 60, 200)
	cursor.global_position = w.player.global_position + Vector2(30, 0)
	g._pay("decoy")
	var t := {"id": "blind", "node": cursor, "pos": cursor.global_position}
	check_eq(g.combo("blind"), "WRONG HALF", "BLIND straight after DECOY is WRONG HALF")
	check("WRONG HALF" in ActionPreview.prompt(ActionPreview.describe(t, w), "E"), "named on the prompt")
	g._cooldown = 0.0
	g._fire(t)
	check(cursor.misled > 0.0, "the cursor is misled")
	check(cursor._goal.x > w.area.bounds.get_center().x, "its goal is in the half she is not in")
	for i in 270:
		cursor._physics_process(1.0 / 30.0)
		if cursor.misled <= 0.0:
			break
		check(cursor.position.x > w.area.bounds.position.x + 60 + 20 or i < 60, "it stays away from her while misled") if i % 40 == 0 else null
	check(cursor._select <= 0.0, "and never starts a click meanwhile")
	check(cursor.misled <= 0.0, "for %.0f seconds, then it is over" % Glitch.WRONG_HALF_TIME)


func test_kept_still_holds_a_restored_person_and_nothing_deletes_them() -> void:
	var w := await _session_in("square", "house")
	var g: GlitchController = w.glitch
	var wren: Npc = w.area.wren
	wren.delete()
	await wait(2.5)
	check(not wren.is_present(), "Wren is deleted")
	g._fire({"id": "restore", "node": wren, "pos": wren.global_position})
	await frames(2)
	check(wren.is_present(), "restored")
	check_eq(g.combo("pause"), "KEPT STILL", "PAUSE straight after is KEPT STILL")
	var t := {"id": "pause", "node": null, "pos": w.player.global_position}
	check("KEPT STILL" in ActionPreview.prompt(ActionPreview.describe(t, w), "E"), "named on the prompt")
	g._cooldown = 0.0
	g._fire(t)
	check(wren.kept > 0.0 and wren.frozen > 0.0, "she stands where she is")
	check(not wren.delete(), "and cannot be deleted")
	check(wren.is_present(), "still here")
	wren.kept = 0.01
	await wait(0.2)
	check(wren.delete(), "when the time is up she can be taken again")
