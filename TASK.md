# TASK — Phase 2: Client loop (CURRENT)

Format: `- [ ] T-### | short title | owner | status` (todo / doing / done / blocked). Each task fits in under ~2 hours.

Done when (PLAN.md): Bernard the Bronze is playable start to finish, including failing and retrying.

Builds on Phase 1: PhotoCamera already has plates + reset_plates(), Keep/Discard, kept_photo / kept_rating / kept_scores, and per-subject visibility (ExposureScorer).

### Game data and state
- [x] T-201 | GameState autoload: current client, satisfied clients, album (best photo per client), settings | Rangga | done
- [x] T-202 | ClientJob Resource: id, name, request text, rules, exposure band, plates, dialogue ids, finale_trick | Rangga | done
- [x] T-203 | Job judging: rules (e.g. bernard ≥ 0.8, passersby ≤ 0.2) + exposure in band → happy / unhappy / funny reaction; scorer must handle several subjects sharing one id | Rangga | done

### Dialogue
- [ ] T-204 | DialogueManager autoload + dialogue box: portrait, name, typed text, blip per letter, "finished" signal (check plugins vs a small custom system first) | Rangga | todo
- [ ] T-205 | Dialogue data in data/dialogue (JSON): format + Bernard's lines (intro, hint, happy, unhappy, funny, retry) | Rangga | todo

### Talking to clients
- [ ] T-206 | Interaction: ray from the eye camera, "F: Talk" / "F: Hand over" prompt, F action | Rangga | todo
- [ ] T-207 | Client NPC scene: billboard sprite + PhotoSubject + ClientJob; F → intro dialogue, job starts (plates reset) | Rangga | todo
- [ ] T-208 | Request note card (sketch + one line), toggle key | Rangga | todo

### The loop
- [ ] T-209 | Hand-over (F) with a kept photo → judge → reaction dialogue → kept photo used up | Rangga | todo
- [ ] T-210 | Fail and retry: out of plates with no good photo → job restarts (plates refill, retry line) | Rangga | todo
- [ ] T-211 | Album entry: best accepted photo per client stored in GameState | Rangga | todo
- [ ] T-212 | SaveSystem autoload: auto-save to user:// (JSON + photo PNGs) after each client; load on start | Rangga | todo

### Bernard the Bronze
- [ ] T-213 | Bernard test scene: Bernard (still "statue" pose) + moving pigeons/passersby (crowd sprite); set his band and rules | Rangga | todo
- [ ] T-214 | Bernard art: world sprite + dialogue portrait (placeholder OK: crowd sprite / Gaston portrait) | Rangga | todo

### Close
- [ ] T-215 | Run the Phase 2 "Done when" check (win, fail, retry) in the web build and record results in LOG.md | Rangga | todo

## Blocked / questions

- Owners default to Rangga; reassign as needed (art T-214 especially).
- Which tester also handles content tasks (PRD "Still open").
- Note card toggle key (T-208): PRD lists none. Suggest Tab.
- Carried from Phase 1: web index.pck is 39 MB (all Quaternius imports exported); trim before release (Phase 5).
