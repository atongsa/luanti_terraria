# Progress Log: Luanti Terraria-Inspired 3D Game

30-day plan complete (v0.1). Continuing with optional post-release content.

## Day 30 - 2026-12-15
**Status:** Done
**What was done:** Package for ContentDB, final docs, v0.1 release. Added MIT LICENSE, updated game.conf (release=0.1), created docs/CONTENTDB.md, finalized README.md.
**Commits/files:** LICENSE, game.conf, docs/CONTENTDB.md, README.md
**Notes/blockers:** Ready for ContentDB submission (GitHub release tag recommended).
**Next:** Optional post-release content.

## Day 31 - 2026-12-17
**Status:** Done
**What was done:** Second town NPC (Barterwight merchant) + simple trade formspec. Sells early items for gel residue, integrates with housing/happiness.
**Commits/files:** mods/entities/merchant.lua, related updates
**Notes/blockers:** None.
**Next:** Additional early-game enemies.

## Day 32 - 2026-12-18
**Status:** Done
**What was done:** Additional early-game enemies (Gloombat flying cave + Duskwalker night surface) + natural spawn system. Gloomtide mixes them in.
**Commits/files:** mods/entities/enemies.lua updates
**Notes/blockers:** None.
**Next:** Basic consumables.

## Day 33 - 2026-12-19
**Status:** Done
**What was done:** Basic consumables (Mendbrew healing potion + Aethersip mana potion) with recipes.
**Commits/files:** items + crafting updates
**Notes/blockers:** None.
**Next:** Temporary buffs/status effects.

## Day 34 - 2026-12-20
**Status:** Done
**What was done:** Temporary buffs/status effects system (regeneration, swiftness) + Vitaldraught and Swiftbrew potions. API in core, /buffs command, recipes added.
**Commits/files:** mods/core/init.lua, crafting recipes
**Notes/blockers:** None.
**Next:** Optional further post-release content.

## Day 35 - 2026-12-22
**Status:** Done
**What was done:** Basic fishing system. Added nodes:water / water_flowing. Mapgen places small surface water pools in forest/snow biomes. items:timberrod tool (right-click near water for random early catch: gel residue, timber, foliage, or occasional copral ore; wears on use). Recipe added. Original names/design only.
**Commits/files:** mods/nodes/init.lua, mods/mapgen/init.lua (water pools), mods/items/init.lua (timberrod), mods/crafting/init.lua (recipe), PROGRESS.md, README.md
**Notes/blockers:** Water textures are placeholders (reuse turf). Instant cast for MVP; can expand with timers, better loot tables, or bait later. Requires new world or /spawn for testing pools.
**Next:** Optional further post-release content (e.g. more fishing depth, additional NPCs, or dedicated textures).

## Day 36 - 2026-12-23
**Status:** Done
**What was done:** Fishing expansion. Improved Timberrod with weighted loot table (higher chance for gel residue, chance for potions, rare Tidepearl). Added 2-second cast cooldown via player meta. Registered items:tidepearl (rare catch) and items:tidecharm (consumable that applies 20s regeneration buff). Added Tidecharm recipe. Original names/design only.
**Commits/files:** mods/items/init.lua (expanded fishing + new items), mods/crafting/init.lua (Tidecharm recipe), PROGRESS.md, README.md
**Notes/blockers:** Textures still placeholders (Tidepearl/Tidecharm use glintcrystal). Cast is still instant after cooldown. Can expand with bait, deeper water loot, or fishing minigame later.
**Next:** Optional further post-release content (e.g. water enemy, more building blocks, or art direction docs).

## Day 37 - 2026-12-24
**Status:** Done
**What was done:** Added Ripplemaw, a low-profile swimming predator that prefers surface water pools. It has reduced gravity/buoyancy in water, contact damage, death animation, and occasional gel residue drop. Integrated into the natural spawn system (spawns near detected water when players are nearby on the surface). Added /spawnripplemaw command. Original name and design only (placeholder texture). Builds on the fishing/water systems from Days 35-36.
**Commits/files:** mods/entities/enemies.lua (new entity + spawn logic + command), README.md, PROGRESS.md
**Notes/blockers:** Texture is a placeholder (reuses turf). AI is simple (periodic velocity bursts). Can expand later with better water pathing, unique drop, or sound hooks.
**Next:** Optional further post-release content (e.g. more building blocks, art direction docs, bait system, or another NPC).

