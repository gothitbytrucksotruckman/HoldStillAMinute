# Hold Still A Minute! — PRD

Nov 27, 2026 · @Rangga Arsandy

## 1. Overview

*Hold Still A Minute!* is a cozy, funny first-person puzzle-story game. Old Gaston, a tinkerer, discovers that a box with a tiny hole captures images, and becomes the world's first photographer. Every photo is a long exposure: **things that stay still appear, things that move fade away.** The player stages scenes (baiting a cat, calming twins, timing a singer) so the right subjects hold still, across three days leading up to his first exhibition.

**Theme link ("Back to Basics"):** photography reduced to first principles: a dark box and light × time. It was inspired by Daguerre's 1838 *Boulevard du Temple* photo, where a busy street came out empty except for one man standing still for a shoeshine.

### Goals

- A judge understands the core rule within the first minute (the opening teaches it by play).
- One continuous story with memorable characters, not a level menu.
- A technically impressive real-time exposure effect that is also stable in a browser build.

### Constraints

| Item | Value |
| --- | --- |
| Build time | 10 days |
| Team | 5 people (1 artist, 2 programmers, 1 UI/UX, 2 testers; one person covers two roles) |
| Engine | Godot 4 |
| Platform | PC; itch.io browser (HTML5) build first, Windows build as fallback |
| Assets | Pre-existing assets allowed **only if not AI-generated**; code may be AI-written |
| Build method | **Phase by phase**; never one-shot (see section 9) |

### Judging weights

| Criterion | Weight | How this design targets it |
| --- | --- | --- |
| Gameplay/design | 25% | Staging puzzles, one new mechanic per chapter, review puzzle before finale |
| Fun factor | 20% | Funny clients, ghostly failed photos, client reactions |
| Technic/execution | 20% | Real-time long-exposure renderer, stable web build |
| Originality | 10% | No game found using exposure time to filter moving subjects |
| Visual | 10% | Paper-style 2D characters in a low-poly 3D world, black-and-white photos |
| Theme match | 10% | Photography's most basic form |
| Audio | 5% | Free human-made music and SFX, band timing cue |

## 2. Story and characters

**Premise:** Old Gaston discovers his "magic box" captures images. His grandkid Margot books the town hall for the world's first photo exhibition, **in 3 days**. The snobby court painter Sir Vermillon shows his paintings the same night and calls photography "a toy for fools." Each day, Gaston photographs townsfolk to fill his exhibition. On the final night, he must photograph the whole crowd.

**Tone:** cozy and funny. Not nostalgic. Every character has a distinct personality; clients are people first, puzzles second.

### Main cast

| Name | Role | Personality | Story purpose |
| --- | --- | --- | --- |
| **Old Gaston** | Protagonist, retired tinkerer | Clumsy, stubborn, optimistic; talks to his box like a pet | Player character |
| **Margot** | Grandkid | Energetic hustler, Grandpa's biggest believer | Books the exhibition; tutorial voice; comforts after failures |
| **Sir Vermillon** | Rival court painter | Dramatic, vain, secretly afraid the camera will replace him | Comic villain; mocks, sabotages one job, asks for a portrait at the end |

### Clients

| Name | Chapter | Personality |
| --- | --- | --- |
| **Bernard the Bronze** | 1 | Street performer posing as a statue; proud he never moves |
| **Babette** | 1 | Flustered baker, always running in and out of her shop |
| **Jules & Amélie** | 1 | Newlyweds; one shy, one fidgety |
| **Auntie Minou** + cat **Biscuit** | 2 | Eccentric; talks only about Biscuit |
| **Farmer Bastien** + goat **Duchess** | 2 | Grumpy skeptic of "magic boxes" |
| **Mimi & Momo** | 2 (and band in 3) | Chaotic twins who never stop running |
| **Mayor Bouffant** | 3 | Pompous, loves speeches, hates being upstaged |
| **Ondine** | 3 | Elegant dancer who never stops twirling |
| **The Tambourines** | 3 | Festival band: **Lucien** (dramatic vocalist), **Tito** (hyperactive drummer), **Noël** (shy guitarist), **Mimi & Momo** (tambourine). Named after the twins' tambourine, "the only instrument they couldn't break." |

