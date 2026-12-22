# Packaging for ContentDB — Luanti Terraria Inspired (v0.1)

**Short description (for ContentDB listing):**  
A 3D voxel sandbox adventure inspired by classic 2D progression systems. Explore layered biomes, craft tools and weapons, fight multi-phase bosses, build towns for NPCs, trigger hardmode, and survive night events — all with original names and design.

**Long description:**

Luanti Terraria Inspired is a fully playable 3D voxel game built on the Luanti engine. It recreates the feel of classic sandbox progression (exploration → crafting → bosses → world transformation) while using completely original names, art direction, and content.

### Features
- Layered procedural world: surface biomes (forest, desert, snow) → underground caves → underworld with lava
- Early-game and hardmode ores with matching tool progression
- Three major multi-phase bosses (Gloomseer, Embermaw, Cogmaw)
- Early enemies including Gelblob, Gloombat, and Duskwalker
- Two NPCs: Wayseer (guide + housing) and Barterwight (merchant)
- Housing system with happiness, crafting stations, furniture, and painting
- Day/night cycle, Gloomtide night event, mana + magic weapons, potions & temporary buffs
- Basic fishing with Timberrod
- HUD with HP, defense, and live boss health bars
- Multiplayer-ready (server-authoritative)

All names, textures, and systems are original. No proprietary assets or trademarks are used.

### Status
v0.1 is a solid, playable MVP. Placeholder textures and sound hooks are in place; the core loop is complete and balanced for early-to-mid game.

## Local Installation
1. Clone or download this repository.
2. Place the folder into your Luanti `games/` directory and name it `luanti_terraria`.
3. Launch Luanti → select the game → create a new world.

## ContentDB Submission (Recommended)
1. Make the repository public if it is not already.
2. Create a GitHub Release tagged **v0.1** (see `RELEASE_NOTES.md`).
3. On ContentDB, submit the game using the GitHub repository URL and select the `v0.1` tag.
4. ContentDB will package it automatically. Add screenshots of the world, bosses, and UI.

## Manual Zip Packaging
1. Download the source zip from the GitHub release.
2. Ensure `game.conf`, `mods/`, `README.md`, and `LICENSE` are at the root of the archive.
3. Upload the zip to ContentDB as a game.

## Metadata Checklist
- `game.conf` — name, description, author, release = 0.1
- `LICENSE` — MIT for code
- Assets are original placeholders (replaceable under compatible licenses)
- No Terraria trademarks, official names, or assets

## After Release
- Replace placeholder textures with dedicated original art
- Add real `.ogg` sound files to `mods/sounds/sounds/`
- Continue content (more bosses, biomes, fishing depth, etc.)

Ready for public testing and ContentDB.
