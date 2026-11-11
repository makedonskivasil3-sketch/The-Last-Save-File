class_name Tutorial
extends Node
## First-session tips, kept only where a control has to be named
## (improvement brief D2): how to walk, tap to touch, hold to glitch. Shown
## one at a time in the HUD's tip card.
##
## Every RULE the old tips explained is now learned by a safe first use in
## play instead (FirstUse, and what the world already shows):
##   the bar            its first tick is a harmless reaction; every rise
##                      is shown at the bar as "+N · why" (Hud.glitch_cost)
##   quitting counts    said where it is decided: the pause menu's Quit
##   Arin's touch, the bin's sweep, the cursor's click
##                      the first one ever does not kill (World.kill)
##   Arin comes home    the first chime ever gives twice the time
##   hiding, quiet places, the missing floor, Pip, the locked door
##                      already safe the first time and shown as they
##                      happen; nothing is said
##
## A tip counts as seen (Settings.tips_seen) once it has been up long enough
## to read, so one cut short by a door or a death comes back. None at all
## with Settings > Tutorial tips off. Turning tips back on replays them, and
## the first uses with them.

## id -> [title, body]. {move} / {interact} become button glyphs.
const TIPS := {
	"move": ["MOVE", "{move} to walk."],
	"interact": ["LOOK CLOSER", "Tap {interact} to talk, read and touch."],
	"crack": ["A THIN WALL", "Face the crack and HOLD {interact} (don't tap) to glitch through."],
	"glitch": ["GLITCH", "HOLD {interact} to glitch what's in the pink brackets. Tapping only talks."],
}
## Shown in this order after waking.
const SEQUENCE := ["move"]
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
	# The cracked wall in the first room teaches the first glitch.
	var cracked: Variant = _world.area.get("cracked")
	if cracked is CrackedWall and not cracked.is_open() and _unseen("crack") and _knows_awareness() \
			and _world.player.global_position.distance_to(cracked.crack) < 90.0:
		return "crack"
	# The glitch tip waits until you've learned to move and what awareness is:
	# a glitch's price only means something once the bar does.
	if _world.glitch and not _world.glitch.target.is_empty() and _unseen("glitch") and _knows_awareness():
		return "glitch"
	if _world.area.area_id != "room":
		return ""
	for id in SEQUENCE:
		if _unseen(id):
			return id
	return ""


## One lesson at a time: walking before glitching.
static func _knows_awareness() -> bool:
	return "move" in Settings.tips_seen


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
		"crack":
			return NOOK.has_point(_world.player.global_position)
	return false  # the rest just need reading time


func _title(id: String) -> String:
	return TIPS[id][0]


func _body(id: String) -> String:
	var text: String = TIPS[id][1]
	for action in ["move", "interact", "pause"]:
		text = text.replace("{%s}" % action, Settings.glyph(action))
	return text