**Biscuit** also appears in the opening, on the dresser by Gaston's front door (she wanders over from town), so players meet her before Chapter 2.

**Art count (corrected):** 16 named people: 3 main cast + Bernard, Babette, Jules, Amélie, Auntie Minou, Farmer Bastien, Mimi, Momo, Mayor Bouffant, Ondine, Lucien, Tito, Noël. If pairs share one portrait (Jules & Amélie, Mimi & Momo), that is **14 portraits**. Plus 2 pets (Biscuit, Duchess) and 3–4 reusable townsfolk sprites for crowds. Earlier brainstorm notes said 12; this count supersedes it.

## 3. Chapters, clients and endings

The game is one continuous story: an opening, three chapters (one day and one area each), and a finale. Each chapter introduces one new mechanic, and clients within a chapter go from easy to harder.

### Opening: Gaston's cabin

Gaston lives in a small cabin in a forest clearing at the edge of the woods, just outside town. The opening is its own area (separate scene); the town is another. Moving between them is a fade with a load, and that's fine: it reads as the walk into town.

1. **Wake-up (2D cutscene over the 3D bed, top-down):** Gaston wakes and sits up.
2. He wonders what to do with his day, then finds a box with a hole in it (on the workbench).
3. He opens it: a plate inside already holds an image. He is surprised. The plate shows his fireplace, sharp: the box sat open on the workbench all night, pointed at it, and nothing moved.
4. **Playable first photo (tutorial):** he decides to test it. A prompt says "Try it." Biscuit walks along the dresser by the door, past a potted cactus. The developed photo shows the cactus sharp and Biscuit as a ghost: the core rule, taught by play. Gaston: "It captured the cactus! But where did the cat go?!" The front door stands open; trying to leave before finding the box, Gaston stops ("Not really the time to head outside...").
5. Margot (his grandkid) is suddenly there, looking at the photo over his shoulder (in-engine and dialogue only, no 2D cutscene). She decides Grandpa's magic box belongs in an exhibition and tells him to get it ready: the show is in three days.
6. Gaston steps out into the clearing and follows a short forest path. At its end the screen fades and Chapter 1 begins at the edge of town (South Street).

### Chapter 1: Town Square (Day One). Mechanic: basic timing

| Client | Request | Puzzle |
| --- | --- | --- |
| Bernard the Bronze | "Capture my art!" | Tutorial: he is still; pigeons and passersby move. Hold long enough to erase them |
| Babette | Her shop sign "with no customers, it looks cheap!" | Long exposure erases moving customers without overexposing |
| Jules & Amélie | Wedding portrait | First light staging: find something in the square to calm the fidgety one |

Story beat: Sir Vermillon mocks Gaston publicly; Margot vows the exhibition will happen.

### Chapter 2: Market and Farm (Day Two). Mechanic: staging

| Client | Request | Puzzle |
| --- | --- | --- |
| Auntie Minou | Portrait of Biscuit | Find fish at the market, place it, shoot while Biscuit eats |
| Farmer Bastien | Prize photo of Duchess | Close the gate, then place a carrot so Duchess stands still and eats |
| Mimi & Momo | One family photo | Give the twins a cupcake so they sit down and eat |

Day Two starts with a fade to a "Day Two" card right after Chapter 1's end beat. The market and the farm are two separate areas joined by a path (fade between them). (Decided 2026-12-02.)

Story beat: Sir Vermillon sabotages a job (for example, lets Duchess out). Word of the camera spreads anyway.

Chapter 2 ends with Margot's news (wherever the last client was), then a fade to a "Day Three" card into the town. (Decided 2026-12-02.)

### Chapter 3: Festival Night (Day Three). Mechanic: crowds, blocking, double exposure

The festival is held in the town (the Chapter 1 area, at festival time); Day Three starts there. (Decided 2026-12-02.)

| Client | Request | Puzzle |
| --- | --- | --- |
| Mayor Bouffant | "Only me, the festival behind me, nobody in front" | Erase the crowd walking in front while he holds his speech pose |
| Ondine | "Show me dancing twice in one picture!" | Double exposure: cover the hole between two pauses |
| The Tambourines | Band photo | **Review puzzle**, two phases (below) |

