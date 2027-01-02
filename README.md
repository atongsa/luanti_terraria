# Luanti Terraria-Inspired 3D Game

A 3D voxel sandbox adventure game inspired by Terraria systems and progression, built on the Luanti (formerly Minetest) engine.

**Important legal note**: This is an original game *inspired by* classic 2D sandbox gameplay loops, progression, biomes, and systems. It does **not** copy any proprietary assets, names, music, exact art, or trademarks. All names, textures, models, and lore are original.

## Status

**v0.1 released** (Day 30 complete). Playable singleplayer MVP with layered world, biomes, early hardmode progression, three major bosses, NPCs + housing, crafting, events, UI polish, and balance pass. Ready for ContentDB packaging or local testing.

**Post-v0.1 updates (Days 31-46)**: Barterwight merchant, Gloombat/Duskwalker enemies, consumable potions, temporary buffs, basic fishing (Timberrod + surface water pools), fishing expansion (weighted loot, rare Tidepearl, Tidecharm), Ripplemaw water predator, fishing bait system (Gelbait/Cragbait for improved catches), Hearthward builder NPC + new building blocks (ashbrick, sandbrick) + timberbed, CragCrawler (tough deeper-cave enemy), art direction document, timberdoor + timberwindow (shelter-compatible barriers), functional open/close Timber Doors, directional Timber Doors (facedir), directional functional Timber Trapdoors, and Timber Bookshelf (storage) + Timber Fence (barrier).

See [OUTLINE.md](OUTLINE.md) for the full plan.
See [PROGRESS.md](PROGRESS.md) for the 30-day log + post-release updates.
See [docs/CONTENTDB.md](docs/CONTENTDB.md) for packaging instructions.
See [docs/MULTIPLAYER.md](docs/MULTIPLAYER.md) for server hosting.
See [docs/BALANCE.md](docs/BALANCE.md) for balance notes.
See [docs/ART_DIRECTION.md](docs/ART_DIRECTION.md) for texture style, palettes, and priority guidance.

## Features (v0.1 + Days 31-46)

- Layered procedural world (surface biomes → underground caves → underworld with lava) + surface water pools
- Biomes: forest (trees), desert, snow
- Early ores + hardmode ores (cobaline, mythral, adamantine)
- Tool, weapon, and armor progression (melee, ranged, magic) + Timberrod fishing (weighted catches including rare Tidepearl; bait improves odds)
- Three major bosses with phase mechanics (Gloomseer, Embermaw, Cogmaw)
- Early enemies: Gelblob, Gloombat (caves), Duskwalker (night surface), Ripplemaw (water pools), CragCrawler (deeper caves)
- NPCs: Wayseer (guide/dialog + happiness), Barterwight (merchant with trades), and Hearthward (builder supplies)
- Housing system, crafting with workbench + furniture (including timberbed, directional functional timberdoor, timberwindow, timbertrapdoor, timberbookshelf storage, and timberfence barriers)
- Day/night cycle, Gloomtide night event (with mixed enemy spawns)
- HUD (HP, defense, boss health bars), particles, screen shake, sound hooks, temporary buffs, Tidecharm
- Multiplayer-ready (server-authoritative)
- Art direction guide for consistent original textures

## How to Install & Test

1. Clone this repo into your Luanti `games/` directory (or download a release zip).
2. Ensure the folder is named `luanti_terraria`.
3. Launch Luanti, select the game, create a new world.
4. Follow the testing steps below or explore freely.

### Quick Test Checklist
- World generates with surface biomes, underground layers, and occasional water pools (forest/snow).
- Craft tools/armor/weapons at the craftbench, including Timberrod, Tidecharm (once you have a Tidepearl), Gelbait, and Cragbait.
- Fish near water with the Timberrod (right-click) for early resources or rare Tidepearl (2s cooldown). Carry bait in inventory for better weighted catches (bait is auto-consumed on cast).
- Fight gelblobs, Gloombats (underground), Duskwalkers (at night), Ripplemaws (in/near water pools), and CragCrawlers (deeper caves); summon bosses.
- Build a shelter for the Wayseer (use timberdoor/timberwindow/timbertrapdoor/timberfence as walls or floors; they count for enclosure). Place a Timber Door — it orients to your facing (facedir). Right-click to open or close it; the room stays valid either way. Place a Timber Trapdoor on a floor or ceiling for vertical access — it orients with facedir, right-click to open/close, and keeps the shelter valid. Place a Timber Bookshelf for extra storage or a Timber Fence for yard barriers.
- Trigger hardmode by defeating Embermaw.
- Use `/progression`, `/equip`, `/time`, `/buffs`, `/spawnripplemaw`, `/spawncragcrawler`, `/spawnhearthward`, and other commands.
- Spawn or find the Barterwight and trade Gel Residue for items.
- Spawn or find the Hearthward and buy building supplies (planks, bricks, ashbricks, sandbricks, furniture, doors, windows, trapdoors, bookshelves, fences).
- Craft or buy a Timberbed and rest on it. Craft Timberdoors, Timberwindows, Timbertrapdoors, Timber Bookshelves, and Timber Fences for better shelters. Open doors/trapdoors to walk through while keeping NPC housing valid.

Full detailed testing steps from previous days remain valid (see prior README history or PROGRESS.md).

## Goals

- Procedural 3D world with layered biomes (surface → underground → deep caverns → underworld)
- Exploration, building, combat, boss progression
- Crafting, NPCs, events, hardmode-style progression, fishing
- Multiplayer support (native to Luanti)
- Fully moddable with Lua

## Tech Stack

- Engine: Luanti (latest stable)
- Scripting: Lua
- Map generation: Custom Lua mapgen
- Assets: Original voxel art / textures (placeholders in v0.1; replace with dedicated art — see docs/ART_DIRECTION.md)

## License

MIT License for code. See [LICENSE](LICENSE).
Assets are original placeholders and may be updated under compatible licenses.

## Contributing / Next Steps

After v0.1 the structure is clean for continued growth: more NPCs, bosses, biomes, dedicated textures/sounds (guided by docs/ART_DIRECTION.md), fishing depth, and balance from real playtests.
