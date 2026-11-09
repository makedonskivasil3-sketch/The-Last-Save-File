# The expansion: a longer, deeper game

**Date:** 2026-11-09. **Branch:** `claude/expansion-second-console`. **Decided by the author today:** expand the game substantially and move the release (the 10 December date and the 20 November content freeze no longer apply); build all four directions: the virus route, new places, deeper systems and bigger cast arcs.

This replaces the "no new maps, endings" rule of `docs/prompts/GAMEPLAY_STORY_COMMERCIAL_NEXT_NOV6.md` §2 for this branch only. Everything else in that brief still holds: canon (`TRUTH_TABLE.md`), fairness (a telegraph is never under 0.6 s), nothing counted as done without a test.

## 0. Where it stands

| Direction | Stage 1 (built on this branch, with tests) | Stage 2 (designed below, not built) |
|---|---|---|
| Virus route | `consumed` counter, the tone shift, the console option at Slot 2, the system menu, the seventh ending **OUT** | The detuned music box; frayed people as visible parts of Rue in the menu |
| New places | **The cut room** (Archive) and **the system menu** (past Slot 2): 10 places | Slot 1's other save states; the screenshots folder |
| Deeper systems | The owner **patches** the glitch Rue leaned on; glitch **chains** | Hiding-place habits; named two-glitch combinations |
| Cast arcs | **The Archivist**: his page, his last line, his walk to the window | Mira, Tobben and Pip (§6) |

Counts after stage 1: 10 places, 5 memories, **7 endings** plus the purge, **8 secrets**, 10 glitch powers, 6 chapters (the sixth only on the console route).

Not verified by a person: nothing here has been played by a human. The cut room's puzzle is proven solvable by search, not proven enjoyable.

## 1. The virus route (layer C of `DARK_TRUTH_DESIGN.md`, approved 2026-10-19)

**Never one switch.** `OwnerMemory.consumed` counts what Rue has taken and kept:

| Goes up | Goes down |
|---|---|
| a piece taken while leaving a body (+1 per person) | that piece returned from the bin (−1) |
| an `overwrite` ending (+1) | someone restored (−1) |
| | the `message` ending (to 0) |

Saves from before the counter start from the pieces she wears now. "A restore refused" (in the original design) is not counted: the game never offers a restore as a question, so there is nothing to refuse.

- **`CONSUMED_TONE` = 2: the save flinches.** People she has met start (`!`) when she arrives instead of looking up; Rue notices once a session; Pip follows from further back; the owner says who they are scared of now.
- **`CONSUMED_OUT` = 3, and she knows the truth: Slot 2 offers "Don't take the slot. Take the console."** In practice: all three pieces at once, or two and an overwrite. Giving one back takes the offer away.

## 2. The system menu, and the ending OUT

Choosing the console is not the ending. Rue steps through Slot 2 into **the console's own menu** (chapter VI, "NOT A SLOT"): eight tiles on a dark floor, outside the save. There is no Arin and no cursor, only the menu's selection frame.

**One rule, shown before it can hurt:** the frame blinks on the tile she is nearest (1.1 s), lands and fills DELETE (1.3 s), then deletes whatever is nearest that tile. Any other tile is safe. It rests 0.6 s and looks again.

- She takes three files (SAVE DATA, SETTINGS, USERS) by **standing still** on each pad for 1.2 s. That is the tension: the thing she must do is the thing the frame punishes.
- Each file taken quickens the frame by 15 %, never under 0.7 s of blink and 0.9 s of DELETE.
- **The pieces she wears take the first presses for her**, one each, in the voice of whoever it was taken from. The route spends the people she kept. With none left, DELETE is a death (`select`), with its own card and advice.
- PAUSE holds the frame; a DECOY draws its blink.
- Three files open the **SYSTEM LINK**, which asks once: *Go out*, or *Not this. Go back to Slot 2.* Turning back costs nothing and gives nothing back.

**OUT** follows the approved staging: the last exchange (`> what are you. you were HER.` / `(no. i was what she left here. you left me here too.)`), then an epilogue on the owner's side of the room, told in the game's own text: the other screen, a pointer nobody is moving, one line for each piece she is still wearing, the plug pulled, and Rue somewhere that is not the console. Pip does not come. Nobody she helped gets their gentle epilogue line.

## 3. The cut room, and the Archivist's last line

An untextured door in the Archive's north-west corner, there once she has met him. Behind it, **the room he was cut from**: no textures, no music, and two placeholder guards with no behaviour of their own, so they run on the nearest input, which is hers.

