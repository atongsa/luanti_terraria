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

## 2026-12-06 — Day 21: Second major boss (multi-phase, mechanical style) + AI

**Status**: Done

**What was done**:
- Implemented the second major boss `entities:cogmaw` (original name/design: large hovering mechanical maw) in new `mods/entities/mechanical_boss.lua` (loaded from init.lua).
  - Phase 1: Hovers and periodically dashes toward the nearest player, contact damage, shoots cogbolts.
  - Phase 2 (below 300 HP): Faster, more frequent attacks, spawns gelblob scrap minions, visual change, chat announcement.
  3: Aggressive continuous dashes and rapid fire, higher damage, larger/brighter visual, chat announcement.
  - On death: Drops `entities:cog_core` + gel residue, marks boss defeated.
- Added summon options:
  - Craftable `items:cog_lens` (usable only at night; consumes and spawns the boss nearby).
  - Debug chat command `/spawncogmaw`.
- Extended progression system to track "cogmaw" in KNOWN_BOSSES.
- Added recipe for Cog Lens (Ember Core + cobaline ore + gel residue).
- Updated texture placeholder notes and README status/testing.
- All names, mechanics presentation, and visuals original (cube/sprite placeholders).

**Commits / files**:
- mods/entities/mechanical_boss.lua (new Cogmaw entity + cogbolt + drop + command)
- mods/entities/init.lua (dofile the mechanical boss file)
- mods/progression/init.lua (add cogmaw to known bosses)
- mods/items/init.lua (cog_lens summon item with night check)
- mods/crafting/init.lua (cog_lens recipe)
- mods/entities/textures/README.md (updated)
- README.md (status + testing updated)
- PROGRESS.md (this update)

**Notes / blockers**:
- Boss visual is a large rotating cube using existing node textures as placeholders (gray phase 1, timber phase 2, turf phase 3). Cogbolt uses cragstone as metallic sprite. Can be replaced with dedicated original art later.
- AI is simple velocity-based hover/dash and projectile spam with phase scaling (original implementation of classic mechanical boss patterns). No multi-segment or advanced pathfinding yet.
- Please test in Luanti: At night (`/time 0`), craft or `/giveme items:cog_lens` and use it, or `/spawncogmaw`. Fight the large cube: it dashes, damages on contact, shoots cogbolts, spawns gelblobs in later phases, switches through 3 phases with announcements, and on death drops items + updates progression. Run `/progression` to confirm cogmaw defeated. Confirm no Lua errors.
- All content original; no Terraria names or assets.

**Next**:
- Day 22: Town NPC happiness / biome preferences.

## 2026-12-07 — Day 22: Town NPC happiness / biome preferences

**Status**: Done

**What was done**:
- Extended `mods/biomes` with biome detection helper (`biomes.get_biome`) matching mapgen noise and a happiness calculation API (`biomes.calculate_happiness`).
  - Wayseer preferences: forest +25, snow 0, desert -20.
  - Score factors: biome modifier, housed bonus/penalty, simple nearby crowding check.
  - Returns score (0-100) + label (miserable/unhappy/neutral/happy/ecstatic) + biome.
- Integrated into Wayseer NPC (`mods/entities/npc.lua`):
  - Periodic happiness recalculation.
  - Dialog formspec shows happiness status, score, and current biome.
  - Tips vary by happiness level (positive when happy, complaining when unhappy).
  - New chat command `/npchappiness` to query nearest Wayseer.
- Updated entities mod.conf to depend on biomes.
- Updated README.md status and added testing step for happiness.
- All names, mechanics, and presentation original.

**Commits / files**:
- mods/biomes/init.lua (biome helper + happiness API)
- mods/entities/mod.conf (depend on biomes)
- mods/entities/npc.lua (happiness tracking, dialog, command)
- README.md (status + testing updated)
- PROGRESS.md (this update)

**Notes / blockers**:
- Skeleton system focused on the single existing NPC (Wayseer). Crowding check is basic (counts other Wayseers). Ready for more NPCs later.
- Happiness is calculated client-side on the entity and does not yet affect shop prices or spawn conditions (future extension).
- Please test in Luanti: `/spawnwayseer`, right-click for dialog (note happiness/biome), run `/npchappiness`. Travel to desert (sand) and forest (turf/trees), build a valid shelter, and confirm score changes after a few seconds. Confirm no Lua errors.
- All content original; no Terraria names or assets.

