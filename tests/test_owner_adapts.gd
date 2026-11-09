extends "res://tests/test_case.gd"
## The expansion's systems: the owner patches the glitch Rue leaned on, and a
## different glitch straight after the last one chains at half price
## (docs/production/EXPANSION_2026-11-09.md §4).


func test_the_glitch_she_leaned_on_is_patched_next_session() -> void:
	var m := memory()
	m.begin_session()
	for i in 3:
		m.note_glitch("phase")
	m.note_glitch("freeze")
	m.record_quit()
	m.begin_session()
	check_eq(m.patched_glitch, "phase", "three uses of one glitch: that one is patched")
	check_eq(Glitch.cost("phase"), ceilf(8.0 * Glitch.PATCH_FACTOR), "patched costs half as much again")
	check_eq(Glitch.cost("freeze"), 6.0, "the others cost what they always did")
	check(Glitch.label("phase").ends_with("+12"), "the label names the real price: %s" % Glitch.label("phase"))
	m.record_quit()
	m.begin_session()
	check_eq(m.patched_glitch, "", "a session without leaning on anything: nothing is patched")


func test_a_light_touch_is_never_patched() -> void:
	var m := memory()
	m.begin_session()
	m.note_glitch("phase")
	m.note_glitch("phase")
	m.note_glitch("unlock")
	m.record_quit()
	m.begin_session()
	check_eq(m.patched_glitch, "", "under %d uses nothing is patched" % OwnerMemory.PATCH_MIN)


func test_the_patch_survives_a_save_and_load() -> void:
	var m := memory()
	m.begin_session()
	for i in 4:
		m.note_glitch("unlock")
	m.record_quit()
	m.begin_session()
	m.note_glitch("freeze")
	m.save_memory()
	m.load_memory()
	check_eq(m.patched_glitch, "unlock", "the patch is in the save")
	check_eq(int(m.glitch_uses.get("freeze", 0)), 1, "and so is this session's count")


func test_the_owner_says_what_he_patched() -> void:
	var m := memory()
	m.begin_session()
	for i in 3:
		m.note_glitch("freeze")
	m.record_quit()
	var w := await start_session()
	check_eq(m.patched_glitch, "freeze", "the session opened with FREEZE patched")
	var want := Glitch.OWNER_PATCHED % "FREEZE"
	var said: Array = (w.hud.history + w.hud._queue).map(func(h: Dictionary) -> String: return str(h.text))
	check(said.any(func(t: String) -> bool: return want in t), "the owner says what he patched")
	check(said.any(func(t: String) -> bool: return t.begins_with(Glitch.PATCH_TAG)), "and the system line names the price")


func test_a_different_glitch_straight_after_chains_at_half_price() -> void:
	var w := await start_session()
	var g: GlitchController = w.glitch
	check(not g.chains("freeze"), "nothing fired yet: no chain")
	var before: float = w.director.awareness
	g._pay("phase")
	check(absf(w.director.awareness - before - 8.0) < 0.5, "the first glitch costs its price (%.2f)" % (w.director.awareness - before))
	check(g.chains("freeze"), "a different glitch right after would chain")
	check(not g.chains("phase"), "the same glitch again never chains")
	var p := ActionPreview.describe({"id": "freeze", "pos": Vector2.ZERO}, w)
	check_eq(float(p.cost), 3.0, "the preview shows the chained price")
	check(Glitch.CHAIN_TAG in ActionPreview.prompt(p, "E"), "and says why: %s" % ActionPreview.prompt(p, "E"))
	before = w.director.awareness
	g._pay("freeze")
	check(absf(w.director.awareness - before - 3.0) < 0.5, "and that is what is paid (%.2f)" % (w.director.awareness - before))
	g._t += Glitch.CHAIN_WINDOW + 0.5
	check(not g.chains("phase"), "after the window the chain is gone")
