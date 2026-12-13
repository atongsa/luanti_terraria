# Multiplayer Setup & Server Configuration

Luanti (Minetest) has native multiplayer support. This game is designed to work in multiplayer out of the box. All game logic (mapgen, entities, progression, events, etc.) runs on the server.

## Basic Server Configuration

Create or edit a `minetest.conf` file (global or per-world) with recommended settings for this game:

```
# Server identity
server_name = Luanti Terraria Inspired
server_description = A 3D voxel sandbox adventure inspired by Terraria. Original content only.
motd = Welcome to the Luanti Terraria-inspired world! Explore, build, fight bosses, and survive. Type /help for commands.

# Networking
port = 30000
max_users = 10
server_announce = false   # set to true to appear on the public server list

# Gameplay (matches singleplayer defaults)
enable_damage = true
creative_mode = false
time_speed = 72

# Security / privileges
disallow_empty_password = true
# default_password = change_me_immediately   # only for initial admin setup; remove after first join
# name = YourAdminName                       # first player with this name becomes admin

default_privs = interact,shout
```

**Important**:
- Restart the server after changing `minetest.conf`.
- The first player to join with the `name` set in config receives full admin privileges.
- Open UDP port 30000 (or your chosen port) on your firewall/router if hosting publicly.

## Starting a Server

### From the Luanti GUI
1. Select this game.
2. Create or select a world.
3. Choose "Host Server" / "Start Server" options if available, or use the dedicated server binary.

### Command line (recommended for dedicated servers)
```bash
luanti --server --worldname YourWorldName --gameid luanti_terraria --config /path/to/minetest.conf
```
(or `luantiserver` binary on some installs)

## Testing Multiplayer

1. Start the server as above.
2. On a second machine (or the same machine with another client instance), open Luanti → Join Game.
3. Enter the server address (localhost or IP) and port 30000.
4. Join with a different player name and password.

### What to verify
- Both players can move, dig, place blocks, and craft.
- Entities (gelblobs, bosses, NPCs, projectiles) are visible and interact correctly for all players.
- Progression flags (boss defeats, hardmode) are shared (world meta).
- Events (Gloomtide) affect the whole world.
- HUD elements, boss health bars, and screen shake appear for the relevant players.
- Chat commands work (`/time`, `/progression`, `/spawnblob`, etc.).
- Player join/leave announcements appear in chat.
- `/players` lists connected players.

## Notes
- Most systems are already multiplayer-safe (server-authoritative).
- Boss fights and events work for all players present.
- Inventory, equipment, and mana are per-player.
- For public servers, consider adding anti-grief mods later and carefully managing privileges.

See the main [README.md](../README.md) for singleplayer testing steps.
