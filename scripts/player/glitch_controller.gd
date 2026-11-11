class_name GlitchController
extends Node2D
## Reads [E]: a tap interacts as always; holding it charges a glitch (see
## Glitch) on whatever it targets, and firing it costs awareness.
##
## Target, in order: the nearest glitchable thing in range (Arin, people,
## notes, a locked door, the cursor, the eraser's void, someone deleted),
## else the wall in front of you (PHASE), else yourself (DECOY while you're
## running, PAUSE while you stand still).
##
## While charging, a ring fills around Rue and a buzz rises; the target gets
## magenta brackets with the glitch's name and cost. When it fires, the
## target tears (GlitchBurst), the screen jolts, the cost flies up to the
## awareness meter, and the owner says something the first time.

## Holding shorter than this is a tap (interact).
const HOLD_START := 0.22
const COOLDOWN := 0.6
const MAGENTA := Color(1.0, 0.25, 0.6)
const CYAN := Color(0.55, 0.95, 1.0)
## PHASE needs a wall (or a gap in the floor) this close in front of you.
const PHASE_PROBE := 9.0
## A charge released before this fraction of its hold time counts as a tap.
const TAP_FRACTION := 0.5

var world: World
## Debug: every glitch, whatever your memories.
var unlock_all := false
## What holding [E] would hit right now: {"id", "pos", "node"} or {}.
var target: Dictionary = {}
## What it will do (ActionPreview.describe), kept in step with `target`.
var preview: Dictionary = {}

var _pressing := false
var _seen_touch_serial := TouchControls.interact_serial
var _press_touch_serial := -1
var _held := 0.0
var _charge := 0.0
var _cooldown := 0.0
var _loop: AudioStreamPlayer
var _reacted: Dictionary = {}
var _probe_shape := RectangleShape2D.new()
var _probe_params := PhysicsShapeQueryParameters2D.new()
var _charge_label: Label
var _t := 0.0
## The last glitch fired, and when (seconds of this controller's clock): a
## different one inside Glitch.CHAIN_WINDOW is a chain.
var _last_id := ""
var _last_at := -1000.0
var _chain_told := false


## Whether firing `id` now would ride the last glitch (Glitch.CHAIN_*).
func chains(id: String) -> bool:
	return _last_id != "" and id != _last_id and id != "shed" and _t - _last_at <= Glitch.CHAIN_WINDOW


## The named combination that firing `id` now would complete ("" if none):
## a chain whose pair has a name, with what the first half touched still
## there to be used (frozen Arin, the person just restored).
func combo(id: String) -> String:
	if not chains(id):
		return ""
	var title := Glitch.combo_name(_last_id, id)
	match title:
		"GHOST STEP":
			return title if _ghost_landing() != Vector2.INF else ""
		"KEPT STILL":
			return title if _last_node is Npc and is_instance_valid(_last_node) and (_last_node as Npc).is_present() else ""
	return title


## Where GHOST STEP lands: the far side of frozen Arin, on free ground.
func _ghost_landing() -> Vector2:
	if world.area == null:
		return Vector2.INF
	var arin: Variant = world.area.get("arin")
	if not (arin is OwnerAvatar) or arin.stunned <= 0.0:
		return Vector2.INF
	var p := world.player.global_position
	var to: Vector2 = arin.global_position - p
	if to.length() > Glitch.GHOST_REACH or to.length() < 1.0:
		return Vector2.INF
	var q: Vector2 = arin.global_position + to.normalized() * Glitch.GHOST_PAST
	return Vector2.INF if not world.area.bounds.has_point(q) or _obstacle(q) else q


var _last_node: Variant = null


