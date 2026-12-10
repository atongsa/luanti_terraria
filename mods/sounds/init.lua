-- Sounds mod
-- Day 25: Sound effects + basic music hooks
-- Provides a simple API and hooks for SFX and ambient/event music.
-- Expects original .ogg files in mods/sounds/sounds/ (see README there).
-- Missing files log warnings but do not break the game.

core.log("action", "[sounds] Sounds mod loaded")

sounds = sounds or {}

-- Helper to play a sound safely
function sounds.play(name, spec)
    if not name or name == "" then return nil end
    spec = spec or {}
    -- Default gain and max_hear_distance
    spec.gain = spec.gain or 1.0
    spec.max_hear_distance = spec.max_hear_distance or 32
    local handle = minetest.sound_play(name, spec)
    if not handle then
        -- Silent fail if sound missing (common during early development)
        -- core.log("action", "[sounds] Could not play (missing?): " .. name)
    end
    return handle
end

-- Stop a previously started looping sound
function sounds.stop(handle)
    if handle then
        minetest.sound_stop(handle)
    end
end

-- Current music state
local current_music = nil
local current_music_name = nil

local function set_music(name, loop, gain)
    if current_music_name == name then return end  -- already playing
    if current_music then
        sounds.stop(current_music)
        current_music = nil
    end
    if not name then
        current_music_name = nil
        return
    end
    current_music_name = name
    local spec = {
        gain = gain or 0.4,
        loop = loop ~= false,  -- default loop
        to_player = nil,       -- global for all players
    }
    current_music = sounds.play(name, spec)
    core.log("action", "[sounds] Music changed to: " .. name)
end

-- Time-of-day and event music
local last_tod_check = 0
minetest.register_globalstep(function(dtime)
    last_tod_check = last_tod_check + dtime
    if last_tod_check < 5 then return end  -- check every 5 seconds
    last_tod_check = 0

    local tod = minetest.get_timeofday()
    local is_night = (tod < 0.25 or tod > 0.75)
    local event_active = events and events.is_active and events.is_active("gloomtide")

    if event_active then
        set_music("gloomtide_music", true, 0.5)
    elseif is_night then
        set_music("night_ambient", true, 0.35)
    else
        set_music("day_ambient", true, 0.35)
    end
end)

-- Digging sounds
minetest.register_on_dignode(function(pos, oldnode, digger)
    if not digger or not digger:is_player() then return end
    local name = oldnode.name or ""
    local sound = "dig_node"
    if name:find("cragstone") or name:find("ore") or name:find("ashrock") then
        sound = "dig_stone"
    elseif name:find("timber") or name:find("plank") then
        sound = "dig_wood"
    elseif name:find("soil") or name:find("turf") or name:find("sand") then
        sound = "dig_soil"
    end
    sounds.play(sound, {pos = pos, gain = 0.8})
end)

-- Placing sounds
minetest.register_on_placenode(function(pos, newnode, placer)
    if placer and placer:is_player() then
        sounds.play("place_node", {pos = pos, gain = 0.6})
    end
end)

-- Player hurt (approximate via HP change)
minetest.register_on_player_hpchange(function(player, hp_change, reason)
    if hp_change < 0 and player:is_player() then
        sounds.play("player_hurt", {to_player = player:get_player_name(), gain = 0.7})
    end
    return hp_change
end, false)  -- not priority, let other handlers run

-- Chat command for testing
minetest.register_chatcommand("playsound", {
    params = "<sound_name> [gain]",
    description = "Play a test sound (e.g. dig_node, boss_spawn)",
    func = function(name, param)
        local parts = param:split(" ")
        local sname = parts[1]
        if not sname or sname == "" then
            return false, "Usage: /playsound <name> [gain]"
        end
        local gain = tonumber(parts[2]) or 1.0
        local player = minetest.get_player_by_name(name)
        local pos = player and player:get_pos() or {x=0,y=0,z=0}
        sounds.play(sname, {pos = pos, gain = gain, to_player = name})
        return true, "Played " .. sname
    end,
})

minetest.register_chatcommand("stopmusic", {
    description = "Stop current background music",
    func = function(name)
        set_music(nil)
        return true, "Music stopped"
    end,
})

-- Expose for other mods
sounds.set_music = set_music

core.log("action", "[sounds] Sound API, dig/place hooks, HP hurt, time/event music, and test commands registered")
