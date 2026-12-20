# Progress Log

Daily progress for the Luanti Terraria-inspired project.

Format for each entry:

```
## YYYY-MM-DD — Day N: Task title

**Status**: Done / Partial / Blocked

**What was done**:
- ...

**Commits / files**:
- ...

**Notes / blockers**:
- ...

**Next**:
- ...
```

---

## 2026-11-15 — Day 0: Project Kickoff

**Status**: Done

**What was done**:
- Confirmed Luanti (formerly Minetest) is a suitable open-source voxel engine for a 3D Terraria-inspired game.
- Clarified legal boundary: original content only, inspired by mechanics/progression, no Terraria assets or names.
- Created empty repository structure and initial files.
- Wrote full project OUTLINE.md with vision, architecture, and 30-day daily task plan.
- Initialized this PROGRESS.md log.

**Commits / files**:
- README.md
- OUTLINE.md
- PROGRESS.md

**Notes / blockers**:
- Repository was empty; now bootstrapped.
- Next real work starts with Day 1 (game skeleton).

**Next**:
- Day 1: Create game skeleton (`game.conf`, basic mod folders, make it loadable in Luanti).

---

[... previous days abbreviated for this update; full history preserved in prior commits ...]

## 2026-12-05 — Day 20: Invasion / event system skeleton (Blood Moon style)

**Status**: Done

**What was done**:
- Created new `mods/events` mod with Gloomtide event (original Blood Moon style night event).
  - Rare automatic chance to start at night (probabilistic check).
  - Tints sky dark red for all players while active.
  - Increases gelblob spawn rate near players (periodic attempts within radius, capped near-enemy count).
  - Ends automatically at dawn with announcement.
  - Chat commands: `/startgloomtide`, `/stopgloomtide`, `/eventstatus`.
  - Simple API: `events.is_active()`, `events.get_active()`.
- Depends on entities and core. Integrates with existing gelblob enemy.
- Updated README.md with status and testing steps for the event.
- All names, mechanics, and presentation original (reuses gelblob; sky tint is simple).

**Commits / files**:
- mods/events/mod.conf (new)
- mods/events/init.lua (Gloomtide logic, sky, spawns, commands, API)
- README.md (status + testing updated)
- PROGRESS.md (this update)

**Notes / blockers**:
- Skeleton only: uses existing gelblob (no unique event enemies yet), basic probabilistic trigger, simple sky base_color change.
- Spawn is surface-ish random offset; no advanced pathing or surface validation yet.
- Please test in Luanti: Use `/startgloomtide` (any time) — sky should turn dark red and gelblobs spawn more often near you. Check `/eventstatus`. Advance to day with `/time 0.5` to confirm it ends (or `/stopgloomtide`). Wait for natural nights for rare auto-trigger. Confirm announcements and no Lua errors.
- All content original; no Terraria names or assets.

**Next**:
- Day 21: Second major boss (multi-phase, mechanical style) + AI.

## 2026-12-15 — Day 30: Package for ContentDB, final docs, v0.1 release tag

**Status**: Done

**What was done**:
- Added MIT LICENSE file.
- Updated game.conf with refined description and release = 0.1.
- Created docs/CONTENTDB.md with local install, GitHub release, and manual zip packaging instructions for ContentDB.
- Finalized README.md as the v0.1 release document (status, features summary, install notes, license link).
- All packaging files prepared for v0.1. GitHub release tag v0.1 can be created from the current main commit (tooling limitation; create via GitHub UI or `gh release create v0.1` if preferred).

**Commits / files**:
- LICENSE (new)
- game.conf (updated description + release)
- docs/CONTENTDB.md (new packaging guide)
- README.md (finalized for v0.1)
- PROGRESS.md (this update)

**Notes / blockers**:
- v0.1 is a playable MVP with placeholder textures and missing .ogg audio (documented). Dedicated original assets can be added post-release.
- ContentDB submission is ready once a GitHub release is tagged (recommended method).
- No further blockers for the 30-day plan. The mod structure is clean for continued development.

**Next**:
- Create the v0.1 GitHub release tag if not done automatically.
- Optional: add original textures/sounds, more content, or submit to ContentDB.