func _ready() -> void:
	z_index = 16
	_probe_shape.size = Vector2(7, 7)
	_probe_params.shape = _probe_shape
	_probe_params.exclude = [world.player.get_rid()]
	_loop = Sfx.loop_player("glitch_charge", self)
	_charge_label = Label.new()
	_charge_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_charge_label.add_theme_font_override("font", UiStyle.system_font())
	var backing := StyleBoxFlat.new()
	backing.bg_color = Color(0.02, 0.02, 0.03, 0.94)
	backing.content_margin_left = 4
	backing.content_margin_right = 4
	backing.content_margin_top = 2
	backing.content_margin_bottom = 2
	_charge_label.add_theme_stylebox_override("normal", backing)
	_charge_label.visible = false
	add_child(_charge_label)


func unlocked(id: String) -> bool:
	return Glitch.is_unlocked(id, OwnerMemory.fragments.size(), unlock_all)


func is_charging() -> bool:
	return _charge > 0.0


func _process(delta: float) -> void:
	var new_touch := TouchControls.interact_serial > _seen_touch_serial
	_seen_touch_serial = TouchControls.interact_serial
	if (new_touch and TouchControls.canceled_interact_serial == _seen_touch_serial) \
			or (_press_touch_serial >= 0 and TouchControls.canceled_interact_serial >= _press_touch_serial):
		_cancel()
		_press_touch_serial = -1
		_update_prompt()
		queue_redraw()
		return
	_t += delta
	var cooldown_before := _cooldown
	_cooldown = maxf(0.0, _cooldown - delta)
	if not world.can_act():
		_cancel()
		target = {}
		_update_prompt()
		queue_redraw()
		return
	# A press the HUD just used (closing a chat, picking a choice) isn't ours.
	var fresh_touch := new_touch and _seen_touch_serial > world.hud.interact_used_touch_serial
	var keyboard_press := Input.is_action_just_pressed("interact") and not new_touch \
		and not TouchControls.interact_held and Engine.get_process_frames() - world.hud.interact_used_frame > 1
	if not _pressing and (fresh_touch or keyboard_press):
		_pressing = true
		_press_touch_serial = _seen_touch_serial if new_touch else -1
		_held = 0.0
		_charge = 0.0
	if not _pressing:
		_retarget(delta)
	if _pressing:
		if Input.is_action_pressed("interact") or (_press_touch_serial >= 0 and TouchControls.interact_held):
			var held_before := _held
			_held += delta
			if _held >= HOLD_START and _cooldown <= 0.0:
				# Only the part of this frame after BOTH gates contributes.
				# Counting the whole crossing frame made low FPS charge faster.
				var blocked := maxf(maxf(0.0, HOLD_START - held_before), cooldown_before)
				var eligible := maxf(0.0, delta - blocked)
				if eligible > 0.0:
					_charge_up(eligible)
		else:
			# Released: a short press (or a hold with nothing to glitch) is a tap.
			# Let go early in a charge and it's still a tap (it was a long-ish
			# press, not a glitch); later, a soft "cancelled" so it's never silent.
			if _charge <= 0.0:
				world.tap_interact()
			elif not target.is_empty() and _charge < Glitch.hold_time(target.id) * TAP_FRACTION:
				world.tap_interact()
			else:
				Sfx.play("denied", -10.0, 1.3)
			_cancel()
	_update_prompt()
	queue_redraw()


## A new target takes over only after it has stayed the best for a moment
## (or the old one is gone): standing between two things, the prompt and the
## brackets don't flicker from one to the other.
const RETARGET_DELAY := 0.15
var _candidate: Dictionary = {}
var _candidate_t := 0.0


func _retarget(delta: float) -> void:
	var best := find_target()
	if _same(best, target):
		_candidate = {}
		return
	# Only a switch between two things in the world waits; Rue's own actions
	# (PAUSE standing still, DECOY running, PHASE at a wall) follow at once.
	var objects: bool = target.get("node") != null and best.get("node") != null and best.id != "scrub" and target.id != "scrub"
	if target.is_empty() or best.is_empty() or not objects or not _still_valid(target):
		target = best
		_candidate = {}
		return
	if _same(best, _candidate):
		_candidate_t += delta
		if _candidate_t >= RETARGET_DELAY:
			target = best
			_candidate = {}
	else:
		_candidate = best
		_candidate_t = 0.0


