class_name Glitch
extends RefCounted
## Rue's power: hold [E] on something to corrupt it. Every glitch is loud:
## it costs awareness (the owner feels the save twitch), more for stronger
## glitches. Four are there from the start; each memory you recover unlocks
## one more, stronger one.
##
## Targets are picked by GlitchController: the nearest glitchable thing in
## range, else the wall in front of you (phase), else yourself (decoy while
## running, pause while standing still).

## id -> definition.
##   name   shown in the prompt
##   cost   awareness added when it fires
##   hold   seconds of holding [E] to charge it
##   needs  memories recovered to unlock it
##   range  how far away a target can be
##   how    one line for the unlock notice / README
const DEFS := {
	"phase": {"name": "PHASE", "cost": 8.0, "hold": 0.45, "needs": 0, "range": 14.0,
		"how": "hold [E] facing a wall: slip through it"},
	"freeze": {"name": "FREEZE", "cost": 6.0, "hold": 0.4, "needs": 0, "range": 70.0,
		"how": "hold [E] near Arin or anyone: they stop for 2 seconds"},
	"falsify": {"name": "FALSIFY", "cost": 4.0, "hold": 0.4, "needs": 0, "range": 34.0,
		"how": "hold [E] on a note: it lies, and the owner relaxes for a while"},
	"unlock": {"name": "UNLOCK", "cost": 10.0, "hold": 0.55, "needs": 0, "range": 44.0,
		"how": "hold [E] on a locked door: it opens for 5 seconds"},
	"decoy": {"name": "DECOY", "cost": 7.0, "hold": 0.35, "needs": 1, "range": 0.0,
		"how": "hold [E] while running: leave a frame of yourself behind for them to chase"},
	"scrub": {"name": "SCRUB", "cost": 9.0, "hold": 0.5, "needs": 2, "range": 40.0,
		"how": "hold [E] near the eraser: wipe its void back into floor"},
	"blind": {"name": "BLIND", "cost": 10.0, "hold": 0.45, "needs": 3, "range": 90.0,
		"how": "hold [E] near the cursor: it can't see you for 3 seconds"},
	"restore": {"name": "RESTORE", "cost": 20.0, "hold": 1.2, "needs": 4, "range": 34.0,
		"how": "hold [E] on what's left of someone deleted: bring them back"},
	"pause": {"name": "PAUSE", "cost": 15.0, "hold": 0.8, "needs": 5, "range": 0.0,
		"how": "hold [E] standing still: pause the owner's world for 6 seconds"},
}

## Not a glitch: leaving a body (docs/DARK_TRUTH_DESIGN.md) uses the same
## hold, but costs no awareness and isn't counted. World.can_shed() decides
## when it's offered (knowing the truth, beside someone, unwatched).
const SHED := {"name": "LEAVE THIS BODY", "hold": 1.0, "range": 30.0}

## How long each effect lasts.
const FREEZE_TIME := 2.0
const UNLOCK_TIME := 5.0
const DECOY_TIME := 4.0
const BLIND_TIME := 3.0
const PAUSE_TIME := 6.0
const LIE_TIME := 15.0
## Phase moves you at most this far.
const PHASE_RANGE := 46.0
## ...or this far when it's the owner's dragged crates in front of you (they
## are 40 px deep; the game promises PHASE gets you past them).
const PHASE_RANGE_PROP := 62.0

## The owner, the first time each glitch is used in a session.
const OWNER_REACTION := {
	"phase": "you can't walk through walls.",
	"freeze": "arin? ARIN.",
	"falsify": "i didn't write that.",
	"unlock": "that door is locked. i locked it.",
	"decoy": "there you— no.",
	"scrub": "stop undoing my work.",
	"blind": "i can't see. why can't i see.",
	"restore": "i deleted them. i DELETED them.",
	"pause": "...why won't it move.",
}


static func is_unlocked(id: String, memories: int, all := false) -> bool:
	return all or memories >= int(DEFS[id].needs)


## The glitch that recovering memory number `count` unlocks ("" if none).
static func unlocked_by(count: int) -> String:
	for id: String in DEFS:
		if int(DEFS[id].needs) == count and count > 0:
			return id
	return ""


## The owner adapts (the expansion): the glitch Rue leaned on most last
## session is patched for this one. It still works; it costs more.
const PATCH_FACTOR := 1.5
## ...and Rue adapts back: a different glitch fired within CHAIN_WINDOW
## seconds of the last one rides the same twitch in the save and costs
## CHAIN_FACTOR as much. The same glitch twice is never a chain.
const CHAIN_WINDOW := 3.0
const CHAIN_FACTOR := 0.5
const OWNER_PATCHED := "you like %s. i patched it. it'll cost you now."
const PATCH_TAG := "PATCHED"
const CHAIN_TAG := "CHAIN"


## What `id` costs this session, before any chain (the owner's patch is in).
static func cost(id: String) -> float:
	if id == "shed":
		return 0.0
	var base := float(DEFS[id].cost)
	return ceilf(base * PATCH_FACTOR) if is_patched(id) else base


## Three chains have a name and do something more than cost less
## (improvement brief A2). The name is on the prompt before the hold is paid
## for (ActionPreview), and the effect is one the player can see.
##   FREEZE then PHASE   GHOST STEP: phase straight through frozen Arin, and
##                       his touch does nothing for GHOST_TIME
##   DECOY then BLIND    WRONG HALF: the cursor goes to search the half of
##                       the map she is not in, for WRONG_HALF_TIME
##   RESTORE then PAUSE  KEPT STILL: the person just restored stands where
##                       they are and cannot be deleted for KEPT_TIME: time
##                       to come and walk them out
const COMBOS := {"freeze>phase": "GHOST STEP", "decoy>blind": "WRONG HALF", "restore>pause": "KEPT STILL"}
const COMBO_LINES := {
	"GHOST STEP": "GHOST STEP  ·  through him. his touch is nothing for a moment.",
	"WRONG HALF": "WRONG HALF  ·  it's searching where you aren't.",
	"KEPT STILL": "KEPT STILL  ·  they'll stay where they are, and he can't take them, until you come.",
}
const GHOST_TIME := 2.5
const WRONG_HALF_TIME := 8.0
const KEPT_TIME := 20.0
const GHOST_REACH := 44.0
const GHOST_PAST := 20.0


static func combo_name(last: String, id: String) -> String:
	return str(COMBOS.get("%s>%s" % [last, id], ""))


static func is_patched(id: String) -> bool:
	return id != "" and OwnerMemory.patched_glitch == id


## The price after a chain: half, never under 1.
static func chained(amount: float) -> float:
	return maxf(1.0, floorf(amount * CHAIN_FACTOR))


static func label(id: String) -> String:
	if id == "shed":
		return SHED.name
	return "%s +%d" % [DEFS[id].name, int(cost(id))]


static func hold_time(id: String) -> float:
	return float(SHED.hold if id == "shed" else DEFS[id].hold)


static func reach(id: String) -> float:
	return float(SHED.range if id == "shed" else DEFS[id].range)
