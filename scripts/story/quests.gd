class_name Quests
extends RefCounted
## The one mission Rue is on, and the ones behind her (docs/INTRO_REBUILD.md
## §3): a reason for every map. Like Progression, read only from the save
## and the run, never from flags of its own, so a save from before missions
## existed opens on the mission its progress has reached.
##
## The HUD shows one line, "TITLE · what to do". Where a place can kill
## her (the Bin, the house, the Edge, under the well), what keeps her alive
## comes first, and the mission after it. Missions frame the story; they
## never gate it: the memories, the truth and all six endings are unchanged.

const ORDER := ["fifth_lantern", "well_light", "under_well", "who_kept", "service_light", "what_she_left", "bring_back", "last_line", "older_saves", "last_picture", "slot2", "out"]
const TITLES := {
	"service_light": "A LIGHT KEPT BURNING",
	"fifth_lantern": "THE FIFTH LANTERN",
	"well_light": "THE LIGHT BY THE WELL",
	"under_well": "UNDER THE WELL",
	"who_kept": "WHO KEPT IT BURNING",
	"what_she_left": "WHAT SHE LEFT",
	"bring_back": "BRING THEM BACK",
	"slot2": "WHAT'S LEFT OF SLOT 2",
	"last_line": "A LAST LINE",
	"out": "NOT A SLOT",
	"older_saves": "THE SAME SQUARE, THREE TIMES",
	"last_picture": "THE LAST ONE HE TOOK",
}
## Why she goes: the journal's line for each (the HUD's comes from line()).
const WHY := {
	"service_light": "A festival wick can relight the service route, joining the well to the Archive without crossing Arin's road.",
	"fifth_lantern": "The fifth lantern is still lit. Find out who kept it burning.",
	"well_light": "The last lantern of the festival still burns by the well, three years on.",
	"under_well": "The lantern's light goes down the well, further than a well should.",
	"who_kept": "The Archive keeps the records of every session. One of them is the festival's.",
	"what_she_left": "Player 2 sat in Arin's house, in front of the screen. Something of hers may still be there.",
	"bring_back": "The owner deleted someone. Deleted things wait in the bin, for a while.",
	"slot2": "Slot 2 was deleted. Something of it is left, north of the square.",
	"last_line": "The Archivist was cut from a room nobody finished. A page about him is still in it.",
	"last_picture": "The owner's screenshots folder has three files. The last is the one he took before he deleted Slot 2.",
	"older_saves": "The owner kept the square three times. Something of the last time is in one of them.",
	"out": "Past the slot there is only the console's own menu, and a way off the console.",
}
const SEP := "  ·  "

## Where she is now (World sets it on arrival), for the journal, which
## doesn't know the world.
static var area_now := ""

const ROOM := "Find who kept the fifth lantern burning: get out of Arin's room."
const WELL := "Reach the fifth lantern by the well; Wren can hide you from Arin."
const OOB := "Follow the lantern's light: cross to the far ledge. Something is waiting there."
const OOB_DONE := "Climb back up at the respawn point. The Archive, east of the square, keeps the festival's records."
## She lit it (the festival shows her doing it); the mystery is how it
## survived three years unsaved (Story.festival_log: "never saved off").
const ARCHIVE := "Ask the Archivist who kept the fifth lantern burning, and where Slot 2 went."
const EAST := "Ask the Archive who kept the fifth lantern burning: the road east leads somewhere old."
const NORTH := "Take the north road out of the village square, to what's left of Slot 2."
const BIN := "When the bin empties, stand in a system file's shadow; between sweeps, restore what was deleted."
const HOUSE := "When the door chimes, step into a closet; until then, look around Arin's house."
const HOUSE_DONE := "Get back to the square: you found what was under the couch."
const EDGE := "Lead the cursor away, then stand in Slot 2 to write yourself in."
const FIND_PAGE := "Find his design page through the untextured door in the Archive."
const RETURN_PAGE := "Bring the design page back to the Archivist."


## Where the story has got to, wherever she stands. `pointer`: this run
## holds the Archivist's pointer to Slot 2 (World.flags), which the save
## also keeps once he has given it.
static func story_mission(pointer := false) -> String:
	if pointer or OwnerMemory.met_archivist:
		return "slot2"
	if OwnerMemory.has_event("archivist.asked"):
		return "last_line"
	if OwnerMemory.found_pip or "archive" in OwnerMemory.places:
		return "who_kept"
	if "square" in OwnerMemory.places:
		return "well_light"
	return "fifth_lantern"