static func _same(a: Dictionary, b: Dictionary) -> bool:
	if a.is_empty() or b.is_empty():
		return a.is_empty() and b.is_empty()
	return a.id == b.id and a.get("node") == b.get("node")


func _charge_up(delta: float) -> void:
	if _charge <= 0.0:
		# The thing the prompt named when the press began: never re-picked
		# mid-hold, so a hold can't land on something else.
		if target.is_empty():
			target = find_target()
		if target.is_empty():
			return
		if not _still_valid(target):
			_fizzle()
			return
	elif not _still_valid(target):
		_fizzle()
		return
	_charge += delta
	var need: float = Glitch.hold_time(target.id)
	var k := clampf(_charge / need, 0.0, 1.0)
	_loop.volume_db = Sfx.LEVEL["glitch_charge"] + linear_to_db(maxf(0.25 + 0.75 * k, 0.001) * Sfx.harshness())
	_loop.pitch_scale = 0.7 + 0.9 * k
	world.fx.noise(0.15 + 0.35 * k, 0.1)
	if _charge >= need:
		_fire(target)


func _cancel() -> void:
	_pressing = false
	_press_touch_serial = -1
	_held = 0.0
	_charge = 0.0
	if _charge_label:
		_charge_label.visible = false
	if _loop:
		_loop.volume_db = -80.0


func _fizzle() -> void:
	Sfx.play("denied", -6.0, 1.4)
	_cancel()
	_cooldown = COOLDOWN


# --- targeting ----------------------------------------------------------------------

func find_target() -> Dictionary:
	var area := world.area
	if area == null:
		return {}
	var p := world.player.global_position
	# A thin story partition is an explicit PHASE affordance. A friendly NPC
	# behind Rue must not steal it just because FREEZE has a larger radius.
	if unlocked("phase") and _blocker(p + world.player.facing() * PHASE_PROBE) is CrackedWall:
		var landing := phase_landing()
		if landing != Vector2.INF:
			return {"id": "phase", "node": null, "pos": landing}
	# GHOST STEP: straight after freezing Arin, PHASE means through him.
	if unlocked("phase") and chains("phase") and _last_id == "freeze":
		var through := _ghost_landing()
		if through != Vector2.INF:
			return {"id": "phase", "node": null, "pos": through, "through": true}
	var best := {}
	var best_score := INF
	var candidates: Array = []
	var arin: Variant = area.get("arin")
	var arin_in_reach := false
	if arin is OwnerAvatar and arin.stunned <= 0.0:
		candidates.append(["freeze", arin, arin.global_position, Glitch.DEFS.freeze.range])
		arin_in_reach = p.distance_to(arin.global_position) <= Glitch.DEFS.freeze.range
	# Beside someone, knowing what she is, unwatched: she can leave this body
	# instead (not a glitch: World.can_shed). Never when Arin is in reach:
	# then the hold means FREEZE on Arin.
	if not arin_in_reach:
		for node in area.interactables:
			if node is Npc and world.can_shed(node) and p.distance_to(node.global_position) <= Glitch.SHED.range:
				return {"id": "shed", "node": node, "pos": node.global_position}
	for node in area.interactables:
		if node is Npc:
			# With Arin in reach, FREEZE means Arin: never the friend you're
			# hiding beside.
			if node.is_present() and node.frozen <= 0.0 and not arin_in_reach:
				candidates.append(["freeze", node, node.global_position, 40.0])
			elif node.state == Npc.State.DELETED:
				candidates.append(["restore", node, node.global_position, Glitch.DEFS.restore.range])
		elif node is Note and not node.falsified:
			candidates.append(["falsify", node, node.global_position, Glitch.DEFS.falsify.range])
	var door: Variant = area.get("door")
	if door is Door and door.state == Door.State.LOCKED and not door.is_forced_open():
		candidates.append(["unlock", door, door.global_position, Glitch.DEFS.unlock.range])
	var cursor: Variant = area.get("cursor")
	if cursor is OwnerCursor and cursor.blinded <= 0.0:
		candidates.append(["blind", cursor, cursor.global_position, Glitch.DEFS.blind.range])
	if area.erasure and unlocked("scrub"):
		var cell := area.erasure.nearest_cell(p, Glitch.DEFS.scrub.range)
		if cell != Vector2.INF:
			candidates.append(["scrub", area.erasure, cell, Glitch.DEFS.scrub.range])
	for c in candidates:
		if not unlocked(c[0]):
			continue
		var score: float = p.distance_to(c[2]) / float(c[3])
		if score <= 1.0 and score < best_score:
			best_score = score
			best = {"id": c[0], "node": c[1], "pos": c[2]}
	if not best.is_empty():
		return best
	var landing := phase_landing()
	if landing != Vector2.INF and unlocked("phase"):
		return {"id": "phase", "node": null, "pos": landing}
	var moving: bool = world.player.velocity.length() > 10.0
	if moving and unlocked("decoy"):
		return {"id": "decoy", "node": null, "pos": p}
	if not moving and unlocked("pause") and not world.is_owner_paused():
		return {"id": "pause", "node": null, "pos": p}
	return {}


