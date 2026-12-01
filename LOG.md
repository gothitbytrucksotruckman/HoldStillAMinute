# LOG — Hold Still A Minute!

Newest entry first.

## 2026-12-02 — Gaston's thinking pose on waking
- Did: [Rangga] The team's new fully rendered Gaston portrait (thinking pose; saved as art/portraits/bernard/thinking.png, same 1791 x 2537 canvas as his other portraits) is Gaston's new "thinking" mood in data/dialogue/speakers.json, used on his second wake-up line ("Now then. What does an old man do with a whole day?..."). Import set to mipmaps on (art/STYLE.md); it was off.
- Result: [Rangga] Cabin screenshots: line 1 keeps the idle sketch portrait, line 2 shows the thinking pose at the same place and size. It is coloured, while his other portraits are uncoloured line art, so the two lines now look different in style. Web release re-exported; build.zip and build/web.zip rebuilt.
- Did: [Rangga] Moved (on request) to art/portraits/gaston/thinking.png together with its .import (same uid); speakers.json updated; nothing else referenced it. Rechecked: line 2 loads it from the new path. Web build and zips refreshed again.

## 2026-12-02 — Quest list made smaller
- Asked: [Rangga] The quest card was too big.
- Did: [Rangga] ui/quest_log.gd: width 27% -> 21% of the screen, title 26 -> 20 px, lines 22 -> 17 px (at 1080p), tighter padding and spacing, tick boxes 18 -> 14 px, thinner border, card 18 px from the corner. Tick-box outline kept at least 1.5 px so it doesn't break up in small windows.
- Result: [Rangga] Screenshots (cabin after the box, town 1/3): about a third smaller, all lines readable. Web release re-exported; build.zip and build/web.zip rebuilt.

