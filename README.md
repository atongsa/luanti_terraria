# Luanti Terraria-Inspired 3D Game

A 3D voxel sandbox adventure game inspired by Terraria systems and progression, built on the Luanti (formerly Minetest) engine.

**Important legal note**: This is an original game *inspired by* classic 2D sandbox gameplay loops, progression, biomes, and systems. It does **not** copy any proprietary assets, names, music, exact art, or trademarks. All names, textures, models, and lore are original.

## Status

**v0.1 released** (Day 30 complete). Playable singleplayer MVP with layered world, biomes, early hardmode progression, three major bosses, NPCs + housing, crafting, events, UI polish, and balance pass. Ready for ContentDB packaging or local testing.

**Post-v0.1 (Day 31)**: Added Barterwight merchant NPC with simple trade formspec (buy early items for Gel Residue). Spawn with `/spawnbarterwight` or naturally on join.

**Post-v0.1 (Day 32)**: Added Gloombat (flying cave enemy) and Duskwalker (night surface enemy) with natural spawning. Test with `/spawngloombat` / `/spawnduskwalker` or explore underground/at night. Gloomtide now mixes in these enemies.

See [OUTLINE.md](OUTLINE.md) for the full plan.
See [PROGRESS.md](PROGRESS.md) for the 30-day log + post-release updates.
See [docs/CONTENTDB.md](docs/CONTENTDB.md) for packaging instructions.
See [docs/MULTIPLAYER.md](docs/MULTIPLAYER.md) for server hosting.
See [docs/BALANCE.md](docs/BALANCE.md) for balance notes.

## Features (v0.1 + Day 31-32)

- Layered procedural world (surface biomes → underground caves → underworld with lava)
- Biomes: forest (trees), desert, snow
- Early ores + hardmode ores (cobaline, mythral, adamantine)
- Tool, weapon, and armor progression (melee, ranged, magic)
- Three major bosses with phase mechanics (Gloomseer, Embermaw, Cogmaw)
- Early enemies: Gelblob, Gloombat (caves), Duskwalker (night surface)
- NPCs: Wayseer (guide/dialog + happiness) and Barterwight (merchant with trades)
- Housing system, crafting with workbench + furniture
- Day/night cycle, Gloomtide night event (with mixed enemy spawns)
- HUD (HP, defense, boss health bars), particles, screen shake, sound hooks
- Multiplayer-ready (server-authoritative)

## How to Install & Test

1. Clone this repo into your Luanti `games/` directory (or download a release zip).
2. Ensure the folder is named `luanti_terraria`.
3. Launch Luanti, select the game, create a new world.
4. Follow the testing steps below or explore freely.

### Quick Test Checklist
- World generates with surface biomes and underground layers.
- Craft tools/armor/weapons at the craftbench.
- Fight gelblobs, Gloombats (underground), and Duskwalkers (at night); summon bosses.
- Build a shelter for the Wayseer.
- Trigger hardmode by defeating Embermaw.
- Use `/progression`, `/equip`, `/time`, and other commands.
- Spawn or find the Barterwight and trade Gel Residue for items.
- Try `/spawngloombat` and `/spawnduskwalker` to test new enemies.

Full detailed testing steps from previous days remain valid (see prior README history or PROGRESS.md).

## Goals

- Procedural 3D world with layered biomes (surface → underground → deep caverns → underworld)
- Exploration, building, combat, boss progression
- Crafting, NPCs, events, hardmode-style progression
- Multiplayer support (native to Luanti)
- Fully moddable with Lua

## Tech Stack

- Engine: Luanti (latest stable)
- Scripting: Lua
- Map generation: Custom Lua mapgen
- Assets: Original voxel art / textures (placeholders in v0.1; replace with dedicated art)

## License

MIT License for code. See [LICENSE](LICENSE).
Assets are original placeholders and may be updated under compatible licenses.

## Contributing / Next Steps

After v0.1 the structure is clean for continued growth: more NPCs, bosses, biomes, dedicated textures/sounds, and balance from real playtests.
