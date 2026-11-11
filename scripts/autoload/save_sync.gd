class_name SaveSync
## Whether the last save has really landed (improvement brief D4).
##
## On the desktop a save is on disk when SafeFile says so. In a browser the
## file is then copied to IndexedDB a moment later, and the engine never says
## when that finished: a tab closed in between loses the save. So after every
## write the page itself looks in IndexedDB until the stored copy is the very
## bytes that were written (same length, same SHA-256), and only then is the
## save called "saved". Until then the HUD says "saving", and the browser asks
## before the tab is closed (the leave guard also watches __tlsfPending).
##
## "saved" is never shown for a write that has not been confirmed.

enum {IDLE, SAVING, SAVED, LATE}

## A write not confirmed after this long is LATE ("not saved yet"): storage
## may be blocked (a private window) or the machine very slow. It can still
## land; the watcher keeps looking.
const LATE_AFTER := 10.0
const POLL := 0.25

static var serial := 0
static var confirmed := 0
static var late := false
## Tests (and nothing else) stand in for the browser: called with the serial,
## returns {"done": bool, "late": bool}.
static var probe := Callable()


static func active() -> bool:
	return probe.is_valid() or OS.has_feature("web")


## A save was just written to `path` as `text`: start watching for it.
static func begin(path: String, text: String) -> void:
	if not active():
		return
	serial += 1
	late = false
	if probe.is_valid():
		return
	var bytes := text.to_utf8_buffer()
	var abs_path := OS.get_user_data_dir().path_join(path.trim_prefix("user://"))
	JavaScriptBridge.eval(WATCH_JS % [JSON.stringify(abs_path), bytes.size(), JSON.stringify(text.sha256_text()), serial, int(LATE_AFTER * 1000.0)], true)


## Asks the page how the watch is going. Cheap; the HUD calls it a few times
## a second while a save is unconfirmed.
static func poll() -> void:
	if not active() or confirmed == serial:
		return
	if probe.is_valid():
		var r: Dictionary = probe.call(serial)
		if r.get("done", false):
			confirmed = serial
			late = false
		else:
			late = bool(r.get("late", false))
		return
	var done := int(JavaScriptBridge.eval("(window.__tlsfSync && window.__tlsfSync.done) || 0", true))
	if done == serial:
		confirmed = serial
		late = false
	else:
		late = int(JavaScriptBridge.eval("(window.__tlsfSync && window.__tlsfSync.late) || 0", true)) == serial


static func state() -> int:
	if not active() or serial == 0:
		return IDLE
	if confirmed == serial:
		return SAVED
	return LATE if late else SAVING


static func pending() -> bool:
	return active() and serial != confirmed


## Tests: back to nothing written.
static func reset() -> void:
	serial = 0
	confirmed = 0
	late = false
	probe = Callable()


## Emscripten's IDBFS keeps user:// in the database named after its mount
## point ("/userfs"), store FILE_DATA, one record per absolute path:
## {timestamp, mode, contents: Uint8Array}. Read-only here; a missing
## database is never created (the upgrade is aborted).
const WATCH_JS := """
(function (path, size, hash, serial, lateAfter) {
	var s = window.__tlsfSync = window.__tlsfSync || { done: 0, late: 0 };
	s.serial = serial;
	window.__tlsfPending = true;
	if (s.timer) { clearInterval(s.timer); }
	var started = Date.now();
	var busy = false;
	function hex(buf) {
		var b = new Uint8Array(buf), out = '';
		for (var i = 0; i < b.length; i++) { out += (b[i] < 16 ? '0' : '') + b[i].toString(16); }
		return out;
	}
	function settle(ok) {
		busy = false;
		if (s.serial !== serial) { return; }
		if (ok) {
			s.done = serial;
			window.__tlsfPending = false;
			clearInterval(s.timer);
			s.timer = null;
		} else if (Date.now() - started > lateAfter) {
			s.late = serial;
		}
	}
	function check() {
		if (busy) { return; }
		busy = true;
		try {
			var open = indexedDB.open('/userfs');
			open.onupgradeneeded = function (e) { e.target.transaction.abort(); };
			open.onerror = function (e) { if (e && e.preventDefault) { e.preventDefault(); } settle(false); };
			open.onsuccess = function () {
				var db = open.result;
				if (!db.objectStoreNames.contains('FILE_DATA')) { db.close(); settle(false); return; }
				var get = db.transaction('FILE_DATA', 'readonly').objectStore('FILE_DATA').get(path);
				get.onerror = function () { db.close(); settle(false); };
				get.onsuccess = function () {
					db.close();
					var c = get.result && get.result.contents;
					if (!c || c.length !== size) { settle(false); return; }
					if (window.crypto && window.crypto.subtle) {
						window.crypto.subtle.digest('SHA-256', c).then(
							function (d) { settle(hex(d) === hash); },
							function () { settle(false); });
					} else {
						settle(true);
					}
				};
			};
		} catch (e) {
			settle(false);
		}
	}
	s.timer = setInterval(check, 400);
	check();
})(%s, %d, %s, %d, %d);
"""