func _still_valid(t: Dictionary) -> bool:
	var node: Variant = t.get("node")
	if node != null and not is_instance_valid(node):
		return false
	if t.id in ["phase", "decoy", "pause"]:
		return true
	var reach: float = Glitch.reach(t.id) * 1.4
	return world.player.global_position.distance_to(t.pos if node == null or t.id == "scrub" else node.global_position) <= maxf(reach, 56.0)


## Where PHASE would put you: just past the wall (or floor gap) in front of
## you, inside the area, on solid ground. Vector2.INF if nowhere.
func phase_landing() -> Vector2:
	var area := world.area
	var p := world.player.global_position
	var dir: Vector2 = world.player.facing()
	if not _obstacle(p + dir * PHASE_PROBE):
		return Vector2.INF
	var reach := Glitch.PHASE_RANGE_PROP if _blocker(p + dir * PHASE_PROBE) is DragProp else Glitch.PHASE_RANGE
	var d := 12.0
	while d <= reach:
		var q := p + dir * d
		if not area.bounds.grow(-5.0).has_point(q):
			return Vector2.INF
		if not _obstacle(q):
			return q
		d += 2.0
	return Vector2.INF


## A wall here, or (out of bounds) no floor here.
func _obstacle(q: Vector2) -> bool:
	if world.area.has_method("floor_at") and not world.area.floor_at(q):
		return true
	return _blocker(q) != null


## The solid thing at q (null if none).
func _blocker(q: Vector2) -> Object:
	_probe_params.transform = Transform2D(0.0, q + Vector2(0, 2))
	_probe_params.collision_mask = world.player.collision_mask
	var hits := world.get_world_2d().direct_space_state.intersect_shape(_probe_params, 1)
	return null if hits.is_empty() else hits[0].collider


# --- firing --------------------------------------------------------------------------

