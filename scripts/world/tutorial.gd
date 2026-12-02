class_name Tutorial
extends Node
## First-session tips: how to move, that the owner is watching, how to hide,
## and that quitting counts. Shown one at a time in the HUD's tip card.
##
## The room tips play in order as soon as you wake; the contextual ones
## (interacting, the locked door, being hidden, Arin, the Archive, Slot 2)
## jump in the first time their moment comes. Each tip counts as seen (Settings.tips_seen) once it has
## been up long enough to read, so one cut short by a door or a death comes back. None
## at all with Settings > Tutorial tips off. Turning tips back on replays them.

## id -> [title, body]. {move} / {interact} / {pause} become button glyphs.
const TIPS := {
	"move": ["MOVE", "{move} to walk. You're not supposed to be here. Don't stand still for long."],
	"watched": ["THE OWNER IS WATCHING", "The bar at the top right fills while you're here, faster when you're seen or idle. Each tick is a new reaction. When it's full, they come for you."],
	"quit": ["QUITTING", "Quit while it's calm and your place is kept, free. Quit while the owner is hunting you, or with it right beside you, and it counts against you, like dying."],
	"wren": ["HIDE WITH WREN", "Some people here will protect you. In the village square, stand right beside Wren and the owner's eyes slide past you."],
	"interact": ["LOOK CLOSER", "Tap {interact} to talk, read and touch things. The prompt above the thing says what a tap does."],
	"way_out": ["LOCKED OUT", "The door is the owner's, not yours. Rooms change when the owner gets suspicious: watch the walls."],
	"hidden": ["HIDDEN", "Arin can't see you here, and the owner slowly loses track of you. But if the owner finds out who helped you, they pay for it."],
	"arin": ["ARIN IS THE OWNER", "The owner plays as Arin. Stay out of the light cone, and never let Arin touch you."],
	"quiet": ["A QUIET PLACE", "The owner can't see in here. Awareness slowly cools, but never below what the owner has already done."],
	"oob": ["THE FLOOR ISN'T THERE", "Only the anchors are solid. Chunks of floor stream in and out: cross while they're there, and get off when they flicker red."],
	"pip": ["PIP", "Pip follows you and runs ahead toward whatever you need next. Pip yips when Arin is close. The owner can't see Pip."],
	"crack": ["A THIN WALL", "Something glints behind that crack. Face the wall and hold {interact} (don't tap) to glitch through it. Every glitch costs awareness: the bar jumps."],
	"glitch": ["GLITCH", "Tapping {interact} talks. Holding it glitches whatever is in the pink brackets; the prompt says what and what it costs. Step closer to something else to change the target. The owner feels every glitch: awareness rises."],
	"bin": ["THE RECYCLE BIN", "Stand beside a deleted file to restore them. When the bin empties, a line sweeps the room: get into a system file's cyan shadow."],
	"house": ["ARIN'S HOUSE", "Arin comes home now and then: the door chimes first. Get into a closet before they walk in, and stay there until they leave."],
	"slot": ["SLOT 2", "Stand in the slot to write yourself in. It takes a few seconds, and the cursor selects anything that holds still. Lead it away first."],
}
## Shown in this order after waking.
const SEQUENCE := ["move", "watched", "quit"]
## A tip stays up at least this long, and at most this long.
const MIN_TIME := 3.5
const MAX_TIME := 8.0
## Behind the cracked wall (the first room's partition).
const NOOK := Rect2(462, 36, 82, 80)
## Breathing room between tips.
const GAP := 1.2

var _world: World
var _current := ""
var _shown_area := ""
var _shown_for := 0.0
var _gap := 1.0
var _moved := 0.0
var _last_pos := Vector2.ZERO
## The tip text as last shown (re-shown when the input device changes its glyphs).
var _shown_body := ""


## Starts the tips for this session (does nothing if tips are off or seen).
func start(world: World) -> void:
	_world = world
	_last_pos = world.player.global_position


static func _unseen(id: String) -> bool:
	return Settings.tutorial_tips and id not in Settings.tips_seen


