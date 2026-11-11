# One glitch answer per place

*12 November 2026. Improvement brief A2: each place should have an obstacle with exactly one clean glitch answer and one costly answer without a glitch, and should name the glitch the first time the obstacle stops her.*

| Place | Obstacle | Clean glitch answer | Costly answer without | Names the glitch on first failure | Proved by |
|---|---|---|---|---|---|
| Arin's room | The cracked wall | PHASE (8) | Wait for the seam to open as the bar rises | Yes, the tip card | `test_onboarding`, the bot |
| Ashvale square | Arin's patrol | FREEZE (6); straight after, PHASE is GHOST STEP | Stay behind his light, or hide beside Wren | Yes, the death card | `test_combos`, death-card tests |
| The Edge | The cursor | BLIND (10); after DECOY it is WRONG HALF | Keep moving and lure it away from the slot | Yes, the death card | `test_combos`, the bot (lure) |
| Recycle Bin | The emptying line | PAUSE (15) | Stand in a file's shadow, away from the line | Yes, the death card | existing bin tests |
| Older saves | The hedge, the crowd | PHASE (8) | Load the right year: two loads and the reload clock | Yes, on first bump | `test_save_states` |
| Screenshots | A standing wall | PHASE (8) | Wait for that wall's picture, up to 14 s | Yes, on first bump | `test_screenshots` |
| Archive | The library ladder | none needed | Lean on it (about a second) | n/a | `test_main_path` |
| Cut room | The two placeholders | **none** | The mirrored walk | n/a | `test_cut_room` |
| Arin's house | Arin comes home | **not audited** | The closets | not audited | |
| Workshop, Out of bounds, System menu | | **not audited** | | | |

**Not met:** the cut room has no glitch answer by design (its walls cannot be phased, so the puzzle cannot be skipped), and four places have not been audited. In the older saves PHASE will not land her on the east side in a save that has no east side.