## The active mission in `area_id` (a dangerous place has its own).
static func active(area_id: String, pointer := false) -> String:
	match area_id:
		"workshop":
			return "service_light"
		"cutroom":
			return "last_line"
		"saves":
			return "older_saves"
		"shots":
			return "last_picture"
		"sysmenu":
			return "out"
		"edge":
			return "slot2"
		"bin":
			return "bring_back"
		"house":
			return "what_she_left"
		"oob":
			return "under_well"
		"archive":
			return "slot2" if pointer or OwnerMemory.met_archivist else ("last_line" if OwnerMemory.has_event("archivist.asked") else "who_kept")
	return story_mission(pointer)


## The HUD's goal line in `area_id` (without the title). `edge_goal` is the
## Edge's own reading of what is happening there, if it has one.
static func line(area_id: String, edge_goal := "", pointer := false) -> String:
	match area_id:
		"workshop":
			return LanternRoute.goal()
		"cutroom", "sysmenu", "saves", "shots":
			if edge_goal != "":
				return edge_goal
			# The journal has no live area object. Give it an actionable
			# fallback rather than an empty line; never claim local timers.
			match area_id:
				"cutroom": return RETURN_PAGE if CutRoom.page_found() else CutRoom.GOAL
				"sysmenu": return Story.GOAL_SYSMENU
				"saves": return SaveStates.GOAL_DONE if OwnerMemory.has_fragment("argument") else SaveStates.GOAL
				"shots": return Screenshots.GOAL_DONE if OwnerMemory.has_event("owner.screenshot") else Screenshots.GOAL
		"edge":
			return edge_goal if edge_goal != "" else EDGE
		"bin":
			return BIN
		"house":
			return HOUSE_DONE if OwnerMemory.found_controller else HOUSE
		"oob":
			return OOB_DONE if OwnerMemory.found_pip else OOB
		"archive":
			if OwnerMemory.has_event("archivist.asked") and not (pointer or OwnerMemory.met_archivist):
				return RETURN_PAGE if CutRoom.page_found() else FIND_PAGE
			if edge_goal != "":
				return edge_goal  # he has asked for his page (ArchiveArea.goal_text)
			return NORTH if pointer or OwnerMemory.met_archivist else ARCHIVE
		"room":
			if story_mission(pointer) == "fifth_lantern":
				return ROOM
	match story_mission(pointer):
		"last_line":
			return RETURN_PAGE if CutRoom.page_found() else FIND_PAGE
		"slot2":
			return NORTH
		"who_kept":
			return EAST
		"well_light":
			return WELL
	return ROOM


## The goal as World shows it: "TITLE  ·  line".
static func goal(area_id: String, edge_goal := "", pointer := false) -> String:
	return TITLES[active(area_id, pointer)] + SEP + line(area_id, edge_goal, pointer)


## A short action on screen; instructions remain available with the goal key.
## Keep source goals intact for the journal, old saves and pause menu.
static func compact_goal(area_id: String, full: String) -> String:
	match area_id:
		"cutroom":
			if CutRoom.page_found() or full.contains(CutRoom.GOAL_DONE):
				return "Bring the page to the Archivist."
			if full.contains(CutRoom.GOAL_OPEN):
				return "Read the page in the open locker."
			if full.contains(CutRoom.GOAL_ONE):
				return "Guide the remaining placeholder onto its plate."
			return "Guide both placeholders onto their plates."
		"sysmenu":
			return "Reach SYSTEM LINK." if full.contains(Story.GOAL_SYSMENU_LINK) else "Collect SAVE DATA, SETTINGS and USERS."
	return full


## Missions finished, from what the save says happened.
static func done(id: String) -> bool:
	match id:
		"service_light":
			return LanternRoute.repaired()
		"fifth_lantern":
			return "square" in OwnerMemory.places
		"well_light":
			return "oob" in OwnerMemory.places
		"under_well":
			return OwnerMemory.found_pip
		"who_kept":
			return OwnerMemory.met_archivist
		"what_she_left":
			return OwnerMemory.found_controller
		"bring_back":
			return not OwnerMemory.restored.is_empty()
		"slot2":
			return not OwnerMemory.endings_seen.is_empty()
		"older_saves":
			return OwnerMemory.has_fragment("argument")
		"last_picture":
			return OwnerMemory.has_event("owner.screenshot")
		"last_line":
			return OwnerMemory.has_event("archivist.line_written") or OwnerMemory.has_event("archivist.line_left")
		"out":
			return "out" in OwnerMemory.endings_seen
	return false


## The quest log (the journal's LEADS): the active mission first, then
## those done. Optional missions she hasn't started aren't listed (no
## spoilers of places she hasn't found).
static func log_text(area_id: String) -> String:
	var now := active(area_id)
	var lines: Array[String] = ["NOW  ·  %s\n%s\n%s" % [TITLES[now], WHY[now], line(area_id)]]
	var finished: Array[String] = []
	for id in ORDER:
		if id != now and done(id):
			finished.append("✓ " + TITLES[id])
	if not finished.is_empty():
		lines.append("DONE\n" + "\n".join(finished))
	return "\n\n".join(lines)