func _fire(t: Dictionary) -> void:
	var id: String = t.id
	var node: Variant = t.get("node")
	if id != "shed":
		PlaytestLog.mark("glitch", id)
		PlaytestLog.mark("FIRST GLITCH", id, true)
	# Checked again at the end of the hold: what was promised still holds.
	var now := ActionPreview.describe(t, world)
	if not now.available:
		world.hud.say("%s  ·  %s" % [now.title, now.reason], "system")
		_fizzle()
		return
	if id == "shed":
		# No price, no count, no owner reaction: it asks first.
		_cancel()
		_cooldown = COOLDOWN
		world.offer_shed(node)
		return
	var pos: Vector2 = t.pos
	var burst_size := Vector2(24, 30)
	var named := combo(id)
	match id:
		"phase":
			var landing := _ghost_landing() if t.get("through", false) else phase_landing()
			if landing == Vector2.INF or landing.distance_to(t.pos) > 2.0:
				# Revalidate, but never silently replace the promised landing
				# when Rue turns/moves or a crate/floor changes during the hold.
				world.hud.say("PHASE cancelled: the landing changed.", "system")
				_fizzle()
				return
			GlitchBurst.at(world, world.player.global_position, Vector2(16, 26), 0.4)
			world.player.phase_to(landing)
			pos = landing
			Sfx.play("phase")
		"freeze":
			if node is OwnerAvatar:
				node.stun(Glitch.FREEZE_TIME)
			else:
				node.freeze(Glitch.FREEZE_TIME)
		"falsify":
			node.falsify()
			world.director.believe_lie(Glitch.LIE_TIME)
			burst_size = Vector2(20, 14)
		"unlock":
			node.force_open(Glitch.UNLOCK_TIME)
			burst_size = Vector2(36, 14)
		"decoy":
			world.spawn_decoy()
		"scrub":
			node.scrub(pos, 28.0)
			burst_size = Vector2(56, 56)
		"blind":
			node.blind(Glitch.BLIND_TIME)
			burst_size = Vector2(20, 24)
		"restore":
			if node.restore():
				world.note_restored(node.npc_id)
		"pause":
			world.pause_owner(Glitch.PAUSE_TIME)
			burst_size = Vector2(40, 40)
	match named:
		"GHOST STEP":
			world.ghost_step(Glitch.GHOST_TIME)
		"WRONG HALF":
			if node is OwnerCursor:
				node.mislead(Glitch.WRONG_HALF_TIME)
		"KEPT STILL":
			(_last_node as Npc).keep_still(Glitch.KEPT_TIME)
	if named != "":
		PlaytestLog.mark("combination", named)
		world.hud.say(Glitch.COMBO_LINES[named], "system")
		GlitchBurst.at(world, pos, burst_size * 1.6, 0.5)
	GlitchBurst.at(world, pos, burst_size)
	GlitchScar.leave(world.area, pos, Glitch.cost(id))
	_last_node = node
	_pay(id)
	_cancel()
	_cooldown = COOLDOWN


## The price: awareness, felt on the screen, the meter and in the owner's voice.
func _pay(id: String) -> void:
	var cost := Glitch.cost(id)
	if chains(id):
		cost = Glitch.chained(cost)
		if not _chain_told:
			_chain_told = true
			world.hud.say("CHAIN  ·  a different glitch, straight after the last: half the price.", "system")
	_last_id = id
	_last_at = _t
	OwnerMemory.note_glitch(id)
	world.director.add_awareness(cost)
	world.hud.glitch_cost(cost)
	world.fx.spike(0.3 + cost * 0.02, 0.35)
	world.fx.noise(0.6, 0.35)
	# The world shudders: the save felt that. So does your hand.
	world.fx.shake(1.5 + cost * 0.15)
	Settings.buzz(30 + int(cost * 2.0))
	Sfx.play("glitch_fire", 0.0, 1.0 + randf_range(-0.05, 0.05))
	world.glitches_used += 1
	OwnerMemory.session_glitches += 1
	OwnerMemory.total_glitches += 1
	world.owner_moves.on_glitch(id)
	if not _reacted.has(id):
		_reacted[id] = true
		get_tree().create_timer(0.7).timeout.connect(_react.bind(id))
	elif Story.GLITCH_ESCALATION.has(world.glitches_used):
		# The more you break, the less patient the owner gets.
		var line: String = Story.GLITCH_ESCALATION[world.glitches_used]
		get_tree().create_timer(0.9).timeout.connect(func() -> void:
			if is_inside_tree() and world.ending == "":
				world.director.say(line))


func _react(id: String) -> void:
	if is_inside_tree() and world.ending == "":
		world.director.say(Glitch.OWNER_REACTION[id])