**The Tambourines:**

- **Phase 1, backstage briefing:** meet each member, learn their habit through dialogue, place props (Tito's snack, a prop so Noël can't hide).
- **Phase 2, live show:** no talking. Watch and time the shot.

| Member | Habit | Mechanic reviewed |
| --- | --- | --- |
| Lucien (vocalist) | Head bobs to the beat; holds still on each long high note, cued by a cymbal hit | Timing |
| Tito (drummer) | Never stops drumming unless he has a snack | Staging |
| Noël (guitarist) | Keeps hiding behind the others | Blocking |
| Mimi & Momo (tambourine) | Run around the stage | Callback: the Chapter 2 trick |

### Finale: exhibition night

Every client attends. Each one fidgets and needs the trick that worked on them before. When everyone is calm, Gaston shouts **"Hold still a minute!"** and the crowd photo is the last image of the game. The finale has its own retry.

### Endings

| Ending | Trigger | What happens |
| --- | --- | --- |
| **Great** | Good crowd shot and most clients satisfied | Cheers; Sir Vermillon asks for his portrait; credits roll over the crowd photo |
| **Okay** | Good crowd shot, few clients satisfied | Crowd is happy, some clients grumble; Vermillon asks half-reluctantly |
| **Bad, but funny** | Blurry or ghostly crowd shot | The ghost photo is shown first; the crowd refuses; Vermillon gloats; Margot says "Tomorrow, Grandpa"; the player can retry the final shot |

Thresholds for "most" and "few" clients satisfied are tuned in Phase 4 (suggested starting point: Great at 7 or more of 9).

## 4. Core mechanics

### The photo rule

A photo is the **average of everything the camera saw while the shutter was open**. Subjects that stay still are present in every frame and come out sharp. Subjects that move are present in only some frames and come out faint or as ghosts.

### Taking a photo

1. **Raise the camera** (right click). The view goes "inside the box": black with a round, soft-edged hole in the centre (no viewfinder frame or hands; changed in Phase 1).
2. **Expose:** hold left click to open the shutter; release to close it. **No fixed time limit**: exposure length = how long the player holds.
3. **Develop:** the photo stays "in the box". Every new photo replaces the one in the box (no Keep/Discard, no limit; changed after the T-315 playtest).
4. **Peek (E):** view the photo in the box any time, with an exposure meter (too dark / good / washed out).
5. **Hand over (F)** while looking at the client. The client reacts (happy, unhappy, or funny complaint like "Why am I see-through?!").
6. The best accepted photo for each client goes into the **Album**.

### Exposure band

