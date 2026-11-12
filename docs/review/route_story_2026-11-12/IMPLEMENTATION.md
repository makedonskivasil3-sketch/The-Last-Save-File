# Route continuity and a personal response from the Archivist

Baseline `2ede40e7034fb656f1f0b2122f3807e7b7fb74be`. Branch `claude/expansion-second-console`. Owner asked to continue the route and emotional-encounter iteration. No new room, mandatory gate, ending requirement, price, release date or public deployment is introduced.

## Player-facing result

The page request remains the active mission while Rue crosses the square. Before she finds it, the objective names the untextured door in the Archive. After she reads it, the square, Archive and cut-room journal direct her to bring it back to the Archivist. Previously, the Archive fell back to the earlier lantern question after the page was found. The already-earned pointer still leads north, including old saves whose only pointer record is `met_archivist`.

The journal supplies an action for the cut room, system menu, older saves and screenshots even when it has no live area object. These are conservative general instructions; they do not pretend to know a room-local timer, loaded year or the current SYSTEM LINK state. The live HUD still uses the area's own stateful goal. Completed older-save/screenshot discoveries point back upstairs.

The Archivist's People entry now has a state-specific open request: find his page, return it, or settle its blank last line. It disappears once the existing choice is recorded. Existing People history continues to hold the choice; no competing quest or relationship save store is added. The open request is below history in the existing scrollable layout; moving urgent requests higher is a remaining UI opportunity, not a claimed change.

On a subsequent conversation in the **same session**, he responds personally to Rue writing his last line or leaving it blank. Each version is two short manually paced lines. Opening it does not count as reading it; an interrupted reply remains available in that session. Once read whole, its conversation ID is saved and does not replay on reload. If Rue returns in a later session, the existing stronger scene at the window takes precedence. No additional return trip is required and no ending is locked by the response.

Four text-only voice-manifest rows register these lines under the existing Archivist voice identity. No recorded actor performance or new synthesised voice asset was created.

## Reset defect

`OwnerMemory.clear_state()` did not reset `away_seconds`, even though that value belongs to the previous save's launch. Starting over after a long absence could leave a stale delay that later triggered a manual PREVIOUSLY cinematic during a quick restart. Clearing it is a real save-reset fix, not a longer test timeout.

The controlled regression sets an old 1260-second absence, resets, makes new progress and asks for a recap. It fails twice with the old `owner_memory.gd`: the stale 1260 remains and the new save invents a long-break recap. The corrected code resets to zero. Loading an actual existing save continues to calculate its absence normally.

## Verification approach and superseded checks

The first focused group reported one session-start timeout. The stale-absence regression reproduces the underlying reset defect; after correction, the updated focused group passes all 33 cases. A separate old-reset-file run retains the failing regression as evidence.

The initial full native attempt then found an outdated character-topic fixture: it assumed the original optional topics began immediately after the last-line choice. The fixture now reads and checks the new blank-line response first, then still requires **every original topic and the original closing directions**. The interruption test now tests the original topic after that response. Both targeted tests pass. The incomplete native attempt is superseded; the final full run starts from complete independent copies with the updated fixture. No topic assertion or failure threshold is weakened.

The bot run uses the exact final gameplay scripts and bot. Its copy differs only in the inactive native-only character-topic fixture above, which the bot runner does not load. Both native shards use the updated character-topic fixture. Source manifests distinguish these copies. A later native-only literal-text expectation is described below.

Staged captures use recorded choice/request fixtures in an unmodified-runtime copy; they are not human playtest or ordinary-play footage. The software renderer uses dummy audio and reports unavailable system TTS (`synth` null), so the capture run is not evidence of voices or listening quality.

## Limits and next work

This removes misleading goals and makes an existing return meaningful. It does **not** remove all backtracking, enlarge maps, finish the art pass or establish commercial readiness. The same Archive hub still connects several places. Its traversal should be evaluated with new players before changing the topology or adding rooms. Physical iPhone/Safari, Windows execution, human pacing/emotional response and full commercial playtime remain unverified. The previously permitted festival Continue cross-test failure remains a separate open issue.

The next bounded pass is the visual slice: the opening, first danger and first important meeting, with consistent contrast, animation and readable story staging. The well remains a recording, Rue remains the character, and Player 2 remains outside the game.


One further test (`test_main_path.test_first_meeting_asks_for_the_page_and_gives_no_pointer`) compared the objective to the exact old sentence. Its original failure remains in the full-run logs. The expected sentence now matches `Quests.FIND_PAGE`, with an additional check that the active mission is `last_line`. All six tests in that file are rerun on the updated fixture, retaining checks for the closed north road, withheld pointer, opened door, repeated request, older pointer saves and interrupted introduction. No production code changes after the full-run snapshot. This targeted fixture rerun is reported separately from the original two-shard totals; those totals are not rewritten as all-green.


UI observation for the next pass: in the staged People capture the Back button lies below the captured viewport. The existing JournalPanel handles pause/cancel as back, so this observation alone is not a proven softlock. Visible touch-only exit and panel height need a rendered regression and device check; this patch does not change JournalPanel layout or claim to fix it.


## Final check results

- **986 inventory cases, each once in the original two normal-speed isolated native shards:** 493 pass / 0 fail, and 491 pass / 2 fail. No skipped native cases, script/parse errors or unexpected engine errors. The raw full-run total is **984 pass / 2 fail**, not all-green.
- One failure is the superseded literal goal expectation described above; the updated **six-case main-path file passes**. The other is the owner's permitted known festival touch Continue case and **remains unresolved**. The two extra character-topic checks and the 33-case focused group pass. See [coverage.json](coverage.json), the full shard logs and the separate targeted logs; the original failures and exits are retained.
- **Nine of nine bot routes pass**, exit 0, at speed 3. Runtime gameplay scripts and bot match the final source. The only earlier-copy difference is an inactive native-test helper, documented above. These routes cover six endings; OUT still has no complete bot route. Wren's ending takes two sessions with one save-related death at the Edge; the other eight routes have zero deaths. This is not human fairness certification.
- Exported Web lifecycle passes: title/festival, real movement, save to IndexedDB, calm close and free resume; no page/runtime errors. Browser output and diagnostics are retained. Initial browser launch failed because the Playwright cached binary was missing; the final test uses the installed Chromium through the retained launch adapter, without changing assertions. Software rendering under concurrent load is not a performance benchmark.
- Staged rendered captures: **2 pass / 0 fail**, both response branches and journal/objective states. Their runtime copy predates only native-test fixture updates; production scripts match. Dummy audio/system-TTS limitation is described above.
- Web and Windows candidate exports succeed. Final commit-stamped builds are packaged separately after commit. Windows execution, real phone/Safari, hardware controller, actor voices and human story/emotion tests remain unverified.

The known Continue failure is not relaxed or called fixed. Main, PRs and the public playable link are untouched.