# --- feedback ------------------------------------------------------------------------

func _update_prompt() -> void:
	var charging := _charge > 0.0 and not target.is_empty()
	if _charge_label:
		_charge_label.visible = charging
		if charging:
			var percent := mini(99, floori(_charge / Glitch.hold_time(target.id) * 100.0))
			_charge_label.text = "%s %d%%" % [Glitch.SHED.name if target.id == "shed" else Glitch.DEFS[target.id].name, percent]
			_charge_label.add_theme_font_size_override("font_size", roundi(9 * Settings.text_scale()))
			_charge_label.reset_size()
			var at := world.player.global_position + Vector2(-_charge_label.size.x * 0.5, 18)
			at = at.clamp(Vector2(8, 8), Vector2(632, 352) - _charge_label.size)
			_charge_label.global_position = at
	# One description for the prompt, the touch button and the commit.
	preview = ActionPreview.describe(target, world)
	world.hud.preview_cost(float(preview.cost) if charging else 0.0)
	if world.touch:
		world.touch.hold_label = "" if target.is_empty() or _cooldown > 0.0 else ActionPreview.short(preview).to_upper()
		world.touch.hold_progress = clampf(_charge / float(preview.hold), 0.0, 1.0) if charging else -1.0
	if target.is_empty() or _cooldown > 0.0:
		world.hud.set_glitch_prompt("")
		return
	# It names the price ("PHASE +8"), what it takes, and the owner's reload.
	world.hud.set_glitch_prompt(ActionPreview.prompt(preview, Settings.glyph("interact")))


func _draw() -> void:
	if target.is_empty():
		return
	var p: Vector2 = world.player.global_position + Vector2(0, -6)
	var charging := _charge > 0.0
	var k := clampf(_charge / Glitch.hold_time(target.id), 0.0, 1.0) if charging else 0.0
	# Brackets on the target (not on yourself).
	if not (target.id in ["decoy", "pause"]):
		var tp: Vector2 = target.pos if target.id in ["phase", "scrub"] or target.node == null else target.node.global_position
		# Bigger and bolder on touch screens, where a thumb hides half the view.
		var big := 1.4 if Settings.using_touch else 1.0
		var pulse := 0.0 if Settings.reduce_flashing else sin(_t * (20.0 if charging else 5.0))
		var s := (12.0 - 4.0 * k) * big + pulse
		var r := Rect2(tp - global_position - Vector2(s, s + 6), Vector2(s, s) * 2.0)
		var c := MAGENTA.lerp(CYAN, k)
		c.a = 0.5 + 0.5 * k if charging else 0.45
		var arm := 4.0 * big
		var w := 2.0 if big > 1.0 else 1.0
		for corner in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
			var dx := arm if corner.x == r.position.x else -arm
			var dy := arm if corner.y == r.position.y else -arm
			draw_line(corner, corner + Vector2(dx, 0), c, w)
			draw_line(corner, corner + Vector2(0, dy), c, w)
		if target.id == "phase":
			_dotted(p + Vector2(0, 6) - global_position, tp - global_position, Color(c, 0.6))
	if charging:
		# Stable progress is readable even with reduced effects and no sound.
		var centre := p - global_position
		draw_arc(centre, 15.0, 0.0, TAU, 32, Color(0, 0, 0, 0.9), 4.0)
		draw_arc(centre, 15.0, 0.0, TAU, 32, Color(1, 1, 1, 0.15), 2.0)
		draw_arc(centre, 15.0, -PI * 0.5, -PI * 0.5 + TAU * k, 32, MAGENTA.lerp(CYAN, k), 2.0)


func _dotted(a: Vector2, b: Vector2, col: Color) -> void:
	var length := a.distance_to(b)
	var d := 0.0
	while d < length:
		draw_rect(Rect2(a.lerp(b, d / length), Vector2(1, 1)), col)
		d += 3.0