## Day 38 - 2026-12-25
**Status:** Done
**What was done:** Fishing bait system. Added consumable baits items:gelbait (common, soft) and items:cragbait (better, rocky). Timberrod now checks player inventory on cast, consumes one bait if present (prefers Cragbait), and switches to an improved weighted loot table (higher chance of ores/potions/Tidepearl, lower empty). Added helper weighted_pick. Recipes: gelbait from gel+foliage, cragbait from cragstone+gel+soil. Original names/design only. Builds on fishing/water from Days 35-37.
**Commits/files:** mods/items/init.lua (baits + rod logic), mods/crafting/init.lua (recipes), README.md, PROGRESS.md
**Notes/blockers:** Textures are placeholders (reuse existing). Bait is auto-consumed from main inventory on cast (no selection UI). Can expand later with more baits, bait-specific unique drops, deeper water bonuses, or fishing minigame.
**Next:** Optional further post-release content (e.g. more building blocks, art direction docs, another NPC, or deeper fishing layers).

## Day 39 - 2026-12-26
**Status:** Done
**What was done:** Third town NPC (Hearthward builder merchant) + new building blocks (ashbrick, sandbrick) + timberbed furniture. Hearthward sells planks, bricks, themed bricks, glowlanterns, stools, and beds for Gel Residue. Integrates with housing and happiness (prefers forest). Natural spawn after delay + /spawnhearthward command. Recipes for ashbrick (from ashrock), sandbrick, and timberbed. Original names/design only. Builds on existing NPC/housing systems.
**Commits/files:** mods/entities/hearthward.lua (new), mods/entities/init.lua (load), mods/nodes/init.lua (ashbrick/sandbrick), mods/housing/init.lua (timberbed), mods/biomes/init.lua (preferences + crowding), mods/crafting/init.lua (recipes), README.md, PROGRESS.md, mods/nodes/textures/README.md
**Notes/blockers:** Textures remain placeholders. Shelter still requires timberstool + glowlantern (bed is optional comfort). Happiness crowding now accounts for three NPCs. Can expand later with more trades, unique drops, or art.
**Next:** Optional further post-release content (e.g. art direction docs, more furniture, another enemy, or fishing depth).

## Day 40 - 2026-12-27
**Status:** Done
**What was done:** Added CragCrawler, a slow, tough low-profile ground enemy that prefers deeper caves (y < 2). Higher HP (28), contact damage (5), simple ground AI with gravity, death animation, gel residue + occasional cragstone drop. Natural spawn near solid stone/soil when players are deeper underground + /spawncragcrawler command. Original name and design only (placeholder cragstone texture). Builds on existing enemy/spawn systems.
**Commits/files:** mods/entities/enemies.lua (new entity + spawn + command), README.md, PROGRESS.md
**Notes/blockers:** Texture is placeholder. AI is basic (periodic slow approach). Can expand later with unique drop (e.g. cragshard), better pathing, Gloomtide integration, or sound hooks.
**Next:** Optional further post-release content (e.g. art direction docs, more furniture, fishing depth, or another NPC/enemy).

## Day 41 - 2026-12-28
**Status:** Done
**What was done:** Art direction document. Created docs/ART_DIRECTION.md with overall style guidelines (16x16 limited-palette pixel art), biome/theme color palettes, priority texture list, and original concept notes for key enemies, bosses, and NPCs. Updated the three texture READMEs (nodes, entities, items) to link to the guide. Updated README.md. All content is original guidance only — no assets copied.
**Commits/files:** docs/ART_DIRECTION.md (new), mods/nodes/textures/README.md, mods/entities/textures/README.md, mods/items/textures/README.md, README.md, PROGRESS.md
**Notes/blockers:** Textures remain placeholders. This document is the reference for the next dedicated art pass. Can be expanded with more detailed silhouettes or example color swatches later.
**Next:** Optional further post-release content (e.g. actual texture creation following the guide, more furniture, fishing depth, another NPC/enemy, or sound placeholders).

