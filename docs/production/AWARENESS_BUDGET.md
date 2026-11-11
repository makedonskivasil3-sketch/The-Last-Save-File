# Awareness budget

*11 November 2026. Improvement brief A3. Numbers are read from the code; the two totals are measured by `tests/bot_playthrough.gd`, `test_budget_careful_and_careless`.*

**The rule this is tuned to:** a careful player on a first run reaches the Edge under the hunt (75). A careless one arrives hunted.

## How the bar moves

The bar runs 0 to 100. Its ticks are 25 (noticed), 40 (suspects), 50 (contains), 65 (goes quiet), 75 (hunts), 100 (purge). **A tick that has fired is a floor:** cooling never takes the bar back under it.

Per second, the bar moves by 0.35 times the place's rate (plus 0.15 per purge, up to three purges):

| Place | Rate | Per second |
|---|---|---|
| Arin's room | 3.0 | +1.05 |
| The Edge | 1.5 | +0.53 |
| Recycle Bin | 1.2 | +0.42 |
| Arin's house | 1.1 | +0.39 |
| Ashvale square | 1.0 | +0.35 |
| System menu | 0.0 | 0 |
| Older saves, Screenshots | −0.4 | −0.14 |
| Archive, Cut room, Workshop | −0.6 | −0.21 |
| Out of bounds | −0.8 | −0.28 |

Modifiers: an escort in view multiplies a rising rate by 1.4. Hidden beside someone, the bar falls 2.0 a second instead. After a lie it rises at 0.35 of its rate for a while. In a truce it rises at 0.3 of its rate outside the room.

## One-off costs

| Action | Cost |
|---|---|
| FALSIFY | 4 |
| FREEZE | 6 |
| DECOY | 7 |
| PHASE | 8 |
| SCRUB | 9 |
| UNLOCK, BLIND | 10 |
| PAUSE | 15 |
| RESTORE | 20 |
| The same glitch within 3 s of the last (a chain) | half price |
| The owner's patched glitch, this session | 1.5 times |
| A named combination (GHOST STEP, WRONG HALF, KEPT STILL) | the chain's half price, nothing more |
| A memory | 6 |
| The planted memory | 20 |
| Reading the owner's note (room) | 4 |
| Touching the save point (room) | 15 |
| A note on the board | 5 |
| The television, under the couch (house) | 4, 10 |
| Tobben mentions you, tells on you | 6, 12 |
| Fireworks | 25 |
| A file comes back, something goes back (bin) | 10, 6 |
| Standing still six seconds where he is looking, once | 5 |
| Talking to someone | by person |

Standing still costs nothing in places with a rate of zero or less. Before 11 November it did, and the two new places ask her to stand and wait; a bot lost 7 points in the screenshots folder that way.

## The two players

**Careful:** the main path with every memory and both new places, one glitch in the room (the crack) and what the route needs after. Measured on the bot's escape route, 287 s of game time:

| Point on the route | Bar |
|---|---|
| Out of the room (35 s) | 43 |
| After the well and out of bounds | 45 |
| Meets the Archivist | 48 |
| Pointer paid for (after the cut room) | 40, the floor |
| Third memory | 46 |
| After the older saves and the screenshots | about 40 to 46 |
| **At the Edge** | **48** |

**Careless:** the same route, plus four glitches before the north road (PHASE, FREEZE, PHASE, FREEZE in quick succession, so three of them at the chain's half price: 8 + 3 + 4 + 3), a board note (5), the owner's note (4), one stand-still (5), one mention by Tobben (6). That is 38 more. The bot pays these through the game's own prices at the foot of the north road; it does not perform them.

| | Table | Measured | Hunt at |
|---|---|---|---|
| Careful, at the Edge | 48 | 48 | 75 |
| Careless, at the Edge | 90 | 90 | 75 |

The careful player has 27 points to spare at the Edge: three PHASEs, or one RESTORE and a memory.

## What this does not cover

- **Wren's ending.** With both detours on her route the owner deleted her before the Edge. The bar was not the cause after all: while Wren walks with Rue and the bar is at 40 or more, he keeps trying to delete her, and the detours gave him 115 more seconds to do it. Fixed on 12 November: he cannot take anyone from the cut room, the older saves or the screenshots, because he is not looking there. Re-measured with both detours: the bot reaches Wren's ending in one session, 331 s, arriving at the Edge at 78 (hunted). One run.
- **A second session.** Each purge starts the bar higher (10 a purge, up to 35) and makes it rise faster. The table is for a first run at purge 0. The purge 3 and purge 5 routes reached the Edge at 73 before the fixes: under the hunt by two points.
- **People.** Every number here is a bot's. A person reads slower, backtracks and stands still.
