# TASK — Phase 3c: Chapter 3, Festival Night (CURRENT)

Format: `- [ ] T-### | short title | owner | status` (todo / doing / done / blocked). Each task fits in under ~2 hours.

Done when (PLAN.md): all 3 jobs are solvable. **Feature freeze at the end of day 7.**

Builds on Phase 3b (closed 2026-12-02, RaymonT's call; its task list is in LOG.md): staging (place spots, lures, gate), restocking stall goods, the Chapter 2 end (Margot, "Day Three" card). Chapter 3's mechanics are **crowds, blocking and double exposure** (PRD section 3, Chapter 3), and the finale crowd photo (Chapter 3's third job) reviews every earlier trick.

**Where it starts (RaymonT, 2026-12-02):** Day Three opens in the town. SceneFlow area "festival" uses levels/bernard_square.tscn with chapter 3; the town's node "Chapter3Director" runs then (the Day One "ChapterDirector" stays quiet). Arrival line + quest "Find three last clients at the festival (0/3)" (clients mayor / ondine / band, ids reserved) already work (T-342).

**Band cut (Asher, 2026-12-04):** The Tambourines are removed (too much art). The third client is the finale crowd photo in the festival square, shown as "???" until the Mayor and Ondine are done; the exhibition night is the ending sequence. See PRD section 3.

### Area
- [x] T-351 | Festival in the town: decide with RaymonT where in the town (Market Square or Statue Plaza), then dress it from the packs (lamps, bunting/crates/barrels, food stalls); place the wooden stage (T-338) for the band; flood-fill check; keep Day One's look for area "square" | Asher | done (Statue Plaza: stage on the west side facing the plaza, two food stalls east, lamps/barrels/crates/pumpkins; benches and Tree_68 leave on Day Three; node "Festival" in bernard_square.tscn, levels/festival_only.gd)
- [x] T-352 | Festival time of day: evening/night look for area "festival" only (Day One unchanged); check browser FPS (shadows double draw calls) | Asher | done
- [x] T-353 | Festival crowd: walkers that cross in front of the Mayor's spot and mill round the square (PhotoSubject "festival_crowd") | Asher | done (7 walkers in Festival/Crowd; the Mayor speaks on the stage)

### Clients
- [x] T-354 | Mayor Bouffant: holds his speech pose; the crowd walking in front must be erased (long exposure); job data + dialogue | Asher | done (jobs/mayor.tres, data/dialogue/mayor.json, Festival/Mayor on the stage)
- [x] T-355 | Double exposure redesign for unlimited photos (PRD section 4 still talks about plates): how a second exposure is added to the same photo and when it's finished | Asher | done (from Chapter 3: the plate waits after release; click adds, E or lowering develops; tutorial card)
- [x] T-356 | Ondine: twirls, pauses in two poses; "dancing twice in one picture" via double exposure; job data + dialogue | Asher | done (characters/ondine.gd/.tscn, jobs/ondine.tres, data/dialogue/ondine.json, Festival/Ondine)
- [x] T-357 | The Tambourines, phase 1 (backstage): meet Lucien, Tito, Noël, Mimi & Momo; learn their habits; place Tito's snack and a prop so Noël can't hide | Asher | cut 2026-12-04 (code removed by T-364; was Festival/Band north of the stage: levels/band.gd, characters/band_member.gd/.tscn, data/dialogue/band.json; croissant and cupcake at the stalls, stool backstage; Babette runs the food stall)
- [x] T-358 | The Tambourines, phase 2 (live show): no talking; band loop with Lucien's long note on a cymbal cue (code-triggered, PRD section 6); one band photo judged on all members | Asher | cut 2026-12-04 (code removed by T-364; was a silent 120 BPM beat clock in levels/band.gd, jobs/band.tres)

- [x] T-364 | Cut the band: remove Festival/Band, levels/band.gd, characters/band_member.gd/.tscn, data/dialogue/band.json, jobs/band.tres, the stool; reword any line naming the Tambourines; checks still pass | Asher | done (the festival croissant and cupcake stay: Babette's and the twins' finale tricks, T-366; quest id "band" left for T-365)
- [x] T-365 | Quest: the third slot reads "???" until the Mayor and Ondine are done, then names the whole town (client id "town" instead of "band") | Asher | done (ChapterDirector hidden_client / hidden_text; QuestLog keeps a "last" line at the bottom; the game ends at the final photo, so "town" is never marked satisfied)
- [x] T-366 | Finale gathering: every earlier client stands in the festival square and fidgets until given their old trick (PRD `finale_trick`) | Asher | done (Festival/Finale, levels/finale.gd, characters/finale_guest.gd/.tscn, data/dialogue/finale.json; pets come too: Asher, 2026-12-04; Duchess has her own sprite since 2026-12-05)
- [x] T-367 | Finale crowd photo: not judged (Asher, 2026-12-04); once everyone is calm, Gaston's "Hold still a minute!", then a 3 s shutter hold takes it and fades to the credits | Asher | done (levels/finale.gd)

### Story
- [x] T-359 | Chapter 3 dialogue and end beat: Vermillon taunts before the crowd photo, Margot after; leads into the ending sequence | Asher | done (chapter3.json gather / vermillon / after_photo; levels/finale.gd plays them)
- [x] T-368 | Ending: the final photo, then scrolling credits from CREDITS.md, "Thanks for playing!", click to play again | Asher | done (ui/credits.gd/.tscn; Great / Okay / Bad, the retry and the exhibition screens dropped 2026-12-04)

### Art and audio (team; placeholders OK until drawn)
- [x] T-360 | Chapter 3 art: Mayor Bouffant, Ondine (world sprites + portraits; Ondine's poses) | team | done 2026-12-05 (one sprite and one idle portrait each; Ondine's poses use the one sprite; Lucien, Tito, Noël cut 2026-12-04)
- [x] T-361 | ~~Band audio: instrumental loop, cymbal hit, Lucien's "laaa"~~ | team | cancelled 2026-12-04 (band cut)
  - Brief (Asher, 2026-12-03): upbeat French guinguette / swing-folk (guitar, drums, tambourine; no vocals in the loop), 120 BPM 4/4, seamless ~60 s (32 bars) OGG loop; a separate crash cymbal; a separate ~4 s held "laaa". The code cues them every 8 bars (cymbal at 11.5 s, note 12–16 s of each 16 s cycle), so any 120 BPM loop fits. CC0/CC-BY, credited in CREDITS.md, no AI audio. Drop them into Festival/Band's band_loop, cymbal, long_note.
- [x] T-312 | (carried from 3a) Biscuit (walk + sitting), Margot (portrait), Vermillon (world sprite) | team | done 2026-12-05 (Margot 2026-12-03, Vermillon 2026-12-04 + grumpy face; Biscuit redrawn as one sprite, no walk/sitting poses: Asher)
- [x] T-313 | (carried from 3a) Babette, Jules & Amélie (world sprites + portraits), the calming item | team | done 2026-12-04 (the calming item stays the flower model already in the square)
- [x] T-331 | (carried from 3b) Auntie Minou, Farmer Bastien, Duchess, Mimi & Momo (world sprites + portraits); Biscuit and Duchess eating poses | team | done 2026-12-05 (Minou, Bastien, Mimi & Momo 2026-12-04; Duchess one sprite; no eating poses for Biscuit or Duchess: Asher)

### Close
- [x] T-362 | Self-check: Chapter 3 start to the ending on desktop and web (extend game/chapter1_check.gd) | Asher | done (`--check=chapter3` / `?check=chapter3`: everything passes on desktop and web except the Mayor on the first try; see Blocked / questions)
- [ ] T-363 | Playtest: new players finish Chapter 3 | Asher | todo (the last open task, 2026-12-05; also look at the new Mayor/Ondine sprite sizes, the farm ambience volume and the credits music, which only the self-checks have covered)

### Phase 4, started early (Asher, 2026-12-04)
- [x] T-369 | Main menu: live 3D backdrop (the cabin's forest clearing, the box on a mossy log), crane-down camera on the first show after launch, camera drifts toward the cursor; menu on the right: Continue, New game, Chapters, Credits, Quit (not on web); the project's main scene | Asher | done (ui/main_menu.gd/.tscn; pause card's "Restart" became "Main menu")
- [x] T-370 | Settings: master / music / SFX volume, mouse sensitivity, exposure mode (hold, or click to start and stop); from the main menu and the pause card; kept across new games | Asher | done (ui/settings_page.gd, default_bus_layout.tres, user://settings.json; Music = the menu track MenuAudioRealOne + ambience, Asher)
- [x] T-371 | Album: best accepted photo per client, from the main menu | Asher | done (ui/album_page.gd: 8 clients in story order, empty frames for the rest, click a photo to see it full size; the cactus photo is never kept, so not listed)
- [x] T-372 | Title intro: the long exposure (PRD section 5) before the menu | Asher | done

## Blocked / questions

- ~~**Mayor's photo is luck (T-362, 2026-12-04)**~~ done 2026-12-04: festival_crowd limit raised 0.2 → 0.3 (jobs/mayor.tres, like Minou's market crowd); the check is back to 3 tries.
- **Carried from 3b:** Chapter 2 wasn't re-played by new players after the T-339–T-341 fixes; RaymonT closed the phase on the self-check plus their own playtest. Duchess only counts in a photo taken from right at the pen fence (RaymonT: no hint, on purpose).
- ~~**Continue (Phase 4)**~~ done in T-369 (main_menu.gd continue_game uses SceneFlow.go_to): a save made on Day Three has area "festival": Continue must load it with `SceneFlow.go_to(&"festival")` (not by loading the scene file), or the town comes up as Day One.
- Assets in hand: Quaternius Dock + Kenney Stairs (levels/assets/buildings/dock, stairs) used by levels/props/wooden_stage.tscn (T-338, done 2026-12-02). Anything else (bunting, lanterns, instruments) needs a check of the packs first, or permission before a download.
- Still placeholders (not blocking the ending): the festival and street crowd are the plain crowd.png figures; no shutter click yet (ui/main_menu.gd shutter_sound slot, the team's to add).
- Owners: code by whoever is prompting Claude (RaymonT, Rangga, Asher); art and audio go to the team.
- Carried: web index.pck 52.8 MB (2026-12-05, after the cleanup and half-size character/portrait imports; was 134 MB); 60 FPS in a small browser pane on market and farm (a full-screen browser or a slower PC untested); thin character lines fade at ~6 m.
