extends "res://tests/test_case.gd"
## Seconds from pressing Load to (a) the first moment the player is moving
## and (b) Rue free to move in Arin's room, for a reading player and for a
## skipping one (improvement brief D1). Injected input, real time, the game's
## own waits. The reader reads every line for its reading time
## (StoryPacing) before pressing on, and does each festival step as soon as
## it is asked. The skipper holds Esc at every chance.
## Targets: moving within 20 s; in the room within 240 s without skipping.
## Run with --tour --filter=tour_opening_timing.

const MOVING_BY := 20.0
const ROOM_BY := 240.0

var _t0 := 0


func _s() -> float:
	return (Time.get_ticks_msec() - _t0) / 1000.0


func _load() -> void:
	settings().opening_seen = false
	tree.change_scene_to_file(TITLE_SCENE)
	await frames(5)
	_t0 = Time.get_ticks_msec()
	scene()._start()
	await wait_until(func() -> bool: return scene() is ColdOpen or scene() is Prologue, 3.0, "the opening")


func _room(path: String, card: float, moving: float) -> void:
	await wait_until(func() -> bool: return scene() is World, 400.0, "the room")
	var w := scene()
	if w is World:
		await wait_until(func() -> bool: return w._awake and not w.player.frozen and not w.hud.is_cinematic() and not w.hud.is_dialogue_open(), 120.0, "free to move in the room")
	var room := _s()
	print("OPENING  %-7s  card over %.1f s · moving %.1f s · free in Arin's room %.1f s" % [path, card, moving, room])
	check(moving <= MOVING_BY, "%s: moving within %.0f s (%.1f)" % [path, MOVING_BY, moving])
	if path == "reader":
		check(room <= ROOM_BY, "reader: in the room within %.0f s without skipping (%.1f)" % [ROOM_BY, room])


func test_b_reader() -> void:
	await _load()
	# The memory card, if it is still its own screen.
	while scene() is ColdOpen:
		var c: ColdOpen = scene()
		if c._done or c._line >= c._labels.size():
			await frames(1)
			continue
		var l: Label = c._labels[c._line]
		var line := c._line
		await wait_until(func() -> bool: return not is_instance_valid(c) or l.visible_characters >= l.text.length(), 10.0, "a card line typed")
		await wait(StoryPacing.reading_time(l.text))
		await press("interact")
		await wait_until(func() -> bool: return not is_instance_valid(c) or scene() != c or c._line != line, 3.0, "the next line")
	var card := _s()
	await wait_until(func() -> bool: return scene() is Prologue, 5.0, "the festival")
	var p: Prologue = scene()
	p.autoplay = false
	var moving := -1.0
	var read_page := ""
	while is_instance_valid(p) and scene() == p and not p._done:
		if p.story.visible:
			var page: String = "%s/%d" % [p.story.story_id, p.story.page]
			if page != read_page:
				read_page = page
				await wait(StoryPacing.reading_time(p.story._body.text))
				if is_instance_valid(p) and p.story.visible:
					p.story.advance()
		else:
			p.autoplay = true  # does the step as soon as it is asked
			if moving < 0.0:
				moving = _s()  # the first frame the festival takes her stick
		await frames(1)
	await _room("reader", card, moving)


func test_a_skipper() -> void:
	await _load()
	var card := -1.0
	var moving := -1.0
	# Hold, let go, hold again: a key still down from the last screen never
	# skips the next one.
	while not scene() is World and _s() < 120.0:
		var s := scene()
		if s is Prologue:
			if card < 0.0:
				card = _s()
			if moving < 0.0 and not (s as Prologue).story.visible and (s as Prologue).beat < Prologue.Beat.TIMELAPSE:
				moving = _s()
		var done: bool = s is Prologue and (s as Prologue)._done
		_act("ui_cancel", not done and fmod(_s(), 1.4) < 1.15)
		await frames(1)
	_act("ui_cancel", false)
	if card < 0.0:
		card = _s()
	# A skipper is never asked to move in the festival: the room is the
	# first place they can.
	var room_first := moving < 0.0
	await wait_until(func() -> bool: return scene() is World, 60.0, "the room")
	var w := scene()
	if w is World:
		await wait_until(func() -> bool: return w._awake and not w.player.frozen and not w.hud.is_cinematic() and not w.hud.is_dialogue_open(), 120.0, "free to move in the room")
	if room_first:
		moving = _s()
	await _room("skipper", card, moving)
