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

## 2026-11-26 — Day 11: Ranged weapon (bow + arrows) + projectile entities

**Status**: Done

**What was done**:
- Registered ranged items in `mods/items/init.lua` with original names:
  - `items:timberbow` (bow tool with on_use that consumes arrows and fires projectiles)
  - `items:pointed_arrow` (stackable craftitem ammunition)
- Implemented projectile entity `entities:pointed_arrow` in `mods/entities/init.lua`:
  - Sprite visual (placeholder timber texture), flies in the fired direction with lifetime.
  - Detects solid node collisions (removes) and object collisions (damages players or punches gelblobs using fleshy damage).
  - Stores owner and damage; supports staticdata for persistence.
- Added shaped recipes in `mods/crafting/init.lua`:
  - Timberbow from timber (3x3 shape).
  - Pointed arrows from cragstone + timber (yields 8).
- Updated texture READMEs for inventory and entity placeholders.
- Bow applies wear on each shot; requires arrows in inventory to fire.

**Commits / files**:
- mods/items/init.lua (timberbow + pointed_arrow registration and on_use)
- mods/entities/init.lua (pointed_arrow projectile entity)
- mods/crafting/init.lua (bow and arrow recipes)
- mods/items/textures/README.md (updated)
- mods/entities/textures/README.md (updated)
- README.md (status + testing updated)
- PROGRESS.md (this update)

**Notes / blockers**:
- Arrow visual is a simple sprite using existing timber texture (original placeholder). Can be replaced with dedicated pixel art later.
- Projectile collision is radius-based and original. Damage to gelblobs reuses the existing on_punch logic.
- Please test in Luanti: craft or `/giveme` the timberbow and some pointed arrows, wield the bow and use it (left-click) to fire. Confirm an arrow flies in your look direction, hits a gelblob (damaging it) or a solid node (disappears), consumes one arrow, and the bow loses durability. Confirm no Lua errors.
- All content original; no Terraria names or assets.

**Next**:
- Day 12: First boss (Eye-of-Cthulhu style mechanics, original name + design) + spawn conditions.

---

## 2026-11-27 — Day 12: First boss (Gloomseer) + spawn conditions

**Status**: Done

**What was done**:
- Implemented the first boss `entities:gloomseer` (original name/design: large floating eye-like entity) in a new `mods/entities/boss.lua` (loaded from init.lua).
  - Phase 1: Hovers and periodically dashes toward the nearest player, contact damage, spawns gelblob minions.
  - Phase 2 (below half HP): Faster dashes, higher damage, visual change (larger, different placeholder texture), chat announcement.
  - On death: Drops gel residue + unique `entities:gloom_shard`, chat announcement.
- Added spawn conditions:
  - Craftable summon item `items:gloom_lens` (usable only at night; consumes and spawns the boss nearby).
  - Natural night spawn chance (low probability when night starts if a player is somewhat hurt).
  - Debug chat command `/spawngloomseer`.
- Added recipe for the Gloom Lens (gel residue + cragstone pattern) in crafting.
- Updated texture placeholder notes in entities and items READMEs.
- All names, mechanics presentation, and visuals original (cube placeholders).

**Commits / files**:
- mods/entities/boss.lua (new Gloomseer entity + drop + night spawn logic + command)
- mods/entities/init.lua (dofile the boss file)
- mods/items/init.lua (gloom_lens summon item with night check)
- mods/crafting/init.lua (gloom_lens recipe)
- mods/entities/textures/README.md (updated)
- mods/items/textures/README.md (updated)
- PROGRESS.md (this update)
- README.md (status + testing updated)