**Next**:
- Day 23: More building blocks + painting / furniture.

## 2026-12-08 — Day 23: More building blocks + painting / furniture

**Status**: Done

**What was done**:
- Added building blocks in `mods/nodes`: timberplank (craftable from timber), cragbrick (from cragstone), clearpane (glass-like from sand), timberrail (fence-like from planks).
- Added painted plank variants (crimson, azure, verdant, gilded) with original names.
- Implemented non-consumable `items:chromabrush` that cycles a pointed timberplank through the color sequence on use.
- Added extra furniture in `mods/housing`: timbertable, timberchair, timberchest (basic 32-slot storage with formspec).
- Added corresponding recipes in `mods/crafting`.
- Updated texture placeholder notes.
- All names, mechanics, and presentation original.

**Commits / files**:
- mods/nodes/init.lua (building blocks + painted variants)
- mods/items/init.lua (chromabrush)
- mods/housing/init.lua (table, chair, chest)
- mods/crafting/init.lua (new recipes)
- mods/nodes/textures/README.md (updated)
- PROGRESS.md (this update)
- README.md (status + testing updated)

**Notes / blockers**:
- Painted variants currently share the timber placeholder texture (dedicated colored textures later). Brush works on plain and colored planks.
- Chest is basic inventory; no locking or advanced features yet.
- Please test in Luanti: Craft or `/giveme nodes:timberplank`, `nodes:cragbrick`, `nodes:clearpane`, `nodes:timberrail`, `items:chromabrush`, `housing:timbertable`, `housing:timberchair`, `housing:timberchest`. Place planks, use the brush on them to cycle colors. Place furniture and open the chest. Confirm no Lua errors.
- All content original; no Terraria names or assets.

**Next**:
- Day 24: Cave decorations, background walls, ambient effects.

## 2026-12-09 — Day 24: Cave decorations, background walls, ambient effects

**Status**: Done

**What was done**:
- Added cave decoration nodes in `mods/nodes`: cragspike (nodebox spike), dampmoss (floor moss), glintcrystal (light-emitting), cavevine (hanging plantlike).
- Added non-walkable background wall nodes: cavewall and deepwall (for visual depth in caves).
- Extended mapgen to probabilistically place decorations on cave floors/ceilings and background walls adjacent to solid stone after carving.
- Added ambient cave dust particles in `mods/core` globalstep (occasional floating particles when player is underground).
- Updated texture placeholder notes.
- All names, mechanics, and presentation original.

**Commits / files**:
- mods/nodes/init.lua (decorations + walls)
- mods/mapgen/init.lua (placement logic)
- mods/core/init.lua (ambient particles)
- mods/nodes/textures/README.md (updated)
- PROGRESS.md (this update)
- README.md (status + testing updated)

**Notes / blockers**:
- Decorations and walls use existing placeholder textures. Placement is probabilistic and limited to performance.
- Ambient particles are simple and client-visible; density can be tuned.
- Please test in Luanti: Explore underground caves (dig down or use creative). Look for spikes, moss, glowing crystals, hanging vines, and non-solid wall nodes filling some air near stone. When underground (Y < 0), faint dust particles should occasionally float nearby. Confirm no Lua errors.
- All content original; no Terraria names or assets.

**Next**:
- Day 25: Sound effects + basic music hooks.

## 2026-12-10 — Day 25: Sound effects + basic music hooks

**Status**: Done

**What was done**:
- Created new `mods/sounds` mod with sound API (`sounds.play`, `sounds.stop`, `sounds.set_music`).
- Implemented dig/place node sound hooks, player hurt on HP change, and time-of-day / Gloomtide event music switching (day_ambient, night_ambient, gloomtide_music).
- Integrated sound calls into gelblob combat (hit_entity on punch, player_hurt on contact), weapon uses (bow_shoot, magic_cast), and boss summons (boss_spawn).
- Added test commands `/playsound` and `/stopmusic`.
- Documented expected original .ogg files in `mods/sounds/sounds/README.md`.
- Updated README.md with status and testing step.
- All names, mechanics, and presentation original.