func _process(delta: float) -> void:
	if _world == null or not Settings.tutorial_tips:
		_dismiss()
		return
	if _current != "" and _shown_area != _world.area.area_id:
		_dismiss()  # a warning about the room must not follow you into a safe area
	var hud := _world.hud
	# Tips wait while you talk, remember, or the session is ending.
	if _world.ending != "" or _world.in_cutscene() or hud.is_dialogue_open() or hud.is_cinematic() or hud.is_choosing() or hud.banner_text() != "" \
			or hud.is_warning_shown() or hud.is_area_title_shown():  # danger first; one message at a time
		if _current != "":
			hud.hide_tip(true)
		return
	var p := _world.player.global_position
	_moved += p.distance_to(_last_pos)
	_last_pos = p

	if _current != "":
		if not hud.is_tip_shown() or _body(_current) != _shown_body:
			_shown_body = _body(_current)
			hud.show_tip(_title(_current), _shown_body)  # back after a pause, or new glyphs
		_shown_for += delta
		if _shown_for >= MIN_TIME:
			_mark_seen(_current)
		# Long tips stay up long enough to read (StoryPacing), never less than MAX_TIME.
		var limit := maxf(MAX_TIME, StoryPacing.reading_time(_body(_current)) * 1.5)
		if _shown_for >= limit or (_shown_for >= MIN_TIME and _done(_current)):
			_dismiss()
		return
	_gap -= delta
	if _gap > 0.0:
		return
	var next := _next_tip()
	if next != "":
		_show(next)


## Which tip should come up now: a contextual one if its moment is here,
## otherwise the next of the waking sequence (first room only).
func _next_tip() -> String:
	if _world.has_focus() and _unseen("interact"):
		return "interact"
	var door: Variant = _world.area.get("door")
	if _world.area.area_id == "room" and door is Door and door.state != Door.State.OPEN and _unseen("way_out"):
		return "way_out"
	if _world.hiding_npc() != null and _unseen("hidden"):
		return "hidden"
	# Right after your first glitch: what it cost.
	if _world.glitches_used >= 1 and _unseen("price"):
		return "price"
	# The cracked wall in the first room teaches the first glitch.
	var cracked: Variant = _world.area.get("cracked")
	if cracked is CrackedWall and not cracked.is_open() and _unseen("crack") and _knows_awareness() \
			and _world.player.global_position.distance_to(cracked.crack) < 90.0:
		return "crack"
	# The glitch tip waits until you've learned to move and what awareness is:
	# a glitch's price only means something once the bar does.
	if _world.glitch and not _world.glitch.target.is_empty() and _unseen("glitch") and _knows_awareness():
		return "glitch"
	if _world.pip != null and _unseen("pip"):
		return "pip"
	var area_tip: String = {"square": "arin", "archive": "quiet", "edge": "slot", "oob": "oob", "bin": "bin", "house": "house"}.get(_world.area.area_id, "")
	if area_tip != "" and _unseen(area_tip):
		return area_tip
	if _world.area.area_id == "square" and _unseen("wren"):
		var wren: Variant = _world.area.get("wren")
		if wren is Npc and wren.is_present() and _world.player.global_position.distance_to(wren.global_position) < 80.0:
			return "wren"
	if _world.area.area_id != "room":
		return ""
	for id in SEQUENCE:
		if _unseen(id):
			return id
	return ""


## One lesson at a time: the bar is explained before anything that raises it.
static func _knows_awareness() -> bool:
	return "move" in Settings.tips_seen and "watched" in Settings.tips_seen


func _show(id: String) -> void:
	_current = id
	_shown_area = _world.area.area_id
	_shown_for = 0.0
	if id == "move":
		_moved = 0.0
	_shown_body = _body(id)
	_world.hud.show_tip(_title(id), _shown_body)
	Sfx.ui("ui_move")


## Read long enough: this tip won't come back, nor the ones it covers.
func _mark_seen(id: String) -> void:
	if id in Settings.tips_seen:
		return
	Settings.mark_tip_seen(id)
	if id == "hidden":
		Settings.mark_tip_seen("wren")  # already experiencing the shelter lesson
	if id == "crack":
		Settings.mark_tip_seen("glitch")  # the same lesson
		# Somewhere outside the screen, someone leans closer.
		_world.get_tree().create_timer(2.5).timeout.connect(func() -> void:
			if is_instance_valid(_world) and _world.ending == "":
				_world.director.say("...is something in the walls?"))


func _dismiss() -> void:
	if _current == "":
		return
	if _shown_for >= MIN_TIME or _done(_current):
		_mark_seen(_current)
	_current = ""
	_gap = GAP
	if _world:
		_world.hud.hide_tip()


## Has the player done what this tip asks?
func _done(id: String) -> bool:
	match id:
		"move":
			return _moved > 48.0
		"interact":
			return not _world.has_focus()
		"hidden":
			return _world.hiding_npc() == null
		"crack":
			return NOOK.has_point(_world.player.global_position)
	return false  # the rest just need reading time


func _title(id: String) -> String:
	if id == "price":
		return Story.PRICE_TIP[0]
	return TIPS[id][0]


func _body(id: String) -> String:
	var text: String = Story.PRICE_TIP[1] if id == "price" else TIPS[id][1]
	for action in ["move", "interact", "pause"]:
		text = text.replace("{%s}" % action, Settings.glyph(action))
	return text