## 2026-12-02 — Note card removed
- Decision: [Rangga] The quest list (T-319) now says what each client wants, so the Tab note card in the top-right corner goes. PRD section 5 (HUD) updated.
- Did: [Rangga] Removed player/note_card.gd (+ .uid), its NoteCard node in player/player.tscn, and the "note" (Tab) input action in project.godot. Nothing else used them (ClientJob.request_text and GameState's current client stay; the intro dialogue still says what each client wants).
- Result: [Rangga] Chapter 1 check: PASS 52.4 s. Town screenshot: only the quest list, top right empty. Web release re-exported; build.zip and build/web.zip rebuilt. Desktop save cleared.

## 2026-12-02 — T-319 Quest list (top left)
- Did: [Rangga] New ui/quest_log.gd, autoload "QuestLog" (CanvasLayer 1, with the game HUD: the peek screen, dialogue, tutorial and pause cards all cover it): a paper card top left, 27% of the screen wide, the goal title and lines with a box each (ticked lines greyed out). API: set_goal(title, lines), set_title, set_line(id, text, done), tick(id, done), is_done, clear. Hidden while there is no goal (wake-up cutscene).
- Did: [Rangga] Opening (levels/opening_director.gd): the top-centre hint text is gone. After the wake lines: "Find out what the box does" / "Look around: something's on the workbench (WASD to walk, F to look)" (ticked on the box). After the box: "Raise the box (right-click)" (ticked when raised), "Point at the cactus and hold left-click for about 3 seconds" (ticked when an exposure ends), "Peek at the photo (E)" (ticked on the look). A miss rewrites the photo line to "Try again: keep the cactus in view..." and unticks the look. After Margot (and on Continue): "Head to town" / "Go out the front door and follow the forest path".
- Did: [Rangga] Town: ChapterDirector got quest_title / done_title (bernard_square: "Find three clients to test out the magic box" with a (n/3) counter; "Day One done! The exhibition is in two days." once complete). ClientJob got quest_text (Bernard "a photo of him with no passersby in it", Babette "her shop sign, with no customers in the photo", Jules & Amélie "a wedding portrait of both of them, nice and clear"); a client adds "Name: quest_text" when met (start_job) and ticks it when happy; clients already happy in a save show ticked. Restart from the pause card clears the list.
- Result: [Rangga] Chapter 1 check (now also checks the quest list): PASS 54.2 s; quest after the wake "Find out what the box does", after Margot "Head to town", on arrival "...magic box (0/3)", at the end "Day One done!..." with all three client lines ticked. Screenshots: cabin after the box (2 of 4 ticked), raised box view (card readable over the black), town with Bernard ticked and Babette met (1/3). Web release re-exported (00:19); build.zip and build/web.zip rebuilt. Desktop save cleared.
- Next: [Rangga] T-320 re-test with a new player.

## 2026-12-02 — T-318 Tutorial cards
- Did: [Rangga] New ui/tutorial_card.gd, autoload "TutorialCard" (CanvasLayer 25: above the dialogue box and the peek screen, under the pause card). `await TutorialCard.show_pages(pages, over_ui)`: a paper card, page by page (picture at its own shape, 620 px wide, plus a centred line; "1 / 3"; Next / Got it, or Enter / Space / F). Pauses the game and frees the mouse while up, then restores both; swallows key presses so E / Esc can't close what's behind it. over_ui = no dimming, card in the upper part of the screen.
- Did: [Rangga] Opening (levels/opening_director.gd): right after the box is picked up, 3 pages: (1) art/tutorial/raise.png "Right-click to raise the box..."; (2) art/tutorial/photo.png, what the box sees next to the photo it made (Biscuit on the dresser / only the cactus), "Hold left-click to let the light in, and let go after about 3 seconds..."; (3) art/tutorial/peek.png "Press E to peek at your photo. Take as many as you like...". On the first peek (new PhotoCamera signal peek_opened): one card over the photo explaining the meter ("That bar isn't a button: it shows how long you held..."), the meter left undimmed below it. The pictures are in-engine renders of the cabin (raised view, a real 4 s photo, the peek screen) composed by a scratch script; no drawn or generated art.
- Did: [Rangga] Meter (camera/peek_screen.gd) reads as a gauge: a pointer above the bar instead of a slider-like line, the time centred over it, and a caption under the labels "exposure: how long you held the shutter". "Count to a few" reworded everywhere to "about 3 seconds, then let go" (hint, Gaston's miss line in opening.json, the "Try it" note card in first_photo.tres).
- Problems / fixes: [Rangga] Found while testing: loading the cabin directly (F6, Continue) opened the pause card by itself, because the first dialogue started before the player captured the mouse, remembered "visible", and freed the mouse again when it ended, which the pause card reads as the browser letting go. DialogueManager._end now only re-captures, never frees the mouse. (The normal path through the wake-up cutscene was not affected.)
- Result: [Rangga] Card test in the cabin: 3 pages after the box (F and the button both advance), closing unpauses and the camera works; first peek shows the meter card over the peek screen; E and Esc while it's up don't close the peek or open the pause card; the meter card doesn't come back on later peeks. Screenshots checked (pages 1-3, meter card). Chapter 1 check (clicks through the cards like a player): PASS 52.3 s. Web release re-exported (00:08); build.zip and build/web.zip rebuilt. Desktop save cleared.
- Next: [Rangga] T-319 quest list (replaces the top-centre hints).

## 2026-12-01 — T-317 No plate limit
- Did: [Rangga] camera/photo_camera.gd: no plates. Every finished photo goes straight "into the box" (kept_photo), replacing the one before; the shutter is never blocked. New signal photo_seen(scores, open_time) fires the first time the player looks at the newest photo (peek screen closed); `unseen` tracks it and drives the "[E] Peek at the photo" prompt (camera/plate_prompt.gd, now without the "plate is still in the box" warning). Removed: plates/max_plates, use_plate/reset_plates, has_pending, Keep/Discard (peek_screen.gd + the Buttons/Keep/Discard nodes in photo_camera.tscn), photo_discarded/out_of_plates/plate_in_box/plates_changed, the viewfinder's plate icons and empty flash, ClientJob.plates, and the client's out-of-plates restart (_check_failed, job_restarted). An unhappy client simply waits for a better photo. Peek with an empty box does nothing.
- Did: [Rangga] Opening (levels/opening_director.gd): Gaston now reacts when the player first looks at a new photo (photo_seen) instead of on Keep; the plate refill is gone. The cactus photo is taken out of the box after the look, so it can't be handed to a town client.
- Did: [Rangga] Test scripts follow: game/chapter1_check.gd and levels/phase2_check.gd close the peek screen instead of pressing Keep (phase2 now: three unhappy hand-overs, the job stays on, then HAPPY); levels/test_exposure.gd label without plates. client_job.gd notes that the dialogue "retry" lines (the "Out of plates" lines in bernard/babette/newlyweds.json) are no longer used.
- Result: [Rangga] Test in the town: 5 photos in a row (0.5-6 s) with no peeking, all developed, the newest (6.0 s) in the box, prompt up; peek → photo_seen once, prompt gone, game unpaused; a second peek doesn't fire it again; hand-over empties the box; peek with an empty box opens nothing. Screenshots: no plate icons in the box view, peek screen without buttons. Chapter 1 check: PASS 51.8 s. Phase 2 check (`--check=phase2`): 3 UNHAPPY, job still on, then HAPPY, album + save. Web release re-exported (23:44); build.zip and build/web.zip rebuilt (the first pass had zipped build/web.zip into build.zip; fixed, both ~86 MB). Desktop save cleared after the tests.
- Next: [Rangga] T-318 tutorial cards (the meter card and the "E Peek" step build on this).

## 2026-12-01 — T-315 playtest results + Decisions
- Result: [Rangga] New-player playtest: "Done when" (finish Chapter 1 without help) not passed yet. Findings: (1) players loved taking photos out of curiosity; the 3-plate limit confused them and made the game tiring; (2) after picking up the box it took them too long to work out what to do despite the hint text; "hold still for a few" confused them and they clicked randomly; they tried to click the exposure meter on the peek screen and didn't know what it meant; (3) in town they had no clear objective.
- Decision: [Rangga] (T-317) No plate limit: unlimited photos; every new photo replaces the one in the box (no Keep/Discard, shutter never blocked); no plate icons, no out-of-plates retry. (T-318) Tutorial cards: right after the box is picked up, a pop-up with 2-3 pages (in-engine screenshots + one line each: raise, hold to expose, E to peek); on the first peek, a card explaining the meter; the meter must not look clickable. (T-319) Quest list top left: opening goals, then "Find three clients to test out the magic box (0/3)" + one line per met client, ticked when happy; replaces the top-centre hints. (T-320) Re-test with a new player.
- Did: [Rangga] PRD sections 4 (taking a photo, photos without a plate limit) and 5 (HUD quest list, peek screen, tutorial cards) updated; PLAN.md Phase 3a design-change note; TASK.md: T-315 done (not passed), new T-317 to T-320.
- Next: [Rangga] T-317 first (the tutorial and quest text depend on how photos work), then T-318, T-319, T-320. Waiting for Rangga's go.

## 2026-11-30 — Esc pause card with "Restart from the beginning"
- Decision: [Rangga] A reset button now, before Phase 4's settings menu: a small Esc pause card, visible to everyone (playtesters too; it also resets between testers on one machine). Phase 4's settings menu grows from it (PLAN.md Phase 4 updated).
- Did: [Rangga] New ui/pause_menu.gd, autoload "PauseMenu" (CanvasLayer 30, above the dialogue box; runs while paused). Esc, or the browser releasing the mouse while playing (on web the first Esc usually goes to the browser), pauses the game and shows a paper card: "Resume" / "Restart from the beginning". Restart asks once ("Start over from the beginning? Your progress will be lost." Yes / No); Yes stops any dialogue, deletes the save (SaveSystem.delete_save, which also resets GameState) and loads the project's main scene (the wake-up). Resume restores the pause state from before (dialogue keeps its own pause); the mouse is captured again by the next click in the game. Not opened during a scene fade; Esc while peeking still just closes the peek screen. DialogueManager: _input ignores clicks while the card is up (so they don't advance the line behind it); new stop() for the restart.
- Result: [Rangga] Test (cabin, with a save holding Bernard satisfied): Esc during dialogue opens the card (paused); clicking Resume closes it, the line behind stays on line 0, dialogue still running; Esc in free play opens it; Restart → confirm card; "No" goes back; Restart → "Yes" → wake-up scene, no save, Bernard not satisfied, unpaused, no dialogue. Chapter 1 check: PASS in 51.6 s (the card never opened by itself). Web release re-exported and build.zip rebuilt (17:22).
- Not checked: [Rangga] In a real browser: Esc while the mouse is locked (the browser takes that Esc to release the mouse; the card should open from the mouse release, or on a second Esc). The app's browser pane was hidden and automated input can't lock the mouse anyway.

## 2026-11-30 — Fix: the box is plain brown again (also in the web build)
- Asked: [Rangga] The box in the exported build is the textured Kenney crate again; it should be the plain brown from yesterday.
- Problems / fixes: [Rangga] The brown was a material_override on the crate's child node inside the instanced Kenney model (cabin.tscn, commit 8eaafdf). It was gone from the scene since commit 032cfc4 (an editor save). Restoring the same override fixed the editor/desktop run but NOT the export: Godot's export conversion of cabin.tscn (.godot/exported/.../cabin.scn) came out without it, though a plain ResourceSaver binary save kept it (with or without a unique_id). Fix that doesn't depend on overriding an instanced child: new levels/magic_box.res = the Kenney crate mesh with a plain brown surface material (#C0A981) baked in; MagicBox is now our own Node3D with a MeshInstance3D "detail-crate" using it (same transform, Interactable unchanged); the Kenney crate ext_resource is no longer used by the cabin.
- Result: [Rangga] Text scene and the exported scene both load MagicBox with magic_box.res, colour (0.753, 0.663, 0.506). Desktop render: plain brown box. Web release re-exported (16:29, index.pck 91,867,268 bytes). In-browser look not re-confirmed: the app's browser pane was throttled to 1 FPS (pane covered) during the check.
- Note: [Rangga] If the editor still has the old cabin.tscn open, close it without saving and reopen, or the old copy would overwrite this.

## 2026-11-30 — Web build re-exported (new cabin, wake-up scene, town)
- Problems / fixes: [Rangga] The web build still showed the old cabin: build/web was the 09:43 export from T-314, made before the cabin, wake-up and town changes, and nothing had been exported since; build.zip (16:03) was zipped from that old build. Re-exported release (`--export-release "Web"`, 16:09). The pack contains cottage_open.res, the Quaternius walls and floor, town_cobbles.tres and path_straight_tile.res.
- Result: [Rangga] Chapter 1 check in the new release build (`?check=chapter1`, Chromium in the app's browser pane, pane visible): PASS in 52.3 s, no console errors; new cabin and cobbled town seen in screenshots; 60 FPS in the town (browser frame cap) on this machine. index.pck 91.9 MB.
- Note: [Rangga] Scene changes reach the web build only after a new export; re-zip build/web after each export before uploading. Browsers may cache the old index.pck: hard refresh (Ctrl+F5).

## 2026-11-30 — Decision: cozy look pass moves to Phase 4
- Asked: [Rangga] Better graphics like a usual cozy game: sun rays, bloom, brightness.
- Decision: [Rangga] Do it after the T-315 playtest, as part of Phase 4 tuning (PLAN.md Phase 4 deliverables updated). Choices made now: the box's photos stay exactly as they look today (the exposure band and old-photo shader were tuned against it), only the live view gets the look; sun rays as a screen-space god-ray shader.
- Docs checked: [Rangga] Godot 4.7 "Overview of renderers": the Compatibility renderer (web) supports Glow, Adjustments, Tonemapping, SSAO, depth/height Fog and custom post-processing with a fullscreen quad (screen and depth textures supported); Volumetric Fog is not supported, and colour precision is RGBA8 (low dynamic range), so glow needs a low threshold.
- Plan for Phase 4: [Rangga] one shared Environment resource for the cabin, wake-up scene and town (glow, adjustments, tonemap, light warm height fog); god rays as a fullscreen-quad spatial shader (radial blur of sky pixels from the sun's screen position, low sample count) on its own visual layer, which the photo camera's cull mask leaves out; the photo camera gets its own Environment so photos keep today's look; check web FPS after.

## 2026-11-30 — T-306 Town: 3D cobbles, Quaternius garden wall
- Asked: [Rangga] The stone floor texture is too low quality: use the Quaternius Path Straight model instead. Replace the garden's stone wall with the Quaternius Wall.
- Did: [Rangga] Cobbles: Path Straight (levels/assets/Buildings/Path Straight by Quaternius, unzipped; real 3D stones) at x4 (tile 1.98 x 3.91 m, stones ~25 cm), laid only where the player can walk: a flood fill from the spawn (player capsule) plus a 1 m margin, outside the garden lawn: 159 tiles over ~780 m2 of street. They are one MultiMeshInstance3D ("Cobbles", levels/town_cobbles.tres, mesh path_straight_tile.res with the FBX's x100 node transform baked in), so all tiles cost about two draw calls (the photo camera renders the scene a second time). Tiles sit 15 cm low so the stone tops are 3 cm above the ground; no colliders (the WorldBoundary floor stays). The 140 m ground plane lost the Kenney cobble texture and is now a plain grout colour (0.36, 0.34, 0.31), which reads as mortar between the stones.
- Did: [Rangga] Garden wall: the 80 Kenney wall-fortified pieces are Quaternius Wall at x1.25 (2.5 x 2.5 m, two high, as before), same spots and directions; the 4 Kenney corner towers (16 pieces) are replaced by Quaternius corner pieces, so the whole wall is one style. Pieces stretched 0.2% to close hairline seams. The lawn (ParkGround) now reaches the walls.
- Problems / fixes: [Rangga] (1) The MultiMesh saved with no tile positions when generated headless (the dummy renderer keeps no instance data): regenerated with a window. (2) The new wall is thin (0.36 m vs the old 2.5 m blocks): the flood fill escaped along a 1 m corridor outside the west wall, past the corner and into the empty map. Fix: the west wall now stands on the old blocks' outer face (x 21.5), closing against the lane's buildings again; lawn widened to match; cobbles regenerated so none sit under the lawn. Patched bernard_square.tscn directly with checked scripts (node counts asserted); no generator rerun.
- Result: [Rangga] Flood fill: 1,440 m2 walkable (was 1,319; the garden grew about 1 m per side with the thinner wall), nothing outside the town. Renders checked (plaza, street, gate from both sides, garden corners, outside). Chapter 1 check: PASS in 52.2 s (Bernard, Babette, newlyweds HAPPY; Vermillon scene; chapter 2 unlocked). Test reset the save.
- Open: [Rangga] Not checked in the web build yet (web FPS with ~80k cobble triangles + ~125k wall triangles to check at the playtest export). The ground beyond the town (seen only from above) is now plain grout colour. levels/assets/textures/.../floor_stone_sand_random.png is no longer used by the town.

## 2026-11-30 — Wake-up scene matches the new cabin
- Did: [Rangga] levels/opening_wake.tscn: the Kenney test bedroom (wall panes, window pane, Kenney floor; bed at scale 1) is replaced by the cabin's own bed corner at the cabin's coordinates: Quaternius Normal Wall (back + left), Wood Floor tiles, a flipped Wood Floor ceiling, Bed_Single at 0.55 and NightStand at 0.5 in their cabin spots, and the cabin's environment, shadowed sun and warm ceiling light. The camera is scaled with the bed (height 1.8 → 0.99, offset ×0.55, now at (-2.27, 0.99, -4.202)), so the bed fills the frame exactly as before and the drawing still lines up. opening_wake.gd unchanged.
- Result: [Rangga] Before/after renders: same framing; the edges now show the cabin's wainscot wall, the nightstand and the plank floor instead of the Kenney pieces. The bed is a little dimmer (the ceiling blocks the sun, as in the cabin). Chapter 1 check: cutscene → cabin at 7.8 s, then PASS in 51.7 s. A first run failed at Babette by chance (one customer 0.30 visible vs the 0.25 limit on a 5 s shot; the check takes one photo, a player would retry); noted for T-306 tuning. The tests reset the save.

## 2026-11-30 — Cabin revision: the cottage
- Decision: [Rangga] The cabin's Kenney shell (wall panes, gate arch, roof, floor) is replaced by the downloaded cottage (levels/assets/Buildings/Cottage by CreativeTrio, Poly Pizza, CC0) on the outside, with a Quaternius interior (Normal Wall, Wood Floor; Rangga's new zips, unzipped next to them). The room becomes 5.8 x 8.7 m (was 12 x 8), because the cottage's door is on its narrow gable end. Its door stays centred at the old spot (x 0, z 4), so the door trigger, Margot's spot, the path and the TownExit are unchanged. No windows inside (the kit has none): the "windowsill" is now a dresser by the front door. PRD, PLAN, TASK and CREDITS updated.
- Did: [Rangga] The cottage only looks right from outside: one mesh, one-sided plaster (see-through from inside) and a baked, closed door. So: (1) a copy of its mesh without the door leaf (62 triangles; frame kept) is saved as cottage_open.res next to the FBX and used at scale 24 (door 1.75 x 2.35 m), sunk 8 cm so its floor sits at ground level; (2) inside, Quaternius Normal Wall panels (scaled 0.58 tall = 3 m, stretched in width so they tile with no overlap, so no z-fighting) line the room just inside the cottage's plaster, with a door gap of x -0.8..0.8 and a short panel above it; (3) Wood Floor tiles make the floor and, flipped, a ceiling at 3 m, which hides the see-through gable from inside. CabinWalls colliders resized to the new walls. Kenney ext_resources r_0..r_4 removed from the scene.
- Did: [Rangga] New layout: fireplace on the back wall under the chimney; workbench with the box and lamp on the left wall, facing it; bed + nightstand back-left; bookcase on the right wall; table + chair front-right; dresser with the cactus and Biscuit front-left by the door; carpet in the middle; ceiling light at 2.6 m; player starts beside the bed facing the workbench. The team's door leaf (swung outward) has its hinge moved out to the cottage's door frame (0.88, 0, 4.55) so it doesn't cut through the wall. art/plates/first_plate_fireplace.png re-rendered from the box's new spot (old plate kept in the scratchpad only).
- Problems / fixes: [Rangga] Grass showed through the floor's plank gaps (green lines): floor raised 4 cm. The stool blocked standing in front of the box: moved to the far end of the bench. The desk lamp was in the plate's view: moved behind the box. Patched cabin.tscn directly with a checked script (node count asserted); no generator rerun, outside nodes untouched.
- Result: [Rangga] Flood fill (0.25 m grid, player capsule): 446 m2 reachable, 30 m2 of it in the room, no leaks; box, dresser, door, outside and path end reachable; nothing gets inside the cottage walls. Chapter 1 self-check (game/chapter1_check.gd): PASS in 51.8 s, first photo cactus 1.0, Biscuit 0.09 (still a ghost). Renders checked inside and out. The test reset the save.
- Open: [Rangga] Not checked in the web build yet (rerun `?check=chapter1` with T-315's build). The interior is quite orange (Quaternius wall colour + the warm ceiling light); tone the light down if it reads too warm. The old Kenney Retro Fantasy pieces are still used by levels/opening_wake.tscn's bedroom.

## 2026-11-30 — T-314 Web check: opening → Chapter 1
- Did: [Rangga] New game/chapter1_check.gd, a test-only autoload (Chapter1Check in project.godot, registered after SceneFlow). It does nothing unless asked: desktop `-- --check=chapter1`, web `index.html?check=chapter1`. It runs from the main scene through the real systems: wake-up cutscene → cabin; walk out early (stopped at the door); F on the box (box_found + plate); a 0.6 s miss, then a 4 s hit on the cactus; Margot; walk into TownExit → town; Bernard 5 s, Babette 5 s, Jules & Amélie (flower, then 3.5 s); Vermillon scene; Chapter 2 unlocked. It prints "CH1 ok/FAIL ..." lines and a "DONE: PASS/FAIL" line. Positions are taken from the scene nodes, so editor moves don't break it. It deletes the save at the start and the end. An autoload because the run crosses three scenes; phase2_check.gd lives in one.
- Decisions: [Rangga] T-306 tuning waits for the T-315 playtest (Rangga's call), so T-314 went first.
- Problems / fixes: [Rangga] First desktop run failed after the hit photo: the check stopped clicking during the quiet gaps between dialogue blocks (the box lowering, the turn to Margot), so the opening never finished and the path walk happened while paused. The check now keeps going until the director's last hint is up. Game code unchanged.
- Result: [Rangga] **"Opening → Chapter 1 complete in the web build": PASS.**
  - Desktop: PASS in 54.2 s. First photo: cactus 1.0, Biscuit 0.01.
  - Web (debug export, Chromium in the app's browser pane, pane visible): PASS in 51.6 s. Cabin at 7.8 s, town at 23.5 s. Bernard 1.0 (passersby 0.00–0.17), Babette's sign 1.0 (customers 0.02–0.09), Jules & Amélie 1.0 each. Unlocked [0, 1, 2] and saved. No errors in the console. The wake-up frames, cabin, path exit and dialogue JSON all load in the web build.
- Open: [Rangga] index.pck is now **91 MB** (was 40.7 MB at T-215). It took 0.35 s from the local server but will be slow on itch. Likely causes are the 158 exported wake frames (only 8 used) and the cabin packs. Trim in Phase 5, or sooner if it gets in the way of the playtest. FPS was not measured, and Firefox and a low-end machine were not tested. The test reset the save.
- Next: [Rangga] T-315 playtest (a new player, testers watch silently), then T-306 tuning from what they see.

## 2026-11-30 — Main scene is the opening
- Did: [Rangga] project.godot run/main_scene = res://levels/opening_wake.tscn (was bernard_square), so F5 / the exported game start with the wake-up cutscene → cabin → path → town. The town alone: open levels/bernard_square.tscn and press F6. The Phase 2 self-check (--check=phase2) lives in bernard_square, so run it with that scene path on the command line.
- Result: [Rangga] Project starts with no errors.

## 2026-11-30 — T-316 Forest path to town
- Did: [Rangga] levels/cabin.tscn edited directly (no generator rerun, so editor changes such as the door polish stay): two bushes and three trees removed from the south of the clearing ring; a dirt path (Kenney floor_ground_dirt on small planes) from the front door through the gap and down a gentle S-curve to z 44; berry bushes wall both sides every 2.4 m (box colliders), two rows of trees behind each side, bushes and trees close the far end. New levels/area_exit.gd (Area3D: player enters → SceneFlow.go_to(to_area)); TownExit at the end of the path goes to "square" (South Street spawn). Opening hint now "Head out the door and follow the path to town."
- Result: [Rangga] Flood fill: 453 m2 reachable (clearing + path), nothing past the path walls or its end. Walking down the path: TownExit after ~3 s → fade → bernard_square, player at South Street spawn (4, 0, 54.5), chapter 1 set and unlocked, area "square", saved.
- Note: [Rangga] The project's main scene is still bernard_square; the full run starts from levels/opening_wake.tscn (F6) until the title screen (Phase 4).

## 2026-11-30 — Opening: cactus, open front door
- Did: [Rangga] The windowsill pot is a cactus, so the lines now say so: "It captured the cactus! Every spine!", "The cactus held still...", "Not much of a cactus...", Margot "Is that your cactus?", "I have one cactus, half a cat...". Hints, the job (jobs/first_photo.tres: subject id "cactus") and the PRD follow.
- Did: [Rangga] The front door stands open (Margot: "The door was open"): the Kenney door panel has its door baked in, so the doorway is now Kenney wall-flat-gate (stone panel with an open arch, scale 4) and a Quaternius door leaf (Door_2, 1.6 x 2.2 m) swung into the room on the hinge side. Wall colliders: door gap widened to 1.6 m to match the arch.
- Did: [Rangga] Leaving before finding the box: a trigger just inside the door stops Gaston with "Not really the time to head outside. I feel like I have something to do first..." (opening.json "door_not_yet"), then he steps back into the room facing it. After the box is picked up the door is free.
- Result: [Rangga] Play-through: walking out early → the line → back at z 2.0 facing the room; the rest as before (cactus 1.0, Biscuit 0.0). Flood fill after the box: 406 m2, inside and outside, ring still closed. Note: the test clears the save, so a finished opening from manual play is reset.

## 2026-11-30 — T-305 Opening sequence
- Did: [Rangga] levels/opening_director.gd (node OpeningDirector in levels/cabin.tscn) runs the opening after the wake-up fade: "wake" lines → hint "Look around" → the box on the workbench has an Interactable ("F Look") → "box_found" → the plate is shown on a paper card while "plate_found" plays → box leaves the bench, the player has the camera → "Try it" job (jobs/first_photo.tres: vase visible ≥ 0.7, band 2–8 s, 3 plates, refilled if all used) with step hints (raise, point at the vase and hold, peek/keep) → a kept photo is judged: miss = "first_photo_miss" and try again; hit = box lowered, "first_photo", then Margot (hidden by the door) appears, the view turns to her, "margot" lines, she leaves → save → hint "Head out the door." The player has no box (camera off, its HUD hidden) until it is picked up. Opening done = GameState "first_photo" satisfied: on reload the cabin skips it all.
- Did: [Rangga] art/plates/first_plate_fireplace.png: the first plate, rendered in-engine from the box's spot on the workbench toward the fireplace through shaders/photo.gdshader (640x360, like real plates).
- Problems / fixes: [Rangga] The plate card covered Gaston's portrait: moved right of it. The box stayed raised during Margot's scene (dialogue pauses the tree mid-lowering): it is now lowered before the dialogue.
- Result: [Rangga] Scripted play-through: wake (2 lines) → "F Look" on the box → box_found + plate (card shown) → camera on, 3 plates → a 0.6 s shot (too dark) → miss lines, 2 plates left → a 4 s shot: vase 1.0, Biscuit 0.01 (a cloud) → first_photo → Margot visible by the door → satisfied, unpaused, hint "Head out the door". Margot is a crowd placeholder (T-312).

## 2026-11-30 — First plate shows the fireplace
- Decision: [Rangga] The pre-filled plate no longer shows Gaston asleep (too much to draw). The box sat on the workbench pointed at the fireplace all night: the plate shows the fireplace, sharp. It can be captured in-engine in the cabin (T-305), no drawing needed.
- Did: [Rangga] opening.json: plate_found (fireplace lines; "with me watching this time") and Margot's "a picture of my fireplace". PRD opening step 3 and TASK.md T-305 updated.

## 2026-11-30 — Biscuit bigger
- Did: [Rangga] Feedback: too small. Drawn part now 0.45 m tall (was 0.3), feet still on the sill; walk shortened to 1.1 m (half_width 0.55) so she stays on the dresser top; her PhotoSubject raised to her new centre (0.22 m).
- Result: [Rangga] 10 s run: walks behind the vase and back, still moving (0.3 m/s), vase still. Lines read better at this size.

## 2026-11-30 — Biscuit's drawing in
- Did: [Rangga] characters/biscuit.png (Rangga's drawing, 1791 x 2537 canvas, cat in rows 603-1854) replaces the stand-in on the windowsill walker. Drawn part scaled to 0.3 m tall, sprite lifted so her feet touch the sill. Generator updated.
- Result: [Rangga] 10 s run: she walks behind the vase and back; facing follows the walk direction from the room side (head leads both ways); vase still. Her thin lines break up a little at room distance (same as Bernard's).

## 2026-11-30 — T-304 Biscuit on the windowsill
- Did: [Rangga] levels/cabin.tscn: Biscuit is a walker (characters/walker.gd) on the windowsill dresser top, 0.3 m tall, strolling 1.3 m back and forth behind the vase at 0.3 m/s with no stops (she must blur in the first photo). Static sprite slid along the path, flipped by direction: no walk animation, by design ("that's called style"). PhotoSubjects: "biscuit" on her, "vase" on the vase (moved 10 cm forward so she passes behind it). Also in the generator.
- Problems / fixes: [Rangga] Her drawing isn't in the project yet (not in Downloads/Desktop/Pictures either), so the sprite uses the crowd stand-in scaled to 0.3 m. Swap: one line in the generator (BISCUIT_TEX + its pixel height), rerun.
- Result: [Rangga] 10 s run: she moves (x -4.5 → -3.8 → -3.64 → -4.39), measured speed 0.3 m/s (counts as moving), the vase reads still. Renders show her passing behind the vase. The scored first photo itself comes with T-305.

## 2026-11-30 — Cabin: plain brown box on the workbench
- Did: [Rangga] The box on the workbench (Kenney crate) had printed planks and a motif that clash with the drawn style. levels/cabin.tscn now overrides its mesh with a plain brown material (albedo 0.42, 0.27, 0.15; then Rangga's sample, 0.753, 0.663, 0.506 = #C0A981); same shape and size. Also in the generator, so a rerun keeps it.
- Result: [Rangga] Render: a plain brown box on the bench; walk test unchanged (406 m2, ring closed).

## 2026-11-30 — T-303 Gaston's cabin + forest clearing
- Did: [Rangga] New levels/cabin.tscn, generated by a script (scratchpad gen_cabin.py) like the town. Cabin: Kenney Retro Fantasy pieces at scale 4 (1 kit unit = 4 m, so the door is tall enough for the player), 12 x 8 m inside: wood-pane walls, door + two windows in front, one window on the east side, wood floor, gable roof. Inside (Quaternius, scaled to the player): bed + nightstand (back left), workbench (Desk) with the box and a desk lamp (back centre), "windowsill" dresser under the front-left window with the vase on it, fireplace (left wall), bookcase (right wall), small round table + chair, rug, warm ceiling light. Outside: a clearing around the cabin closed by a ring of bushes (box colliders) with three rings of trees behind (trunk colliders), a few trees, rocks, stumps and a log inside, a short wood fence by the east wall, low ground plants.
- Decisions: [Rangga] The kit has no log walls; its wood-framed stone panes read as a cottage. Walls are zero-thickness panes, so the cabin has its own box colliders (door gap left open) instead of box_colliders.gd. Kenney roof-edge is one gable end with a hipped back end: two full-length copies with gables at opposite ends (one 2 cm higher) make one clean gable roof. Box = Kenney crate and vase = Quaternius houseplant until real ones exist. The Kenney windows sit high (about 1.8 m at this scale), so the "windowsill" is a dresser below the window: Biscuit (T-304) walks along its top. The clearing ring is closed for now; T-316 opens the south side for the path.
- Did: [Rangga] SceneFlow area "workshop" replaced by "cabin" (levels/cabin.tscn); opening_wake now fades into the cabin. Bernard's out-of-plates line says "cabin". levels/workshop.tscn is no longer used (not deleted).
- Result: [Rangga] Flood fill with the player's capsule: about 406 m2 reachable, inside the cabin and out the door, never past the ring (farthest 13.3 m from the clearing centre, ring at 15 m). Wake-up cutscene → fade → cabin works.

## 2026-11-30 — Opening story flow (from Rangga) + dialogue rewrite
- Decision: [Rangga] Opening order: wake-up (2D cutscene) → Gaston wonders what to do → finds a box with a hole → opens it: a plate already holds an image → decides to test it (tutorial: vase + Biscuit) → Margot is suddenly there looking at the photo (no 2D cutscene) → she decides the box belongs in an exhibition, ready in three days → out the door. No more 2D cutscenes for now.
- Decision: [Rangga] The pre-filled plate shows his room with Gaston asleep, sharp (the box sat open all night and he held still while sleeping). Proposed by Claude; it previews the core rule. To be confirmed.
- Did: [Rangga] PRD "Opening: Gaston's cabin" steps rewritten (6 steps). TASK.md T-305 updated. data/dialogue/opening.json: wake (shortened, no alarm), new box_found and plate_found, first_photo/first_photo_miss kept, margot rewritten so she appears quietly instead of bursting in.

## 2026-11-30 — Wake-up cutscene: top-down camera over the bed
- Did: [Rangga] Feedback: Gaston is lying in bed at the start, but the front-facing camera made him look seated. The camera in levels/opening_wake.tscn now looks straight down at the Quaternius Bed_Single from 1.8 m (screen up = headboard), like the reference top view: pillow behind his head, blanket below. No new model needed.
- Revision: [Rangga] Camera moved 0.15 m toward the headboard (z -1.03 → -1.18, then -1.26, then -1.34) so his head sits on the middle of the pillow.
- Result: [Rangga] Ran it: lying frames sit on the pillow; the sit-up frames (top of his head toward the camera) read correctly from above; ends and fades to Workshop.

## 2026-11-30 — Test: Gaston wake-up cutscene (2D over 3D)
- Did: [Rangga] New levels/opening_wake.tscn + .gd: a 3D bedroom (Kenney wall-pane-wood walls, window, wood floor; Quaternius Bed_Single + NightStand) with a fixed camera facing the bed, and an AnimatedSprite2D on a CanvasLayer playing art/cutscenes/opening/gaston_wake/scene_1 over it, scaled to the screen height and centred. When the animation ends it fades (SceneFlow) to the workshop placeholder.
- Decisions: [Rangga] The 158 frames are 8 distinct drawings on holds, so only those 8 are loaded, each with its hold as the SpriteFrames frame duration, at 24 fps (about 6.6 s). That keeps video memory at ~8 textures instead of 158. Export already uses "all_resources", so the frames loaded by path are included.
- Result: [Rangga] Ran the scene: animation plays over the room, ends, fades to Workshop. Not wired to a title screen yet (none exists; Phase 4). Room is a test backdrop, not the final cabin (T-303).

## 2026-11-29 — Plan change: the opening moves to Gaston's cabin
- Decision: [Rangga] Gaston lives in a cabin in a forest clearing at the edge of the woods, just outside town (not a workshop in town). The opening is its own area (separate scene), the town another; the move between them is a SceneFlow fade with a load, which is fine ("that's the beauty of it"). After the first photo and Margot's visit, Gaston walks a short forest path; at its end the fade brings Chapter 1 in at the start of South Street.
- Did: [Rangga] PRD: "Opening: Gaston's cabin" (new step 4: the path and fade), Biscuit wanders over from town to the cabin windowsill, title screen box sits in the cabin, Phase 3a row. PLAN.md Phase 3a deliverables. TASK.md: T-303 is now cabin interior + forest clearing; T-305 ends out the door; new T-316 forest path → fade → South Street; T-306 renamed "town"; assets note updated (cabin buildable from the Kenney Retro Fantasy kit + Quaternius furniture + the colored nature pack; vase still missing). T-311 checkbox ticked (was done, box left empty).
- Why: [Rangga] Fits the asset packs we have, gives the "walk into town" moment, and keeps the tested town scene untouched.

## 2026-11-29 — Note card hides when the job is done
- Did: [Rangga] The request card (Tab) kept showing a finished job, because the job stays GameState.current_job until the player talks to another client. player/note_card.gd now treats a satisfied current job like no job: card and "Tab Note" chip hidden, Tab does nothing. Nothing else that reads current_job changed.
- Result: [Rangga] Newlyweds test: card visible during the job, hidden right after the happy hand-over.

## 2026-11-29 — Gaps between buildings covered
- Asked: [Rangga] Slits and wider gaps between neighbouring buildings showed sky and the empty map behind.
- Did: [Rangga] Cause: rows leave up to ~0.45 m between bounding boxes, and real walls sit inside the boxes (eaves, porches, recessed fronts), so visible gaps reach ~1.5 m. The generator now puts a strip of Kenney stone wall (wall.glb, stretched to fit) in every gap between neighbouring buildings: 2.5 m behind the fronts (behind porches), 1 m wider than the gap on each side (tucked under both neighbours), 70% of the lower neighbour's height (never above a roof). Row ends get strips only where a row meets Babette's shop; other row ends sit against corner buildings. New node GapFill (box colliders like the rest).
- Tried first: [Rangga] One continuous backdrop wall 4 m behind every row: rejected, it poked through pitched roofs and stuck out at lane corners.
- Result: [Rangga] 12 oblique views along every row checked: slits now show stone in shadow, not sky. Flood-fill: no leaks. Babette (6.5 s washed out, 5 s HAPPY), newlyweds (HAPPY with flower), Phase 2 check (HAPPY, saved) pass.

## 2026-11-29 — Flower moved into the garden
- Did: [Rangga] The flower pickup was still on the market paving; moved it to the garden at (33, 0, 6), on the grass in front of the fenced bed by the south garden wall (~9 m from the couple). Hints updated to match: Gaston "She keeps looking around the garden...", Jules "I saw one growing by the fence, near the garden wall."
- Result: [Rangga] Newlyweds test: "Pick up Flower" at the fence → "Give Flower" → calm → 3.5 s photo HAPPY. Flood-fill: still no leaks, flower reachable.

## 2026-11-29 — T-306 Town, second pass: bigger town with a route
- Asked: [Rangga] Clients still stood in their test spots; the square was small with invisible walls and an empty middle; wanted a bigger town with a real route so the chapter takes longer than ~5 minutes.
- Did: [Rangga] Rebuilt bernard_square.tscn as a town (about 1,300 m² walkable, was ~350). Route: South Street (spawn at (4, 0, 54.5)) → Statue Plaza 24×14 m (Bernard + his passersby moved together to (4, 0, 33.5)) → lane north → Market Square (Babette and her shop unchanged; the flower stays here) → lane east → walled Garden 25×27.5 m (Jules & Amélie at (37, 0, -2)). The couple sends the player back to the market for the flower.
- Did: [Rangga] Edges are all visible: rows of Quaternius buildings (filled by a generator so façades meet; square buildings turn the outside corners, filler blocks close the inside corners) and a Kenney stone wall (two pieces high) with corner towers around the garden. The invisible Bounds walls are gone. Middle filled: three market stalls (Quaternius Table_RoundLarge + Quaternius food at 0.3 scale, crates), plaza benches (Kenney overhang pieces) and bushes, garden trees/hedges/rocks/benches/fenced beds on a Kenney grass ground, lamps along every street. Trees use trunk-only colliders (box_colliders.gd trunk_only), so their crowns don't block photos or walking.
- Did: [Rangga] vermillon_scene.gd: Vermillon and Margot now take the first spot around the player with a clear line of sight (rays at knee and head height), instead of a fixed offset that could land in a wall. phase2_check.gd positions are now relative to Bernard.
- Result: [Rangga] Flood-fill with the player's capsule from the spawn: no reachable spot outside the planned streets; Bernard, Babette, the couple and the flower all reachable. Babette test (6.5 s washed out, 5 s HAPPY), newlyweds test (full flower puzzle, HAPPY), Vermillon scene (in the garden: 11 lines, chapter 2 unlocked), Phase 2 check (3 fails, retry, HAPPY, saved) all pass. Views rendered and checked.
- Note: [Rangga] The layout generator lives in the session scratchpad (gen_town.py + building_dims.json); re-running it overwrites the Buildings/Props/Trees/Walls nodes, so hand edits in the editor should go after it, not before.

## 2026-11-29 — T-306 Town square layout (first pass)
- Did: [Rangga] Built the Chapter 1 square in bernard_square.tscn from the team's packs, around the existing (tuned) gameplay spots. Façade lines: north z=-9.5, east x=10, west x=-7 (Babette's shop juts to -5.3), south z=11. Buildings (Quaternius, scale 2.5 import): north Building3_Big + 2Story_Wide; east 2Story_Columns, Building2_Small, 2Story_Balcony; west 3Story_Balcony, Babette's shop, House2; south 2Story_Wide + 2Story_Sign, with a gap for the road to the workshop (fenced for now) and a 1Story_GableRoof at its far end. Props: Quaternius street lamps (x3 scale), CommonTree/Bush (120725Z pack, colored), Kenney barrels/crates/fence (x2.5). Ground: Kenney floor_stone_sand_random tiled every 2 m (the retro-kit cobblestone had dark stripes that read as tram tracks). Old test buildings removed.
- Did: [Rangga] levels/box_colliders.gd: the models have no collision, so at start each direct child of Buildings/Props gets a static box around its meshes (player can't walk through; ExposureScorer's blocked ray sees them). Invisible Bounds walls behind the façade lines close the gaps. Babette's shop got a hand-sized body that contains ShopSign (a hit on an ancestor body doesn't count as blocked). CREDITS: Kenney (CC0) added.
- Result: [Rangga] Renders checked (aerial, spawn, north-west, east, south). Babette test: 6.5 s washed out, 5 s HAPPY. Newlyweds test: full flower puzzle HAPPY. Phase 2 check (desktop): 3 fails, retry, 5 s HAPPY, saved.
- Note: [Rangga] Nature packs 120447Z, 120237Z and the new 053433Z (a copy of 120447Z) import white: their texture images aren't in the folders. Only 120725Z (CommonTree etc.) and 120522Z have colors. Kenney building-kit (modern/industrial) and the Quaternius street tiles/traffic signs (asphalt, modern) not used: wrong era. Vermillon/Margot still spawn beside the player (no wall check). index.pck grows with every imported pack (trim in Phase 5).

## 2026-11-29 — T-311 Dialogue writing
- Did: [Rangga] New data/dialogue/opening.json for T-305, keys: "wake" (Gaston wakes, talks to the box like a pet), "first_photo" (PRD line "It captured the vase! But where did the cat go?!" + the rule said plainly: the box keeps what stays, forgets what wanders), "first_photo_miss" (fallback if the vase isn't in the shot), "margot" (bursts in, sees the photo, books the town hall, "three days", sends Gaston to the square and Bernard). newlyweds.json: Jules made shy ("Um... sorry"), per PRD "one shy, one fidgety". chapter1.json: Vermillon now shows his secret fear ("No machine will ever replace the artist's hand. Never. Ha. Ha ha."), his rival show is across the street (Margot has the town hall), Margot notices his shaking hands, then the vow with "two days left". Bernard and Babette unchanged (already match the PRD voices).
- Result: [Rangga] Check script: all 5 files parse, 94 lines, every speaker and mood exists in speakers.json. Long lines page automatically (earlier fix).
- Note: [Rangga] Margot has no portrait yet (T-312), so her lines show the name only.
- Next: [Rangga] T-303/T-304/T-305/T-306 wait for the asset packs; art T-312/T-313 by the team.

## 2026-11-29 — Fix: "F" hint showing during dialogue
- Did: [Rangga] The interactor (which sets the hint) is paused with the game during dialogue, so a prompt set just before a dialogue froze on screen (seen in the Vermillon scene: "F Hand over"). player/interact_hint.gd now runs while paused, hides on DialogueManager.line_started and stays hidden while DialogueManager.is_playing. Covers every dialogue, not just this scene.
- Result: [Rangga] Test: hint "Talk" up before; hidden on all 10 lines (newlyweds happy + Vermillon/Margot); back after.

## 2026-11-29 — Fix: Vermillon cut off the last client's lines
- Did: [Rangga] client.hand_over() calls GameState.mark_satisfied() and then starts the happy lines in the same frame, so ChapterDirector's "wait while DialogueManager.is_playing" saw false and started the Vermillon scene at once. ChapterDirector._complete() now waits one frame before that check.
- Result: [Rangga] Test (third client satisfied, then its happy lines started the same frame, like hand_over): lines seen Amélie, Jules, then the 8 Vermillon/Margot lines; chapter 2 unlocked, unpaused.

## 2026-11-29 — T-310 Vermillon scene
- Did: [Rangga] levels/vermillon_scene.gd: Chapter 1 end beat. Pauses the game, places Sir Vermillon 4 m off to the player's right and Margot 2.2 m to the left, turns the camera (eased tween on body yaw + head pitch, 0.8 s, runs while paused) to Vermillon → "vermillon" lines → he leaves → turns to Margot → "end" lines → unpause. ChapterDirector gained end_scene (a node with play()), used instead of the plain end dialogue. data/dialogue/chapter1.json: Vermillon mocks the "grey smudge" ("A toy for fools", same-night painting show), Gaston answers, Margot vows the exhibition will happen (draft; T-311 polishes). VermillonScene node added to bernard_square.tscn with crowd placeholder sprites (Margot smaller). Checked Tween docs (create_tween, tween_method, set_parallel).
- Result: [Rangga] Test: mark all three clients satisfied → 8 lines in order (Vermillon ×2, Gaston, Vermillon ×2, Margot, Gaston, Margot), camera faces each speaker, chapter 2 unlocked, game unpaused, Vermillon hidden after. Screenshots checked.
- Note: [Rangga] shortcut: actors spawn relative to wherever the player stands (no wall check); fix positions by hand in T-306. Vermillon world sprite and Margot art are T-312.
- Next: [Rangga] T-311 (writing); T-303/T-306 wait for assets.

## 2026-11-29 — T-309 Jules & Amélie
- Did: [Rangga] characters/fidget.gd: sways (±0.14 m at 1.4 Hz) and bobs its children until calm_down(); a PhotoSubject inside reads "moving" (auto mode), so the fidgeter smears in photos. characters/newlyweds.tscn + newlyweds.gd (extends client.gd): one client, two people: Jules (still, subject "jules") and Amélie (inside a Fidget, slightly smaller, subject "amelie"); item_given → Amélie calms (also calm when loaded satisfied). ClientJob gained client_subjects (who counts as "the client" for FUNNY see-through and album quality; default [id]). jobs/newlyweds.tres: jules ≥ 0.8, amelie ≥ 0.8, client_subjects [jules, amelie], wants_item flower, band 2–5 s, finale trick "A flower for Amélie". data/dialogue/newlyweds.json (intro, hint pointing at flowers, given, happy, unhappy + amelie_missing / jules_missing / too_dark / washed_out, funny "ghost bride", retry) + speakers. In bernard_square.tscn: Newlyweds at (5, 0, 1.5) (crowd placeholder sprites), a Flower pickup (Flower_3) at (-4, 0, -6).
- Decisions: [Rangga] Amélie fidgets continuously (never still on her own), so the flower is required, not a lucky shot: PRD "first light staging". Band 2–5 s, easier than Babette, since the challenge is the staging.
- Result: [Rangga] Played through the real controls: intro → band 2–5 s, Amélie fidgeting; 3.5 s photo without the flower → UNHAPPY amelie_missing ("Where am I?! I'm just a smudge next to Jules!"), Amélie 0.01, Jules 1.00; flower: "Pick up Flower" → at the couple "Give Flower" → "For me? Oh... it's beautiful.", calm; 3.5 s photo → HAPPY ("That's us! That's really us!..."), both 1.00, satisfied. Screenshots: Amélie a double-image smear before, sharp after.
- Note: [Rangga] All three Chapter 1 clients now exist in the square, so the chapter can be completed in play (ChapterDirector end beat). Positions are provisional (T-306); Jules/Amélie need art (T-313).
- Next: [Rangga] T-310 (Vermillon scene) or T-311 (writing); T-303/T-306 wait for assets.

## 2026-11-29 — Fix: dialogue text cut off
- Problems / fixes: [Rangga] Reported: long lines were cut off. Cause: the fixed-size box clipped its text, and the text area was only 48 px tall (one row at 19 px). Fixes in dialogue_manager.gd: (1) box top 0.80 → 0.77 of the screen, so the text area is 68 px = two rows; (2) automatic paging: _fit() takes the longest run of whole words that fits the text area (Font.get_multiline_string_size), the rest waits and F shows it as the next page of the same line (same speaker), then moves on; (3) right content margin 22 → 64 px so text never runs under "F ▸". play() waits one frame after showing the box so the text area has its real size before measuring.
- Decisions: [Rangga] Paging instead of shrinking the font or growing the box: the box stays one fixed size (earlier request), the font stays consistent.
- Result: [Rangga] Test with Babette's intro + hint lines and a 300-character test line: every page fits, joined pages equal the original text exactly (no words lost), the box kept one size throughout; all real lines fit on one page, only the test line pages (3 pages). Screenshot: two full rows, "F ▸" clear of the text.
- Note for writers: [Rangga] One page ≈ two rows (~150 characters at 1152 px wide); longer lines simply page.

## 2026-11-29 — T-307 Babette
- Did: [Rangga] ExposureScorer: a hidden subject (is_visible_in_tree false) counts as not in the photo. walker.gd customer mode (enters_at_start, inside 1.5–4 s): at the -half_width end it goes "inside" (hidden), then walks back out. jobs/babette.tres (ResourceSaver): rules shop_sign ≥ 0.8, customers ≤ 0.25; band 3.5–5.5 s, wash_span 2.5 (tighter top than Bernard: "without overexposing"); finale trick "A fresh croissant to hold". data/dialogue/babette.json (intro, hint, happy, unhappy + reason lines too_dark / washed_out / customers_visible / shop_sign_missing, retry; placeholder writing in tone) and speakers.json entry. In bernard_square.tscn: BabetteShop (Quaternius 1Story_Sign_Mat at (-8, 0, 1.5), turned to face the square) with a ShopSign subject on the sign board (world (-5.25, 3.6, 1.5)), Babette client (crowd placeholder sprite) beside it, three customer walkers between door and square.
- Tuning: [Rangga] 8 exposures per length from (3, 0, 2): 2–3 s 0/8 (too dark), 3.5 s 3/8, 4 s 6/8, 4.5 s 7/8, 5–5.5 s 8/8, 6–7 s 0/8 (washed out); sign always 1.00. No changes needed; sweet spot ~4.5–5.5 s vs Bernard's 4–7 s, so Chapter 1 gets harder from client to client.
- Result: [Rangga] Played through the real controls: intro → band 3.5–5.5, 3 plates; 6.5 s photo → "It's all flour! My sign is just... flour!"; 5.0 s photo → "Look at it! Not a soul in sight!...", satisfied. Peek screenshot: sign sharp, customers ghosted (0.00–0.01).
- Notes: [Rangga] Shop and customers are placed provisionally in Bernard's square; final positions come with the real square layout (T-306, waiting for assets). Babette needs art (T-313).
- Next: [Rangga] T-309, Jules & Amélie.

## 2026-11-29 — T-308 Held item
- Did: [Rangga] player/hands.gd (Player/Hands): one item at a time (item_id, display_name, optional icon); hold(), take(), has_item(id); signal changed; draws a "Holding / <name>" paper card bottom-left (hidden while the box is raised). game/pickup_item.tscn + .gd: an item in the world (Interactable sphere at 0.25 m; add the model as a child); prompt "Pick up <name>", or "Hands full" when carrying something; F puts it in Hands and removes it from the world. Player joins group "player" in _enter_tree so items/clients can find Hands. ClientJob gained wants_item; client.gd: when started, not satisfied, not yet given and the player holds that item → prompt "Give <name>" (takes priority over "Hand over"); F takes it, sets given, emits item_given(item_id), plays the "given" dialogue key if written.
- Decisions: [Rangga] One item, no inventory screen (PRD keeps staging simple). Flower test model: TreesnNature Flower_3 (~0.5 m, scale 1.0). The held item isn't saved or carried between areas yet (not needed in Chapter 1).
- Result: [Rangga] Test in Bernard's square with two flowers and a test job wanting "flower": "Pick up Flower" → held, flower removed; second flower "Hands full", F does nothing; at Bernard (job started) "Give Flower" → item_given [flower], hands empty, given; then "Talk". Screenshot: Holding card readable.
- Problems / fixes: [Rangga] Test-only: aiming with player.look_at pitched the body (origin at the feet), so tests now aim like the mouse (body yaw + head pitch).
- Next: [Rangga] T-309 needs the newlyweds (art or placeholder) and the square layout; asset-blocked tasks: T-303, T-306.

## 2026-11-29 — T-302 Chapter progression
- Did: [Rangga] Added game/chapter_director.gd (class_name ChapterDirector): exports chapter, clients (job ids), dialogue_file, end_key. Listens to GameState.client_satisfied; progress_changed(done, total); when all listed clients are satisfied and the chapter isn't completed yet: waits for any playing dialogue (the last client's happy lines), plays the end beat, unlock_chapter(chapter + 1), saves, chapter_completed. "Completed" = next chapter unlocked (already saved, so it never replays after loading). Also unlocks its own chapter on start. Added to bernard_square.tscn: chapter 1, clients [bernard, babette, newlyweds], data/dialogue/chapter1.json (placeholder Margot/Gaston end lines; the Vermillon scene replaces/extends this in T-310, final writing in T-311).
- Result: [Rangga] Test: bernard → 1/3, an unrelated id ignored, babette → 2/3 (not complete); newlyweds while a client line is playing → end beat waits, then 3 end lines play; chapter_completed(1), unlocked includes 2, saved in save.json; satisfying again → no replay.
- Note: [Rangga] Babette and the newlyweds don't exist yet (T-307, T-309), so Chapter 1 can't complete in real play until then.
- Next: [Rangga] T-308, held item (code; no new assets needed). T-303/T-306 wait for the team's asset packs.

## 2026-11-29 — T-301 Scene flow
- Did: [Rangga] Added game/scene_flow.gd, autoload "SceneFlow" (CanvasLayer 50, PROCESS_MODE_ALWAYS; registered after SaveSystem). AREAS table: area id → scene path + chapter (workshop → levels/workshop.tscn, chapter 0; square → levels/bernard_square.tscn, chapter 1). `await SceneFlow.go_to(&"square")`: fade to black (0.5 s, clicks blocked), change_scene_to_file, await SceneTree.scene_changed, unpause, set GameState.current_area; if the area's chapter is later than the current one → set current_chapter, unlock_chapter, save; signal area_changed; fade in. Returns false for an unknown area / unloadable scene, or while a move is already running. GameState gained current_area (saved, for Continue). Added levels/workshop.tscn: a test-only placeholder (invisible floor, player, a "waiting for assets" label) until T-303.
- Docs checked (Godot 4.7 SceneTree): change_scene_to_file returns OK / ERR_CANT_OPEN / ERR_CANT_CREATE; the swap happens at the end of the frame; scene_changed is emitted when the new scene is ready.
- Decisions: [Rangga] Chapters only move forward: revisiting an earlier area keeps the reached chapter. A pause left on by dialogue/peek is cleared on arrival.
- Result: [Rangga] Test: → workshop (chapter 0, area workshop); → square: mid-fade alpha 0.47, a second go_to refused; arrives with chapter 1, unlocked [0, 1], saved (save.json current_area "square", chapter 1), fade back to 0; back to workshop → chapter stays 1; from a paused state → unpaused; unknown area "moon" → error, false, scene unchanged.
- Next: [Rangga] T-302, Chapter 1 progression.

## 2026-11-29 — Phase 3a decisions
- Decisions: [Rangga] Jules & Amélie's calming item is a **flower** (TreesnNature has Flower_1..5, Plant_Flowers). Playtest tester for T-315 is arranged by the team. **No geometry generated by Claude for visible art** (walls/floors/props built from primitives would count as AI-made art for the jam): the team sources the missing 3D packs (non-AI, preferably CC0 Quaternius/Kenney). Asset inventory showed gaps: walls/floor/ceiling, town ground, street props, vase; later farm gate/fence, bell, festival stage/lanterns/bunting. T-303/T-306 wait for the packs; code tasks (T-301, T-302, T-308) go first using test-only placeholder scenes.

## 2026-11-29 — Phase 2 closed → Phase 3a (Opening + Chapter 1) CURRENT
- Did: [Rangga] Phase 2 closed with team approval: tasks T-201 to T-215 done; "Done when" passes (see T-215). PLAN.md: Phase 2 done, Phase 3a CURRENT. TASK.md replaced with Phase 3a tasks T-301 to T-315.
- Decisions: [Rangga] Order: scene flow and chapter progression first (everything else plugs into them), then the opening, then the square's two new jobs (Babette = timing like Bernard; Jules & Amélie = first staging, needing a held-item system), then the Vermillon beat, writing, art, web check and a silent playtest (the done-check needs a new player). Title screen intro stays in Phase 4.
- Open: [Rangga] What calms the fidgety newlywed (PRD: "something in the square")?
- Next: [Rangga] Wait for approval of the Phase 3a tasks, then T-301.

## 2026-11-29 — T-215 Phase 2 done-check: PASS
- Did: [Rangga] Added levels/phase2_check.gd (node in bernard_square.tscn, test-only, dormant unless asked: desktop `-- --check=phase2` / `--check=reload`, web `index.html?check=phase2` / `?check=reload`, read via JavaScriptBridge.eval("window.location.search")). It plays Bernard's job through the real systems: walk up, F to talk (intro), three 1 s exposures (raise, shutter, peek → Keep, F to hand over), then one 5 s exposure, and prints "PHASE2 …" lines; the reload mode reads the save back and deletes it.
- Results: [Rangga] **"Bernard the Bronze is playable start to finish, including failing and retrying": PASS** on desktop and in the debug web build (Chromium, pane visible).
  - Intro → job started, band 3–7 s, 3 plates; dialogue JSON loads in the web build (include_filter works).
  - Fail: three 1 s photos → UNHAPPY (too_dark, plus passersby_visible), plates 2 → 1 → retry line → refilled to 3.
  - Win: 5 s photo → HAPPY; Bernard 1.0, passersby 0.01–0.22 (web) / 0.00–0.23 (desktop).
  - Save: written after the win; desktop restart and web page reload both load Bernard satisfied with his album photo (open time 5.02 s). Web save persists in IndexedDB as the docs describe.
- Problems / fixes: [Rangga] First desktop run: a save left by an earlier test loaded Bernard as already satisfied (no intro, no hand-overs). The check now deletes the save and resets Bernard's state before playing, and deletes its save at the end.
- Open: [Rangga] index.pck is now 40.7 MB (all Quaternius imports exported); trim before release (Phase 5). Bernard's thin sketch lines fade at ~6 m.
- Next: [Rangga] Close Phase 2 on approval; create Phase 3a tasks.

## 2026-11-29 — T-213 Bernard's square + T-214 Bernard art
- Did: [Rangga] Team art: characters/bernard.png (world sprite; figure 2279 px, hat to feet) and art/portraits/bernard/idle-pose.png (portrait), both imported with mipmaps on; speakers.json bernard → portrait "idle". Added characters/walker.gd (passerby: walks back and forth on local X, stops now and then; pause 0.5–1.2 s, walk 3.5–7 s, start_offset so walkers aren't in step). Added levels/bernard_square.tscn: ground + collider, three Quaternius buildings behind, Bernard (client.tscn, bernard.tres, pixel_size 0.000768 = 1.75 m with hat, sprite_center_y 0.869), four crowd-sprite passersby (PhotoSubject id "passersby") on paths in front of, behind and beside him, player at z = 6 facing him. Main scene → levels/bernard_square.tscn (test_exposure.tscn and its automatic Phase 1 check stay as a test scene only).
- Tuning: [Rangga] 8 simulated exposures per length from the start spot (box raised). First pass (pauses 0.8–2 s every 2–5 s, rule passersby ≤ 0.2): 0/8 at every length; one of four walkers always stayed ~0.3–0.4 visible. Second pass (pauses 0.5–1.2 s every 3.5–7 s, rule ≤ 0.3): 1 s 0/8, 2 s 0/8, 3 s 2/8, 4–7 s 8/8; Bernard 1.00 throughout. Band 3–7 s kept.
- Decisions: [Rangga] bernard.tres passersby rule 0.2 → 0.3; walker pause defaults lowered. "Hold long enough (≥ 4 s) but not past 7 s" now emerges from the numbers, matching PRD Chapter 1's "Hold long enough to erase them".
- Notes: [Rangga] Bernard's sketch lines are thin (~0.3% of his height vs art/STYLE.md's ~1.2%); he reads well up close, faint at ~6 m. Thicker outer lines would help at distance. No pigeons yet (no art); passersby cover the rule.
- Next: [Rangga] T-215, Phase 2 done-check (win, fail, retry) in the web build.

## 2026-11-29 — T-212 SaveSystem
- Did: [Rangga] Added game/save_system.gd, autoload "SaveSystem" (registered after GameState and DialogueManager). Files: user://save/save.json (GameState.to_dict(), tab-indented) + user://save/album_<id>.png per album photo. Auto-save when a client is satisfied or the album changes, batched to one save per frame (request_save → call_deferred). Writes save.json.tmp then swaps it in. load_game() on start: restores GameState and reattaches album PNGs as textures; unreadable save → warning, fresh state, file left in place (not deleted). delete_save() for New Game. client.gd: a client already satisfied in GameState (loaded save) starts as done: no intro, F replays "happy".
- Docs checked (Godot 4.7 "File paths in Godot projects"): user:// is always writable, also in exports; on HTML5 it is a virtual filesystem in IndexedDB.
- Result: [Rangga] Three separate game runs: (1) satisfy Bernard with an orange test photo → 1 save, save.json + album_bernard.png written, no .tmp left; (2) new process → client bernard, satisfied, album photo loaded with the same pixel colour (0.8, 0.3, 0.1), open_time 4.5, scores kept; (3) corrupted save.json → JSON warning, starts with 0 satisfied / empty album, file kept; then cleaned up. Satisfied-from-save Bernard: started + satisfied, F plays "Magnificent...". Desktop save location: %APPDATA%/Godot/app_userdata/holdstillaminute/save.
- Not checked: [Rangga] Saving/reloading in the web build (IndexedDB) — do in T-215 by reloading the page.
- Next: [Rangga] T-213, Bernard's scene.

## 2026-11-29 — T-211 Album entry
- Did: [Rangga] ClientJob.quality(scores, open_time) = the client's own lowest visibility minus 0.01 × seconds away from the band's middle. client.gd: on a HAPPY hand-over, _store_in_album() writes GameState.set_album_entry(job.id, photo, rating, open_time, scores), replacing an existing entry only if the new photo's quality is higher.
- Decisions: [Rangga] Album = accepted (HAPPY) photos only. Since a satisfied client takes no more photos, "best" only matters when a job is played again (chapter select); clarity of the client counts most, exposure closeness breaks ties.
- Result: [Rangga] quality: 0.95 @5 s = 0.950, 0.85 @5 s = 0.850, 0.95 @3 s = 0.930. Bad photo → no album entry; accepted photo → entry with the same texture, GOOD, 5.0 s, scores; replay with a worse photo (0.82) → old entry kept; better (0.98) → replaced.
- Next: [Rangga] T-212, SaveSystem.

## 2026-11-29 — T-210 Fail and retry
- Did: [Rangga] client.gd `_check_failed()`: if the job is started and not satisfied, plates = 0, no photo pending in the box and no kept photo → play "retry", reset_plates(), signal job_restarted. Runs after every hand-over dialogue and when a photo is discarded (camera.photo_discarded, connected once per camera).
- Decisions: [Rangga] PRD section 4: running out restarts that client's job only, no game over. A kept or pending photo still counts as a chance, so no restart while one exists. Discard connection is CONNECT_DEFERRED: photo_discarded fires while the peek screen is still closing (and unpausing), so starting the retry dialogue right then would leave the pause state wrong.
- Result: [Rangga] A: three bad hand-overs → plates 2, 1, then retry + refill to 3 (restarts 1). B: two bad hand-overs, last plate discarded in peek → retry line plays ("Out of plates. Back to the workshop..."), plates back to 3, game unpaused afterwards. C: 0 plates but a kept photo → no restart.
- Note: [Rangga] The test scene's automatic Phase 1 photo (at 2 s) leaves a plate "in the box"; scripted tests now switch it off. Retire it with T-213.
- Next: [Rangga] T-211, album entry.

## 2026-11-29 — T-209 Hand-over
- Did: [Rangga] PhotoCamera.take_kept_photo() returns {photo, rating, open_time, scores} and clears the kept photo. characters/client.gd: once the job has started and the player holds a kept photo, the prompt reads "Hand over"; F → hand_over(): judge (ClientJob.judge on the photo's scores and open time) → HAPPY plays "happy", marks the client satisfied (client + GameState); FUNNY plays "funny"; UNHAPPY plays "unhappy_<first reason>" if written, else "unhappy". Signal photo_judged(verdict + photo) for the album (T-211). Without a photo F plays "hint" (or "happy" again once satisfied). A satisfied client no longer takes photos. Interactor now refreshes the hint text every physics frame so the prompt can change while looked at.
- Decisions: [Rangga] Every handed-over photo is used up, good or bad (it went to the client). Only the first reason picks the reaction line; others are in the verdict for later use.
- Result: [Rangga] Through F on Bernard: 1.5 s photo → UNHAPPY too_dark, "Is this a photograph of the night?..."; see-through (0.5) → FUNNY "Why am I see-through?!..."; passerby at 0.7 → UNHAPPY passersby_visible, "Who is THAT?..."; good → HAPPY, "Magnificent...", GameState satisfied. Photo cleared each time. After success: prompt "Talk" even with a new kept photo; F replays the happy line and keeps the photo.
- Next: [Rangga] T-210, fail and retry.

## 2026-11-29 — T-208 Request note card
- Did: [Rangga] New input action "note" = Tab (physical key, added via headless ProjectSettings; project.godot +5 lines). GameState gained current_job (ClientJob, not saved) and set_client(id, job); client.gd passes its job. Added player/note_card.gd (Player/Interactor/HUD/NoteCard): top-right paper card with the client's display name, request line (wrapped) and optional sketch, "Tab to hide" in its corner. Opens when a job starts; Tab toggles; closed → a small "[Tab] Note" chip. Hidden while the box is raised and when there's no job.
- Decisions: [Rangga] Toggle key Tab (PRD named none; question removed from TASK.md). Top-right so it doesn't collide with the test overlays or the bottom prompts; while raised the plate icons use that corner and the card is hidden anyway.
- Result: [Rangga] Test: no job → hidden; Bernard's job starts → open card with "Bernard the Bronze" + request; Tab → chip; Tab → card; raised → hidden; lowered → shown and still open. Screenshots readable at 1152×648.
- Next: [Rangga] T-209, hand-over.

## 2026-11-29 — No interaction while the box is raised
- Decisions: [Rangga] Team request after playtesting: talking with the hole vignette on felt wrong. player/interactor.gd skips the look-ray while PhotoCamera.raised: no target, no "[F] …" hint, F does nothing. Hand-over (T-209) will follow the same rule: lower the box to hand a photo over.
- Result: [Rangga] Test facing Bernard: lowered → "Talk"; raised → no target, no hint, F starts no dialogue; lowered again → "Talk".

## 2026-11-29 — T-207 Client NPC
- Did: [Rangga] Added characters/client.tscn + client.gd: Sprite3D (Y-billboard, alpha cut; texture, pixel_size 0.000789 and center height 0.849 as exports), PhotoSubject at 0.85 m (id set from job.id), Interactable (capsule 0.35 × 1.7 m). Export `job: ClientJob`. First F → intro dialogue (DialogueData), then start_job(player's PhotoCamera): GameState.set_client, camera band = job.band, max_plates = job.plates, reset_plates(); signal job_started. Later F → hint dialogue. Test scene: Bernard (bernard.tres, crowd placeholder sprite) at (-0.9, 0, 1.6); the temporary T key is removed.
- Problems / fixes: [Rangga] The "[F] Talk" hint stayed on screen during the dialogue (the game pauses, so the hint never updated). Interactor now clears the hint when F is used; it comes back on the next physics frame after the dialogue.
- Result: [Rangga] Test: looking at Bernard → "Talk", subject id bernard, still; F → 6-line intro; after it: started, GameState.current_client = bernard, camera band 2–6 → 3–7 s, plates 2/5 → 3/3; second F → 2-line hint (Gaston). Screenshot: Bernard sprite + dialogue, no stray hint.
- Note: [Rangga] The scene's automatic Phase 1 check still runs on start (raises the box, takes a photo, opens peek). Close the peek (Keep/Discard) before talking to Bernard by hand. Retire the auto run when Bernard's own scene arrives (T-213).
- Next: [Rangga] T-208, request note card.

## 2026-11-29 — T-206 Interaction (F)
- Did: [Rangga] Added game/interactable.gd (class_name Interactable, Area3D: prompt, enabled, interact(by) → signal interacted). Added player/interactor.gd + player/interact_hint.gd and wired them into player/player.tscn (Interactor node with its own HUD/Hint). Each physics frame a ray from the eye camera (reach 3 m, areas included, player body excluded) finds the Interactable in view; the hint draws "[F] <prompt>" just below the screen center (same key-cap look as the plate prompt). F ("interact") calls interact(player) and is marked handled. DialogueManager uses _input, so while a dialogue plays F advances it instead of interacting.
- Decisions: [Rangga] Interactables are Area3D so NPC sprites (no physics body) can be talked to; prompt text comes from the target (later "Hand over" when a kept photo is ready, T-209).
- Result: [Rangga] Test: target 2 m ahead → current "Talk", hint shown; F → interacted ×1; facing a target ~5.8 m away → none, no hint, F does nothing; disabled target → ignored. Screenshot: "[F] Talk" readable below center.
- Next: [Rangga] T-207, client NPC scene.

## 2026-11-29 — Fix: dialogue box stays a fixed size
- Problems / fixes: [Rangga] Reported: the box grew slightly downward when "F ▸" appeared (the label sat in the box's column, so showing it changed the column's height). "F ▸" now lives outside the column, pinned over the box's bottom-right corner. The text label also clips (clip_text) so an overlong line can't grow the box; keep lines to about 2 rows.
- Result: [Rangga] Box rect sampled every frame over Bernard's 6 intro lines plus a deliberately overlong line (typing, finished with "F ▸", advancing): 1 distinct rect (737×104 at 1152×648). Screenshot: "F ▸" inside the bottom-right corner.
- Also: [Rangga] Test-only T key in levels/test_exposure.gd plays Bernard's intro (removed when the client NPC lands in T-207).

## 2026-11-29 — T-205 Dialogue data + Bernard's lines
- Did: [Rangga] Format: data/dialogue/speakers.json (speaker id → display name + portraits by mood: gaston idle/hands_out/hands_crossed, vermillon palms_out, margot and bernard with no portraits yet) and one JSON per client: key → list of {speaker, mood (optional), text}. Added dialogue/dialogue_data.gd (class_name DialogueData, static): lines(file, key) → lines for DialogueManager.play() (name + portrait texture + text; unknown mood → speaker's first portrait; no portraits → none), first_lines(file, keys) for "most specific first" (e.g. ["unhappy_too_dark", "unhappy"]), has_key(); files cached; missing file / bad JSON → push_error, missing key → push_warning + []. Wrote data/dialogue/bernard.json: intro (6), hint (2), happy (2), unhappy (1), reason lines unhappy_too_dark / unhappy_washed_out / unhappy_passersby_visible / unhappy_bernard_missing, funny (3, "Why am I see-through?! I am BRONZE, not glass!"), retry (2). Web export preset: include_filter "*.json" so the data files are packed.
- Decisions: [Rangga] Reason keys match ClientJob.judge reasons, so hint lines follow what went wrong, with plain "unhappy" as the fallback. Lines are placeholder writing in the PRD's cozy/funny tone; edit freely in the JSON.
- Result: [Rangga] All six keys load (Gaston lines with portrait, Bernard without); too_dark picks its own line; an unwritten reason falls back to "unhappy"; a missing key warns and gives 0 lines; Bernard's intro plays in the dialogue box (screenshot: Gaston portrait + line 2).
- Not checked: [Rangga] JSON files inside the web build (include filter added; verify at T-215).
- Next: [Rangga] T-206, interaction (F).

## 2026-11-29 — Dialogue box revision
- Did: [Rangga] dialogue_manager.gd layout: the box is smaller (bottom center, 18–82% of the width, 80–96% of the height; name 22 px, text 19 px) and the portrait moved out of the box: large (14–40% of the width, 30–86% of the height), standing on the box's top-left with its feet tucked behind the box's top edge (portrait drawn first, box over it).
- Decisions: [Rangga] Team request: smaller box, portrait bigger and outside the box so the drawing reads clearly. Portrait folder renamed by the team to art/portraits/sir-vermillon (matches the PRD's "Vermillon"); no code referenced the old name.
- Result: [Rangga] Dialogue test still passes (typing, finish-then-advance, three lines, unpause, no shutter). Screenshots at 1152×648: Gaston and Sir Vermillon portraits large and clear above a compact box.

## 2026-11-29 — T-204 DialogueManager + dialogue box
- Did: [Rangga] Added dialogue/dialogue_manager.gd, autoload "DialogueManager" (CanvasLayer, layer 20, PROCESS_MODE_ALWAYS; UI built in code). `await DialogueManager.play(lines)`, each line {name, portrait (Texture2D, optional), text}. Bottom box (paper fill, ink border), portrait left, name + text right; text types at 45 letters/s with a blip every 2 letters (pitch 0.85–1.25); "F ▸" when a line is fully shown. F (interact) or left click: first press finishes the line, next press advances; the press is marked handled so it can't fire the shutter. Game paused while playing, restored after. Signals line_started(index), finished. Portrait imports (art/portraits/**) set to mipmaps on.
- Decisions: [Rangga] Custom system, not a plugin: PRD section 7 allows a small custom system, and a plugin would be a third-party download. Blip = a 35 ms 660 Hz tone generated into an AudioStreamWAV at startup (16-bit PCM; Godot 4.7 AudioStreamWAV docs: "can also be used to store dynamically-generated PCM"). It's a plain sample, so it plays in the web export's Sample audio mode, where procedural generators aren't supported. Replace with a recorded/CC0 blip in the audio pass.
- Result: [Rangga] Test with Gaston and Sir Vermillon portraits + a no-portrait line: playing → paused; after 0.33 s 19/48 letters shown, blip playing; first F finishes the line (48/48), next advances; line 2 types out alone; three lines started [0, 1, 2]; after the last F → finished, unpaused, shutter didn't fire. Screenshots: box, portrait, name, text and "F ▸" readable.
- Problems / fixes: [Rangga] Parse error (untyped `advance` from event.pressed) → typed as bool. Portraits looked grainy (large drawings shown small, no mipmaps) → mipmaps on.
- Notes: [Rangga] Portraits are full-body drawings, so they read small in the 150 px slot; consider bust crops or a bigger slot with the UI pass. Folder is art/portraits/sir-vermillion while the PRD spells "Vermillon"; pick one spelling for ids.
- Next: [Rangga] T-205, dialogue data format + Bernard's lines.

## 2026-11-29 — T-203 Job judging
- Did: [Rangga] ExposureScorer now scores each PhotoSubject separately (keyed by instance id); results() returns id → Array of visibilities, lowest first. Callers updated: peek debug readout lists all values per id; GameState album scores store the arrays (from_dict converts each to float). ClientJob.judge(scores, open_time) → {reaction: HAPPY / UNHAPPY / FUNNY, reasons}: band rating adds "too_dark" / "washed_out"; AT_LEAST rules use the lowest value (every subject with that id must be clear, e.g. both twins) and add "<id>_missing"; AT_MOST rules use the highest value (one clear passerby spoils it) and add "<id>_visible"; a subject absent from the scene counts as 0.
- Decisions: [Rangga] FUNNY = the client's own subject (rule on job.id) is a see-through ghost, visibility between 0.15 (GHOST_MIN) and its rule value: the PRD's "Why am I see-through?!" moment. It wins over other reasons. Below 0.15 the client is just missing (UNHAPPY). Reasons are plain keys for hint dialogue (T-205/T-209).
- Result: [Rangga] 8 judging cases all as expected (happy; too dark; washed out; one clear passerby; see-through → FUNNY; missing; no passersby in scene → HAPPY; Bernard absent → missing). Scene test: walker + a standing subject, both "passersby" → [0.0, 1.0] → UNHAPPY passersby_visible. GameState round trip with array scores OK.
- Next: [Rangga] T-204, DialogueManager + dialogue box.

## 2026-11-29 — T-202 ClientJob resource
- Did: [Rangga] Added jobs/job_rule.gd (class_name JobRule: subject_id, op AT_LEAST / AT_MOST, value 0..1, describe()) and jobs/client_job.gd (class_name ClientJob: id, display_name, request_text, sketch, rules: Array[JobRule], band: ExposureBand, plates, dialogue_file (JSON; keys intro/hint/happy/unhappy/funny/retry, format in T-205), finale_trick). Created jobs/bernard.tres with ResourceSaver (so the .tres format is Godot's own): rules bernard ≥ 0.80, passersby ≤ 0.20; band 3–7 s (longer than the default so the moving crowd can be erased; tune in T-213); 3 plates; dialogue res://data/dialogue/bernard.json; finale trick "Ask him to strike his statue pose".
- Result: [Rangga] Loaded back as ClientJob with every field intact; band rates 5 s GOOD, 2 s TOO_DARK.
- Found for T-203: ExposureScorer sums still time per id, so several subjects sharing one id (e.g. many "passersby") could score above 1. T-203 must score each subject separately and combine per id (e.g. worst case for AT_MOST, so one clear passerby fails the photo).
- Next: [Rangga] T-203, job judging.

## 2026-11-29 — T-201 GameState autoload
- Did: [Rangga] Added game/game_state.gd, registered as autoload "GameState" (project.godot [autoload] GameState="*res://game/game_state.gd", written via a headless ProjectSettings script; diff = that section only). Holds current_chapter, current_client, satisfied (set of client ids), unlocked_chapters, album (client id → photo, rating, open_time, scores), settings (exposure_mode hold/toggle, master/music/SFX volume, mouse_sensitivity). Methods: set_client, mark_satisfied, is_satisfied, satisfied_count, set_album_entry, unlock_chapter, reset. Signals: client_changed, client_satisfied, album_changed. to_dict()/from_dict() give JSON-safe data for SaveSystem (T-212); album photos are left out of the dict (saved as PNGs in T-212).
- Docs checked (Godot 4.7 "Singletons (Autoload)"): an enabled autoload is reachable by name from GDScript and its node is added to the root before other scenes.
- Decisions: [Rangga] "Best photo" choice is left to T-211; GameState only stores what it's given. Settings live here; applying them (volume, sensitivity) comes with the settings menu (Phase 4).
- Result: [Rangga] Runtime test: /root/GameState is the root's first child; a script using `GameState.set_client` compiles and works; mark_satisfied twice → one signal; unlock_chapter(1) → [0, 1]; to_dict → JSON → reset → from_dict restores client, satisfied, chapters, album rating/open_time/scores (photo null by design).
- Next: [Rangga] T-202, ClientJob resource.

## 2026-11-28 — Phase 1 closed → Phase 2 (Client loop) CURRENT
- Did: [Rangga] Phase 1 closed with team approval: all tasks T-101 to T-118 done; all four "Done when" checks pass (see T-118 entry). PLAN.md: Phase 1 done, Phase 2 CURRENT. TASK.md replaced with Phase 2 tasks T-201 to T-215 (Phase 1's list is recorded in the entries below).
- Decisions: [Rangga] Phase 2 order: data/state first (GameState, ClientJob, judging), then dialogue, interaction and client NPC, then the hand-over / fail / retry loop, album and save, then Bernard's scene. Album *screen* stays out (Phase 4, cut-list item 1); only the album data is in Phase 2.
- Open: [Rangga] note card toggle key (suggest Tab); 39 MB web pack carried to Phase 5.
- Next: [Rangga] Wait for approval of the Phase 2 tasks, then T-201.

## 2026-11-28 — T-117 Hands UI
- Did: [Rangga] Added camera/hands_ui.gd (HUD/Hands, drawn behind the other HUD layers) showing characters/hands-ui.png (team art; 1791×2537 canvas, transparent; drawn part x 284–1791, y 1127–2537). Only that region is drawn (draw_texture_rect_region), anchored to the bottom-right corner at 45% of the screen height; texture filter LINEAR_WITH_MIPMAPS and import mipmaps on so the large drawing stays smooth when shown small. PhotoCamera tweens hide_t 0 → 1 with the raise (hands slide below the screen while the hole closes) and back on lowering.
- Decisions: [Rangga] Hands answer the T-117 question: shown only while walking with the box lowered; never while aiming (view is from inside the box).
- Result: [Rangga] Test at 1152×648: lowered → hide_t 0, hands + box in the bottom-right corner, no overlap with the bottom-center peek prompt; raised → hide_t 1, no hands, hole view unchanged.
- Next: [Rangga] All Phase 1 tasks done; close Phase 1 on approval.

## 2026-11-28 — T-118 Phase 1 done-checks
- Did: [Rangga] levels/test_exposure.gd now runs the real photo flow on start (raise at 2 s, 3 s exposure through PhotoCamera while the walker walks, develop, score, open the peek screen) and prints one "PHASE 1 CHECK" line. Ran it on desktop (1152×648) and in a debug web export (--export-debug "Web", Chromium, local server, pane visible).
- Results: [Rangga] **All four checks PASS.**
  - Still prop sharp: table + plant crisp in the developed photo; plant visibility 1.00 (desktop and web).
  - Moving sprite ghost: walker is a faint smear right of the table; visibility 0.00 desktop / 0.04 web.
  - Exposure meter: 3.0 s → GOOD with the marker in the green zone; too dark / washed out verified earlier (T-109 values, T-112 screenshots).
  - Smooth in the web build: 57.7 FPS average during the exposure (desktop 60.0). Debug readout visible in the browser.
- Decisions: [Rangga] T-116 closed as a static placeholder sprite: no idle/walk frames (team decision; "crowd" is the fill-in for people).
- Problems / fixes: [Rangga] (1) Godot imported the exported PNGs inside build/web → added empty build/.gdignore and removed the stray .import files. (2) Web console: "WrongDocumentError ... not valid for pointer lock" from capturing the mouse at startup without a click; player.gd now skips the startup capture on web (first click captures). Desktop re-run passes; not yet re-checked in a new web export.
- Open: [Rangga] index.pck is 39 MB (Phase 0: 7 KB) because export_filter = all_resources packs every imported Quaternius model. Before release, export only used resources (or move unused packs out) to cut web load time. T-117 (hands) still open/blocked.

## 2026-11-28 — T-116 (part) New crowd sprite
- Did: [Rangga] characters/crowd.png replaced with a thicker-outline drawing (same 1791×2537 canvas; figure 2154 px tall, rows 191–2345; line ~21 px). Reimported (mipmaps still on). pixel_size 0.000795 → 0.000789 (1.7 / 2154) in levels/test_exposure.tscn and levels/test_billboard.tscn; sprite y stays 0.849 (feet on the ground).
- Result: [Rangga] Line is ~0.97% of the figure height (old: 0.47%). Rendered at 1280×720: outline clearly visible at ~6 m and still visible at ~10 m (old sprite lost it beyond ~2 m). Height matches the 1.7 m reference capsule.
- Still differs from art/STYLE.md (not blocking): canvas is 2154 px per 1.7 m instead of 512 px (bigger texture than needed), fill is pure white and ink pure black instead of #E7E7E7 / #2F2F2F, line 0.97% vs the sheet's 1.2%.
- Next: [Rangga] T-116 stays open for the idle (2) and walk (4) frames.

## 2026-11-28 — T-115 Debug readout
- Did: [Rangga] peek_screen.gd: `debug_readout` export (default OS.is_debug_build(): on in the editor and debug exports, off in release exports). When on, the peek screen's top left shows: open time, band, rating; brightness and wash; visibility per PhotoSubject id. open() takes the scores; PhotoCamera passes last_scores (pending photo) or kept_scores (kept photo).
- Problems / fixes: [Rangga] The "E Peek at the plate" prompt showed faintly through the peek backdrop; it now hides while peeking and shows again on close.
- Result: [Rangga] Test (editor = debug build): readout on; 2.5 s photo with the walker moving → "open 2.52 s band 2.0-6.0 s GOOD", "brightness 1.00 wash 0.00", plant 1.00, walker 0.01; readout off → hidden. Pending-plate flow test still passes.
- Note: [Rangga] Release web exports hide the readout. For the T-118 done-checks, export with --export-debug (or set debug_readout on) to see the numbers in the browser.
- Next: [Rangga] T-116, redraw the crowd sprite (art).

## 2026-11-28 — T-114 Scoring
- Did: [Rangga] Added scoring/exposure_scorer.gd (class_name ExposureScorer) as PhotoCamera/Scorer. While active, each physics frame, for every PhotoSubject: in frame = photo camera's is_position_in_frustum (so it matches the 16:9 photo exactly); blocked = a ray from the photo camera to the subject's center hits something (player body excluded; hitting the subject's own body doesn't count); still = PhotoSubject.is_still(). In frame + not blocked + still adds the frame's delta to that id's still time. results() → id → still_time / open_time (0 if never seen). begin() / resume() (for double exposure) / stop(). last_frame keeps the per-subject booleans for the debug readout (T-115). PhotoCamera starts/stops it with the shutter and stores last_scores (and kept_scores on Keep). Test scene: table got a cylinder collider; added a tall "Screen" panel (box + collider) that the walker passes behind.
- Docs checked (Godot 4.7 "Ray-casting"): get_world_3d().direct_space_state, PhysicsRayQueryParameters3D.create(from, to) + exclude (objects or RIDs), intersect_ray returns {} on no hit; space queries only safe in _physics_process.
- Decisions: [Rangga] One ray to the subject's center (shortcut comment in the code: upgrade to a few sample points if half-hidden subjects feel unfair). Occluders need colliders to block.
- Result: [Rangga] A still in the open → walker 1.0, plant 1.0; B walking → walker 0.01; C still behind the screen → walker 0.0 (in frame, still, blocked); D player facing away → both 0.0 (out of frame); E still for half then walking → walker 0.51; F real exposure via controls → last_scores plant 1.0, walker 1.0.
- Problems / fixes: [Rangga] The table is too short to block the walker's center from eye height (ray clears it at ~1.05 m), so a taller test occluder was added.
- Next: [Rangga] T-115, debug readout of scoring numbers.

## 2026-11-28 — T-113 PhotoSubject
- Did: [Rangga] Added scoring/photo_subject.gd (class_name PhotoSubject, Node3D): `id` (StringName, matches job rules later), joins group "photo_subjects", placed at the subject's visual center (T-114 raycasts aim there). Still/moving: auto mode measures speed from position each physics frame (still below 0.05 m/s); manual mode lets the owner set `still` for subjects that move in place (drummer, bobbing head). is_still() returns the right one. Test scene: "plant" subject on the table (y 0.75), "walker" subject on the crowd sprite.
- Decisions: [Rangga] Auto mode by default (works for walkers, props, pets on paths) with a manual switch for in-place motion, instead of making every character report state.
- Result: [Rangga] Test: group has plant + walker; walking → walker 1.20 m/s not still, plant 0.00 still; walker stopped → still; resumed → moving; manual mode follows `still` regardless of position.
- Next: [Rangga] T-114, scoring per physics frame.

## 2026-11-28 — Design change: must peek before the next photo
- Did: [Rangga] Removed the post-photo reveal (camera/photo_reveal.gd and its node deleted). After an exposure the plate is "in the box": has_pending is set when the shutter closes (not after develop's one-frame await, so no exposure can slip in), the shutter is blocked until Keep or Discard, and no plate is spent on a blocked press. Added camera/plate_prompt.gd (HUD/PlatePrompt): while pending, a steady "[E] Peek at the plate" prompt (paper key cap + label, bottom center); a blocked shutter press shows Gaston's line "The plate is still in the box, maybe I can take a look?" above it for 1.8 s, fading over 0.7 s. Text has an ink outline so it reads on any background. New signal plate_in_box. Guard: E is ignored in the one frame while the photo is still being copied out.
- Decisions: [Rangga] **Decision (team-approved):** the player must judge each photo (peek → Keep/Discard) before taking another; the peek screen is the only place the photo is shown. Replaces PRD section 4 step 3's "develop: the plate fades in slowly"; noted in PLAN.md. Closing the peek with E/Esc without deciding keeps the shutter blocked.
- Result: [Rangga] Test: photo → pending, prompt shown, plates 2; shutter again → no exposure, plates still 2, plate_in_box ×1, warning shown; warning fades by 2.5 s while the prompt stays; peek + Esc → still blocked; Keep → prompt gone; shutter works again (plates 1). Screenshot: warning and prompt readable over the scene.
- Problems / fixes: [Rangga] An edit merged the new signal's comment with the next line and hid `signal developed` (parse error); fixed.

## 2026-11-28 — T-112 Peek screen
- Did: [Rangga] Added camera/peek_screen.gd (HUD/Peek, with a Keep / Discard HBoxContainer). E ("peek") when not exposing opens it: dark backdrop, photo large on a paper card, exposure meter (three zones scaled 0 → max_time + wash_span: dark brown "too dark", green "good", paper "washed out"; white marker + "x.x s" at the open time; the current rating's label highlighted), Keep / Discard. While open: tree paused (Peek runs WHEN_PAUSED), mouse visible; closing restores the previous mouse mode. E or Esc closes without deciding (photo stays pending). photo_camera.gd: has_pending, kept_photo / kept_rating / kept_open_time, signals photo_kept and photo_discarded; peek() opens the pending photo with buttons, else the kept photo without buttons; opening stops the reveal card.
- Decisions: [Rangga] No client satisfaction on this screen (PRD section 5). Discard never refunds the plate (PRD section 4). A new exposure replaces an undecided pending photo. Pausing during peek so the player can't walk with the mouse freed. Colors from the art/STYLE.md palette.
- Result: [Rangga] Test: E with no photo → nothing; after a 2.5 s photo → open, buttons, paused, mouse visible, reveal hidden; Esc → closed, unpaused, still pending, mouse captured; Keep → kept 1, not pending; E again → kept photo shown without buttons; 0.7 s photo → meter at "too dark"; Discard → discarded 1, kept photo unchanged, plates 1. Screenshots match.
- Not done: [Rangga] Keep/Discard use Godot's default button theme; restyle to line art with the UI pass.
- Next: [Rangga] T-113, PhotoSubject node.

## 2026-11-28 — T-111 Develop: save + reveal
- Did: [Rangga] photo_camera.gd develop(): after the Developer renders, the photo is copied out with ImageTexture.create_from_image(get_image()) (one GPU readback per photo) into last_photo, plus last_open_time. Signal is now developed(photo: ImageTexture, rating, open_time). Added camera/photo_reveal.gd (HUD/Reveal): a centered photo card (half screen width, 16:9, warm paper border, ink outline) appears in 0.3 s as blank paper, the image emerges over 2.5 s (sine ease-in: slow start), holds 1.5 s, fades out in 0.4 s. Ignores the mouse and doesn't block play.
- Decisions: [Rangga] The copy makes each photo independent of the next exposure (needed for Keep/Discard and the Album). Timings are exports for tuning.
- Result: [Rangga] Test: 2.5 s exposure → developed(ImageTexture 640×360, GOOD, 2.52); t+0.75 s card shown, develop_t 0.04; t+3.3 s develop_t 1.00; t+5.3 s hidden. Second (dark) exposure: first photo mean 0.630 before and after, second 0.070, different objects. Screenshots: blank plate with a faint table, then the full old photo with the walker's ghost.
- Next: [Rangga] T-112, peek screen (E).

## 2026-11-28 — T-110 Old-photo shader
- Did: [Rangga] Extended shaders/photo.gdshader (the develop pass): exposure (T-109) → grayscale (luma 0.299/0.587/0.114) → contrast 1.1 → overexposure wash → per-texel grain (hash, amount 0.07) → round vignette (aspect-corrected for 16:9; starts at 0.45 from center, strength 0.45) → warm tint (1.0, 0.94, 0.84) multiplied onto the gray; alpha 1. All looks are shader uniforms with hint_range for tuning. photo_camera.gd sets a random `seed` per develop so every photo has its own grain.
- Decisions: [Rangga] Grain is fixed per photo (the plate develops once), not animated. Tint is applied last, so washed-out plates fade to warm paper, not pure white.
- Result: [Rangga] Same plate at 1/4/8/14 s → mean luminance 0.294 / 0.629 / 0.729 / 0.828 (order kept); samples warm gray (r > g > b); corners darker than center. Images: 4 s reads as an old photograph with the walker's ghost; 14 s is warm paper with a trace of the table.
- Next: [Rangga] T-111, develop: save the image and slow fade-in reveal.

## 2026-11-28 — T-109 Exposure band
- Did: [Rangga] Added camera/exposure_band.gd (class_name ExposureBand, Resource): min_time 2.0 s, max_time 6.0 s, wash_span 4.0 s; rate() → TOO_DARK / GOOD / WASHED_OUT; brightness() = open_time / min_time (capped at 1); wash() = 0 inside the band, rising to 1 over wash_span past max_time. Added shaders/photo.gdshader (develop pass: rgb × brightness, then mix toward white by wash × 0.92 so a ruined plate keeps a faint trace; alpha forced to 1). PhotoCamera got a Developer SubViewport (640×360, renders once per develop via UPDATE_ONCE) showing the accumulator through that shader; `band` export (defaults to 2–6 s), develop(open_time) runs after each exposure, last_rating, signal developed(rating, open_time). Test scene's right preview now shows the developed photo.
- Decisions: [Rangga] Exposure is judged from open time only (PRD "Exposure = total open time compared to the job's ideal range"), not from pixels. Default band 2–6 s (PRD example) until client jobs set their own in Phase 2. Linear darkening below the band so "half the time = half as bright" is easy to read.
- Result: [Rangga] Band table: 0.5 s → TOO_DARK 0.25; 2/4/6 s → GOOD; 8 s → WASHED_OUT wash 0.5; 10 s+ → wash 1. Same plate developed at 1/4/8/14 s → mean luminance 0.362 / 0.724 / 0.850 / 0.979, alpha 1.00. Real 1 s exposure through the controls → developed(TOO_DARK, 1.0). Images: 1 s dim, 8 s faded; walker ghost visible in both.
- Next: [Rangga] T-110, old-photo shader (into shaders/photo.gdshader).

## 2026-11-28 — Fix: visible "out of plates" cue
- Problems / fixes: [Rangga] Reported: pressing the shutter with no plates showed nothing (T-108 only emitted the out_of_plates signal). Now the plate icons flash brick red (#A34A3B, art/STYLE.md palette) and fade back over 0.5 s (viewfinder.empty_flash, tweened by photo_camera.gd). The signal stays for a later Margot line or sound.
- Result: [Rangga] Test: 4th press → no exposure, signal ×1, flash 0.87 right after, 0.0 after 0.7 s; screenshot shows three red plate icons.

## 2026-11-28 — T-108 Hold to expose
- Did: [Rangga] PhotoCamera now owns the renderer: PhotoView and Accumulator moved into camera/photo_camera.tscn (PhotoView.source_camera set from view_camera in _ready); test scene previews point at Player/PhotoCamera/*. Hold "shutter" (left click) while raised → spends a plate and opens the accumulator; release → closes it. Lowering the box mid-exposure ends it. No plate → no exposure, emits out_of_plates. New signals: exposure_started, exposure_finished(open_time), out_of_plates. Open time comes from Accumulator.open_time. Ticking dial (bottom right, paper on black) while open: one turn per second in 4 discrete ticks. test_exposure.gd: manual exposure removed (the real controls handle it); info line shows plates.
- Decisions: [Rangga] The dial only shows time passing, not a target: the "too dark / good / washed out" judgment stays on the peek screen (PRD 5: satisfaction is revealed later), and T-109 sets the band. Shutter ignored while the mouse is free or the box is lowered.
- Result: [Rangga] Automated test: shutter while lowered → nothing, plates 3; hold 1.5 s raised → exposing, plates 2, open_time 1.50; release → exposure_finished(1.52); 3 exposures → plates 0; 4th press → no exposure, out_of_plates ×1; lowering mid-exposure → closed, exposure_finished fired. Auto exposure test still runs (180 frames, 60 FPS).
- Next: [Rangga] T-109, exposure band.

## 2026-11-28 — Slight zoom while raised
- Did: [Rangga] camera/photo_camera.gd: new exports view_camera (set to Player/Head/Camera3D in player.tscn) and raised_fov_scale = 0.87. Raising tweens the eye camera's FOV 75° → 65.25° in parallel with the hole closing (0.2 s); lowering tweens it back.
- Decisions: [Rangga] Looking from inside the box sits a little further back, so the view narrows slightly (team request). The photo camera copies the eye camera's FOV every frame, so **the photo zooms the same amount**: what's in the hole is what's photographed (center), and the 16:9 photo still shows a bit beyond the hole at the sides.
- Result: [Rangga] Test: raised → eye FOV 65.25, photo FOV 65.25; lowered → 75.0. Raise/lower/plates checks unchanged. Screenshot: subjects slightly larger.
- Next: [Rangga] T-108, hold left click to expose.

## 2026-11-28 — Decision: photo stays 16:9
- Decisions: [Rangga] **The developed photo stays the full 16:9 frame**, not circular, even though the aiming view is a round hole.
- Consequence: things just outside the hole (left/right edges) still end up in the photo. Watch for this in playtests; scoring (T-114) checks the photo frame, not the hole, so a subject outside the hole can still count as "in frame".
- Next: [Rangga] T-108, hold left click to expose.

## 2026-11-28 — Design change: view from inside the box
- Did: [Rangga] Rewrote camera/viewfinder.gd. Removed the placeholder hands/box and the edge vignette. Raising the camera now shows pure black with a round hole in the center (radial GradientTexture2D drawn in a centered square so it stays circular on any window shape; diameter 92% of screen height; outer 18% of the radius fades clear → black). On raise, the hole closes in from beyond the screen diagonal while fading in (ease on raise_t); lowering reverses it. Plate icons stay top right, drawn on the black.
- Decisions: [Rangga] **Decision (team-approved): the player looks from inside the pinhole box**, so no hands while aiming and everything outside the hole is black. Replaces "viewfinder frame" and "hands holding the box" in PRD sections 4 and 5; noted in PLAN.md.
- Result: [Rangga] Raise/lower/plates test passes unchanged; screenshot shows a round soft hole with pure black around it and readable plate icons.
- Open (TASK.md questions): (1) T-117 hands: show them only while walking with the camera lowered, or cut? (2) The photo still captures the full 16:9 view while the player sees a circle; suggest making the developed photo circular in T-110 so it matches.
- Next: [Rangga] T-108, hold left click to expose.

## 2026-11-28 — Design change: vignette instead of viewfinder
- Did: [Rangga] Removed the corner brackets and center mark from camera/viewfinder.gd. Raising the camera now fades in a radial vignette (GradientTexture2D, FILL_RADIAL, clear to 55% radius, ink #2F2F2F at 0.75 alpha at the edge), alpha tied to raise_t. Plate icons moved to the top-right corner, paper-filled (left) / faded (used) with ink outline so they read on the dark corner.
- Decisions: [Rangga] **Decision (team-approved): a pinhole box has no viewfinder**, so the brackets/crosshair felt modern and off-theme. The photo is exactly the on-screen view, so no frame is needed to show what gets captured. Replaces "viewfinder frame" in PRD sections 4 and 5; noted in PLAN.md. Removing the brackets also removes the 16:9-only bracket shortcut from T-107.
- Idea parked (not scheduled): an upside-down "ground glass" preview, historically accurate but likely confusing.
- Result: [Rangga] Raise/lower/plates test passes unchanged; screenshot shows vignette, hands and plate icons.
- Next: [Rangga] T-108, hold left click to expose.

## 2026-11-28 — T-107 PhotoCamera raise/lower + viewfinder
- Did: [Rangga] Added camera/photo_camera.tscn/.gd (child of Player) and camera/viewfinder.gd. Right click ("camera_raise") toggles raised; the viewfinder (CanvasLayer HUD) shows and the hands slide in over 0.2 s (tween on raise_t), and slide out then hide when lowered. Signals: raised_changed, plates_changed. Plates: max_plates 3, use_plate() spends one and returns false when empty, reset_plates() refills. Viewfinder is drawn in code: corner brackets, center mark, placeholder hands + box edge (paper fill, ink outline, 4 px at 1080p per art/STYLE.md), plate icons top right (filled = left, outline = used).
- Decisions: [Rangga] Right click is ignored while the mouse is free, so that click only recaptures the mouse (T-106). Placeholder hands are drawn shapes until T-117.
- Result: [Rangga] Automated test: RMB → raised, visible, raise_t 1.0; RMB again → lowered, hidden, raise_t 0.0; use_plate ×4 → true, true, true, false, plates 0; reset → 3; RMB with mouse free → not raised, mouse recaptured. Screenshots: frame, hands and plate icons render correctly at 960×540.
- Problems / fixes: [Rangga] GDScript couldn't infer types from loops over plain arrays (`for side in [-1, 1]`) → typed loop variables. A failed script left the test running until timeout; test runs now use --quit-after. Known limit (shortcut comment in viewfinder.gd): brackets mark the window edges, which only equal the 16:9 photo's edges on 16:9 windows.
- Next: [Rangga] T-108, hold left click to expose.

## 2026-11-28 — T-106 First-person controller
- Did: [Rangga] Added player/player.tscn + player.gd: CharacterBody3D, capsule 0.3 × 1.7 m, Head at 1.6 m with Camera3D. WASD via Input.get_vector on the T-105 actions, walk_speed 2.5 m/s, gravity via get_gravity(), move_and_slide(). Mouse look: yaw on the body, pitch on Head, clamped ±85°, mouse_sensitivity 0.002 rad/px (export, for the Phase 4 setting). Mouse captured on start and on any click while free (that click is marked handled so it can't fire the shutter); "pause" (Esc) frees it. Test scene: fixed camera replaced by Player at z = 4; Ground got a StaticBody3D + WorldBoundaryShape3D; PhotoView now follows Player/Head/Camera3D.
- Decisions: [Rangga] Mouse look uses `screen_relative`, not `relative`. Godot 4.7 InputEventMouseMotion docs: relative is scaled by the stretch mode, so look speed would change with window size; screen_relative is recommended for captured-mouse aiming. Capture-on-click because browsers only allow pointer lock after a user gesture.
- Result: [Rangga] Automated test: forward 1 s → 2.50 m; strafe 0.5 s → 1.25 m; stays on the floor (y = 0); 100 px mouse → −11.459° (expected −11.459°); pitch clamps at 85°; Esc → mouse visible; click → captured; photo camera matches the player camera every rendered frame.
- Problems / fixes: [Rangga] First run turned 20% too fast (−13.75°): `relative` scaled by 1152/960 (default size vs test window) → switched to screen_relative. A "photo camera lags" reading was a test artifact (SceneTree.process_frame fires before nodes' _process).
- Not checked: [Rangga] Real mouse/keyboard by hand, and pointer lock in the web build (do in T-118 or with T-107).
- Next: [Rangga] T-107, PhotoCamera raise/lower and viewfinder.

## 2026-11-28 — T-105 Input map
- Did: [Rangga] Added 9 input actions to project.godot ([input]) via a headless ProjectSettings script: move_forward (W), move_back (S), move_left (A), move_right (D), camera_raise (right mouse), shutter (left mouse), peek (E), interact (F), pause (Esc). Mouse look needs no action (read mouse motion directly in T-106). levels/test_exposure.gd now uses the "shutter" action instead of the raw left button.
- Decisions: [Rangga] Keys use `physical_keycode` (Godot 4.7 InputEventKey docs: "meant for game input, such as WASD movement"), so WASD stays in the same place on AZERTY/other layouts. Action names follow PRD section 4 controls.
- Result: [Rangga] Runtime check: every key/button triggers its action (all 9 true), W does not trigger "shutter". project.godot diff = 48 added lines only. Test scene still runs (180 frames, 60 FPS, no errors).
- Problems / fixes: [Rangga] The Godot editor was open while project.godot was written from outside: reload the project in the editor (Project → Reload Current Project) before saving there, or the editor may overwrite the new [input] section.
- Next: [Rangga] T-106, first-person controller.

## 2026-11-28 — T-104 Exposure spike in the web build
- Did: [Rangga] Added levels/test_exposure.gd (test-only): waits 2 s, runs a 3 s exposure, prints an "EXPOSURE TEST" line (frames, open time, avg FPS, buffer format, mean luminance); on-screen FPS line; hold left mouse for manual exposures after. Exported to web and ran it in Chromium (local server).
- Result: [Rangga] **PASS.** Web: 180 frames in 3.00 s = 60 FPS (browser frame cap), buffer format 11 (RGBAH, so use_hdr_2d works in WebGL 2 / Compatibility), mean luminance 0.704 vs desktop 0.702, ghost visible in the plate preview, no errors. Desktop: 60 FPS, 0.702.
- Decisions: [Rangga] Keep 640×360 and accumulate every frame; no fallback needed. Main scene set to levels/test_exposure.tscn for Phase 1 (web build opens straight into the test; boot.tscn kept).
- Problems / fixes: [Rangga] First web run gave 9 FPS because the browser pane was hidden (hidden tabs are throttled); rerun with the pane visible. Only tested on this machine in Chromium; 60 FPS is the cap, so headroom on weaker hardware is unknown; recheck in Firefox and a low-end laptop at the Phase 1 done-check (T-118).
- Next: [Rangga] T-105, input map.

## 2026-11-28 — T-103 Accumulation buffer
- Did: [Rangga] Added camera/exposure_accumulator.tscn/.gd and shaders/accumulate.gdshader. A 2D SubViewport (never clears, use_hdr_2d, transparent_bg) draws the PhotoView texture each frame with weight 1/n via a premultiplied-alpha shader: A_n = A_{n-1}·(n−1)/n + F_n/n. API: open_shutter() (new plate), resume() (keep adding, for double exposure later), close_shutter(); exposes frame_count and open_time. Viewport only updates while the shutter is open, so the plate holds when closed.
- Decisions: [Rangga] **Picked "never-clear viewport"; ping-pong not needed.** The accumulator is a 2D pass (a flat TextureRect of the 3D photo), so render_target_clear_mode = Never is used as the docs intend (2D). use_hdr_2d (RGBA16, per Viewport docs) keeps tiny 1/n contributions from being lost to 8-bit rounding.
- Result: [Rangga] Precision: still scene, 360 frames → mean luminance 0.7016 vs single frame 0.7057, max pixel diff 2/255. Ghosting: walker moving, 3.0 s (179 frames) → walker is a faint smear, table and plant stay sharp. Walker standing still → sharp.
- Problems / fixes: [Rangga] (1) Plain alpha blending at 1/n also averaged alpha → saved image fully transparent; fixed with `render_mode blend_premul_alpha` (alpha stays ~1). (2) Alpha was still 0 until transparent_bg = true on the accumulator (an opaque viewport didn't keep its alpha channel). Alpha now ≈0.99; the photo shader (T-110) will force it to 1. (3) Image.linear_to_srgb only works on 8-bit images; not needed: accumulator values match the source directly.
- Next: [Rangga] T-104, check the spike in the web build (HDR 2D in the browser is the main unknown).

## 2026-11-28 — T-102 Photo camera SubViewport
- Did: [Rangga] Created branch feature/exposure-spike. Added camera/photo_view.tscn + photo_view.gd: a 640×360 SubViewport (render_target_update_mode = 4, UPDATE_ALWAYS) with a PhotoCamera that copies the source camera's global transform, fov, near and far every frame (process_priority = 100 so it runs after movement). Added it to levels/test_exposure.tscn with a test-only corner preview (levels/test_preview.gd).
- Docs checked (Godot 4.7 SubViewport / Viewport): a SubViewport with no world_3d set uses its parent's World3D (find_world_3d searches ancestors), so it renders the same scene. get_texture() must be read after RenderingServer.frame_post_draw. render_target_clear_mode is documented as "intended for 2D usage".
- Result: [Rangga] Photo image is 640×360; framing matches the main view; after moving and turning the main camera, the photo camera follows (transforms equal, fov 75/75). No errors.
- Decisions: [Rangga] Because clear mode is 2D-only per the docs, T-103 should expect the "never-clear viewport" method to fail for 3D and try ping-pong accumulation as the main option.
- Next: [Rangga] T-103, accumulation buffer.

## 2026-11-28 — T-101 Exposure test scene
- Did: [Rangga] Built levels/test_exposure.tscn: ground, still prop (Table_RoundSmall + Houseplant_1 on top, like the opening's vase), a crowd sprite walking back and forth behind it (characters/test_walker.gd: ±3 m at 1.2 m/s, flips to face its direction), sun, environment, fixed camera at eye height (1.6 m), 4 m away.
- Result: [Rangga] Ran it and captured two frames 1.5 s apart: walker moved 1.8 m (matches 1.2 m/s), prop unchanged, walker correctly hidden behind the table. No errors.
- Decisions: [Rangga] InteriornFurniture pack imports too large (Chair_1 1.77 m, Table_RoundSmall 1.15 m tall). Set nodes/root_scale = 0.6 on Table_RoundSmall and Houseplant_1 only (table now 0.69 m, plant 0.43 m). Rest of the pack still at 1.0: check 2 more and apply pack-wide before using other furniture.
- Problems / fixes: [Rangga] Work happened on main; per PLAN, Phase 1 work should go on a feature branch (e.g. feature/exposure-spike) before committing.
- Next: [Rangga] T-102, SubViewport second camera.

## 2026-11-28 — Phase 1 tasks created
- Did: [Rangga] Replaced TASK.md with Phase 1 (Core camera) tasks T-101 to T-118. Phase 0's task list is recorded in the entries below.
- Decisions: [Rangga] Exposure-renderer spike first (T-101 to T-104), as PRD section 7 says. Exposure-mode setting (hold vs click) left to Phase 4 settings. Owners default to Rangga until reassigned.
- Next: [Rangga] Wait for approval, then T-101.

## 2026-11-28 — T-014 Phase 0 done-checks → Phase 0 closed
- Did: [Rangga] Ran the Phase 0 "Done when" checks.
  - **Empty web build runs in a browser: PASS.** Locally (T-005) and on itch.io, private (T-009, Asher): the boot label shows; console shows "OpenGL ES 3.0 (WebGL 2.0 …) - Compatibility" and "single-threaded, no GDExtension support".
  - **One Quaternius prop and one test sprite display correctly: PASS.** House1.fbx at import scale 2.5 (T-010, levels/test_import.tscn); crowd.png as a Y-billboard Sprite3D at 1.7 m (T-012, levels/test_billboard.tscn).
- Decisions: [Rangga] Phase 0 closed. CURRENT moved to Phase 1 (Core camera) in PLAN.md. T-011 (Kenney) skipped: no Kenney assets.
- Problems / fixes: [Rangga] Carried into Phase 1: crowd.png must be redrawn to art/STYLE.md (outline vanishes past ~2 m); skin tones not defined; first-person hands not drawn yet (placeholder OK for Phase 1).
- Next: [Rangga] Create Phase 1 tasks in TASK.md after team approval.

## 2026-11-28 — T-007 / T-008 done
- Did: [Rangga] Confirmed Godot 4.7.2.stable on every team machine (T-007). Created the git repo, pushed to the shared remote, team agreed on branch-per-feature with a daily merge (T-008).
- Decisions: [Rangga] None new.
- Problems / fixes: [Rangga] None reported.
- Next: [Rangga] T-014, Phase 0 done-checks. T-009 (itch.io upload, Asher) still open.

## 2026-11-28 — T-013 Line-art style sheet
- Did: [Rangga] Wrote art/STYLE.md: line rules, world-sprite scale, screen-space art sizes, palette, file checklist.
- Decisions: [Rangga] World sprites: 512 px = 1.7 m, 6 px line, one `pixel_size` = 0.00332 for every character (follows from T-012: line must stay ≥ 1.5 px on a 1080p screen to ~10 m at Godot's default 75° FOV). Hands/portraits/UI: drawn at 2×, 8 px line (4 px on screen). Ink `#2F2F2F`, no pure white (use `#E7E7E7`), since unshaded sprites look brighter than the lit world.
- Decisions: [Rangga] Palette = 14 colors sampled from the most used Quaternius material colors in levels/assets (headless script over all imported FBX), so 2D matches 3D (PRD section 6).
- Problems / fixes: [Rangga] characters/crowd.png doesn't follow the sheet yet (2138 px tall, ~10 px line, pure white fill); redraw it before Phase 1 sprite work. Skin tones still to be added.
- Next: [Rangga] T-014, Phase 0 done-checks.

## 2026-11-28 — T-012 Billboard test (crowd sprite)
- Did: [Rangga] Built levels/test_billboard.tscn: three Sprite3D "crowd" figures (characters/crowd.png), House1, a 1.7 m reference capsule. Rendered from front, side (90°), high angle and close-up.
- Settings (checked in Godot 4.7 SpriteBase3D docs): `billboard = 2` (BaseMaterial3D.BILLBOARD_FIXED_Y: turns to face the camera but stays upright), `alpha_cut = 1` (ALPHA_CUT_DISCARD: no transparency sorting issues between overlapping sprites), `pixel_size = 0.000795` (figure is 2138 px tall in the PNG → 1.7 m), sprite y = 0.849 so the feet touch the ground. Texture import: mipmaps/generate = true.
- Result: [Rangga] Billboarding works from every angle, stays upright from above, matches 1.7 m, and is correctly hidden behind 3D geometry (porch railing).
- Problems / fixes: [Rangga] **The outline disappears beyond ~2 m.** The PNG is 1791×2537 with a ~10 px line; on screen the figure is ~100 px tall, so the line shrinks below 1 px. Mipmaps help a little, not enough. Fix is in the art, not the engine: draw lines ~3× thicker, or export sprites smaller (e.g. ~512 px tall) with the line kept ~4–6 px at that size. Sprites are unshaded (default), so they read pure white next to the lit house; revisit with the shared palette (T-013).
- Next: [Rangga] T-013, line-art style sheet (line weight from this result).

## 2026-11-28 — CREDITS.md format
- Did: [Rangga] Replaced the per-pack lines with one "3D models: Quaternius (CC0)" credit.
- Decisions: [Rangga] All 3D models come from several Quaternius packs (all CC0, credit optional), so one creator-level credit covers them.
- Next: [Rangga] T-012, art style test sprite.

## 2026-11-28 — T-011 skipped
- Did: [Rangga] Skipped the Kenney test import. levels/assets has only Quaternius packs (Buildings, Foods, InteriornFurniture, TreesnNature).
- Decisions: [Rangga] Kenney is a backup source (PRD section 6); if a Kenney model is added later, test its import scale first, the same way as T-010.
- Problems / fixes: [Rangga] CREDITS.md listed Kenney Nature Kit but no Kenney asset is in the project; removed that line.
- Next: [Rangga] T-012, art style test sprite.

## 2026-11-28 — T-010 Quaternius test import
- Did: [Rangga] Test model: House1.fbx (Quaternius Simple Building Pack, levels/assets/Buildings/.../FBX/). FBX imported by Godot's built-in FBX importer with no errors. Measured mesh bounds headless, then rendered levels/test_import.tscn (house + 1.7 m capsule as a person marker + ground) to check by eye.
- Result: [Rangga] At import scale 1.0 the two-storey house is 2.6 × 3.2 × 3.9 m; the 1.7 m marker reaches the eaves (too small). At **nodes/root_scale = 2.5** it is 6.4 × 7.9 × 9.7 m and the marker is door height. Set in House1.fbx.import (Import dock → Root Scale).
- Decisions: [Rangga] Scale 2.5 for this pack's buildings, pending a check on 1–2 more buildings before applying it to the rest. levels/test_import.tscn kept as the scale-reference scene.
- Problems / fixes: [Rangga] Quaternius Foods pack (Apple.fbx) imports at ~0.8 m wide at scale 1.0, so it will need about 0.1; it is not listed in CREDITS.md yet.
- Next: [Rangga] T-011, Kenney prop test import.

## 2026-11-28 — T-010 follow-up: building scale check
- Did: [Rangga] Measured 4 more buildings at scale 1.0 from both Buildings folders: Building4 (5.5 m tall, 4 storeys), Building1_Small (4.7 m, 3 storeys), 1Story_Mat (1.7 m), 2Story_Mat (2.7 m). Lined them up in levels/test_import.tscn with 1.7 m markers.
- Result: [Rangga] All were too small by the same factor (~2.4–2.5 for ~3–3.5 m per storey). Set **nodes/root_scale = 2.5 on all 35 building .fbx.import files** in levels/assets/Buildings (both folders) and reimported headless. Re-render: every marker fits its door.
- Decisions: [Rangga] One import scale (2.5) for all Quaternius buildings.
- Problems / fixes: [Rangga] Folder FBX-20261128T120858Z (the *_Mat buildings) has a different style from Simple Building Pack; confirm which Quaternius pack it is and add it to CREDITS.md. Editor was open during the reimport: Reimport in the editor if anything still looks small.

## 2026-11-27 23:50 — TASK.md owners
- Did: [Rangga] Reassigned Phase 0 owners: T-007, T-008, T-010 to T-014 → Rangga; T-009 (itch.io upload) → Asher.
- Decisions: [Rangga] Owners confirmed by the team lead; removed the "owner mapping assumed" question from TASK.md.
- Problems / fixes: [Rangga] None.
- Next: [Rangga] T-007, confirm Godot 4.7.2.stable on every team machine.

## 2026-11-27 23:45 — T-006 CREDITS.md
- Did: [Rangga] Added an empty CREDITS.md (title only) in the repo root.
- Decisions: [Rangga] Entries get added as each asset comes in (PRD section 6); it feeds the in-game credits and the itch.io page.
- Problems / fixes: [Rangga] None.
- Next: [Rangga] Today's setup tasks are done. Remaining Phase 0: T-007 to T-013 (team), then T-014 done-checks (Larry).

## 2026-11-27 23:40 — T-004 / T-005 Web export
- Did: [Rangga] Set the project renderer to Compatibility, added an empty main scene (levels/boot.tscn: one Label), added a "Web" export preset (export_presets.cfg → build/web/index.html), exported headless with Godot 4.7.2 (`--headless --export-release "Web"`, exit 0), served build/web on a local server and opened it in a browser.
- Decisions: [Rangga] **Renderer = Compatibility** (`rendering/renderer/rendering_method="gl_compatibility"`) for the whole project, not only web. Source: Godot 4.7 docs "Exporting for the Web": web targets WebGL 2.0 only, via Compatibility; Forward+/Mobile are not supported on web. Developing in Compatibility from day 1 so effects don't break late (PRD section 7).
- Decisions: [Rangga] Web preset uses single-threaded export (`variant/thread_support=false`), the docs' default and preferred option; works on itch.io without cross-origin isolation headers.
- Decisions: [Rangga] Added .claude/launch.json ("web-build": python http.server on port 8060 serving build/web) for local web testing.
- Result: [Rangga] Build loads; browser console: "OpenGL ES 3.0 (WebGL 2.0) - Compatibility", "single-threaded", no errors. Label renders.
- Problems / fixes: [Rangga] Export templates were not installed and the editor was open; Rangga installed templates 4.7.2 and closed the editor first.
- Next: [Rangga] T-006, CREDITS.md. itch.io upload is T-009 (Salman).

## 2026-11-27 23:06 — T-003 PLAN / TASK / LOG
- Did: [Rangga] Created PLAN.md (phases 0–5 from PRD section 8, Phase 0 CURRENT), TASK.md (Phase 0 tasks with owners) and LOG.md.
- Decisions: [Rangga] Pinned Godot 4.7.2.stable in PLAN.md (the installed version). Owner-to-role mapping in TASK.md is provisional until the team confirms.
- Problems / fixes: [Rangga] LOG.md did not exist during T-001 and T-002; their entries below were added now.
- Next: [Rangga] T-004, web export renderer and empty-scene HTML5 export.

## 2026-11-27 23:00 — T-002 .gitignore
- Did: [Rangga] Kept Godot's generated .gitignore (.godot/, /android/) and added *.translation, /build/ and OS files.
- Decisions: [Rangga] Ignore list follows the Godot 4.7 docs, "Version control systems": .godot/ and *.translation. export_presets.cfg stays committed (docs: 4.1+ keeps credentials out of it). Exports go to /build/, which is ignored.
- Problems / fixes: [Rangga] Folder is not a git repo yet, so ignore rules are untested (see T-008).
- Next: [Rangga] T-003.

## 2026-11-27 22:55 — T-001 Project and folders
- Did: [Rangga] Confirmed the Godot 4.7.2 project (project.godot) is valid via the Godot MCP. Created camera/, shaders/, scoring/, player/, game/, dialogue/, jobs/, chapters/, characters/, art/, ui/, levels/, audio/, data/dialogue/, each with a .gitkeep so git keeps empty folders.
- Decisions: [Rangga] Project currently uses Forward Plus; renderer to be decided in T-004 from the docs.
- Problems / fixes: [Rangga] project config/name is "holdstillaminute"; may rename to "Hold Still A Minute!".
- Next: [Rangga] T-002.
