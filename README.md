# Luanti Terraria-Inspired 3D Game

A 3D voxel sandbox adventure game inspired by Terraria, built on the Luanti (formerly Minetest) engine.

**Important legal note**: This is an original game *inspired by* Terraria's gameplay loop, progression, biomes, and systems. It will **not** copy Terraria's assets, names, music, exact art, or proprietary content. All names, textures, models, and lore will be original.

## Status

Day 29 complete: Balance pass + bug fixing. Tuned gelblob HP, early armor defense, tool durability, mana regen, and boss HP/damage. Fixed projectiles so they damage all entities (including bosses) and a HUD update loop bug. Added `docs/BALANCE.md`. Previous features remain in place.

See [OUTLINE.md](OUTLINE.md) for the full plan and 30-day roadmap.
See [PROGRESS.md](PROGRESS.md) for daily logs.
See [docs/MULTIPLAYER.md](docs/MULTIPLAYER.md) for server hosting guide.
See [docs/BALANCE.md](docs/BALANCE.md) for balance notes.

## How to test

1. Clone this repo into your Luanti `games/` directory (or symlink).
2. Rename the folder to `luanti_terraria` if needed.
3. Launch Luanti, select the game, create a new world.
4. It should generate a layered world with varying biomes: forest (turf + occasional trees), desert (sand), snow. Underground has cragstone with early ores (copral near surface, others deeper). Caves still present.
5. Movement should feel snappier with higher jumps and floatier gravity. Falling more than ~8 blocks deals custom damage (reduced if armor equipped).
6. Dig timber and craft a Craftbench (2x2 timber) or `/giveme crafting:craftbench`. Place it and right-click to open the 3x3 crafting grid. Craft tools from timber/cragstone/soil. Craft hide armor and gel charm from gel residue (drop from gelblobs). Craft timberbow (timber) and pointed arrows (cragstone + timber, yields 8). Craft Gloom Lens from gel residue + cragstone. Craft Glowlantern and Timber Stool for shelters. Craft Sparkstaff from gel residue + timber. Craft Ember Guide from Gloom Shard + ashrock + gel residue. After hardmode, craft Cobaline Pick / Mythral Blade / Adamantine Pick from the new ores. Craft Cog Lens from Ember Core + cobaline ore + gel residue. Craft timberplanks (from timber), cragbricks (from cragstone), clearpanes (from sand), timberrails (from planks), chromabrush (gel residue + timber), and furniture (timbertable, timberchair, timberchest).
7. Give yourself tools with `/giveme items:cragpick` (or timberaxe, soilscoop, shortblade) and confirm they dig the matching nodes at reasonable speeds and lose durability. Ores dig with cragpick.
8. Observe the day/night cycle: lighting on the surface changes from bright day to dark night. Use `/time` to view current time of day, or `/time 0.5` (noon) / `/time 0` (midnight) to jump the clock. Confirm sky, sun, and stars appear appropriately.
9. Test combat: `/spawnblob` to spawn a gelblob. It hops toward you and damages on close contact. Punch it (preferably with the shortblade) until it dies and drops gel residue. Confirm knockback and no Lua errors.
10. Test equipment: `/giveme items:hide_tunic` (or other hide pieces / gel_charm). Use `/equip` to open the equipment formspec. Place matching armor in the correct slots (head/chest/legs/feet/accessories). Defense total is shown. Take damage from a gelblob or a fall and confirm reduced damage. Confirm no Lua errors in the console.
11. Test ranged: `/giveme items:timberbow` and `/giveme items:pointed_arrow 16` (or craft them). Wield the timberbow and left-click/use it while having arrows in inventory. An arrow projectile should fly in your look direction, hit a gelblob or boss (damaging it via punch logic) or a wall (disappear), and consume one arrow + wear the bow. Confirm no Lua errors.
12. Test first boss: Craft or `/giveme items:gloom_lens`. At night (`/time 0` or wait), use the lens to summon the Gloomseer (large floating cube). It will dash at you, deal contact damage, spawn gelblob minions, and switch to a faster phase 2 when damaged enough. Defeat it for gel residue + Gloom Shard. Alternatively use `/spawngloomseer`. Confirm phase change message, drops, and no Lua errors. After defeat, run `/progression` — it should list gloomseer as defeated. Use `/resetprogression` to clear flags if needed.
13. Test NPC: Use `/spawnwayseer` or join a new world (natural spawn after a few seconds near surface). Right-click the tall brown cube to open the Wayseer dialog formspec with a random tip. Confirm it is friendly (punching shows a chat message and does not kill it). Confirm no Lua errors.
14. Test housing: Craft or `/giveme housing:glowlantern` and `/giveme housing:timberstool`. Build a small enclosed room (solid walls/floor/ceiling), place the lantern and stool inside, stand in the room and run `/checkshelter`. It should report a valid shelter. Spawn a Wayseer nearby; after a short time it should teleport into the room and show "(housed)" in its dialog. Confirm no Lua errors.
15. Test magic: Observe the mana HUD (bottom of screen, starts at 100). Use `/mana` to check or set it. Craft or `/giveme items:sparkstaff`. Wield the Sparkstaff and left-click/use it. It should consume 15 mana and fire a green sparkbolt projectile that damages gelblobs, bosses, or vanishes on solid nodes. Mana regenerates over time (slower than before). Confirm no Lua errors.
16. Test progression: Defeat the Gloomseer (as above), then use `/progression` to confirm the flag is set. Restart the world and confirm it persists. Use `/resetprogression` to clear.
17. Test underworld: Dig or explore downward past Y ≈ -90 (or use creative / give yourself a way down). The solid material should switch to ashrock. Look for open spaces containing glowing moltenflow (lava) that deals damage on contact. Confirm no Lua errors.
18. Test hardmode boss: Go deep into the underworld (Y < -70). Craft or `/giveme items:ember_guide` and use it, or use `/spawnembermaw`. The large Embermaw cube will advance toward you, deal contact damage, and shoot glowing emberbolts. It has a phase 2 when damaged enough. Defeat it to drop an Ember Core + gel residue, mark the boss defeated, and activate hardmode (chat announcement "Hardmode has begun! The world transforms..."). Run `/progression` to confirm both the boss and Hardmode: Yes. Use `/resetprogression` to clear. Confirm no Lua errors.
19. Test hardmode ores + tools: After hardmode is active, dig underground (or explore new chunks) to find cobaline/mythral/adamantine ores, or use `/spawnhardmodeores` (near you). Early tools (cragpick) struggle with them; craft or `/giveme items:cobaline_pick` (and higher) to mine efficiently. Craft the mythral_blade for better melee. Confirm ores drop, tools dig faster with higher durability, and no Lua errors.
20. Test Gloomtide event: Use `/startgloomtide` (works any time; auto-starts rarely on nights). Sky should tint dark red and gelblobs should spawn more frequently near you. Use `/eventstatus` to check. Use `/time 0.5` to reach day and confirm it ends (or `/stopgloomtide`). Confirm chat announcements and no Lua errors.
21. Test mechanical boss: At night (`/time 0`), craft or `/giveme items:cog_lens` and use it, or use `/spawncogmaw`. The large Cogmaw cube hovers, dashes toward you, shoots cogbolts, and in later phases spawns gelblob minions while accelerating. It has three phases with chat announcements and visual changes. Defeat it to drop a Cog Core + gel residue and mark the boss defeated. Run `/progression` to confirm cogmaw is listed. Confirm no Lua errors.
22. Test NPC happiness: Spawn a Wayseer (`/spawnwayseer`). Right-click it to see happiness status and biome in the dialog. Use `/npchappiness` for a chat summary. Move to a desert (sand surface) and wait a few seconds — happiness should drop and tips become more negative. Build a valid shelter in a forest and confirm it rises (housed + preferred biome). Confirm no Lua errors.
23. Test building blocks + painting + furniture: Craft or `/giveme nodes:timberplank`, `nodes:cragbrick`, `nodes:clearpane`, `nodes:timberrail`, `items:chromabrush`, `housing:timbertable`, `housing:timberchair`, `housing:timberchest`. Place the blocks. Wield the Chroma Brush and use it on a timberplank to cycle through crimson/azure/verdant/gilded variants. Place the table/chair and right-click the chest to open its inventory. Confirm no Lua errors.
24. Test cave decorations + ambient: Dig underground into caves. Look for cragspikes, dampmoss, glowing glintcrystals, hanging cavevines, and non-walkable cavewall/deepwall nodes near solid stone. When your Y is below 0, occasional faint dust particles should float nearby. Confirm no Lua errors.
25. Test sounds + music: Dig nodes (should attempt dig sounds), punch gelblobs (hit_entity), take damage (player_hurt), fire bow/magic or summon bosses (bow_shoot/magic_cast/boss_spawn). Background music should switch between day_ambient / night_ambient (use `/time`) and gloomtide_music during `/startgloomtide`. Use `/playsound dig_node` (or other names) to test individual clips. Missing .ogg files produce console warnings only. Confirm no Lua errors. Add original .ogg files to `mods/sounds/sounds/` for full audio.
26. Test particles, death animations, and screen shake: `/spawnblob` and punch the gelblob — green particles appear on each hit. When it dies it briefly shrinks then bursts into particles before vanishing. Take damage (from a gelblob or a high fall) — your view should briefly jitter (screen shake). Fire a timberbow or sparkstaff and watch small impact particles when the projectile hits a wall or enemy. Defeat a Gloomseer for a larger death particle burst. Use `/testeffects` to manually trigger a burst + shake. Confirm no Lua errors.
27. Test UI polish and boss bars: Observe the bottom-left HP and Defense text (updates when damaged or when armor is equipped). Use `/equip` to open the improved equipment formspec. Spawn any boss (`/spawngloomseer`, `/spawnembermaw`, or `/spawncogmaw`) and move near it — a boss health bar should appear at the top of the screen showing the name, current/max HP, and phase number after it transitions. The bar should disappear when the boss dies or you move far away. Confirm no Lua errors.
28. Test multiplayer: Follow the guide in [docs/MULTIPLAYER.md](docs/MULTIPLAYER.md). Start a server, join with a second client, verify shared world state (blocks, bosses, progression, events), player announcements, and `/players`. Confirm no Lua errors.
29. Test balance changes: Equip full hide armor and confirm higher Defense. Fight a Gloomseer with arrows/sparkbolts (should take damage). Note slightly tougher gelblobs and slower mana regen. See [docs/BALANCE.md](docs/BALANCE.md) for details.

## Goals

- Procedural 3D world with layered biomes (surface → underground → deep caverns → underworld)
- Exploration, building, combat, boss progression
- Crafting, NPCs, events, hardmode-style progression
- Multiplayer support (native to Luanti)
- Fully moddable with Lua

## Tech Stack

- Engine: Luanti (latest stable)
- Scripting: Lua
- Map generation: Custom Lua mapgen + engine mapgens
- Assets: Original voxel art / textures

## License

To be decided (likely LGPL or MIT for code, CC for assets).