Holding too short leaves the photo dark; holding too long washes it out. Each client job defines its own ideal range (short for Lucien's long note, long for erasing a crowd). This replaces a hard time cap and stops "just hold forever."

### Photos (no plate limit)

- **Unlimited photos** (decided after the T-315 playtest: new players loved experimenting, and the 3-plate limit confused and tired them). The newest photo is the one in the box; there is no Keep/Discard and nothing runs out, so there is no job restart. An unhappy client simply waits for a better photo.
- The finale: a failed crowd shot leads to the "Bad, but funny" ending, then a retry.

### Staging

Players change the scene so a subject holds still: place bait (fish for Biscuit), close gates, give items (Tito's snack), trigger distractions. Every subject has two clearly readable states: **moving** and **still**.

### Double exposure (Chapter 3)

Unlocked from Chapter 3 (Day Three) on; Chapters 1–2 are unchanged (every release develops a photo at once). Decided with Asher, 2026-12-02 (T-355), to fit unlimited photos:

- Letting go of the shutter does not develop the photo: the plate **waits** in the box. A prompt reads "[E] Develop (left-click adds more)".
- Left-click again (box still raised) adds another open period to the **same** plate. The image keeps averaging over all open periods; total open time and each subject's still time add up, so the exposure band and the rules judge the plate as a whole.
- **E develops** the plate and opens the peek on it. **Lowering the box also develops** it, so a plate is never lost and handing over (F, box lowered) always has the newest photo.
- The first time a plate waits, a tutorial card explains this (once per session).

### Scoring (separate from the image)

The image is rendered for looks only. Success is judged from simple numbers per tagged subject:

- **Visibility** = share of open-shutter time the subject was still, inside the frame, and not blocked.
- **Exposure** = total open time compared to the job's ideal range.
- Each job defines rules, for example: Biscuit visibility ≥ 0.8, passersby ≤ 0.2, exposure in range.

This keeps judging fair and predictable, instead of trying to recognize objects in pixels.

### Controls

| Action | Input |
| --- | --- |
| Move | WASD |
| Look | Mouse |
| Raise / lower camera | Right click (toggle) |
| Expose | Hold left click while the camera is raised |
| Peek at the photo | E |
| Interact / talk / pick up / place item / hand over photo | F |
| Pause / menu | Esc |

**Settings:** exposure mode (hold, or click to start and click to stop), master/music/SFX volume, mouse sensitivity.

## 5. Screens and UI

All 2D UI uses the same clean line-art style, line weight and palette as the character portraits.

### Title screen

- The magic box sits on Gaston's workbench (inside the opening's cabin, so the room is built once).
- **Long-exposure intro:** the background scene moves, the shutter clicks, moving things fade out, and the title *Hold Still A Minute!* appears in the developed image.
- Any key skips the intro.
- Menu labels (clean line art) appear over the developed photo.

### Main menu

| Item | Behavior |
| --- | --- |
| Start / Continue | New game, or continue from the last auto-save (saved after each client) |
| Chapters | Unlocked as reached; lets judges jump to a chapter |
| Album | Best accepted photo per client |
| Settings | Exposure mode, volumes, mouse sensitivity |
| Credits | Team, plus every asset and music credit |
| Quit | Hidden in the web build |

### In-game HUD (minimal)

- Small interaction prompt when looking at something usable ("F: Talk", "F: Place fish").
- **Quest list, top left** (after the T-315 playtest): the current goal in plain words, e.g. "Find three clients to test out the magic box (0/3)", then one line per client once met (what they want), ticked when they're happy. The opening uses it too ("Find out what the box does", "Head to town"). It replaces the old top-centre hint text.
- When the camera is raised: the view "inside the box" (black with a round hole), a subtle ticking indicator while exposing. No plate icons.
- (Removed 2026-12-02: the Tab note card with the current client's request; the quest list covers it.)

### Peek screen (E)

- The developed black-and-white photo, large.
- Exposure meter: too dark / good / washed out. It must read as information, not a control (playtesters tried to click it); the first peek shows a small card explaining it.
- No buttons: the photo in the box is always the newest one.
- The client's satisfaction is **not** shown here; it is revealed on hand-over.

### Tutorial cards

After the T-315 playtest: right after Gaston picks up the box, a pop-up card with 2-3 pages (an in-engine screenshot plus one line each): right-click raises the box; hold left-click while what you want stays still; E to peek. The first time the peek screen opens, a small card explains the meter. Each card closes with a button; the game is paused while it's up.

### Dialogue

- Dialogue box with the speaker's 2D portrait and name.
- Short text with typed-out letters and a pitch-varied blip per character.
- Cutscenes are camera moves plus dialogue boxes, not full animation.

### Ending screens

- The final crowd photo fills the screen, then the ending dialogue and credits.
- Bad ending: the ghostly photo first, then dialogue, then a **Retry final shot** button.

## 6. Art and audio

### Visual style

| Layer | Style | Source |
| --- | --- | --- |
| Environment | 3D low-poly | [Quaternius](https://quaternius.itch.io/) packs (main), [Kenney](https://kenney.nl/) (backup props). All CC0 |
| Characters and animals | **2D paper-style sprites in the 3D world**, billboarded (always face the camera) | Drawn and animated by the team |
| First-person hands | 2D clean line art | Team |
| Dialogue portraits and UI | 2D clean line art, same line weight and palette as the hands | Team |
| Photos | Black and white, grain, vignette, slight warm tone | Shader |

**Consistency rules:** one shared shader, palette and lighting across all 3D packs; soft fog; the 2D palette matches the 3D world palette.

### Character sprite frames (minimum)

- **Idle:** 2 frames. **Walk:** 4 frames. **One special pose** per character (Lucien's long note, Biscuit eating, Bernard's statue pose).
- The still state and the moving state must read clearly at a glance; the whole game depends on it.
- Background crowds reuse 3–4 townsfolk sprites in different colors.

### Asset rules

- Only assets that are **not AI-generated**. Prefer packs labeled "No generative AI was used" or released before AI art tools.
- **Format: FBX** for 3D. If an animated FBX imports badly, convert to `.glb` in Blender.
- Check scale on one model per pack before importing the rest; set scale in import settings.
- Add collisions only to things the player bumps into (rocks, trunks, walls).
- Turn each prop into a reusable scene.

### Audio sources

| Source | Use | License |
| --- | --- | --- |
| [Kevin MacLeod (incompetech)](https://incompetech.com/) | Music | Free with credit (CC BY) |
| [Kenney audio](https://kenney.nl/) | UI clicks, footsteps, small SFX | CC0 |
| [Freesound](https://freesound.org/) | Specific SFX (filter by CC0) | Varies; check each sound |
| [OpenGameArt](https://opengameart.org/) | Music and SFX packs | Varies; check each |

Avoid Pixabay audio, or check each file's AI label, because Pixabay hosts AI-generated content.

### Music (about 6 tracks)

| Where | Mood |
| --- | --- |
| Title | Warm, whimsical |
| Chapter 1, Town Square | Light, cheerful, morning |
| Chapter 2, Market and Farm | Bouncy, playful, pastoral |
| Chapter 3, Festival Night | Lively, magical |
| Band performance | Upbeat instrumental loop with a strong beat |
| Endings | Warm and triumphant (Great, Okay); comic "wah-wah" (Bad) |

### Sound effects

- **Camera:** shutter open, soft ticking while exposing, shutter close, develop reveal, washed-out or failed photo.
- **Interaction:** pick up, place, hand over photo, dialogue blips, UI clicks.
- **World:** footsteps, ambiences (square, market, farm, festival crowd), cat meow, goat bleat, pigeons.
- **Reactions:** client happy, client unhappy, crowd cheer.

### Band audio trick

The band track is an instrumental loop. Lucien's long note is a **separate sound triggered by code** at fixed times, preceded by a cymbal hit. This makes the puzzle timing reliable. The team can record the "laaa" themselves (allowed, not AI).

### Credits

Keep a `CREDITS.md` file updated as each asset is added; it feeds the in-game credits and the itch.io page.

## 7. Technical design

This section is a starting design, not final code. Every Godot class, property and setting named here must be **checked against the current Godot 4 documentation** before use; versions differ.

### Project setup

- Godot 4 (pin one exact version for the whole team on day 1).
- **Web export first:** test an empty HTML5 export on day 1. Web builds may require a specific renderer (likely "Compatibility"); verify in the docs and develop with that renderer from the start so effects don't break late.
- Version control: Git repo, one branch per feature, merge daily.

### Global systems (autoload singletons)

| System | Responsibility |
| --- | --- |
| `GameState` | Current chapter and client, satisfied clients, album photos, unlocked chapters, settings |
| `SaveSystem` | Auto-save after each client to `user://` (JSON) |
| `DialogueManager` | Plays dialogue lines with portrait, name and text; emits signals when done |
| `AudioManager` | Music per area, SFX playback, volume settings |

A dialogue plugin can be used if it saves time (check that it supports the pinned Godot version). Otherwise a small custom system reading dialogue from JSON or Resources is enough.

### Player

- First-person controller: WASD, mouse look, F to interact via a raycast from the camera.
- `PhotoCamera` component: raise/lower state, exposure input, the photo in the box, peek, hand-over.

### Exposure renderer (the core risk; build first)

Goal: a real-time, black-and-white photo of exactly what the player aimed at, where moving things naturally become ghosts.

1. A **second camera** inside a `SubViewport` copies the player camera's position and angle, rendering at a small size (for example 640×360) for performance.
2. An **accumulation buffer** collects frames while the shutter is open, using a running average:

```latex
A_n = A_{n-1} \cdot \frac{n-1}{n} + F_n \cdot \frac{1}{n}
```

Here Fₙ is the current frame and Aₙ the accumulated image. Possible methods (pick after a spike): a second viewport that never clears and draws each new frame with alpha 1/n, or two viewports used in turn (ping-pong).

3. **Exposure brightness:** scale the final image by a factor based on total open time versus the job's ideal range, so short holds are dark and long holds wash out.
4. **Old-photo shader:** grayscale, grain, vignette, slight warm tint.
5. **Save:** on develop, copy the final image to a texture/image stored with the photo.
6. **Double exposure:** keep accumulating across several open periods on the same plate until it is developed (E, or lowering the box).

**Spike first:** one test scene, one moving sprite, one still prop. Hold, release, peek. If the averaging method is too slow in the browser, lower the resolution or accumulate every second frame.

### Scoring

Each scorable thing has a `PhotoSubject` node with an id and a way to report whether it is currently still. While the shutter is open, each physics frame:

- Check whether the subject is inside the camera frame and not blocked (raycast to its center or a few points).
- Add the frame's time to `visible_still_time` if it is in frame, unblocked and still.
- Track `total_open_time` for the exposure band.

On develop: visibility = visible\_still\_time / total\_open\_time per subject, then compare with the job's rules.

### Client job data

Each client is a data Resource, so designers can tune without code:

| Field | Example |
| --- | --- |
| `id` | `minou` (jobs/minou.tres) |
| `request_text` / sketch | "Biscuit, nice and clear!" |
| `rules` | Biscuit visibility ≥ 0.8; market crowd ≤ 0.3 |
| `exposure_range` | 2.0–6.0 s of open time |
| `dialogue` | Intro, hints, happy, unhappy, funny reactions |
| `finale_trick` | Which item or action calms them in the finale |

### Character sprites

- 2D frames shown in the 3D world with a billboard sprite node (check `Sprite3D` / `AnimatedSprite3D` and billboard settings in the docs).
- Each character has a simple state machine: wander/act (moving), still (idle or special pose), and a scripted trigger that makes them still (eating, sitting, long note).

## 8. Build phases, team and risks

The game is built **phase by phase**. A phase is closed only when its done checks pass and the build is playable. No work starts on a later phase early.

### Phases

| Phase | Days | Delivers | Done when |
| --- | --- | --- | --- |
| **0. Setup** | 1 | Repo, pinned Godot version, empty web export on itch.io (private), PLAN/TASK/LOG files, one test import per asset pack, art style test | Empty web build runs in a browser; one Quaternius prop and one test sprite display correctly |
| **1. Core camera** | 1–3 | First-person movement, raise camera, hold-to-expose, real-time accumulation, old-photo shader, exposure band, peek (E), scoring numbers, one test scene | Still prop comes out sharp, moving sprite comes out as a ghost, exposure meter reacts correctly, it runs smoothly in the web build |
| **2. Client loop** | 3–4 | Dialogue system with portraits, client job data, 3 plates, hand-over (F), reactions, album entry, auto-save | Bernard the Bronze is playable start to finish, including failing and retrying |
| **3a. Opening + Chapter 1** | 4–5 | Cabin opening with Biscuit (cabin, clearing, forest path), town square, Babette, Jules & Amélie, Vermillon scene | A new player finishes Chapter 1 without help |
| **3b. Chapter 2** | 5–6 | Market and farm, staging items (fish, gate, carrot, cupcake), Minou, Bastien, Mimi & Momo, sabotage beat | All 3 staging puzzles solvable; testers understand them from dialogue hints |
| **3c. Chapter 3** | 6–7 | Festival, Mayor, Ondine (double exposure), The Tambourines (briefing + live show with cymbal cue) | All 3 jobs solvable. **Feature freeze at end of day 7** |
| **4. Finale and wrap-up** | 8–9 | Finale crowd shot, 3 endings, title screen intro, main menu, chapter select, settings, audio pass, tuning, bug fixing | Full playthrough with each ending reached at least once; no blocking bugs |
| **5. Release** | 10 | Final web + Windows builds, itch.io page, screenshots/GIFs, credits | Submitted before the deadline, with time to spare |

### Cut list (if behind schedule, cut in this order)

1. Album screen
2. Chapter select (keep Continue)
3. "Okay" ending (keep Great and Bad)
4. Ondine's double exposure (replace with a simpler timing job)
5. The Tambourines' backstage phase (use hints from a band manager instead)

Never cut: the exposure renderer, the opening's first photo, the finale.

### Team roles (suggested)

| Person | Main ownership |
| --- | --- |
| Programmer A | Exposure renderer, scoring, peek, double exposure, web performance |
| Programmer B | Player controller, interaction, dialogue, game state, client jobs, save, menus, endings |
| Artist | Character sprites and animation, portraits, first-person hands |
| UI/UX designer | HUD, peek screen, menus, title screen, dialogue box, itch.io page; helps assemble areas from asset packs |
| Tester (doubles as content assistant) | Playtests every phase, keeps the bug list, sources audio and keeps `CREDITS.md`, dresses scenes with props |

### Risks

| Risk | Mitigation |
| --- | --- |
| Exposure renderer is too slow or looks muddy in the browser | Build it first (Phase 1); lower resolution; accumulate every second frame |
| Players don't understand "moving = fades" | The opening teaches it by play; clear still/moving sprite states |
| "Hold forever" solves everything | Exposure band per job |
| Too much art (14 portraits + sprites) | Minimal frames; reuse townsfolk; artist starts on day 1 with main cast and Chapter 1 |
| Staging puzzles are unclear | Dialogue hints; testers watch new players silently in each phase |
| 3D packs look mismatched | One shader, palette and lighting for everything |
| Scope creep | Phase rule, feature freeze on day 7, cut list |

## 9. Tracking files: PLAN, TASK, LOG

Three markdown files in the repo root keep the build phased and stop one-shot work. Paste the prompt below into Claude Code (or hand it to a teammate) at the start of the project, together with this PRD.

| File | Purpose | Updated |
| --- | --- | --- |
| `PLAN.md` | Phase roadmap with done criteria (from section 8) | At setup; only when the plan changes |
| `TASK.md` | Current phase split into small tasks with status and owner | Whenever a task starts or finishes |
| `LOG.md` | Dated, newest-first diary of work, decisions, problems and fixes | After every task or work session |

### Setup prompt

```markdown
You are helping build "Hold Still A Minute!", a Godot 4 game, following the attached PRD.
We build PHASE BY PHASE. Never build the whole game, or a whole phase, in one go.

STEP 1 — Create three files in the repo root:

1. PLAN.md
   - Copy the phases from PRD section 8 (Phase 0 to Phase 5).
   - For each phase: goal, deliverables, "Done when" checks, target days.
   - Mark exactly one phase as CURRENT (start with Phase 0).

2. TASK.md
   - Break ONLY the current phase into small tasks (each doable in under ~2 hours).
   - Format each task as: - [ ] T-001 | short title | owner | status (todo / doing / done / blocked)
   - Add a "Blocked / questions" section at the bottom.

3. LOG.md
   - Newest entry first.
   - Entry format:
     ## YYYY-MM-DD HH:MM — <task id or topic>
     - Did: ...
     - Decisions: ...
     - Problems / fixes: ...
     - Next: ...

STEP 2 — Working rules (follow every time):

- Before any work, read PLAN.md, TASK.md and LOG.md.
- Work only on tasks from the CURRENT phase. Never start a later phase early.
- Do ONE task at a time: mark it "doing", implement it, test it, mark it "done", add a LOG.md entry. Then stop and report before the next task.
- If a Godot class, method or setting is uncertain, say so and check the Godot 4 docs; do not guess APIs.
- A phase is closed only when every "Done when" check in PLAN.md passes and the build is playable. Record the check results in LOG.md, then move CURRENT to the next phase and create its tasks in TASK.md.
- Any change to scope, design or schedule: write it in LOG.md ("Decision"), update PLAN.md, and ask the team before continuing.
- Respect the cut list in PRD section 8 if behind schedule.
- Never add AI-generated art or audio assets. Code may be AI-written.
- Keep CREDITS.md updated whenever an asset is added.

STEP 3 — After creating the files, show me PLAN.md and the Phase 0 tasks, and wait for approval before writing any game code.
```

### Still open

- Exact client-satisfaction thresholds for the Great / Okay endings (tune in Phase 4).
- Exposure ranges per client (tune in Phases 3–4).
- Which tester also handles content tasks.
