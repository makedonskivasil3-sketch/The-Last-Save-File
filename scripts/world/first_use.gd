class_name FirstUse
## A rule's first use is safe (improvement brief D2): the first time ever
## that something would hurt, it teaches instead. Remembered with the tips
## (Settings.tips_seen, as "first_<id>"), so it follows the same switch:
## off with Settings > Tutorial tips, and replayed when they are turned back
## on.

## Still unused? Does not use it up.
static func fresh(id: String) -> bool:
	return Settings.tutorial_tips and not ("first_" + id) in Settings.tips_seen


## Uses it up. True the one time it was still fresh.
static func take(id: String) -> bool:
	if not fresh(id):
		return false
	Settings.mark_tip_seen("first_" + id)
	return true