## 2026-12-17 — Day 31: Second town NPC (Barterwight merchant) + simple trade formspec

**Status**: Done

**What was done**:
- Added post-v0.1 content: second town NPC `entities:barterwight` (original merchant-style NPC) in new `mods/entities/merchant.lua`.
  - Short sturdy cube placeholder that moves into shelters and tracks happiness (prefers forest).
  - Right-click opens a trade formspec selling early items (Shortblade, Timberbow, arrows, Hide Tunic, Gel Charm) for Gel Residue.
  - Purchase buttons check inventory, deduct cost, and give the item (refunds if full).
  - Spawn via `/spawnbarterwight` or naturally near the first joining player after a short delay.
- Updated entities/init.lua to load merchant.lua.
- Extended biomes preferences for barterwight and updated crowding check to count both Wayseer and Barterwight.
- All names, mechanics, and presentation original.

**Commits / files**:
- mods/entities/merchant.lua (new Barterwight entity, shop formspec, trades, commands)
- mods/entities/init.lua (dofile merchant.lua)
- mods/biomes/init.lua (preferences + crowding update)
- PROGRESS.md (this update)
- README.md (status note added)

**Notes / blockers**:
- Simple fixed-price trades using existing Gel Residue as currency. No dynamic pricing or happiness effects on shop yet.
- Natural spawn is once-per-world on join (similar to Wayseer). Visual is placeholder cube.
- Please test in Luanti: Wait a few seconds after joining or use `/spawnbarterwight`. Right-click the short gray cube for the shop. Farm gel residue from gelblobs (`/spawnblob`) and buy items. Confirm purchases work, inventory checks, housing/happiness, and no Lua errors.
- All content original; no Terraria names or assets.

**Next**:
- Optional further post-release content: more NPCs, dedicated textures/sounds, additional bosses, or ContentDB submission.

## 2026-12-18 — Day 32: Additional early-game enemies (Gloombat + Duskwalker) + natural spawn

**Status**: Done

**What was done**:
- Added two new early-game enemy types in `mods/entities/enemies.lua` (loaded from entities/init.lua).
  - **Gloombat** (`entities:gloombat`): Small dark flying/hovering cave enemy. Darts toward players, contact damage, prefers underground (natural spawn when y < 8 near solid). Death animation + particle burst. Occasional gel residue drop.
  - **Duskwalker** (`entities:duskwalker`): Taller slow ground walker that appears on the surface at night. Approaches players, contact damage. Natural spawn only at night on turf/sand/snow/soil. Death animation + particles. Occasional gel residue drop.
- Lightweight natural spawn system (globalstep every ~12s, capped counts per player, simple air + ground checks).
- Updated Gloomtide event to occasionally spawn Gloombats and Duskwalkers in addition to gelblobs for more variety during the event.
- Testing commands: `/spawngloombat`, `/spawnduskwalker`.
- All names, mechanics, and presentation original. Visuals are placeholder cubes using existing node textures.

**Commits / files**:
- mods/entities/enemies.lua (new: Gloombat, Duskwalker, natural spawn, commands)
- mods/entities/init.lua (dofile enemies.lua + log update)
- mods/events/init.lua (Gloomtide variety spawn)
- PROGRESS.md (this update)

**Notes / blockers**:
- Natural spawn is basic (no advanced pathfinding, biome-specific rates, or underground cave validation beyond y and air). Rates are conservative to avoid performance issues.
- Visuals are simple dark cubes; dedicated original textures recommended later.
- Please test in Luanti: Use `/spawngloombat` and `/spawnduskwalker` to confirm AI, contact damage, death animation, and particles. Dig underground or wait at night for natural spawns. Start `/startgloomtide` and observe mixed enemy types. Confirm no Lua errors in debug log.
- All content original; no Terraria names or assets.

**Next**:
- Optional further post-release content: more NPCs or enemy types, dedicated textures/sounds, additional bosses, potions/consumables, or ContentDB submission.

## 2026-12-19 — Day 33: Basic consumables (healing and mana potions)

**Status**: Done

