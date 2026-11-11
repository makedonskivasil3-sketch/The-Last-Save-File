extends "res://tests/test_case.gd"
## Screenshots of the older saves, one per year. --tour --filter=tour_save_states


func test_years() -> void:
	memory().met_archivist = true
	var w := await start_session()
	await go_to(w, "saves", "log")
	await wait(1.0)
	await shot("saves_last")
	w.player.global_position = SaveStates.POINT_MIDDLE
	w.area.load_year(SaveStates.Year.FESTIVAL)
	await wait(1.0)
	await shot("saves_festival")