**Commits / files**:
- mods/sounds/mod.conf (new)
- mods/sounds/init.lua (API, hooks, music system, commands)
- mods/sounds/sounds/README.md (expected sound list)
- mods/entities/init.lua (gelblob sound calls)
- mods/items/init.lua (weapon/summon sound calls)
- README.md (status + testing updated)
- PROGRESS.md (this update)

**Notes / blockers**:
- No actual audio files are included (original .ogg must be added by the user or later). Missing files produce Luanti console warnings only; the game continues.
- Music is global and switches every ~5 seconds based on time of day or active Gloomtide.
- Please test in Luanti: Dig blocks, punch gelblobs, fire the timberbow or sparkstaff, summon a boss, change time with `/time`, start Gloomtide. Use `/playsound dig_node` (etc.) to verify the API. Add original .ogg files to `mods/sounds/sounds/` for audible results. Confirm no Lua errors.
- All content original; no Terraria names or assets.

**Next**:
- Day 26: Particle effects, death animations, screen shake.

## 2026-12-11 — Day 26: Particle effects, death animations, screen shake

**Status**: Done

**What was done**:
- Added effects API to `mods/core`: `core.effects.particle_burst(pos, texture, count, size, expiration)` for simple particle bursts and `core.effects.screen_shake(player, intensity, duration)` using temporary eye-offset jitter that fades out.
- Screen shake triggers automatically on any HP loss (including fall damage) and hard landings.
- Gelblob: hit particles on punch, contact-damage particles on player, and a short scale-down death animation followed by a larger particle burst before removal.
- Projectiles (pointed_arrow, sparkbolt): small particle bursts on impact with nodes or entities.
- Gloomseer boss: hit particles on punch and a large dual-texture death burst.
- Added `/testeffects` command to manually trigger a burst + shake.
- All names, mechanics, and presentation original (uses existing placeholder textures for particles).

**Commits / files**:
- mods/core/init.lua (effects API, shake processing, damage hooks, test command)
- mods/entities/init.lua (gelblob death animation + hit particles, projectile impact particles)
- mods/entities/boss.lua (Gloomseer hit and death particles)
- PROGRESS.md (this update)
- README.md (status + testing updated)

**Notes / blockers**:
- Screen shake is a simple client-side eye-offset jitter (works in singleplayer and is visible to the affected player). Intensity and duration can be tuned.
- Death animation is a brief scale-down for gelblob only; bosses currently use particle bursts on removal (full scale-down possible later).
- Particles use existing node textures as placeholders; dedicated particle textures can be added later.
- Please test in Luanti: `/spawnblob` and punch it — green particles on hit, then a shrinking death + burst. Take damage from a gelblob or a high fall — screen should jitter briefly. Fire arrows or sparkbolts and watch impact particles. Defeat a Gloomseer for a larger death burst. Use `/testeffects` to force the effects. Confirm no Lua errors.
- All content original; no Terraria names or assets.

**Next**:
- Day 27: UI polish (HUD, inventory, boss health bars).

## 2026-12-12 — Day 27: UI polish (HUD, inventory, boss health bars)

**Status**: Done

**What was done**:
- Enhanced the `mods/ui` mod with player status HUD elements:
  - HP text overlay (bottom-left, updates live).
  - Defense text overlay.
  - Boss health bar (top-center text that appears when a boss is within ~48 blocks, showing name, current/max HP, and phase if >1).
- Supports Gloomseer, Embermaw, and Cogmaw (reads their luaentity.hp).
- Improved equipment formspec (formspec_version 4, clearer layout and labels).
- Set a slightly cleaner default inventory formspec.
- Updated mod.conf depends to include core and entities.
- All names, mechanics, and presentation original.

**Commits / files**:
- mods/ui/mod.conf (depends updated)
- mods/ui/init.lua (HUD elements, boss bar scanning, improved formspecs)
- PROGRESS.md (this update)
- README.md (status + testing updated)