**Notes / blockers**:
- Boss visual is a large rotating cube using existing node textures as placeholders (gray phase 1, green phase 2). Can be replaced with dedicated original art later.
- AI is simple velocity-based dashes and hover (original implementation of classic eye-boss patterns). No advanced pathfinding yet.
- Natural spawn is a basic globalstep check; can be refined later.
- Please test in Luanti: craft or `/giveme items:gloom_lens`, wait for night (or `/time 0`), use the lens to summon. Fight the floating cube: it dashes, damages on contact, spawns gelblobs, switches to phase 2, and drops items on death. Also try `/spawngloomseer`. Confirm no Lua errors.
- All content original; no Terraria names or assets.

**Next**:
- Day 13: Basic NPC (Guide equivalent, original name) + simple dialog formspec.

---

## 2026-11-28 — Day 13: Basic NPC (Wayseer) + simple dialog formspec

**Status**: Done

**What was done**:
- Implemented the basic NPC `entities:wayseer` (original name/design: tall standing Guide-equivalent figure) in a new `mods/entities/npc.lua` (loaded from init.lua).
  - Idle behavior with light gravity and occasional small movement.
  - Right-click opens a simple dialog formspec showing a random helpful tip (crafting, combat, bosses, exploration).
  - Friendly: punching does not damage or remove it (chat message instead).
- Added spawn options:
  - Chat command `/spawnwayseer`.
  - Natural spawn once per world near the first joining player (after a short delay, on surface nodes).
- Updated entity texture placeholder notes.
- All names, dialog, and visuals original (tall timber-colored cube placeholder).

**Commits / files**:
- mods/entities/npc.lua (new Wayseer entity + dialog + spawn logic + command)
- mods/entities/init.lua (dofile the npc file)
- mods/entities/textures/README.md (updated)
- README.md (status + testing updated)
- PROGRESS.md (this update)

**Notes / blockers**:
- Visual is a tall cube using the existing timber texture as a brown placeholder. Can be replaced with dedicated original art or a simple upright sprite later.
- Dialog is a single random tip per click (original formspec). Can expand to multi-page topics or recipe hints later.
- Natural spawn is basic (first join only, simple ground find). Can be refined with housing system on Day 14.
- Please test in Luanti: `/spawnwayseer` or join a fresh world. Right-click the tall figure to open the dialog. Confirm it stays friendly and no Lua errors.
- All content original; no Terraria names or assets.

**Next**:
- Day 14: Housing system (room detection for NPCs).

---

## 2026-11-29 — Day 14: Housing system (room detection for NPCs)

**Status**: Done

**What was done**:
- Created new `mods/housing` mod with room/shelter detection using flood-fill on air spaces.
  - Valid shelter requires: enclosed volume (12–250 air nodes within search radius), at least one Glowlantern (light source), and one Timber Stool (comfort item).
  - Detection stops if the space leaks outside the search radius or exceeds max volume.
- Registered original furniture nodes: `housing:glowlantern` (light-emitting) and `housing:timberstool` (nodebox seat).
- Added recipes for both in crafting mod (glowlantern from timber + gel residue; stool from timber).
- Chat command `/checkshelter` to test if the space around the player is a valid shelter.
- Integrated with Wayseer NPC: periodically checks current location; if not valid, searches nearby and teleports into a valid shelter if found. Dialog shows housed status. Added tip about building shelters.
- All names, logic, and visuals original (placeholders using existing textures).

**Commits / files**:
- mods/housing/mod.conf (new)
- mods/housing/init.lua (detection logic, furniture, commands, helpers)
- mods/crafting/init.lua (recipes for glowlantern and timberstool)
- mods/entities/npc.lua (housing check + move logic + status in dialog)
- PROGRESS.md (this update)
- README.md (status + testing updated)

**Notes / blockers**:
- Detection is a simple flood-fill approximation of enclosure (good enough for MVP; can refine with stricter boundary checks later).
- Furniture uses existing node textures as placeholders. Glowlantern provides light_source=12.
- Wayseer movement into houses is a teleport for reliability (no pathfinding yet).
- Please test in Luanti: craft or `/giveme housing:glowlantern` and `housing:timberstool`. Build a small enclosed room (walls, floor, ceiling of solid nodes like timber/cragstone), place the lantern and stool inside, stand in it and run `/checkshelter`. Spawn a Wayseer (`/spawnwayseer`); it should eventually move into the valid room and show "(housed)" in dialog. Confirm no Lua errors.
- All content original; no Terraria names or assets.

