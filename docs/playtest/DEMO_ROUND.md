# Demo playtest: one session per player (2026-12-02)

**Status: ready to run; not run.** Nothing here is a finding until people have played.

**The one question:** is the demo interesting to someone who has never heard of the game? Would they want the full game?

This is shorter than [`RUN_A_ROUND.md`](RUN_A_ROUND.md): one sitting of about 40 minutes per player, the demo only, and no movement or camera variants. Consent, keeping the log and fresh profiles work as described there (§2, §3, §6); the short version is below.

## 1. Who

- **Five people** who have never seen or heard about the game. Friends of friends are better than close friends.
- Mix them: two who play story or indie games often, two who play a little, one who rarely plays.
- Nobody who has read the docs, seen screenshots or watched you work on it.
- Invitation: use the message in [`RUN_A_ROUND.md`](RUN_A_ROUND.md) §1, and say "about 30–40 minutes".

## 2. The link (the same for everyone)

```
https://makedonskivasil3-sketch.github.io/The-Last-Save-File/?demo=workshop&playtest=1
```

- `demo=workshop` is the demo. It ends after Wren sees the lantern you repaired, and keeps its own save, apart from the full game. Every way past it says "not yet" and points back to the mission.
- `playtest=1` makes the game keep a log of what happens. The log stays in the browser and is sent nowhere.
- **Before each player:**
  - Open the link yourself first.
  - Write down the build: the page `.../build_info.json` shows the commit.
- **Fresh start for each player:** a new regular browser profile, made for them (Chrome or Edge: profile menu → Add). Not a private window. Delete the profile after the round.
- **Desktop browser** (Chrome, Edge or Firefox), keyboard or controller, sound on, headphones if possible. Phones are not part of this round.

## 3. Before they play (2 minutes)

Send [`TESTER_NOTE.md`](TESTER_NOTE.md) beforehand, or say:

1. "It's an unfinished game, and you can't do it wrong. I'm testing the game, not you."
2. "Please think out loud: what you're trying, what confuses you, what you like."
3. "I won't explain anything; that's on purpose. Stop whenever you like."
4. Ask, and note the answers on the sheet:
   - "May I take notes?"
   - "May I record the screen and your voice?" (optional; say where it's kept and that it's deleted after the round).

**Say nothing about the story, the controls or the goal.** If they're stuck for 2 minutes, write the time and what they tried, then say only "keep going, or stop if you like."

## 4. The sheet (one per player)

Player code: ____ · Date: ____ · Browser / input: ____ · Build (commit): ____ · Notes / screen / voice: Y/N · Y/N · Y/N

**Times** (mm:ss from pressing "Load Slot 1"; the log records most of these, so if you miss one, it's in the log):

| Moment | Time | Notes |
|---|---|---|
| Memory card: read or skipped | | |
| Festival: finished or skipped | | |
| First move in Arin's room | | |
| First glitch (which?) | | |
| Out of Arin's room (how?) | | |
| First death (cause) | | Did they understand why? |
| Down the well | | |
| Workshop, lantern repaired | | |
| Wren sees the light: **demo end** | | |
| Stopped before the end? When, and why (their words) | | |

**Watch for, and note the time:**
- [ ] **Hooked:** a laugh, "oh!", leaning in, or a comment about the story. When?
- [ ] **Drifting:** skimming text, sighing, checking the phone, "what am I supposed to do?" When, and where?
- [ ] **Lost:** more than 60 s without progress. Where, what they tried, how it ended.
- [ ] **Misread:** something they believed that isn't so ("I thought the blue figure was an enemy").
- [ ] **Text:** read the bottom log lines, or ignored them? Read the side checklist?
- [ ] **Owner:** reacted to the owner's typed notes ("someone's watching")? When?
- [ ] **Glitches:** found holding E on their own? Used FREEZE or DECOY on purpose?
- [ ] **Quit:** paused or quit during the session? What happened?

## 5. Questions afterwards (in this order, answers word for word)

1. "In one or two sentences, how would you describe this game to a friend?"
2. "Who were you, and who was the owner?"
3. "When, if ever, did you want to know what happens next? What was it?"
4. "When were you bored, lost or annoyed?"
5. "Was there anything on the screen you stopped reading or ignored?"
6. "If the full game came out, would you play it? Definitely / probably / maybe / probably not / no. Why?"
7. "Would you recommend this demo to a friend, 0 to 10?"
8. "Anything else?"

**One line, yours:** the biggest problem you saw.

## 6. The log

At the end, with their OK:
1. Esc → **Playtest log** → **Copy to clipboard**. The demo's end card also says this.
2. Paste it into `P<code>_demo_<date>.txt`, next to the sheet. Player codes only, never names.

## 7. After five players: decide

Fill in the table, then add it to [`../PLAYTEST_RESULTS.md`](../PLAYTEST_RESULTS.md) under a dated heading, with the commit.

| | P1 | P2 | P3 | P4 | P5 | Count |
|---|---|---|---|---|---|---|
| Reached the demo end | | | | | | _ / 5 |
| Time to the end (min) | | | | | | median _ |
| Time to first glitch (min) | | | | | | median _ |
| Time out of Arin's room (min) | | | | | | median _ |
| Described the premise (someone else's save; the owner is watching) | | | | | | _ / 5 |
| "Definitely" or "probably" would play the full game | | | | | | _ / 5 |
| Recommend score | | | | | | median _ |
| Where they drifted or got lost (one line) | | | | | | |

**Decision rules (written before the round, so the results can't bend them):**
- **3 or more of 5 would definitely or probably play the full game, and 3 or more described the premise:** the demo works. Go on to the trailer, the itch.io page and a public release.
- **2 or more drifted before leaving Arin's room, or the median time out of the room is over 8 minutes:** fix the opening first (the festival, the room's first lesson), then run another round.
- **The median time to the first glitch is over 6 minutes:** move the first glitch earlier.
- **3 or more of 5 couldn't say who they were or who the owner was:** the premise still isn't landing. Fix that before anything cosmetic.
- **3 or more of 5 ignored the text at the bottom or the side:** cut it further, or move what matters into the world.
- **2 or more didn't reach the end and gave the same reason:** fix that reason before any public release.

Then add a dated line to [`../RELEASE_READINESS.md`](../RELEASE_READINESS.md): what was run, with which commit, by how many people, and the decisions taken.