## Day 42 - 2026-12-29
**Status:** Done
**What was done:** Added Timberdoor and Timberwindow as new building/furniture nodes. Both use simple nodebox shapes with existing placeholder textures. Updated housing.check_shelter so doors and windows are treated as solid barriers (do not leak the room volume). Added recipes (2 doors from planks+timber; 2 windows from planks+clearpane). Hearthward now sells them for Gel Residue. Original names and designs only. Improves shelter building options.
**Commits/files:** mods/housing/init.lua (new nodes + barrier logic), mods/crafting/init.lua (recipes), mods/entities/hearthward.lua (trades), README.md, PROGRESS.md
**Notes/blockers:** Doors/windows are currently solid (walkable=true) so they seal shelters cleanly; player passage can be added later with a simple toggle or doors mod integration. Textures remain placeholders (timber + turf). Shelter still requires timberstool + glowlantern.
**Next:** Optional further post-release content (e.g. functional doors with open/close, more furniture, actual texture art following ART_DIRECTION.md, fishing depth, or another NPC/enemy).

## Day 43 - 2026-12-30
**Status:** Done
**What was done:** Made Timber Doors functional. Right-click toggles between closed (walkable solid slab) and open (non-walkable swung nodebox) states. Both states count as barriers in housing.check_shelter so rooms remain valid whether the door is open or closed. Open variant drops the closed door item. Optional place_node sound on toggle. Original design only; builds directly on Day 42 doors.
**Commits/files:** mods/housing/init.lua (functional door + open variant + barrier update), README.md, PROGRESS.md
**Notes/blockers:** Facing is not yet directional (simple fixed open pose). Windows remain solid barriers. Textures still placeholders. Can expand later with proper facing/param2, multi-height doors, or dedicated door textures/sounds.
**Next:** Optional further post-release content (e.g. actual texture art following ART_DIRECTION.md, more furniture, fishing depth, another NPC/enemy, or directional doors).

## Day 44 - 2026-12-31
**Status:** Done
**What was done:** Made Timber Doors directional. Added paramtype2 = "facedir" to closed and open door variants (and windows) so they orient correctly based on placement facing. Open/close swaps preserve param2 so the door stays properly oriented. Nodeboxes and selection boxes rotate with facedir. Both states still count as shelter barriers. Original design only; builds on Days 42-43 doors.
**Commits/files:** mods/housing/init.lua (directional facedir doors + window), README.md, PROGRESS.md
**Notes/blockers:** Hinge side is fixed relative to facing (simple swung pose). No multi-block height yet. Textures remain placeholders. Can expand later with proper hinge selection, trapdoors, or dedicated door textures/sounds.
**Next:** Optional further post-release content (e.g. actual texture art following ART_DIRECTION.md, more furniture, fishing depth, another NPC/enemy, or trapdoors).

## Day 45 - 2027-01-01
**Status:** Done
**What was done:** Added functional directional Timber Trapdoors. Closed state is a thin horizontal floor/ceiling plate (walkable); open state is a vertical swung panel (passable). Both use paramtype2=facedir for orientation on placement and preserve facing on toggle. Right-click opens/closes. Both states count as barriers in housing.check_shelter so rooms stay valid. Added recipe (2 from planks + timber) and Hearthward trade. Original name/design only; builds on the door system from Days 42-44.
**Commits/files:** mods/housing/init.lua (trapdoor nodes + barrier update), mods/crafting/init.lua (recipe), mods/entities/hearthward.lua (trade), README.md, PROGRESS.md
**Notes/blockers:** Open pose is a simple side-swung vertical; no ceiling-specific variant or multi-block yet. Textures remain placeholders (reuse timber). Can expand later with dedicated textures, sounds, or more furniture.
**Next:** Optional further post-release content (e.g. actual texture art following ART_DIRECTION.md, more furniture, fishing depth, another NPC/enemy, or sound hooks).

## Day 46 - 2027-01-02
**Status:** Done
**What was done:** Added Timber Bookshelf (nodebox shelves with 8x3 inventory storage) and Timber Fence (thin walkable nodebox barrier). Both use placeholder timber textures. Bookshelf provides extra storage for bases; fence seals shelters and yards as a solid wall. Added recipes (bookshelf from planks+timber; 4 fences from planks+timber) and Hearthward trades. Original names/design only. Builds on housing/furniture system.
**Commits/files:** mods/housing/init.lua (new nodes), mods/crafting/init.lua (recipes), mods/entities/hearthward.lua (trades), README.md, PROGRESS.md
**Notes/blockers:** Textures are placeholders. Fence is fully walkable so blocks movement and flood-fill. Bookshelf inventory is simple (no special sorting). Can expand later with dedicated textures, books, or more furniture variants.
**Next:** Optional further post-release content (e.g. actual texture art following ART_DIRECTION.md, more furniture, fishing depth, another NPC/enemy, or sound hooks).
