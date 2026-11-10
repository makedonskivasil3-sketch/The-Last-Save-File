# Text for approval: everything written for the expansion

**Date:** 2026-11-10. **Branch:** `claude/expansion-second-console` at `74c2fa4`. **Status:** nothing in this file is approved. It is in the game on the branch and in the author's private build; it is not on `main`.

This lists every player-facing line added since `main` (`6c44535`): 203 lines in 10 groups, taken from the code by script, so it is complete for strings of 14 characters or more that contain a space. Shorter labels (tile names, button words) are not listed.

**How to mark it:** tick a line to approve it; write a replacement after it to change it; strike it to cut it. Nothing in the game changes from this file until it is marked (improvement prompt, item B4).

## 1. New story facts

These are claims about the world that were not in `TRUTH_TABLE.md` before. Each needs a yes or a no; a no means the lines that carry it are rewritten.

- [ ] The girl went home from the festival before the fireworks; they were never set off (the owner's line in the square).
- [ ] Tobben remembers the owner looking up at something "when he was little" (his line after the fireworks).
- [ ] The Archivist has never left his desk, because nobody wrote him a reason to. His design page lists: portrait unfinished, reason to leave the desk none, last line blank.
- [ ] The room he was cut from held a "keeper's hall", a boss door and a reward chest, all cut (wall labels).
- [ ] Pip's record: last saved the day before the well; state "following"; target lost three years. In the den: a chewed festival ribbon and a yellow pixel.
- [ ] Mira says the owner has watched her door since the note went up. Nothing in play enforces this.
- [ ] Mira watched the festival through glass and has never heard of the Archive or the workshop.
- [ ] The console has two user profiles; one has not signed in for three years. Its settings hold the name of the house's wifi.
- [ ] In OUT, Rue reaches a second screen in the same room ("the one with the homework and the photos") and moves its pointer; the owner pulls the console's plug.
- [ ] "The van comes on friday": the day is new. The truth table only says the house is being cleared and the console goes with it.
- [ ] The pieces Rue wears can speak one line each in the system menu and are spent when they take a press for her.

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

- [ ] A DOOR WITH NO TEXTURE
- [ ] You went through my door. The one nobody textured.
- [ ] That's the room I was cut from. I've never been in. Nobody wrote me a reason to leave this desk.
- [ ] There was a page about me in there, once. How I was meant to end. If you find it, I'd like to read it.
- [ ] That's my page. You went in there for my page.
- [ ] 'Talks too much.' Well. Yes.
- [ ] 'Last line:' ...and then nothing. I always thought it was filed somewhere I hadn't looked.
- [ ] I've kept every record in this game, and I'm the one nobody finished.
- [ ] It's still blank. The line. I keep reading it as if it might have filled in.
- [ ] The Archivist's last line is blank.
- [ ] Leave it for him to write
- [ ] (small, under the rule: "you can stop keeping it. someone read it.")
- [ ] ...'Someone read it.' I'm filing that under PEOPLE.
- [ ] (he left my page blank for me. i'm leaving his for him.)
- [ ] Then I had better think of something worth saying. I have time. I've only ever had time.
- [ ] Don't look so surprised. Eleven steps. I counted.
- [ ] Nobody wrote me a reason to leave the desk. You brought me one.
- [ ] You can see the square from here. I've filed that square for years and never once looked at it.
- [ ] I wrote it, by the way. My last line. 'Come back and tell me how it ended.' It only works if somebody comes back. I thought that was clever.
- [ ] 'Someone read it.' I keep it on top of the pile.
- [ ] The Archivist's last line
- [ ] His design page ended on a blank: LAST LINE.
- [ ] I wrote one for him: "you can stop keeping it. someone read it."
- [ ] I left it blank, for him. He left mine blank for me.

### 3.2 The cut room

*Where:* Behind the Archive's untextured door: the locker, the design page, the note on the rail, Rue's thoughts, goal lines and wall labels.

- [ ] LOCKER · cut_content/
- [ ] locker_01  ·  state: shut.  opens when: 2 guards stand where they were told.
- [ ] Nobody ever told them where. The two plates out there are still waiting.
- [ ] archivist.npc  ·  DESIGN PAGE  ·  STATUS: CUT
- [ ] ROLE: keeps the records. Tells the player what the owner has done.  NOTE: 'talks too much, breaks the mood'.
- [ ] PORTRAIT: unfinished.   REASON TO LEAVE THE DESK: none written.
- [ ] LAST LINE, for when the player has read everything:  ______
- [ ] The line is ruled and empty. Nobody wrote how he ends.
- [ ] (he's been waiting on a line that doesn't exist. he should see this.)
- [ ] A NOTE ON THE RAIL
- [ ] placeholder_01, placeholder_02  ·  behaviour: none.  input: nearest.
- [ ] Someone has added, in pencil: nearest is you. one of them gets left and right wrong. the other gets up and down wrong.
- [ ] And under that, smaller: they can't back out of a notch the way they went in. you can.
- [ ] (they move when i move. not the way i move.)
- [ ] (it's caught in the notch. i can step back and it stays.)
- [ ] placeholder_%02d  ·  behaviour: stand here.  (it finally has something to do.)
- [ ] locker_01  ·  open.
- [ ] Walk the two placeholders onto their plates: they copy your steps, mirrored. The note on the rail says how.
- [ ] One placeholder is standing where it was told. Now the other.
- [ ] The locker in the pen's north wall is open.
- [ ] Take the page back to the Archivist.
- [ ] (a door with no texture. it isn't locked. it just isn't finished.)
- [ ] CUT ROOM · NEVER FINISHED
- [ ] The Archivist's design page
- [ ] TAKEN: archivist_design_page.txt  (journal: Objects)
- [ ] keeper's hall · floor: not built
- [ ] boss door · cut
- [ ] music: none assigned
- [ ] reward chest · cut
- [ ] (the cut room. nobody finished it while i was gone.)
- [ ] no textures. no music. somebody stopped building this halfway through a wall.
- [ ] the things standing in here don't have anything to do. they're watching my feet.

### 3.3 Mira: the windowsill

*Where:* Arin's room, once her note is on the board. Keepsake pickup lines are said in the workshop, the Archive and under the well.

- [ ] I've seen the square now. Once. I keep thinking there must be more behind it.
- [ ] I can't go again. He's watched the door since the note. But you go everywhere.
- [ ] Bring me something from where I can't go? Anything small. I'll keep it on the sill.
- [ ] My note's on the board. A piece of me got out, at least. I keep thinking about what's past it.
- [ ] A wick end. It smells like the festival. I watched that whole afternoon through glass and never smelled it.
- [ ] There's a workshop under the Archive? ...There's an Archive?
- [ ] A blank page. From a place that keeps everything written down.
- [ ] I like that it's blank. It's the only thing in this room nobody has decided yet.
- [ ] It's... nothing. A piece of where the floor isn't. It's cold.
- [ ] So that's what's under us. I'm putting it at the far end of the sill.
- [ ] Three places I'll never stand in. I can see all of them from the table now.
- [ ] That's more of the world than Arin ever brought back, and he's the hero.
- [ ] (she watched the festival through glass. this is what it smelled like.)
- [ ] (the archivist won't miss one page with nothing on it.)
- [ ] A PIECE OF NO FLOOR
- [ ] a piece of where the floor isn't
- [ ] (it's cold. she should know what's under her.)
- [ ] TAKEN FOR MIRA: %s.

### 3.4 Tobben: the fireworks

*Where:* The square. His offer, the question with its price, the show (Rue, the owner, Wren), and his lines afterwards.

- [ ] Two names in the book again. That's two of us who remember the festival.
- [ ] The fireworks. I'd light them. Three years I've said I would, if anybody stood by the well to watch.
- [ ] It'd be loud. He'd hear. He'd stop and look up, mind. Everybody does.
- [ ] They're still under the counter. Say the word and stand by the well.
- [ ] Three years. Worth it. Don't tell him I said so.
- [ ] He was looking up as well. Did you see? Same as when he was little.
- [ ] Tobben will light the festival fireworks if you stand by the well. Loud: the owner hears (+%d awareness), and Arin stops to watch.
- [ ] Tobben has the fireworks out. Stand by the well when you're ready.
- [ ] (three years late. they still work.)
- [ ] ...who lit those.
- [ ] we never set those off. she'd gone home before the fireworks.
- [ ] They're real! I drew them wrong. They go UP.
- [ ] (the sky's dark again. arin is looking down.)

### 3.5 Pip: the trail and the den

*Where:* Under the well, with Pip. The record, the writable field, both answers.

- [ ] pip.companion  ·  OWNER: RUE (SLOT 2)  ·  LV 31
- [ ] LAST SAVED: the day before the well.
- [ ] STATE: following.   TARGET: rue.   TARGET LOST: three years.
- [ ] It never stopped following. There was nobody in front of it, so it waited where she fell.
- [ ] Around the file: a chewed festival ribbon, a yellow pixel, a dent in the floor the shape of a small fox.
- [ ] (three years of 'following', with nothing in front of it.)
- [ ] pip.companion  ·  STATE: following.  The field can be written.
- [ ] Leave it: following
- [ ] (it's what pip is. i'm not rewriting my fox.)
- [ ] i'm good at following. i'm better at it when there's somebody.
- [ ] ...i can go anywhere?
- [ ] i want to go where you go.
- [ ] (nothing makes it follow now. it's still here. that's different. that's better.)
- [ ] (there's floor here that wasn't here before. it's only there when pip is.)

### 3.6 The console route: tone shift, system menu, ending OUT

*Where:* Slot 2's extra option, the system menu (owner lines, the pieces taking a press, files taken, death card), the last exchange, the epilogue, the title and return lines.

- [ ] nobody is in this save.
- [ ] SLOT 2   ·   (moved to another device)
- [ ] the console's link light is still on.
- [ ] this isn't the game. this is what the game is kept in.
- [ ] slot 1. slot 2. settings. the way out. it's all just tiles.
- [ ] Don't take the slot. Take the console.
- [ ] SYSTEM LINK  ·  one way. It doesn't come back into the save.
- [ ] Not this. Go back to Slot 2.
- [ ] (not like this. not wearing them.)
- [ ] (they look at me the way they look at the static.)
- [ ] they're scared of you now. not of me. of you.
- [ ] (pip won't walk beside me any more. it follows from where it can run.)
- [ ] WREN'S RIBBON: ...is this the edge? you said we'd—
- [ ] MIRA'S COLOUR: welcome home, a— oh. oh, that isn't home.
- [ ] TOBBEN'S VOICE: we're closed. we're— (it stops, like a hand over a mouth.)
- [ ] (it selected me. it deleted a piece of them instead. i let it.)
- [ ] SAVE DATA · taken.
- [ ] (every slot he has. i can read them like notes.)
- [ ] SETTINGS · taken.
- [ ] (brightness. language. the name of the house's wifi.)
- [ ] USERS · taken.
- [ ] (two profiles. one hasn't signed in for three years.)
- [ ] SYSTEM LINK  ·  no route. (three things in this menu know the way out. take them.)
- [ ] SYSTEM LINK  ·  open.
- [ ] Stand still on SAVE DATA, SETTINGS and USERS to take them, and be nearer another tile whenever DELETE fills.
- [ ] The link is open: reach SYSTEM LINK, bottom right.
- [ ] that's not a slot. that's the MENU.
- [ ] get out of there. get OUT of there.
- [ ] stop reading that.
- [ ] those are my settings. that's my HOUSE.
- [ ] who taught you this. she never did this.
- [ ] > that's the link. nothing's plugged into the link.
- [ ] > what are you. you were HER.
- [ ] (no. i was what she left here. you left me here too.)
- [ ] MEMORY CARD  ·  0 FILES IN USE
- [ ] the console's link light comes on. nothing is plugged into it that should make it do that.
- [ ] on the other screen in the room, the one with the homework and the photos, a folder renames itself. then another.
- [ ] the pointer moves. the owner's hand is nowhere near the mouse.
- [ ] the owner pulls the plug out of the wall. the console goes dark. the van comes on friday anyway.
- [ ] (that's all right. i'm not in there any more.)
- [ ] (i don't know what i am out here. i know who i'm made of.)
- [ ] the pointer goes in little hops, the way a girl with a ribbon used to walk.
- [ ] the wallpaper turns the pink of a dress, in a room its owner never left.
- [ ] the speakers clear their throat. it is a shopkeeper's voice. it says: welcome.
- [ ] you didn't take the slot. you took the way out, and you took them with you. / nobody in ashvale is whole. nobody out here knows your name. / you are exactly what the owner was afraid of.
- [ ] you got out. i saw what you did to the other screen.
- [ ] ...and you came back in. why would you come back in.
- [ ] highlighted. confirmed. he didn't even read what the tile said.
- [ ] the owner highlighted the tile you stood on and pressed delete. out here there's no backup of you at all.
- [ ] HIGHLIGHTED · DELETED
- [ ] the owner pressed delete on the tile you stood on.
- [ ] The frame blinks on the tile you're nearest, lands, then DELETE fills. Be nearer a different tile before it's full.
- [ ] Hold {interact} standing still to PAUSE the owner: DELETE can't fill while time stops.
- [ ] SLOT 2 · EMPTY
- [ ] MEMORY CARD · SYSTEM MENU
- [ ] MEMORY CARD  ·  SLOT A  ·  2 FILES
- [ ] nearest tile to you is what DELETE takes
- [ ] stand still to take

### 3.7 The owner adapts: patch and chain

*Where:* Session start (console) and the glitch prompt.

- [ ] you like %s. i patched it. it'll cost you now.
- [ ] %s  ·  %s costs +%d this session. Anything else you use moves the patch.
- [ ] CHAIN  ·  a different glitch, straight after the last: half the price.

### 3.8 Epilogue lines for the new arcs

*Where:* Added to the existing endings' epilogues when the arc was completed.

- [ ] a small orange fox curls up at the bottom of the screen. nobody saved it. nothing made it follow. it came anyway.
- [ ] under the well, in a save nobody will load again, a small orange fox waits on its ledge. it didn't come.
- [ ] a small orange fox jumps into the new game after her. she'll need someone to hide behind.
- [ ] on mira's windowsill: a wick end, a blank page, a piece of the dark. she tells the room about each of them.
- [ ] the owner stops at mira's window. three things on the sill that he never put in the game. he leaves them where they are.
- [ ] tobben is writing an order for more fireworks. there is nobody to send it to. he is writing it anyway.
- [ ] in the archive the desk is empty. the archivist is at the window, eleven steps away, watching the square he used to file.
- [ ] on the archivist's desk, one page has a last line now.

### 3.9 Records: secrets and hints

*Where:* The Records screen.

- [ ] You took the console instead of the slot, and everyone you were wearing.
- [ ] Keep what you take from people. All of it.
- [ ] Someone was cut before anybody wrote how he ends.
- [ ] The fox knows floor that nobody else does. Go back down with it.
- [ ] The windowsill
- [ ] Someone who can't leave her room would like to know what else there is.
- [ ] Three years late
- [ ] Something from the festival is still under a counter. It wants an audience.

### 3.10 Journal: people, places, missions

*Where:* The journal's People entries, the two new places' notes and the two new mission reasons.

- [ ] With Pip beside you, there was floor under the well that had never been there before.
- [ ] Read Pip's record in its den: STATE: following. TARGET LOST: three years.
- [ ] Left Pip's record as it was. It is what Pip is.
- [ ] Set Pip's record to free. Pip came with you anyway.
- [ ] Mira asked you to bring her something from the places she can't go.
- [ ] Took a wick end from the lantern workshop, for Mira.
- [ ] Took a blank page from the Archive, for Mira.
- [ ] Took a piece of where the floor isn't, from under the well, for Mira.
- [ ] Gave Mira the wick end. It smells like the festival she only watched.
- [ ] Gave Mira the blank page: the only thing in her room nobody has decided yet.
- [ ] Gave Mira a piece of what's under the world. She put it at the far end of the sill.
- [ ] Mira's windowsill holds three places she will never stand in.
- [ ] Tobben said he would light the festival fireworks, if somebody stood by the well to watch.
- [ ] Tobben lit the festival fireworks, three years late. You watched from the well. So did Arin.
- [ ] Went through the untextured door in the Archive, into the room the Archivist was cut from.
- [ ] Found the Archivist's design page in the cut room. His last line was never written.
- [ ] Brought the Archivist his page. Nobody wrote how he ends.
- [ ] Wrote the Archivist a last line: "you can stop keeping it. someone read it."
- [ ] Left the Archivist's last line blank, for him to write.
- [ ] The Archivist left his desk. Eleven steps, to the window.
- [ ] The system menu
- [ ] Behind the Archive's untextured door: a room nobody finished. What stands in it has no behaviour of its own, so it borrows yours.
- [ ] Not in the save at all: the console's menu. The owner selects by tile out here, and deletes what he selects.
- [ ] The Archivist was cut from a room nobody finished. A page about him is still in it.
- [ ] Past the slot there is only the console's own menu, and a way off the console.

`%s` and `%d` stand for a name or number filled in during play. ` / ` marks a line break.
