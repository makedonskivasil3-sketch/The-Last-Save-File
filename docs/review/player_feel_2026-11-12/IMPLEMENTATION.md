# Next iteration: touch control and objective clarity

Baseline: `a4c64304e11761522a8418794eebab765cab2871`, branch `claude/expansion-second-console`. This is the next bounded implementation batch in the owner's ordered plan. It does not claim all player-feel, narrative or commercial work is complete.

## Changes

- Pause and goal hit circles are 44 game pixels across (16 visible radius + 6 hit margin), or 47.67 CSS pixels in an 844×390 landscape viewport. Their centres are 50 game pixels apart, so they do not overlap. The goal button moves from y126 to y140; Pause remains y90.
- Dragging a finger off E cancels that gesture beyond its radius plus 12 game pixels. Returning into E does not reactivate it; a new press is required. The existing cancellation serial prevents the canceled event becoming a world interaction. Multi-touch movement remains independent.
- Cut-room and system-menu objectives become actions of at most eight words, with the original complete goal as the expanded hint. Pause and journal keep their existing source goals. No puzzle rule, ending or route gate is changed.
- A place-checkpoint return names the actual place and the retained memory count, journal and relationships. It changes feedback, not checkpoint persistence, purge or suspend semantics.

## Additional bot-budget defect found during verification

The unfiltered bot batch also ran the separate awareness-budget case. It failed: careful 48 versus table 48; careless 74 versus table 90 and hunt threshold 75, after two Square eraser deaths. The bot retained `_careless_paid=true` through a death, even though the checkpoint caps returned awareness. Its later attempt consequently did not represent the same careless behaviour.

The bot now clears that flag when starting an attempt after death. The game, costs, hunt threshold and ±15% tolerance are unchanged. A targeted final-tooling rerun again had two Square eraser deaths and then passed: careful 48, careless 100. The latter differs from 90 by 11.1%, within the existing tolerance. This is **not a deathless first-session measurement**; the older table's first-run interpretation still needs a separate controlled cohort. No original failure is removed from the evidence.

All nine ordinary route tests instantiate their own bot with `_careless=false`; only the separate budget case enables it. Clearing the spent flag is a no-op for those routes. Their run uses the identical production scripts and the bot before this three-line reset; the targeted budget run uses the final bot. This tooling difference is disclosed rather than called an exact-final-tooling nine-route rerun.

## Findings and limits

The formerly permitted festival story Continue failure did **not** reproduce in a standalone baseline run or the complete 14-case baseline touch-reliability file. Those passing runs do not establish that the previous full-suite failure was fixed. Its cross-test/physical-device cause remains open until reproduced or explained. No speculative change to narration pacing was made: the festival reader already defaults to manual advance, stops simulation while reading, and records only acknowledged pages.

The canonical story is not “real humans physically trapped”: Rue is the slot's character; Player 2 is the girl outside the game, who moved away. The well preserves recordings, not live contact. New emotional writing must preserve these distinctions. The first shared-lantern exchange and named speaker labels already establish the two people beside the television; the People journal already stores encountered relationship events in chronological order. These systems should be refined, not duplicated with a new journal or rewritten premise.

Screenshots and older saves already show countdowns: `Screenshots._paint` labels the active image with seconds, and `SaveStates._paint` names the newest-save reload time. The 14-second older-save value is a reversion deadline after a load, not a mandatory 14-second loading wait (`LOAD_TIME=1`). A new wait mechanic is unnecessary to resolve that historical description.

## Remaining ordered work

1. Real-phone sessions: E while moving, dragging out, interrupted dialogue, first-light Continue, Skip, focus loss and resume. Browser emulation cannot certify Safari or thumb reach.
2. Route comprehension: observe five new players without coaching. Record wrong exits, repeated map crossings and whether they can name the next objective. Do not enlarge maps until the observed repeated travel has a cause and a useful new event.
3. Emotional revision: one complete existing character arc at a time, using persistent events and People-history entries. Test return after death, unread/interrupted dialogue, restored character and old saves. Stage the CHARACTER FILE reveal through deliberate actions without changing its truth or granting unread knowledge.
4. A finished visual slice: compare the opening, first danger and first important meeting against the same lighting/contrast/animation standard. Preserve danger boundaries, reduced-motion and reduced-flashing settings. Do not call the whole art pass complete.
5. Commercial demo: measure actual human first-ending duration, completion and voluntary desire to continue. Bot time is not player session length. No commercial outcome or revenue is established by automated coverage.

No main merge, PR, public post or playable-link replacement belongs to this batch. A new publication requires the owner's separate approval and an authorised publishing path.

## Final verification

- Native inventory: **979**. Two normal-speed, isolated complete source/XDG shards: **489 pass + 1 permitted failure**, **489 pass + 0 fail**. Every expected case executed once, no skipped native case, no script/parse errors or unexpected engine errors. Exact IDs and raw logs are in `coverage.json` and `native-shard-*.log`.
- All **nine named route cases passed** in the broader bot batch; it also contained the initial budget failure described above and an intentionally disabled scarred-square probe. The full batch's exit **1 is preserved**, not described as a green unfiltered bot suite. The final bot-budget-only run passed, exit 0, after exercising two deaths. The three-line tooling difference and its irrelevance to the nine ordinary routes are documented above and in the source manifests.
- The route cases cover six endings. OUT is not certified by a complete bot route. Some successful routes include deaths; no claim of deathless or human-fair completion is made.
- Baseline touch file with the two new regressions: **0 pass / 2 fail**, showing the missed cancellation and undersized/overlapping targets. Current equivalents pass in the native suite.
- Exported-Web opening: read-card and skip-card routes plus festival hold Skip pass. First-light Continue: two real touch events each acknowledge one page (96 ms and 123 ms), with IndexedDB persistence (1648 ms and 1315 ms), session/purge both 0, no page errors. The derived test script is retained as `story-touch-check.cjs`.
- Exported-Web orientation: portrait freezes play/refuses Resume, landscape preserves pause, explicit Resume restores control; no page errors.
- Staged software-rendered UI capture passes with large text and phone-size viewports. Pink circles are diagnostic hit-area overlays, not shipped graphics. Portrait capture is 390×844; gameplay captures show the letterboxed game content after rotation to 844×390. The capture uses a dummy audio driver and this machine reports unavailable system TTS (`synth` null); it is not a listening/voice test. The pause caused by rotation is explicitly resumed by the capture harness before map captures. No edited runtime script is used for these images.
- Web and Windows candidate exports succeed. Their gameplay sources match the native snapshots. A stamped post-commit export is packaged separately; local files are not public download URLs.

Discarded setup attempts used incomplete test copies (first missing shaders; then missing export presets). They are not included in the 979-case verification and are not game regressions. Complete tracked-file copies fixed the harness. The original final native copies and final bot delta are represented separately in the source manifests.

Not completed here: physical iPhone/Safari, Windows execution, controller hardware, human narrative comprehension, new character dialogue, eight-rule-card screenshot audit, 60-second before/after play clips, a full art pass, public deployment or revenue validation. These remain work, not implied successes.