**Next**:
- Day 15: Magic weapon prototype + mana system.

---

## 2026-11-30 — Day 15: Magic weapon prototype + mana system

**Status**: Done

**What was done**:
- Implemented a basic mana system in `mods/core/init.lua`:
  - Players start with 100 max mana, stored in player meta (persists).
  - Regenerates at 8 mana per second while below max.
  - Simple cyan text HUD at the bottom of the screen showing current/max mana.
  - Exported `core.get_mana`, `core.set_mana`, `core.consume_mana` for other mods.
  - Chat command `/mana [amount]` for testing (get or set).
- Added magic weapon prototype `items:sparkstaff` in `mods/items/init.lua`:
  - On use, consumes 15 mana and fires a `entities:sparkbolt` projectile in the look direction.
  - Applies wear (durability); has light melee fallback.
  - Chat feedback if not enough mana.
- Implemented `entities:sparkbolt` projectile in `mods/entities/init.lua`:
  - Sprite visual (placeholder foliage texture with glow), lifetime, damages players or punches gelblobs on hit, removes on solid nodes.
- Added shaped recipe in `mods/crafting/init.lua` (gel residue + two timber).
- Updated texture placeholder notes for the new item and projectile.
- All names, mechanics, and visuals original.

**Commits / files**:
- mods/core/init.lua (mana system, regen, HUD, /mana command)
- mods/items/init.lua (sparkstaff registration and on_use)
- mods/entities/init.lua (sparkbolt projectile entity)
- mods/crafting/init.lua (sparkstaff recipe)
- mods/items/textures/README.md (updated)
- mods/entities/textures/README.md (updated)
- PROGRESS.md (this update)
- README.md (status + testing updated)

**Notes / blockers**:
- Mana HUD is a basic text element (can be replaced with a proper bar later). Regeneration is continuous and simple.
- Sparkstaff and sparkbolt use existing node textures as placeholders (missing texture indicator is fine until dedicated art is added).
- Projectile collision and damage reuse the same radius/punch approach as the arrow for consistency.
- Please test in Luanti: Observe the mana HUD on join (starts at 100). Use `/mana` to check or `/mana 50` to set. Craft or `/giveme items:sparkstaff`. Wield it and use (left-click) while looking at a gelblob or empty space. It should consume 15 mana, fire a green spark bolt that damages the gelblob or vanishes on a wall, and the staff loses durability. Wait a few seconds to confirm mana regenerates. Confirm no Lua errors.
- All content original; no Terraria names or assets.

**Next**:
- Day 16: World progression flags (bosses defeated stored in world meta).

---

## 2026-12-01 — Day 16: World progression flags (bosses defeated stored in world meta)

**Status**: Done

**What was done**:
- Implemented world progression flags in `mods/progression/init.lua` using `core.get_mod_storage()` for persistent per-world data:
  - `progression.is_boss_defeated(boss_id)` and `progression.mark_boss_defeated(boss_id)`.
  - Tracks early bosses (starting with "gloomseer").
  - Chat commands `/progression` (show defeated list) and `/resetprogression` (clear flags for testing).
- Hooked Gloomseer death in `mods/entities/boss.lua` to call `progression.mark_boss_defeated("gloomseer")` and announce the update.
- Updated `mods/entities/mod.conf` to depend on progression so the global is available.
- All names and logic original.

**Commits / files**:
- mods/progression/init.lua (full progression flags system + commands)
- mods/entities/mod.conf (added progression dependency)
- mods/entities/boss.lua (mark defeated on death)
- README.md (status + testing updated)
- PROGRESS.md (this update)

