extends "res://tests/test_case.gd"
## A screenshot of the screenshots. --tour --filter=tour_screenshots


func test_stills() -> void:
	memory().met_archivist = true
	var w := await start_session()
	await go_to(w, "shots", "hatch")
	await wait(1.2)
	await shot("shots_first")
	w.area.advance()
	w.area.advance()
	w.player.global_position = Screenshots.CAPTION_POS + Vector2(-30, 40)
	await wait(1.0)
	await shot("shots_last")
