extends "res://tests/test_case.gd"
## Control remapping (backlog B7): keyboard keys for moving, interacting and
## pausing can be changed; conflicts are refused; prompts follow; it's kept;
## the arrow keys and Esc always still work.


func after_each() -> void:
	settings().reset_binds()
	super()


func _press(code: int, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = pressed
	Input.parse_input_event(e)
	# Delivered now, not at the next frame's flush (which a test run first
	# in a fresh engine can miss).
	Input.flush_buffered_events()


func test_rebinding_interact_moves_the_key_and_the_prompt() -> void:
	check_eq(settings().bind_key("interact", KEY_F), "", "interact -> F")
	_press(KEY_F, true)
	await frames(1)
	check(Input.is_action_pressed("interact"), "F interacts")
	_press(KEY_F, false)
	_press(KEY_E, true)
	await frames(1)
	check(not Input.is_action_pressed("interact"), "E no longer does")
	_press(KEY_E, false)
	_press(KEY_SPACE, true)
	await frames(1)
	check(Input.is_action_pressed("interact"), "Space still does (a fixed fallback)")
	_press(KEY_SPACE, false)
	check_eq(settings().glyph("interact"), "F", "prompts say F")


func test_a_key_in_use_is_refused() -> void:
	var why: String = settings().bind_key("move_up", KEY_D)
	check(why.contains("Move right"), "D is moving right: refused (%s)" % why)
	why = settings().bind_key("interact", KEY_UP)
	check(why.contains("Move up"), "the arrow keys are kept for moving (%s)" % why)
	why = settings().bind_key("interact", KEY_ESCAPE)
	check(why != "", "Esc is kept for pausing")
	check_eq(settings().key_for("move_up"), KEY_W, "nothing changed")


func test_movement_keys_and_arrows() -> void:
	check_eq(settings().bind_key("move_up", KEY_I), "", "up -> I")
	_press(KEY_I, true)
	await frames(1)
	check(Input.is_action_pressed("move_up"), "I moves up")
	_press(KEY_I, false)
	_press(KEY_UP, true)
	await frames(1)
	check(Input.is_action_pressed("move_up"), "the up arrow still does")
	_press(KEY_UP, false)
	check(settings().glyph("move").begins_with("IASD"), "the move prompt names the keys (%s)" % settings().glyph("move"))


func test_pause_rebound_keeps_escape() -> void:
	check_eq(settings().bind_key("pause", KEY_P), "", "pause -> P")
	_press(KEY_ESCAPE, true)
	await frames(1)
	check(Input.is_action_pressed("pause"), "Esc still pauses")
	_press(KEY_ESCAPE, false)
	check_eq(settings().glyph("pause"), "P / ESC", "and the prompt says both")


func test_kept_across_launches_and_reset() -> void:
	settings().bind_key("interact", KEY_G)
	settings().key_binds.clear()
	settings()._load()
	settings().apply_binds()
	check_eq(settings().key_for("interact"), KEY_G, "read back from the settings file")
	settings().reset_binds()
	check_eq(settings().key_for("interact"), KEY_E, "reset: E again")
	check_eq(settings().glyph("move"), "WASD / ARROWS", "and the move prompt as before")


func test_the_settings_panel_rebinds() -> void:
	var panel := SettingsPanel.new()
	tree.root.add_child(panel)
	await frames(2)
	panel._start_binding("interact")
	check(panel._bind_buttons.interact.text.contains("press a key"), "it waits for a key")
	var e := InputEventKey.new()
	e.physical_keycode = KEY_R
	e.pressed = true
	panel._input(e)
	check_eq(settings().key_for("interact"), KEY_R, "the key pressed is the binding")
	check(panel._bind_buttons.interact.text.ends_with("R"), "and the button says so (%s)" % panel._bind_buttons.interact.text)
	panel._start_binding("interact")
	e = InputEventKey.new()
	e.physical_keycode = KEY_D
	e.pressed = true
	panel._input(e)
	check(panel._bind_note.text.contains("not changed"), "a conflict is explained (%s)" % panel._bind_note.text)
	panel.queue_free()
	await frames(1)


func test_goal_rebinds_keeps_tab_and_updates_the_hud() -> void:
	check_eq(settings().bind_key("goal", KEY_G), "", "goal -> G")
	_press(KEY_G, true)
	await frames(1)
	check(Input.is_action_pressed("goal"), "G opens the goal")
	_press(KEY_G, false)
	_press(KEY_Q, true)
	await frames(1)
	check(not Input.is_action_pressed("goal"), "Q no longer opens the goal")
	_press(KEY_Q, false)
	_press(KEY_TAB, true)
	await frames(1)
	check(Input.is_action_pressed("goal"), "Tab remains the fixed fallback")
	_press(KEY_TAB, false)
	settings().using_touch = false
	settings().using_gamepad = false
	check_eq(Hud.goal_key_label(), "G", "the HUD shows the actual binding")
	var hud := Hud.new()
	tree.root.add_child(hud)
	hud.show_objective("Read the rest", "There is a longer hint.")
	check(hud._objective.text.contains("[G]"), "the visible row shows G")
	settings().bind_key("goal", KEY_H)
	await frames(2)
	check(hud._objective.text.contains("[H]") and not hud._objective.text.contains("[G]"), "an existing row updates without a mission change")
	settings().using_gamepad = true
	await frames(2)
	check(hud._objective.text.contains("[Y]"), "device switching updates the same visible row")
	settings().using_gamepad = false
	settings().bind_key("goal", KEY_G)
	hud.queue_free()
	await frames(2)
	check(settings().bind_key("interact", KEY_G) != "", "goal's key cannot also interact")
	check(settings().bind_key("interact", KEY_TAB) != "", "Tab is reserved for the goal")
	settings().key_binds.clear()
	settings()._load()
	settings().apply_binds()
	check_eq(settings().key_for("goal"), KEY_G, "the binding survives load")
	settings().reset_binds()
	check_eq(settings().key_for("goal"), KEY_Q, "reset restores Q")


func test_old_q_and_tab_bindings_do_not_double_activate_the_goal() -> void:
	settings().key_binds = {"interact": KEY_Q, "move_up": KEY_TAB}
	settings().save()
	settings()._load()
	settings().apply_binds()
	check_eq(settings().key_for("interact"), KEY_Q, "keep the old Q customisation")
	check(settings().key_for("goal") != KEY_Q, "the new goal gets a free key")
	check_eq(settings().key_for("move_up"), KEY_UP, "the old conflicting Tab uses its safe movement fallback")
	_press(KEY_Q, true)
	await frames(1)
	check(Input.is_action_pressed("interact") and not Input.is_action_pressed("goal"), "Q only interacts")
	_press(KEY_Q, false)
	_press(KEY_TAB, true)
	await frames(1)
	check(Input.is_action_pressed("goal") and not Input.is_action_pressed("move_up"), "Tab only opens the goal")
	_press(KEY_TAB, false)
