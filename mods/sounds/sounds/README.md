# Sounds Placeholders

Place original .ogg sound files in this directory (mods/sounds/sounds/).

Expected files (all original compositions/effects):

- dig_node.ogg          -- general dig
- dig_stone.ogg         -- mining stone/cragstone
- dig_wood.ogg          -- chopping timber
- dig_soil.ogg          -- digging soil/turf
- hit_entity.ogg        -- hitting an enemy (gelblob etc.)
- player_hurt.ogg       -- player takes damage
- tool_break.ogg        -- tool breaks
- bow_shoot.ogg         -- timberbow fire
- magic_cast.ogg        -- sparkstaff cast
- boss_spawn.ogg        -- boss summoned (Gloomseer, Cogmaw, Embermaw)
- boss_phase.ogg        -- boss phase change
- boss_death.ogg        -- boss defeated
- day_ambient.ogg       -- looping daytime background (forest/surface)
- night_ambient.ogg     -- looping nighttime background
- gloomtide_music.ogg   -- Gloomtide event music
- footstep.ogg          -- optional footsteps
- place_node.ogg        -- placing a block

The game will attempt to play these via minetest.sound_play(). Missing files produce console warnings but do not crash.

All audio must be original (no Terraria or copyrighted sounds).
