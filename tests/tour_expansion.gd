extends "res://tests/test_case.gd"
## Captures of the expansion's two places and the Archive's new door
## (docs/production/EXPANSION_2026-11-09.md). Not playtest evidence. Run with
## --tour --filter=tour_expansion --screenshots=<directory> (needs a display).


func _quiet() -> void:
	settings().reduce_flashing = true
	settings().glitch_intensity = 0.0
	settings().tutorial_tips = false


func _met() -> Node:
	memory().met_archivist = true
	var w := await start_session()
	w.flags["pointer"] = true
	Relationships.add("archivist.pointer")
	Relationships.add("archivist.introduced")
	return w


func test_archive_door() -> void:
	_quiet()
	var w := await _met()
	await go_to(w, "archive", "cutroom")
	await wait(1.0)
	await shot("exp_archive_door")


func test_cut_room_start_and_midway() -> void:
	_quiet()
	var w := await _met()
	await go_to(w, "cutroom", "door")
	await wait(1.0)
	await shot("exp_cutroom_start")
	var a: CutRoom = w.area
	a.guards[0] = CutRoom.cell_centre(CutRoom.NOTCH_A[1])
	a.guards[1] = CutRoom.cell_centre(Vector2i(9, 3))
	w.player.global_position = CutRoom.cell_centre(Vector2i(12, 10))
	await wait(0.4)
	await shot("exp_cutroom_notch")
	a.guards[0] = CutRoom.cell_centre(CutRoom.PLATE_A) + Vector2(0, 2)
	a.guards[1] = CutRoom.cell_centre(CutRoom.PLATE_B) + Vector2(-2, 0)
	a.step_guards(Vector2(1, -1))
	w.player.global_position = CutRoom.LOCKER_POS + Vector2(0, 16)
	await wait(2.5)
	await shot("exp_cutroom_open")


func test_system_menu() -> void:
	_quiet()
	var m := memory()
	m.knows_truth = true
	m.sessions = 1
	m.begin_session()
	for id: String in ["wren", "mira", "tobben"]:
		m.fray(id, "archive")
	m.record_quit()
	var w := await start_session()
	await go_to(w, "sysmenu", "slot")
	var a: SystemMenu = w.area
	a.set_owner_paused(true)
	await wait(1.0)
	await shot("exp_sysmenu_arrival")
	w.player.global_position = SystemMenu.pad("saves") + Vector2(0, 2)
	a.target = 2
	a.phase = SystemMenu.Phase.BLINK
	a._taking = "saves"
	a._take_t = 0.7
	await wait(0.3)
	await shot("exp_sysmenu_blink")
	a.phase = SystemMenu.Phase.CONFIRM
	a.left = a.confirm_time() * 0.4
	await wait(0.2)
	await shot("exp_sysmenu_delete")
	a.taken.assign(["saves", "settings", "users"])
	a.link.open = true
	a.target = -1
	w.player.global_position = SystemMenu.pad("link") + Vector2(-20, 0)
	await wait(0.4)
	await shot("exp_sysmenu_link")


func test_fireworks() -> void:
	_quiet()
	var m := memory()
	m.meet("tobben", "square")
	m.guestbook_restored = true
	var w := await start_session()
	await go_to(w, "square", "house")
	var a: VillageSquare = w.area
	a.fireworks_armed = true
	w.player.global_position = VillageSquare.WELL.get_center() + Vector2(0, 30)
	a._fireworks_process()
	await wait(4.0)
	await shot("exp_fireworks")


func test_pips_den() -> void:
	_quiet()
	memory().found_pip = true
	var w := await start_session()
	await go_to(w, "oob", "anchor")
	w.player.global_position = OutOfBounds.PIP_DEN.get_center() + Vector2(14, 10)
	if w.pip:
		w.pip.arrive(OutOfBounds.PIP_DEN.get_center() + Vector2(-16, 12))
	await wait(1.2)
	await shot("exp_pip_den")


func test_miras_sill() -> void:
	_quiet()
	var m := memory()
	m.meet("mira", "room")
	m.mira_quest = "pinned"
	for e: String in ["mira.pinned", "mira.asked_beyond", "mira.keep_wick", "mira.gave_wick", "mira.keep_page", "mira.gave_page", "mira.keep_dark", "mira.gave_dark"]:
		Relationships.add(e)
	var w := await start_session()
	w.player.global_position = ArinsRoom.MIRA_WINDOW + Vector2(30, 40)
	await wait(1.0)
	await shot("exp_mira_sill")
