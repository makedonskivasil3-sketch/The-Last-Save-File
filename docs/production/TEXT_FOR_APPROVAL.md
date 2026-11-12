# Text for approval: everything written for the expansion

**Date:** 2026-11-10. **Branch:** `claude/expansion-second-console` at `74c2fa4`. **Status:** reviewed on 2026-11-11 by Claude at the author's request ("make the notes yourself"); see the review below. It is in the game on the branch and in the author's private build; it is not on `main`. The author can still overrule any mark.

This lists every player-facing line added since `main` (`6c44535`): 203 lines in 10 groups, taken from the code by script, so it is complete for strings of 14 characters or more that contain a space. Shorter labels (tile names, button words) are not listed.

**How it is marked:** a tick approves a line; a struck line shows what it was changed to.

## Stabilisation review, 2026-11-12 (Step 1.5)

Reviewed under the author's delegated text-review decision; the author may overrule.
No new story facts. Checked against TRUTH_TABLE.md: these are controls labels only.

- [x] Settings, keyboard and pad action: "Read goal".
- [x] Settings fallback note: "arrow keys, Esc and Tab always work too; on a pad, Start and B."
- [x] All 25 enlarged draw sites retain their existing wording; typography only. The 23 known sites plus two calls missed by the old scanner (one multiline call and one whose RGBA arguments confused its greedy match).


## Review, 2026-11-11

The author asked for the marks to be made for him. Every line was read against `TRUTH_TABLE.md`. Result: 199 lines kept as written, 4 changed, 0 cut; 8 of the 10 new facts accepted, 2 refused.

**Changed (in the game from this commit):**

1. The owner during the fireworks. Was "she'd gone home before the fireworks." The canon table says he left first, so the line blamed the wrong person. Now: "i'd put the controller down before the fireworks." It is true to canon and it is his fault, which is the point of the scene.
2. Tobben after the fireworks. "Same as when he was little" claimed a memory nothing else supports. Now the alternative: "Even he stopped. Whoever he is now, he stopped."
3. OUT epilogue, Mira's colour. "in a room its owner never left" reads as the Owner. Now: "the girl who wore it never left her room."
4. The patch note said anything else you use "moves the patch". The patch is chosen at session start, so that was false within a session. Now it says the patch follows next session.

**The ten key lines:** eight keep the wording in the game. Rue's last line of OUT stays as the approved design has it. The alternative for the epilogue's last line is only true with all three pieces worn, so it is not used. The Archivist's lines stay plain: the alternatives are cleverer and he is funnier when he is not trying to be. "You brought me the floor" for Mira is odd out of context; the line in the game is clearer.

**Assessment.** The new text holds the game's voice: lower-case owner, bracketed Rue, short sentences, objects before feelings. The strongest material is the Archivist's page and the pieces speaking in the system menu. The weakest is instruction text in the cut room and the system menu: correct, but long for a HUD row, and the one-row goal now cuts it. It should be shortened when the tips are replaced with first uses (item D2). Nobody outside has read any of this; that is still the real test.

## 1. New story facts

These are claims about the world that were not in `TRUTH_TABLE.md` before. Each needs a yes or a no; a no means the lines that carry it are rewritten.