**Notes / blockers**:
- Uses modern mod storage (equivalent to world meta for this purpose; persists across restarts).
- Only Gloomseer is wired so far; future bosses can call the same API.
- Please test in Luanti: Defeat a Gloomseer (summon with `/spawngloomseer` or lens), confirm chat message about progression update, then run `/progression` to see it listed. Restart the world and confirm the flag persists. Use `/resetprogression` to clear. Confirm no Lua errors.
- All content original; no Terraria names or assets.

**Next**:
- Day 17: Underworld / deep layer mapgen + lava.

---

## 2026-12-02 — Day 17: Underworld / deep layer mapgen + lava

**Status**: Done

**What was done**:
- Registered underworld nodes in `mods/nodes/init.lua`:
  - `nodes:ashrock` (deep stone equivalent).
  - `nodes:moltenflow` (lava source, liquid with light, damage, viscosity) + flowing variant.
- Updated mapgen in `mods/mapgen/init.lua`:
  - Defined UNDERWORLD_TOP at Y = -90.
  - Below that level, solid material is ashrock (with sparse molten sources).
  - Added underworld-specific carves that create open spaces with moltenflow pools at the bottom.
  - Limited normal caves to above the underworld boundary.
- Updated texture placeholder notes for the new nodes.
- All names, mechanics, and visuals original (placeholders).

**Commits / files**:
- mods/nodes/init.lua (ashrock + moltenflow registrations)
- mods/mapgen/init.lua (deep layer logic + lava pools)
- mods/nodes/textures/README.md (updated)
- PROGRESS.md (this update)
- README.md (status + testing updated)

**Notes / blockers**:
- Ashrock and moltenflow use existing cragstone texture as placeholder (will show missing/pink until dedicated art is added; liquid still functions).
- Generation is simple but creates a distinct deep layer with solid ashrock and lava pools for exploration.
- Please test in Luanti: Create a new world or dig/explore deep (below ~Y=-90). Confirm ashrock appears, and you encounter open areas with glowing moltenflow that damages on contact. Confirm no Lua errors in the console. Existing surface/underground generation remains unchanged.
- All content original; no Terraria names or assets.

**Next**:
- Day 18: Hardmode trigger boss (Wall-of-Flesh style mechanics, original name) + world transformation.

---

## 2026-12-03 — Day 18: Hardmode trigger boss (Embermaw) + world transformation

**Status**: Done

**What was done**:
- Implemented the hardmode trigger boss `entities:embermaw` (original name/design: large ash-and-molten wall-like maw) in new `mods/entities/hardmode_boss.lua` (loaded from init.lua).
  - Advances toward the nearest player (wall-like pursuit), contact damage, periodically shoots `entities:emberbolt` projectiles.
  - Phase 2 (below half HP): Larger visual, faster, higher damage, higher glow, chat announcement.
  - On death: Drops `entities:ember_core` + gel residue, marks boss defeated, and sets hardmode flag (announces world transformation).
- Added summon options:
  - Craftable `items:ember_guide` (usable only in underworld Y < -70; consumes and spawns the boss nearby).
  - Debug chat command `/spawnembermaw`.
- Extended progression system with `progression.is_hardmode()` / `progression.set_hardmode()`, updated `/progression` and `/resetprogression` to include hardmode status and the new boss.
- Added recipe for Ember Guide (Gloom Shard + ashrock + gel residue).
- Updated texture placeholder notes.
- All names, mechanics presentation, and visuals original (cube/sprite placeholders).

**Commits / files**:
- mods/entities/hardmode_boss.lua (new Embermaw entity + emberbolt + drop + command)
- mods/entities/init.lua (dofile the hardmode boss file)
- mods/progression/init.lua (hardmode flag API + Embermaw tracking)
- mods/items/init.lua (ember_guide summon item with underworld check)
- mods/crafting/init.lua (ember_guide recipe)
- mods/entities/textures/README.md (updated)
- README.md (status + testing updated)
- PROGRESS.md (this update)

