# TASK — Phase 3b: Chapter 2, Market and Farm (CURRENT)

Format: `- [ ] T-### | short title | owner | status` (todo / doing / done / blocked). Each task fits in under ~2 hours.

Done when (PLAN.md): all 3 staging puzzles are solvable; testers understand them from dialogue hints.

Builds on Phase 3a (closed 2026-12-02, see LOG): scene flow, ChapterDirector + quest list, clients + job data + judging, held item (pick up / give), walkers, Fidget (still when calmed), tutorial cards, dialogue JSON. Chapter 2's new mechanic is **staging**: change the scene so a subject holds still (PRD section 4 "Staging").

### Flow
- [x] T-321 | Day Two start: after Chapter 1's end beat, a "Day Two" fade into the market area (SceneFlow area "market", chapter 2); arrival line + quest "Find three more clients for the exhibition (0/3)" via ChapterDirector | RaymonT | done (levels/market.tscn is a placeholder grass field until T-322; arrival lines final since T-330)

### Area
- [x] T-322 | Market area (own scene, SceneFlow "market"): market street with a fish stall, Auntie Minou's spot, an open green for the twins, an exit to the farm; Quaternius/Kenney only; flood-fill check | RaymonT | done (levels/market.tscn; Spots markers FishStall / MinouSpot / TwinsSpot / FarmPathEnd; the farm path is closed by two bushes until T-334 adds the exit)
- [x] T-334 | Farm area (own scene, SceneFlow "farm"): farm yard with a fenced pen + gate (Kenney fences), Bastien's spot, an exit back to the market; both exits fade with SceneFlow; flood-fill check | RaymonT | done (levels/farm.tscn; pen gate is its own node "PenGate" (starts open since T-329); Spots BastienSpot / DuchessSpot / PenInside; 2026-12-02 dressing pass: crop beds, yard dressing, stepping-stone paths on farm and market)

### Staging systems
- [x] T-323 | Placing items: holding an item + F on a marked spot puts it there (extends player/hands.gd; T-308 only gives to clients) | RaymonT | done (game/place_spot.tscn: `accepts` item ids, signals placed/removed; market has FishItem on the stall crate + FishSpot by Minou's spot; the farm's carrot + spot come with T-327)
- [x] T-324 | Lure: a walker that goes to a placed item and stays still on it (eats) for a set time, then wanders again; used by Biscuit (fish) and Duchess (carrot) | RaymonT | done (characters/walker.gd: set `lure_items`; `eat_time`, `lure_range`, `lure_cooldown`; signals eating_started / eating_finished, `is_eating()`)
- [x] T-325 | Gate: F opens/closes the pen gate; Duchess wanders out through an open gate (photo fails: she's out of frame/blocked) | RaymonT | done (levels/pen_gate.gd on PenGate, signal toggled; characters/duchess.gd; Duchess uses a pale Biscuit sprite as placeholder until T-331)

### Clients
- [x] T-326 | Auntie Minou job: Biscuit, nice and clear (fish from the stall, place it, shoot while she eats; market crowd erased) | RaymonT | done (jobs/minou.tres, data/dialogue/minou.json; Minou + Biscuit in levels/market.tscn; Minou uses the crowd placeholder sprite until T-331)
- [x] T-327 | Farmer Bastien job: Duchess for the prize photo (close the gate, place the carrot, shoot while she eats) | RaymonT | done (jobs/bastien.tres, data/dialogue/bastien.json; Bastien (crowd placeholder), CarrotItem by the field's south fence, CarrotSpot inside the pen gate in levels/farm.tscn)
- [x] T-328 | Mimi & Momo job: the twins run around until given the cupcake ("treat"), then both sit still for a while; one family photo | RaymonT | done (characters/twins.tscn + twins.gd; jobs/twins.tres, data/dialogue/twins.json; CupcakeItem restocks on the pastry crate (-2.9, -14.4); twins use small crowd placeholders until T-331)

### Story
- [x] T-329 | Vermillon's sabotage: the first time the gate is closed, he opens it and Duchess runs out; Gaston closes it again (a beat, not a fail) | RaymonT | done (levels/gate_sabotage.gd, node GateSabotage on the farm; lines "sabotage" / "sabotage_after" in chapter2.json; the pen gate now starts open)
- [x] T-330 | Dialogue: Day Two arrival, Minou, Bastien, Mimi & Momo, sabotage, chapter end ("word of the camera spreads") (data/dialogue JSON) | RaymonT | done (chapter2.json: arrive names the three clients and where they are, end = Margot's news; minou / bastien / twins / sabotage lines written in T-326-T-329)

### Visual pass (asked by RaymonT, 2026-12-02)
- [x] T-335 | Lighting for market and farm | RaymonT | dropped (RaymonT, 2026-12-02: keep the normal lighting)
- [x] T-336 | Paths: the white streaks on the market street | RaymonT | done, nothing to change (the streaks are the white placeholder people seen from above; RaymonT: the real issue is the ground outside the street, which is T-337)
- [x] T-337 | Backdrop: something visible beyond the gaps between buildings (scenery only) | RaymonT | done (market.tscn node "Backdrop": grass outside the town instead of the brown ground, 18 back-row houses, 35 trees; no colliders)

### Art (placeholders OK until drawn)
- [ ] T-312 | (carried from 3a) Biscuit (world sprite, walk + sitting), Margot (portrait), Vermillon (world sprite) | team | todo
- [ ] T-313 | (carried from 3a) Babette, Jules & Amélie (world sprites + portraits), the calming item | team | todo
- [ ] T-331 | Chapter 2 art: Auntie Minou, Farmer Bastien, Duchess, Mimi & Momo (world sprites + portraits); Biscuit and Duchess still/eating poses | team | todo

### Close
- [x] T-332 | Self-check: Chapter 2 start to end on desktop and web (like game/chapter1_check.gd) | Rangga | done (`--check=chapter2` / `?check=chapter2` in game/chapter1_check.gd; desktop 3/3 PASS, web PASS at 60 FPS on market and farm; fixed: the market's farm exit was blocked by two hedge bushes)
- [ ] T-333 | Playtest: new players solve the 3 staging puzzles from dialogue hints alone; testers watch silently (the phase's Done-when check) | RaymonT | todo

## Blocked / questions

- **Decided 2026-12-02 (RaymonT):** Day Two starts with a fade to a "Day Two" card right after Chapter 1's end beat, straight into the market (no sleep scene). Market and farm are **two scenes** joined by exits (T-322, T-334); one ChapterDirector must count clients across both (Minou + twins in the market, Bastien on the farm). Staging: Duchess = carrot, twins = cupcake.
- Props in the packs: Fish, Carrot, Cupcake (Quaternius food pack in levels/assets/Foods), fences and gates (Kenney Retro Fantasy kit). No market stall model: build stalls from crates/barrels/awnings already in the packs, or ask before downloading one.
- Owners: RaymonT for code; art goes to the team.
- Carried: web index.pck 62 MB after the asset trim of 2026-12-02 (was ~104 MB; further trim in Phase 5); thin character lines fade at ~6 m.
- The farm costs ~935 draw calls on desktop (town ~755): check its browser FPS; if low, merge the grass, flowers and crop plants into MultiMeshes.
- The white-rendering nature pack (TreesnNature/FBX-20261128T120447Z-1-001) was deleted in the 2026-12-02 asset trim; levels/assets is now sorted into buildings/, interior/, nature/, food/, street/, textures/.