**What was done**:
- Added two original consumable potions in `mods/items`:
  - **Mendbrew** (`items:mendbrew`): Restores 8 HP (up to max). Refuses use if already full health. Placeholder green texture, particle burst and soft sound on use.
  - **Aethersip** (`items:aethersip`): Restores 40 mana. Refuses use if mana is already full. Placeholder bright texture, particle burst and magic sound on use.
- Stack size 20. Consumed on successful use via `on_use`.
- Added simple recipes in `mods/crafting`:
  - Mendbrew ×2 from 2 Gel Residue + 1 Timber.
  - Aethersip ×2 from 2 Gel Residue + 1 Foliage.
- Integrates with existing HP system and mana system in core. All names, mechanics, and presentation original.

**Commits / files**:
- mods/items/init.lua (new craftitems: mendbrew, aethersip)
- mods/crafting/init.lua (recipes for the potions)
- PROGRESS.md (this update)

**Notes / blockers**:
- Textures are solid-color placeholders (turf/foliage). Dedicated original bottle/potion art recommended later.
- No use cooldown beyond the full-health/mana check (can drink multiple in a row if needed). Sound falls back silently if .ogg missing.
- Please test in Luanti: Farm gel residue (`/spawnblob`), gather timber/foliage, craft the potions at a Craftbench. Take some damage (or use `/time` and fall, or spawn enemies) then use Mendbrew. Spend mana with Sparkstaff then use Aethersip. Confirm healing/mana restore, item consumption, chat messages when full, particles, and no Lua errors.
- All content original; no Terraria names or assets.

**Next**:
- Optional further post-release content: more potion types (buffs, regeneration), dedicated textures/sounds, additional enemies/NPCs/bosses, or ContentDB submission.

## 2026-12-20 — Day 34: Temporary buffs system + regeneration and swiftness potions

**Status**: Done

**What was done**:
- Added a simple temporary buffs / status effects system in `mods/core`:
  - API: `core.apply_buff(player, buff_name, duration)` and `core.has_buff`.
  - Supports "regeneration" (heals 1 HP every 2 seconds while active) and "swiftness" (1.5× movement speed via physics override).
  - Tracks end times in memory, processes in globalstep, restores effects and notifies on expire.
  - Cleared on player leave. Debug command `/buffs` lists active buffs with remaining time.
- Added two new original consumable potions in `mods/items`:
  - **Vitaldraught** (`items:vitaldraught`): Applies regeneration buff for 15 seconds. Placeholder green texture, particle burst and soft sound on use.
  - **Swiftbrew** (`items:swiftbrew`): Applies swiftness buff for 20 seconds. Placeholder bright texture, particle burst and magic sound on use.
- Stack size 20. Consumed on use.
- Added simple recipes in `mods/crafting`:
  - Vitaldraught ×2 from 3 Gel Residue + 1 Turf.
  - Swiftbrew ×2 from 2 Gel Residue + 1 Foliage + 1 Timber.
- All names, mechanics, and presentation original. Integrates with existing HP, physics, effects, and sounds systems.

**Commits / files**:
- mods/core/init.lua (buffs API, process_buffs, /buffs command, physics restore)
- mods/items/init.lua (vitaldraught and swiftbrew craftitems)
- mods/crafting/init.lua (recipes for the buff potions)
- PROGRESS.md (this update)

**Notes / blockers**:
- Buffs are short-duration and in-memory only (not persisted across restarts or leaves). Swiftness uses a simple physics override multiplier and restores the base on expire.
- Regeneration heals only if below max HP; particles on each tick.
- Textures are solid-color placeholders. Dedicated original potion art recommended later.
- Please test in Luanti: Farm gel residue (`/spawnblob`), gather materials, craft the potions at a Craftbench. Use Vitaldraught while damaged and watch HP recover over time (check `/buffs`). Use Swiftbrew and notice increased movement speed, then wait for it to wear off. Confirm chat notifications, particles, item consumption, and no Lua errors.
- All content original; no Terraria names or assets.

**Next**:
- Optional further post-release content: more buff types (e.g. defense, mana regen), dedicated textures/sounds, additional enemies/NPCs/bosses, or ContentDB submission.