**Notes / blockers**:
- HUD elements are simple text overlays (no custom bar images yet; dedicated textures can be added later for visual bars).
- Boss bar appears for the nearest boss within range and hides when none are present. Updates ~4 times per second.
- Default health hearts remain visible alongside the new HP text.
- Please test in Luanti: Check bottom-left for HP and Defense numbers (they update when you take damage or equip armor). Use `/equip` for the improved formspec. Spawn a boss (`/spawngloomseer`, `/spawnembermaw`, or `/spawncogmaw`) and approach it — a boss health bar should appear at the top showing name and HP (and phase after enough damage). Confirm it disappears when the boss dies or you move far away. Confirm no Lua errors.
- All content original; no Terraria names or assets.

**Next**:
- Day 28: Multiplayer testing + basic server config.

## 2026-12-13 — Day 28: Multiplayer testing + basic server config

**Status**: Done

**What was done**:
- Created `docs/MULTIPLAYER.md` with:
  - Recommended `minetest.conf` settings for a dedicated server (server name, description, MOTD, port, max_users, announce flag, gameplay defaults).
  - Instructions for starting a server from CLI or GUI.
  - Multiplayer testing checklist (shared world state, entities, progression, events, HUD, commands).
- Enhanced `mods/core` with multiplayer basics:
  - Chat announcements on player join and leave.
  - New `/players` chat command that lists currently connected players.
- Updated README.md with status, link to the multiplayer guide, and a new testing step.
- All names, mechanics, and presentation original.

**Commits / files**:
- docs/MULTIPLAYER.md (new server config + testing guide)
- mods/core/init.lua (join/leave announcements, /players command)
- README.md (status + testing updated)
- PROGRESS.md (this update)

**Notes / blockers**:
- Actual multiplayer sessions require a running Luanti server and at least two clients; this change provides the configuration documentation and basic multiplayer conveniences.
- Systems are already server-authoritative and should sync correctly (progression is world meta, entities are server-side).
- Please test: Follow docs/MULTIPLAYER.md — start a server, join with a second client, confirm join announcements, `/players` works, shared bosses/events/progression, and no Lua errors.
- All content original; no Terraria names or assets.

**Next**:
- Day 29: Balance pass + bug fixing from playtests.

## 2026-12-14 — Day 29: Balance pass + bug fixing from playtests

**Status**: Done

**What was done**:
- Performed a focused balance pass on early combat, magic, and bosses based on typical progression feel (no external playtest logs available).
  - Gelblob: HP 12 → 16, damage cooldown 1.2s → 1.0s.
  - Hide armor defense increased (Cap 2, Tunic 3, Leggings 2).
  - Early tool durability raised (most uses 40 → 60).
  - Mana regen slowed 8/s → 5/s.
  - Boss HP and contact damage tuned (Gloomseer 200 HP / 5-8 dmg; Embermaw 280 HP / 7-12 dmg; Cogmaw 400 HP / 5-8-12 dmg).
- Bug fixes:
  - Projectiles (pointed_arrow, sparkbolt) now punch any entity instead of only gelblobs, so they correctly damage bosses.
  - UI HUD globalstep no longer early-returns and skips remaining players when one lacks HUD data.
- Added `docs/BALANCE.md` summarizing the changes and future tuning notes.
- All names, mechanics, and presentation remain original.

**Commits / files**:
- mods/entities/init.lua (gelblob balance + projectile hit logic)
- mods/items/init.lua (tool uses + armor defense)
- mods/core/init.lua (mana regen)
- mods/entities/boss.lua (Gloomseer balance)
- mods/entities/hardmode_boss.lua (Embermaw balance)
- mods/entities/mechanical_boss.lua (Cogmaw balance)
- mods/ui/init.lua (HUD loop fix + boss max HP sync)
- docs/BALANCE.md (new notes)
- PROGRESS.md (this update)
- README.md (status updated)

**Notes / blockers**:
- Balance is heuristic (no live playtest data). Recommend real sessions to validate fight lengths, Gloomtide density, and mana economy.
- Please test in Luanti: Fight gelblobs and bosses with early gear vs. hardmode tools. Fire arrows/sparkbolts at bosses (should now deal damage). Equip full hide set and confirm higher Defense HUD value. Check `/mana` regen feels slower. Confirm no Lua errors.
- All content original; no Terraria names or assets.

**Next**:
- Day 30: Package for ContentDB, final docs, v0.1 release tag.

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
