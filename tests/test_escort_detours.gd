extends "res://tests/test_case.gd"
## Whoever walks with Rue comes down into the two side places and back.


func test_an_escort_follows_into_the_older_saves_and_the_screenshots() -> void:
	memory().met_archivist = true
	var w := await start_session()
	await go_to(w, "square", "house")
	w.start_escort(w.area.wren)
	await frames(3)
	check_eq(w.escort_id(), "wren", "Wren walks with her")
	for place: Array in [["archive", "west"], ["saves", "log"], ["archive", "saves"], ["shots", "hatch"], ["archive", "shots"]]:
		w.escort.global_position = w.player.global_position + Vector2(10, 0)  # at her side, inside the leash
		await go_to(w, place[0], place[1])
		await frames(4)
		print("ESCORT in %s: %s" % [place[0], w.escort_id()])
		check_eq(w.escort_id(), "wren", "still with her in %s" % place[0])
	# He cannot delete her from a place he is not looking at.
	w.escort.global_position = w.player.global_position + Vector2(10, 0)
	await go_to(w, "shots", "hatch")
	await frames(3)
	w.director.awareness = OwnerDirector.HUNT
	w.owner_moves._next_wren = 0.0
	w.owner_moves.wren_delete = 0.5
	w.owner_moves._update_wren(OwnerMoves.WREN_DELETE_TIME * 2.0, OwnerDirector.HUNT)
	check_eq(w.escort_id(), "wren", "not deleted in the screenshots, however long it takes")
	check(absf(w.owner_moves.wren_delete - 0.5) < 0.01, "a ring already closing waits")
	for id in OwnerMoves.UNWATCHED:
		check(id in ["cutroom", "saves", "shots"], "%s is one of the three places he is not looking at" % id)
