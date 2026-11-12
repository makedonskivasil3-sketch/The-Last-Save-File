# Step 1 — Stabilisation, 12 November 2026

Branch: `claude/expansion-second-console`. Baseline: `d05fb0a`.
Scope: items 1.1–1.5. Publication (1.6) requires separate owner permission.
No main merge, pull request, store change, purchase or public build replacement.

## Changes and causes

### Game: interrupted Archivist introduction could block progression

The shipped first encounter immediately kept `archivist.asked`, but only a fully
read introduction kept `archivist.introduced`. Returning after an interruption
selected the waiting line indefinitely. The page exchange requires `introduced`,
so even a found page could not open it. Death/relaunch preserved the bad combination.

The introduction now repeats while unread, without duplicating the door/light
side effects. Once heard, the normal page exchange proceeds. Existing dialogue
is reused; no new story fact. The new regression fails against baseline archive.gd
and passes with the repair. Narrative tests also cover returning after death and
an older save which already holds the pointer.

### Bot: an intentional exit was treated as an accidental one

At the Edge the bot's `_avoid` turned every downward heading back up once Rue
crossed y=266, even while `_leave_edge_south` deliberately targeted the road home.
The diagnostic run turned with Rue at (95,262), cursor at (525,90), unblinded,
40 px/s, awareness 53.6, purge 0. It reached the road, refused to go south, drifted
away and eventually died. This was a bot policy defect, not proof of an undodgeable
cursor. An explicit intended-return context retains the ordinary accidental-exit
guard while allowing that crossing. A regression drives actual movement through it.

### Bot: a wall-only replan could reject an available static detour

Fixing the exit exposed a later square stall. The bot waited for a waypoint timeout,
planned through visible static on a wall-only grid, then rejected that route.
It did not search for a different route around the hazard.

Replanning now builds a fresh bot-owned grid with clearance around visible erased
cells, requests a complete route, checks it while walking, and can start before
waiting a full waypoint timeout. It never edits the area's shared navigation grid.
An isolated navigation regression checks a full safe detour. Frozen Arin and
blinded cursors no longer trigger active-threat repulsion in the bot. Its lookahead
is clamped to the current goal; a planned safe route uses the same static clearance
as the route validator. A return to the well chooses a reachable side inside the
actual interaction radius, with room for the walker's five-pixel arrival tolerance.
A regression drives the well entry from a safe side when its old waypoint is erased,
and also checks the normal Wren-return approach. Game threat speed,
telegraphs, death rules and static growth have not been weakened.

### Input: remappable goal action and truthful live labels

Keyboard and gamepad settings now include Read goal. Tab stays a keyboard fallback;
the HUD follows rebinding and device changes without waiting for a new mission.
Old Q/Y custom bindings receive a separate free goal control. Old conflicting Tab
bindings use their action's safe fallback, so one input does not trigger two actions.
Tests cover actual input, conflicts, save/load, reset and the visible HUD row.

### Typography: remove the allowance, including multiline omissions

Raised the 23 known literal draw sites below 8 px. The old scanner
also missed the multiline writing-slot label and Pip's sleeping mark (its greedy
match read an RGBA component as the size).
Those are raised too: 25 draw sites in total. Paired measurements, sign backing,
nameplate space, slot-label width and the Bin progress-bar spacing follow the size.
The floor test has no older-file allowance and a positive multiline detection check.
Existing wording is retained. Controls wording is reviewed in TEXT_FOR_APPROVAL.md.

### Fixtures: test the order that actually ships

The base fixture now uses the page-first Archivist order. Updated the characters,
narrative semantics, world, older-saves and screenshots tests separately; they no longer assume a first
meeting hands over the pointer. Topic fixtures explicitly represent finding the
page and use the shipped exchange/choice. Cut-room solving is covered separately.
Old-save compatibility is represented by actual saved facts, not a global legacy switch.

## Measurement discipline

Baseline source contains 966 native test methods, rather than the prompt's stale
963. Eight regressions were added: four remapping/migration, three bot-navigation,
and one interrupted-introduction case. Candidate inventory: 974.

Diagnostic subpart A: baseline nine routes once, followed by targeted reproductions
and navigation repair. Subpart B: frozen-source acceptance in two native shards,
a final nine-route suite and three strict RUE attempts. Purge-5 stress cohorts are
listed with their actual source snapshot; the final margin change is confined to
RUE's five-memory return branch and is never executed by purge-5 escape.