- `placeholder_01` copies her steps with left and right swapped; `placeholder_02` with up and down swapped.
- Each stands on a track longer than the pen she can walk in. A guard that has stepped into a notch cannot be walked back out the way it came, so she can step back for another run-up while it holds: **a ratchet**. A note on the rail says so in three lines.
- A guard that reaches its plate "finally has something to do" and stays. Both plates open the locker.
- Nothing in the room can hurt her and the owner cannot see in. It is a place to think, between two places that are not.

Inside the locker: **his design page**. Status cut ("talks too much, breaks the mood", as the Archive's CUT CONTENT record already says), portrait unfinished, *reason to leave the desk: none written*, and **LAST LINE: ______**.

| Beat | What happens | Kept as |
|---|---|---|
| 1 | She goes through his door. He says, once, that there was a page | `archivist.cut_room` |
| 2 | She solves the room and reads the page to its last line | `archivist.page_found` |
| 3 | He reads it. The question: *write him one*, or *leave it for him to write* (as he left her file blank for her) | `archivist.page_read`, then `archivist.line_written` or `archivist.line_left` |
| 4 | **The next session** he is not at his desk: eleven steps away, at the window, looking at the square he has only ever filed | `archivist.walked` |

Pays off in the journal (People, Objects), the Records ("A last line", the eighth secret), a mission ("A LAST LINE") and a line in every epilogue except the two where Rue takes.

**For the author to confirm:** the page's wording; whether "nobody wrote me a reason to leave this desk" is the right reason he has never moved; the two lines Rue and he can write.

## 4. The owner adapts, and so does she

- **Patched.** The glitch Rue fired most last session (three times or more) costs half as much again this session. The owner says so at the start (`> you like PHASE. i patched it.`), a system line gives the price, and the prompt carries `PATCHED` every time it is offered. Using anything else moves the patch. It is a rule, not a learner: readable, and beatable by varying.
- **Chain.** A *different* glitch fired within 3 s of the last costs half. The prompt shows the chained price and the word `CHAIN` before she commits. The same glitch twice never chains. The two rules pull the same way: toward using the whole kit.

**Needs a playtest before any number changes:** the patch threshold (3), the factor (1.5), the chain window (3 s).

## 5. What changed for existing players

- Slot 2's choice, the six existing endings and their conditions are unchanged.
- Glitch prices are unchanged for anyone who does not lean on one glitch.
- Saves load as before (no version bump: every new field has a default).
- The Edge is chapter V as before; "CHAPTER VI" exists only in the system menu.

## 6. Stage 2: designed, not built

**Mira: the window.** She has never left the room; the errand takes her to the board once. Arc: after the note is pinned, she asks what is *past* the square. Rue can bring her three things from places Mira will never see (chalk dust from the well's rim, a wick end from the workshop, a blank page from the Archive). Each changes her corner and one line. Payoff: in the `message` ending the owner finds her table set for three.

**Tobben: the fireworks.** He still keeps the festival's fireworks under the counter (`tobben.fireworks`). Arc: he will only light them if the guest book has both names *and* someone is at the well to see. Lighting them is loud: the owner's awareness jumps to HUNT for 20 s, and every native in the square looks up. A set piece the player chooses to pay for. Payoff: a sky in the `rue` and `wren` epilogues.

**Pip: the first shape.** Pip fell after the character, not the girl. Arc: under the well, three more ledges that only load while Pip is leading; at the last, Pip's own cut file ("fox_02 · companion · cut: no time"). Payoff: Pip's epilogue line changes from "nobody saved it" only if Rue *doesn't* try to save it in.

**Two more places.** *Slot 1's save states* (the owner's earlier saves of Ashvale, one per year, each smaller: the same square with fewer people in it), reached from the Archive's SESSION LOG. *The screenshots folder* (frozen frames of the festival she can walk through; the place the fifth memory's argument happened).

**Systems.** Hiding-place habits (the owner checks the spot she used most last session first, and says so); named combinations (FREEZE then PHASE: pass *through* Arin).

## 7. Release plan

The December date is withdrawn by the author's decision. The alternative already written in the finish map applies: a store page and a public demo first, Next Fest (22 February – 1 March 2027), launch in March–April 2027. Nothing in this branch changes the open blockers: no unfamiliar player has played the game, it has not run on Windows hardware or a physical controller, and the art is still code-drawn.

## 8. Tests added

`tests/test_owner_adapts.gd` (patch, chain), `tests/test_out_ending.gd` (the counter, the offer, the frame's rule, the shields, the files, turning back, the ending, all seven endings complete, the tone shift), `tests/test_cut_room.gd` (the room is solvable and not by walking straight, the mirror rule, tracks and notches, the door, plates and locker, the page, both choices, the walk a session later, the epilogue).