**Notes / blockers**:
- Boss visual is a large rotating cube using existing node textures as placeholders (dark phase 1, brighter phase 2). Emberbolt uses foliage texture as glowing sprite. Can be replaced with dedicated original art later.
- AI is simple velocity-based advance and projectile spam (original implementation of classic underworld wall-boss patterns). No multi-segment wall or advanced pathfinding yet.
- World transformation is currently the persistent hardmode flag + global announcement. Full biome conversion (e.g., surface changes, new ores) is deferred to later days (Day 19+).
- Please test in Luanti: Go deep (Y < -70), craft or `/giveme items:ember_guide` and use it, or `/spawnembermaw`. Fight the large cube: it advances, damages on contact, shoots emberbolts, switches to phase 2, and on death announces hardmode + drops items. Run `/progression` to confirm Embermaw defeated and Hardmode: Yes. Confirm no Lua errors.
- All content original; no Terraria names or assets.

**Next**:
- Day 19: Hardmode ores + new tools/weapons.

---

## 2026-12-04 — Day 19: Hardmode ores + new tools/weapons

**Status**: Done

**What was done**:
- Registered three original hardmode ore nodes in `mods/nodes/init.lua`:
  - `nodes:cobaline_ore` (cobalt-like, shallower hardmode)
  - `nodes:mythral_ore` (mythril-like, mid)
  - `nodes:adamantine_ore` (adamantite-like, deeper)
  - All use cracky=2 so early tools (maxlevel=1) cannot mine them efficiently; hardmode tools can.
- Updated mapgen in `mods/mapgen/init.lua`:
  - Places the hardmode ores in underground layers only when `progression.is_hardmode()` is true (depth-tiered).
  - Added `mapgen.spawn_hardmode_ores_near(pos, radius)` for converting existing stone to hardmode ores.
  - Chat command `/spawnhardmodeores` for testing.
  - mapgen now depends on progression.
- Added new hardmode tools in `mods/items/init.lua`:
  - `items:cobaline_pick` (maxlevel=2, better durability/speed on cracky)
  - `items:mythral_blade` (higher melee damage)
  - `items:adamantine_pick` (maxlevel=3, best pick)
- Added shaped recipes in `mods/crafting/init.lua` for the three tools (from the corresponding ores + timber).
- Hooked progression.set_hardmode(true) to automatically spawn ores near connected players.
- Updated texture placeholder READMEs.
- All names, mechanics, and visuals original (placeholders reuse existing textures).

**Commits / files**:
- mods/nodes/init.lua (cobaline/mythral/adamantine ore registrations)
- mods/mapgen/init.lua (hardmode ore placement in generation + spawn helper + command)
- mods/mapgen/mod.conf (added progression dependency)
- mods/items/init.lua (hardmode tools: cobaline_pick, mythral_blade, adamantine_pick)
- mods/crafting/init.lua (recipes for the new tools)
- mods/progression/init.lua (call ore spawn on hardmode activation)
- mods/nodes/textures/README.md (updated)
- mods/items/textures/README.md (updated)
- README.md (status + testing updated)
- PROGRESS.md (this update)

**Notes / blockers**:
- Ores use existing cragstone texture as placeholder (will show missing/pink until dedicated blue/green/red art is added).
- Tools reuse early tool inventory images as placeholders.
- Existing world conversion is local (near players on hardmode start or via command); newly generated chunks after hardmode automatically include the ores. Full-world conversion can be refined later.
- Please test in Luanti: Activate hardmode (defeat Embermaw or set via progression if needed), then dig underground or run `/spawnhardmodeores`. Confirm hardmode ores appear. Early cragpick should dig them slowly or poorly; craft or `/giveme items:cobaline_pick` (etc.) and confirm faster mining + higher durability. Craft the mythral_blade and test higher punch damage. Confirm no Lua errors.
- All content original; no Terraria names or assets.

**Next**:
- Day 20: Invasion / event system skeleton (Blood Moon style).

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