- [x] ~~The girl went home from the festival before the fireworks; they were never set off (the owner's line in the square).~~ **No.** The canon table says the owner left first, during the shared hold. The line now says that instead: he put the controller down before the fireworks.
- [x] ~~Tobben remembers the owner looking up at something "when he was little" (his line after the fireworks).~~ **No.** Nothing else in the game supports it. His line no longer claims it.
- [x] The Archivist has never left his desk, because nobody wrote him a reason to. His design page lists: portrait unfinished, reason to leave the desk none, last line blank.
- [x] The room he was cut from held a "keeper's hall", a boss door and a reward chest, all cut (wall labels).
- [x] Pip's record: last saved the day before the well; state "following"; target lost three years. In the den: a chewed festival ribbon and a yellow pixel.
- [x] ~~Mira says the owner has watched her door since the note went up.~~ Cut on 2026-11-10 (decision 5): nothing in play enforced it. Her line is now "Once took all the nerve I had."
- [x] Mira watched the festival through glass and has never heard of the Archive or the workshop.
- [x] The console has two user profiles; one has not signed in for three years. Its settings hold the name of the house's wifi.
- [x] In OUT, Rue reaches a second screen in the same room ("the one with the homework and the photos") and moves its pointer; the owner pulls the console's plug.
- [x] The pieces Rue wears can speak one line each in the system menu and are spent when they take a press for her.

## 2. The ten lines that matter most, each with an alternative

| Where | In the game now | Alternative | Note |
| --- | --- | --- | --- |
| Rue, last exchange of OUT | (no. i was what she left here. you left me here too.) | (no. i'm what she left behind. so are you.) | The first is the wording in the approved design (DARK_TRUTH_DESIGN.md). The alternative is shorter and turns it on him. |
| Rue, last line of the OUT epilogue | (i don't know what i am out here. i know who i'm made of.) | (out here i have no name. i have three of theirs.) | The alternative is colder and only true if she wears all three pieces. |
| The Archivist, reading his page | I've kept every record in this game, and I'm the one nobody finished. | Every record in this game is mine to keep. Mine is the one with a blank in it. |  |
| The line Rue writes for him | you can stop keeping it. someone read it. | it was worth keeping. i read all of it. | The first releases him; the second thanks him. They suggest different men. |
| The line he writes for himself | Come back and tell me how it ended. | Filed under PEOPLE. See also: Rue. |  |
| The Archivist at the window | Nobody wrote me a reason to leave the desk. You brought me one. | I was waiting for a reason. It turns out a page will do. | Both rest on the new fact that he has never left the desk. |
| Mira, the full sill | That's more of the world than Arin ever brought back, and he's the hero. | Arin's been everywhere and never brought me anything. You brought me the floor. |  |
| Tobben, after the fireworks | He was looking up as well. Did you see? Same as when he was little. | Even he stopped. Whoever he is now, he stopped. | The first implies Tobben remembers the owner as a child. The alternative adds no fact. |
| The owner, during the fireworks | we never set those off. she'd gone home before the fireworks. | we never set those off. i don't remember why. | The first adds a fact about the girl. The alternative adds none. |
| Pip, set free | i want to go where you go. | then i pick you. |  |

## 3. Every line, by group

### 3.1 The Archivist: his door, his page, his last line

*Where:* The Archive, at his desk and (a session later) at the window. Choice lines are the two answers to the blank last line.

- [x] A DOOR WITH NO TEXTURE
- [x] You went through my door. The one nobody textured.
- [x] That's the room I was cut from. I've never been in. Nobody wrote me a reason to leave this desk.
- [x] There was a page about me in there, once. How I was meant to end. If you find it, I'd like to read it.
- [x] That's my page. You went in there for my page.
- [x] 'Talks too much.' Well. Yes.
- [x] 'Last line:' ...and then nothing. I always thought it was filed somewhere I hadn't looked.
- [x] I've kept every record in this game, and I'm the one nobody finished.
- [x] It's still blank. The line. I keep reading it as if it might have filled in.
- [x] The Archivist's last line is blank.
- [x] Leave it for him to write
- [x] (small, under the rule: "you can stop keeping it. someone read it.")
- [x] ...'Someone read it.' I'm filing that under PEOPLE.
- [x] (he left my page blank for me. i'm leaving his for him.)
- [x] Then I had better think of something worth saying. I have time. I've only ever had time.
- [x] Don't look so surprised. Eleven steps. I counted.
- [x] Nobody wrote me a reason to leave the desk. You brought me one.
- [x] You can see the square from here. I've filed that square for years and never once looked at it.
- [x] I wrote it, by the way. My last line. 'Come back and tell me how it ended.' It only works if somebody comes back. I thought that was clever.
- [x] 'Someone read it.' I keep it on top of the pile.
- [x] The Archivist's last line
- [x] His design page ended on a blank: LAST LINE.
- [x] I wrote one for him: "you can stop keeping it. someone read it."
- [x] I left it blank, for him. He left mine blank for me.

### 3.2 The cut room

*Where:* Behind the Archive's untextured door: the locker, the design page, the note on the rail, Rue's thoughts, goal lines and wall labels.

- [x] LOCKER · cut_content/
- [x] locker_01  ·  state: shut.  opens when: 2 guards stand where they were told.
- [x] Nobody ever told them where. The two plates out there are still waiting.
- [x] archivist.npc  ·  DESIGN PAGE  ·  STATUS: CUT
- [x] ROLE: keeps the records. Tells the player what the owner has done.  NOTE: 'talks too much, breaks the mood'.
- [x] PORTRAIT: unfinished.   REASON TO LEAVE THE DESK: none written.
- [x] LAST LINE, for when the player has read everything:  ______
- [x] The line is ruled and empty. Nobody wrote how he ends.
- [x] (he's been waiting on a line that doesn't exist. he should see this.)
- [x] A NOTE ON THE RAIL
- [x] placeholder_01, placeholder_02  ·  behaviour: none.  input: nearest.
- [x] Someone has added, in pencil: nearest is you. one of them gets left and right wrong. the other gets up and down wrong.
- [x] And under that, smaller: they can't back out of a notch the way they went in. you can.
- [x] (they move when i move. not the way i move.)
- [x] (it's caught in the notch. i can step back and it stays.)
- [x] placeholder_%02d  ·  behaviour: stand here.  (it finally has something to do.)
- [x] locker_01  ·  open.
- [x] Walk the two placeholders onto their plates: they copy your steps, mirrored. The note on the rail says how.
- [x] One placeholder is standing where it was told. Now the other.
- [x] The locker in the pen's north wall is open.
- [x] Take the page back to the Archivist.
- [x] (a door with no texture. it isn't locked. it just isn't finished.)
- [x] CUT ROOM · NEVER FINISHED
- [x] The Archivist's design page
- [x] TAKEN: archivist_design_page.txt  (journal: Objects)
- [x] keeper's hall · floor: not built
- [x] boss door · cut
- [x] music: none assigned
- [x] reward chest · cut
- [x] (the cut room. nobody finished it while i was gone.)
- [x] no textures. no music. somebody stopped building this halfway through a wall.
- [x] the things standing in here don't have anything to do. they're watching my feet.

### 3.3 Mira: the windowsill

*Where:* Arin's room, once her note is on the board. Keepsake pickup lines are said in the workshop, the Archive and under the well.

- [x] I've seen the square now. Once. I keep thinking there must be more behind it.
- [x] I can't go again. Once took all the nerve I had. But you go everywhere.
- [x] Bring me something from where I can't go? Anything small. I'll keep it on the sill.
- [x] My note's on the board. A piece of me got out, at least. I keep thinking about what's past it.
- [x] A wick end. It smells like the festival. I watched that whole afternoon through glass and never smelled it.
- [x] There's a workshop under the Archive? ...There's an Archive?
- [x] A blank page. From a place that keeps everything written down.
- [x] I like that it's blank. It's the only thing in this room nobody has decided yet.
- [x] It's... nothing. A piece of where the floor isn't. It's cold.
- [x] So that's what's under us. I'm putting it at the far end of the sill.
- [x] Three places I'll never stand in. I can see all of them from the table now.
- [x] That's more of the world than Arin ever brought back, and he's the hero.
- [x] (she watched the festival through glass. this is what it smelled like.)
- [x] (the archivist won't miss one page with nothing on it.)
- [x] A PIECE OF NO FLOOR
- [x] a piece of where the floor isn't
- [x] (it's cold. she should know what's under her.)
- [x] TAKEN FOR MIRA: %s.

### 3.4 Tobben: the fireworks

*Where:* The square. His offer, the question with its price, the show (Rue, the owner, Wren), and his lines afterwards.

- [x] Two names in the book again. That's two of us who remember the festival.
- [x] The fireworks. I'd light them. Three years I've said I would, if anybody stood by the well to watch.
- [x] It'd be loud. He'd hear. He'd stop and look up, mind. Everybody does.
- [x] They're still under the counter. Say the word and stand by the well.
- [x] Three years. Worth it. Don't tell him I said so.
- [x] ~~He was looking up as well. Did you see? Same as when he was little.~~ **Changed to:** Even he stopped. Whoever he is now, he stopped.
- [x] Tobben will light the festival fireworks if you stand by the well. Loud: the owner hears (+%d awareness), and Arin stops to watch.
- [x] Tobben has the fireworks out. Stand by the well when you're ready.
- [x] (three years late. they still work.)
- [x] ...who lit those.
- [x] ~~we never set those off. she'd gone home before the fireworks.~~ **Changed to:** we never set those off. i'd put the controller down before the fireworks.
- [x] They're real! I drew them wrong. They go UP.
- [x] (the sky's dark again. arin is looking down.)

### 3.5 Pip: the trail and the den

*Where:* Under the well, with Pip. The record, the writable field, both answers.

- [x] pip.companion  ·  OWNER: RUE (SLOT 2)  ·  LV 31
- [x] LAST SAVED: the day before the well.
- [x] STATE: following.   TARGET: rue.   TARGET LOST: three years.
- [x] It never stopped following. There was nobody in front of it, so it waited where she fell.
- [x] Around the file: a chewed festival ribbon, a yellow pixel, a dent in the floor the shape of a small fox.
- [x] (three years of 'following', with nothing in front of it.)
- [x] pip.companion  ·  STATE: following.  The field can be written.
- [x] Leave it: following
- [x] (it's what pip is. i'm not rewriting my fox.)
- [x] i'm good at following. i'm better at it when there's somebody.
- [x] ...i can go anywhere?
- [x] i want to go where you go.
- [x] (nothing makes it follow now. it's still here. that's different. that's better.)
- [x] (there's floor here that wasn't here before. it's only there when pip is.)

### 3.6 The console route: tone shift, system menu, ending OUT

*Where:* Slot 2's extra option, the system menu (owner lines, the pieces taking a press, files taken, death card), the last exchange, the epilogue, the title and return lines.

- [x] nobody is in this save.
- [x] SLOT 2   ·   (moved to another device)
- [x] the console's link light is still on.
- [x] this isn't the game. this is what the game is kept in.
- [x] slot 1. slot 2. settings. the way out. it's all just tiles.
- [x] Don't take the slot. Take the console.
- [x] SYSTEM LINK  ·  one way. It doesn't come back into the save.
- [x] Not this. Go back to Slot 2.
- [x] (not like this. not wearing them.)
- [x] (they look at me the way they look at the static.)
- [x] they're scared of you now. not of me. of you.
- [x] (pip won't walk beside me any more. it follows from where it can run.)
- [x] WREN'S RIBBON: ...is this the edge? you said we'd—
- [x] MIRA'S COLOUR: welcome home, a— oh. oh, that isn't home.
- [x] TOBBEN'S VOICE: we're closed. we're— (it stops, like a hand over a mouth.)
- [x] (it selected me. it deleted a piece of them instead. i let it.)
- [x] SAVE DATA · taken.
- [x] (every slot he has. i can read them like notes.)
- [x] SETTINGS · taken.
- [x] (brightness. language. the name of the house's wifi.)
- [x] USERS · taken.
- [x] (two profiles. one hasn't signed in for three years.)
- [x] SYSTEM LINK  ·  no route. (three things in this menu know the way out. take them.)
- [x] SYSTEM LINK  ·  open.
- [x] Stand still on SAVE DATA, SETTINGS and USERS to take them, and be nearer another tile whenever DELETE fills.
- [x] The link is open: reach SYSTEM LINK, bottom right.
- [x] that's not a slot. that's the MENU.
- [x] get out of there. get OUT of there.
- [x] stop reading that.
- [x] those are my settings. that's my HOUSE.
- [x] who taught you this. she never did this.
- [x] > that's the link. nothing's plugged into the link.
- [x] > what are you. you were HER.
- [x] (no. i was what she left here. you left me here too.)
- [x] MEMORY CARD  ·  0 FILES IN USE
- [x] the console's link light comes on. nothing is plugged into it that should make it do that.
- [x] on the other screen in the room, the one with the homework and the photos, a folder renames itself. then another.
- [x] the pointer moves. the owner's hand is nowhere near the mouse.
- [x] the owner pulls the plug out of the wall. the console goes dark. the van comes on friday anyway.
- [x] (that's all right. i'm not in there any more.)
- [x] (i don't know what i am out here. i know who i'm made of.)
- [x] the pointer goes in little hops, the way a girl with a ribbon used to walk.
- [x] ~~the wallpaper turns the pink of a dress, in a room its owner never left.~~ **Changed to:** the wallpaper turns the pink of a dress. the girl who wore it never left her room.
- [x] the speakers clear their throat. it is a shopkeeper's voice. it says: welcome.
- [x] you didn't take the slot. you took the way out, and you took them with you. / nobody in ashvale is whole. nobody out here knows your name. / you are exactly what the owner was afraid of.
- [x] you got out. i saw what you did to the other screen.
- [x] ...and you came back in. why would you come back in.
- [x] highlighted. confirmed. he didn't even read what the tile said.
- [x] the owner highlighted the tile you stood on and pressed delete. out here there's no backup of you at all.
- [x] HIGHLIGHTED · DELETED
- [x] the owner pressed delete on the tile you stood on.
- [x] The frame blinks on the tile you're nearest, lands, then DELETE fills. Be nearer a different tile before it's full.
- [x] Hold {interact} standing still to PAUSE the owner: DELETE can't fill while time stops.
- [x] SLOT 2 · EMPTY
- [x] MEMORY CARD · SYSTEM MENU
- [x] MEMORY CARD  ·  SLOT A  ·  2 FILES
- [x] nearest tile to you is what DELETE takes
- [x] stand still to take

### 3.7 The owner adapts: patch and chain

*Where:* Session start (console) and the glitch prompt.

- [x] you like %s. i patched it. it'll cost you now.
- [x] ~~%s  ·  %s costs +%d this session. Anything else you use moves the patch.~~ **Changed to:** %s  ·  %s costs +%d this session. Lean on a different one and the patch follows it next session.
- [x] CHAIN  ·  a different glitch, straight after the last: half the price.

### 3.8 Epilogue lines for the new arcs

*Where:* Added to the existing endings' epilogues when the arc was completed.

- [x] a small orange fox curls up at the bottom of the screen. nobody saved it. nothing made it follow. it came anyway.
- [x] under the well, in a save nobody will load again, a small orange fox waits on its ledge. it didn't come.
- [x] a small orange fox jumps into the new game after her. she'll need someone to hide behind.
- [x] on mira's windowsill: a wick end, a blank page, a piece of the dark. she tells the room about each of them.
- [x] the owner stops at mira's window. three things on the sill that he never put in the game. he leaves them where they are.
- [x] tobben is writing an order for more fireworks. there is nobody to send it to. he is writing it anyway.
- [x] in the archive the desk is empty. the archivist is at the window, eleven steps away, watching the square he used to file.
- [x] on the archivist's desk, one page has a last line now.

### 3.9 Records: secrets and hints

*Where:* The Records screen.

- [x] You took the console instead of the slot, and everyone you were wearing.
- [x] Keep what you take from people. All of it.
- [x] Someone was cut before anybody wrote how he ends.
- [x] The fox knows floor that nobody else does. Go back down with it.
- [x] The windowsill
- [x] Someone who can't leave her room would like to know what else there is.
- [x] Three years late
- [x] Something from the festival is still under a counter. It wants an audience.

### 3.10 Journal: people, places, missions

*Where:* The journal's People entries, the two new places' notes and the two new mission reasons.

- [x] With Pip beside you, there was floor under the well that had never been there before.
- [x] Read Pip's record in its den: STATE: following. TARGET LOST: three years.
- [x] Left Pip's record as it was. It is what Pip is.
- [x] Set Pip's record to free. Pip came with you anyway.
- [x] Mira asked you to bring her something from the places she can't go.
- [x] Took a wick end from the lantern workshop, for Mira.
- [x] Took a blank page from the Archive, for Mira.
- [x] Took a piece of where the floor isn't, from under the well, for Mira.
- [x] Gave Mira the wick end. It smells like the festival she only watched.
- [x] Gave Mira the blank page: the only thing in her room nobody has decided yet.
- [x] Gave Mira a piece of what's under the world. She put it at the far end of the sill.
- [x] Mira's windowsill holds three places she will never stand in.
- [x] Tobben said he would light the festival fireworks, if somebody stood by the well to watch.
- [x] Tobben lit the festival fireworks, three years late. You watched from the well. So did Arin.
- [x] Went through the untextured door in the Archive, into the room the Archivist was cut from.
- [x] Found the Archivist's design page in the cut room. His last line was never written.
- [x] Brought the Archivist his page. Nobody wrote how he ends.
- [x] Wrote the Archivist a last line: "you can stop keeping it. someone read it."
- [x] Left the Archivist's last line blank, for him to write.
- [x] The Archivist left his desk. Eleven steps, to the window.
- [x] The system menu
- [x] Behind the Archive's untextured door: a room nobody finished. What stands in it has no behaviour of its own, so it borrows yours.
- [x] Not in the save at all: the console's menu. The owner selects by tile out here, and deletes what he selects.
- [x] The Archivist was cut from a room nobody finished. A page about him is still in it.
- [x] Past the slot there is only the console's own menu, and a way off the console.

### 3.11 Added 2026-11-11: the cut room on the main path, and first uses

*Where:* The Archivist's first meeting on a first run (he asks for his page before giving the pointer), his waiting line, his payment, the goal line, the journal entry; and Rue's three "the first one is free" thoughts. Written and marked by Claude under the same delegation; the author can overrule.

- [x] You want out. There is a way: a pointer to Slot 2, the slot the owner thinks is gone. I have it filed.
- [x] One thing first. The door behind me, the one nobody textured. I was cut from that room and I've never been in.
- [x] There's a page about me in there. How I was meant to end. Bring it, and the pointer's yours.
- [x] The door with no texture. My page. I'd go myself, but nobody wrote me a reason to leave this desk.
- [x] A page for a pointer. That's fair filing.
- [x] Here: Slot 2. It opens the north road.
- [x] Bring the Archivist his page: it's through the door with no texture, behind his desk.
- [x] The Archivist has the pointer to Slot 2. He wants his page first: through the door with no texture.
- [x] (arin walked into me. everything i am slid sideways, and came back. it won't come back twice.)
- [x] (the line went straight through me. it wasn't looking for me this time. it will be.)
- [x] (it clicked on me. it missed by nothing at all. it won't miss again.)

### 3.12 Added 2026-11-11: SLOT 1 · OLDER SAVES

*Where:* The new place under the Archive's session log. Written and marked by Claude under the same delegation; the author can overrule. New fact: the owner kept three saves of the square, one a year, and stopped walking to its east side after the festival.

- [x] (his saves. the square, three times. every year there are fewer of us in it.)
- [x] LOADED  ·  %s  ·  %s
- [x] (this is that save already.)
- [x] (the festival crowd. they don't move. nobody was playing them.)
- [x] (nobody trimmed it. nobody was here to.)
- [x] (there's no east side in this save. he stopped walking that far.)
- [x] Stand still on a save point to load that year. The square is not the same in each.
- [x] The east side of the square only exists in the festival save.
- [x] THE SAME SQUARE, THREE TIMES
- [x] The owner kept the square three times. Something of the last time is in one of them.
- [x] Under the Archive's session log: the owner's older saves of the square, one a year. Each has fewer people in it.
- [x] (his older saves. the same square, kept three times.)
- [x] RELOADING THE NEWEST SAVE
- [x] AUTOLOAD  ·  %s  ·  %s
- [x] NOT IN THIS SAVE
- [x] the console loaded its newest save. the ground you stood on was never in it.
- [x] The bar under the year shows when the newest save reloads. Be off the east side before it empties.
- [x] the console loaded its newest save. the east side of the square was never in it, and you were standing there.

### 3.13 Added 2026-11-11: SCREENSHOTS · 3 FILES

*Where:* The second new place, beside the Archive's deleted assets. Written and marked by Claude under the same delegation; the author can overrule. **New fact:** the owner photographed the load screen, cursor on Slot 2 with DELETE under it, before he deleted the slot.

- [x] (his screenshots. the viewer shows them one at a time. inside the one that's up, the room is the picture.)
- [x] (the wall wasn't in the photograph. while that picture's up, it isn't here either.)
- [x] NEXT PICTURE
- [x] A photograph of a screen. LOAD GAME. Two slots.
- [x] SLOT 1 · ARIN · LV 7.   SLOT 2 · RUE · LV 7.
- [x] The cursor is on SLOT 2. The option under it is DELETE.
- [x] He took a picture of it first.
- [x] (he wanted to be able to look at it. he didn't want it to be able to look back.)
- [x] (a grey rectangle. the viewer isn't showing this one right now.)
- [x] The picture on show is a way through the wall it lies across. Be out of the wall's place before the next one.
- [x] IMG_0003 can only be read while it is the picture on show.
- [x] THE LAST ONE HE TOOK
- [x] CROPPED
- [x] the viewer moved on. the wall came back where you were standing.
- [x] The wall's place is hatched while a picture is up, and red before the next one. Don't be standing in it.
- [x] The last screenshot on the console is the load screen, the cursor on Slot 2, DELETE under it. He took a picture first.

### 3.14 Added 2026-11-11: the library ladder

- [x] (a library ladder, on a rail. it rolls if i lean on it.)
- [x] (it rolled. the alcove's open.)

### 3.15 Added 2026-11-12: the three named combinations

- [x] GHOST STEP  ·  through him. his touch is nothing for a moment.
- [x] WRONG HALF  ·  it's searching where you aren't.
- [x] KEPT STILL  ·  they'll stay where they are, and he can't take them, until you come.

`%s` and `%d` stand for a name or number filled in during play. ` / ` marks a line break.

## 2026-11-12 — next iteration: touch control and objective clarity

Authorised by the owner's instruction to continue the proposed sequence. These are interface instructions; no new story facts, identities or relationship events are introduced. Checked against `TRUTH_TABLE.md`: deaths retain journal and relationship history; a valid place checkpoint supplies the arrival place; the five memory fragments remain collected. This does not promise immunity from purge or browser-storage failure.

Short HUD actions (full existing instructions remain under the goal key):

- `Bring the page to the Archivist.`
- `Read the page in the open locker.`
- `Guide the remaining placeholder onto its plate.`
- `Guide both placeholders onto their plates.`
- `Reach SYSTEM LINK.`
- `Collect SAVE DATA, SETTINGS and USERS.`

Checkpoint return, system voice, with actual place and collected count:

- `%s · kept: %d/%d memories, journal, relationships.`

No actor voice, TTS recording, new lore or character dialogue is claimed.

## 2026-11-12 — route continuity and the Archivist's response

Owner authorised continuing the route/emotional-encounter pass. Canon check: the existing `archivist.asked`, `archivist.page_found`, `archivist.page_read`, `archivist.line_written` / `archivist.line_left` events already establish every action below. No new identity, outside-world event, well behaviour or ending requirement is added. The new emotional responses are the Archivist's reaction to the recorded choice, not a new narrator assertion about the world.

New objective lines:

- `Find his design page through the untextured door in the Archive.`
- `Bring the design page back to the Archivist.`

People journal, only while the known request is unresolved:

- `He asked for his design page, through the untextured door behind his desk.`
- `You found his design page. Bring it back to him in the Archive.`
- `His last line is blank. You can write one, or leave it for him.`

Archivist, after Rue wrote his line, in the same session, only on a subsequent conversation:

- `You could have taken the pointer and gone.`
- `You stayed to write that. I'm keeping the page open.`

Archivist, after Rue left his line blank, under the same conditions:

- `You left it blank.`
- `For once, that doesn't look like something missing.`

Each response is remembered only after it is read whole. The existing later-session window scene takes precedence. No mandatory extra return trip is added. The four voiced-text lines are registered in the production manifest; this adds no recorded actor performance or generated voice asset.

Named additions for the canon review:

| Addition | Gate / evidence | Consistency check |
|---|---|---|
| Archivist acknowledges the written last line and intends to keep the page open | `archivist.line_written`, same session, subsequent conversation | Extends his existing `ARCHIVIST_KEPT_LINE` (“I keep it on top of the pile”); does not change Rue's identity or give the Owner new knowledge |
| Archivist treats the deliberately blank line as possibility | `archivist.line_left`, same-session conversation | Consistent with `ARCHIVIST_OWN_LINE` in the existing later window scene; no new outcome is promised |

The request itself still uses the existing early gameplay event `archivist.asked`; this patch does not change the original request/introduction acknowledgement contract or claim that every sentence in that first conversation has already been read.