Only complete nine-route suites count as such. Superseded/cancelled diagnostic
batches and failed targeted attempts are retained separately, not counted as passing
gates. The baseline complete suite and final complete suite are distinct from the
targeted repetitions. No other production step is started in this turn.

## Final gates

| Item | Result | Evidence / limit |
|---|---|---|
| 1.1 Nine existing routes | **9/9** on final tooling, 1083.0 s wall time | `release-nine-01.log`, `bots.json`; baseline also 9/9 in 1173.9 s. Six ending identities; OUT has no existing full bot route |
| 1.2 RUE/Edge return | **3 consecutive RUE endings, no Edge death** | 406, 414, 394 s game time. Attempts 1/3: one session, no death. Attempt 2: two sessions, one Square eraser death. No ending taken between sessions |
| 1.3 Purge-5 escape | **10/10**, all one session, zero deaths | Ten fresh synthetic purge-5 profiles, different erasure RNG seeds, no seeded earlier Square death marks. Logs retain north-road state. Not certification of every scarred/hunted state |
| 1.4 Shipped fixtures | **Updated** | Base fixture uses page-first; characters, narrative semantics, world, older-saves and screenshots expectations migrated. All their final cases pass |
| 1.5 Controls/text | **Updated and checked** | Read goal remaps on keyboard/pad with live HUD labels and profile migration; 25 direct draw sizes raised, no older-size allowance |
| Full native suite | **973 passed, 1 owner-permitted failure, 0 skipped** | Two normal-speed shards: 487/0 in 946.8 s, 486/1 in 984.4 s. Every one of 974 expected IDs executed exactly once; no unexpected engine errors. `coverage.json`, raw shard logs |
| Local Web checks | **Audio, lifecycle, opening touch routes passed** | Audible title/room, no clipping/page errors; actual movement, IndexedDB save and free resume; raw touch reads/skips card and skips festival. These do not cover the failing festival story-Continue case |
| Exports | **Web and Windows export succeeded** | Windows executable was built on Linux, not played on a physical PC. Post-commit packages receive the exact commit stamp |
| 1.6 Publication | **Pending owner permission and confirmed target** | No playable link replaced, main merged, PR opened or commercial publication made |

### The accepted failure is still a failure

`test_touch_reliability.test_festival_story_touch_continue_and_final_skip_without_mouse`:
"touch advances one story page (expected 1, got 0)". Ground rule 4 explicitly permits
this one case. The runner still returns 1 for its shard. The suite is not reported
as wholly green. No test/error gate was relaxed. Browser Skip passes do not prove
that festival touch Continue is repaired. That remains open.

### Revision provenance and bounded claims

`source-sha256.json` is the final frozen GDScript manifest checked against the
worktree. The native shards, final nine and final three RUE attempts use that
snapshot. Purge-5 stress used identical gameplay scripts and tooling differing only
in the later RUE-only approach margin/comment. That branch requires
`_one_playthrough`; purge-5 escape sets it false and never calls it. The equivalence
was checked; the final nine additionally rechecks purge 5 with final tooling. The
Web checks and captures use the same unchanged gameplay scripts. Tests are excluded
from shipping exports.

Eight new native regressions increase baseline inventory 966 to 974. They are
actual interaction/navigation/state tests plus the controls checks, not new content.
Prior failed and cancelled diagnostic runs do not form part of the passing final
coverage. Their retained logs include the original game softlock, outdated hatch
fixtures, the initial bot exit refusal, a later Square stall, and my first approach
helper's missed arrival tolerance. The margin was corrected and covered by a
Wren-return regression before the final runs.

No person has validated this candidate's fairness or comprehension. Physical
phones, Windows/controller play, human audio listening and a complete OUT bot route
are unverified. No other production step has been started.

## Кратък отчет за собственика

- **Готово:** 1.1–1.5; поправен блокиращ разговор, бот навигация, преназначаване на целта и 25 малки надписа.
- **Проверено:** два нативни дяла — 973 успешни и едно разрешено изключение; девет маршрута 9/9; RUE 3/3 без смърт на Edge; purge 5 — 10/10; локални Web проверки.
- **Непроверено:** физически устройства, човешко изиграване/прослушване, всички възможни състояния със стари следи от смърт, пълен OUT бот маршрут.
- **Проблеми:** известният festival touch Continue тест остава; един RUE опит включва смърт в площада. Не са прикрити.
- **Нужно от теб:** отделно разрешение за 1.6 и потвърден адрес/начин за подмяна на играемата версия.
- **Следва:** след разрешение — публикуване на проверения head и проверка на действителната публикувана версия. Не започвам Стъпка 2.
