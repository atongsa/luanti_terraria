# Packaging for ContentDB (v0.1)

This game is structured as a standard Luanti game folder ready for ContentDB submission or local installation.

## Local Installation
1. Clone or download this repository.
2. Place the entire folder (containing `game.conf` and `mods/`) into your Luanti `games/` directory.
3. Rename the folder to `luanti_terraria` if it is not already.
4. Launch Luanti and select the game.

## ContentDB Submission
ContentDB accepts games as zip archives or via GitHub integration (recommended).

### Recommended: GitHub Release
1. Ensure the repository is public.
2. Create a GitHub release tagged `v0.1` (or the desired version) with the notes from this file and `README.md`.
3. On ContentDB, submit the game using the GitHub repository URL and point to the release tag.
4. ContentDB will package it automatically. Include screenshots and a short description matching `game.conf`.

### Manual Zip Packaging
1. Download the source as a zip from the GitHub release or main branch.
2. Extract and ensure the root contains `game.conf`, `mods/`, `README.md`, and `LICENSE`.
3. Zip the contents (not the parent folder) so that `game.conf` is at the root of the archive.
4. Upload the zip to ContentDB as a game.

## Metadata Checklist
- `game.conf`: name, description, author, release = 0.1
- `LICENSE`: MIT (code); assets are original placeholders and may be replaced under the same or compatible license.
- No Terraria trademarks, names, or assets are used.
- All content is original. Mechanics are inspired by classic 2D sandbox progression systems.

## Post-Release Notes
- Add original .ogg sound files to `mods/sounds/sounds/` for full audio.
- Replace placeholder textures (see texture READMEs in each mod) with dedicated original art.
- Further balance and content can continue after v0.1.

This completes the 30-day MVP packaging.
