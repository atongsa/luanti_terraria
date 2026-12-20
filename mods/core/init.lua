-- Core mod for Luanti Terraria-inspired game
-- Day 4: Player physics tuning (speed, jump, gravity, fall damage)
-- Day 7: Day/night cycle + basic time-of-day lighting
-- Day 15: Mana system for magic weapons
-- Day 24: Ambient cave effects (dust particles underground)
-- Day 26: Particle effects, death animations, screen shake API
-- Day 28: Multiplayer basics (join/leave announcements, /players command)
-- Day 29: Balance pass (slower mana regen)
-- Day 34: Temporary buffs / status effects system (regeneration, swiftness)

core.log("action", "[core] Luanti Terraria-inspired game core mod loaded")

-- Physics overrides for Terraria-like platforming feel in 3D
-- Higher jump, slightly faster movement, lower gravity for floatier jumps
local PHYSICS = {
    speed = 1.2,      -- movement speed multiplier
    jump = 1.8,       -- jump height multiplier
    gravity = 0.7,    -- lower gravity for floatier feel
    sneak = 1.0,
    sneak_glitch = false,
    new_move = true,  -- use improved movement if available
}

-- Custom fall damage: safe fall height ~8 blocks, then scaling damage
-- Cancels engine fall damage and applies our own
local SAFE_FALL = 8
local DAMAGE_PER_BLOCK = 2

local last_y = {}
local is_falling = {}

-- Day 15: Mana system
local MAX_MANA = 100
local MANA_REGEN_RATE = 5  -- mana per second (balanced down from 8)
local mana_hud = {}

local function get_mana(player)
    if not player then return 0 end
    local meta = player:get_meta()
    local m = meta:get_float("mana")
    if m == 0 and meta:get("mana") == nil then
        -- First time, initialize to max
        m = MAX_MANA
        meta:set_float("mana", m)
    end
    return m
end

local function set_mana(player, amount)
    if not player then return end
    amount = math.max(0, math.min(MAX_MANA, amount))
    player:get_meta():set_float("mana", amount)
    -- Update HUD
    local name = player:get_player_name()
    if mana_hud[name] then
        player:hud_change(mana_hud[name], "text", string.format("Mana: %d / %d", math.floor(amount), MAX_MANA))
    end
end

local function consume_mana(player, amount)
    local cur = get_mana(player)
    if cur >= amount then
        set_mana(player, cur - amount)
        return true
    end
    return false
end

-- Export for other mods
core.get_mana = get_mana
core.set_mana = set_mana
core.consume_mana = consume_mana
core.max_mana = MAX_MANA

-- Day 34: Temporary buffs / status effects
-- Simple in-memory buff tracker with end times (short durations, cleared on leave)
local player_buffs = {}  -- name -> {buff_name = end_gametime}
local regen_accum = {}   -- for timed healing

function core.apply_buff(player, buff_name, duration)
    if not player or not buff_name or not duration then return end
    local name = player:get_player_name()
    player_buffs[name] = player_buffs[name] or {}
    local end_time = minetest.get_gametime() + duration
    player_buffs[name][buff_name] = end_time

    -- Immediate effects
    if buff_name == "swiftness" then
        local override = table.copy(PHYSICS)
        override.speed = PHYSICS.speed * 1.5
        player:set_physics_override(override)
    end

    minetest.chat_send_player(name, "You feel the effects of " .. buff_name .. "! (" .. math.floor(duration) .. "s)")
    core.log("action", "[core] Applied buff " .. buff_name .. " to " .. name .. " for " .. duration .. "s")
end

function core.has_buff(player, buff_name)
    if not player then return false end
    local name = player:get_player_name()
    local buffs = player_buffs[name]
    if not buffs or not buffs[buff_name] then return false end
    return buffs[buff_name] > minetest.get_gametime()
end

local function process_buffs(dtime)
    local now = minetest.get_gametime()
    for name, buffs in pairs(player_buffs) do
        local player = minetest.get_player_by_name(name)
        if not player then
            player_buffs[name] = nil
            regen_accum[name] = nil
        else
            local to_remove = {}
            for buff_name, end_time in pairs(buffs) do
                if now >= end_time then
                    table.insert(to_remove, buff_name)
                    -- Restore effects
                    if buff_name == "swiftness" then
                        player:set_physics_override(PHYSICS)
                        minetest.chat_send_player(name, "The swiftness effect has worn off.")
                    elseif buff_name == "regeneration" then
                        minetest.chat_send_player(name, "The regeneration effect has worn off.")
                    end
                    core.log("action", "[core] Buff " .. buff_name .. " expired for " .. name)
                else
                    -- Ongoing effects
                    if buff_name == "regeneration" then
                        regen_accum[name] = (regen_accum[name] or 0) + dtime
                        if regen_accum[name] >= 2.0 then
                            local hp = player:get_hp()
                            local props = player:get_properties()
                            local max_hp = (props and props.hp_max) or 20
                            if hp < max_hp then
                                player:set_hp(math.min(max_hp, hp + 1))
                                if core.effects and core.effects.particle_burst then
                                    local pos = player:get_pos()
                                    if pos then
                                        core.effects.particle_burst(pos, "nodes_turf.png", 4, 0.6, 0.6)
                                    end
                                end
                            end
                            regen_accum[name] = 0
                        end
                    end
                end
            end
            for _, bn in ipairs(to_remove) do
                buffs[bn] = nil
            end
            if next(buffs) == nil then
                player_buffs[name] = nil
            end
        end
    end
end

-- Day 26: Effects API (particles, screen shake, death helpers)
core.effects = {}

function core.effects.particle_burst(pos, texture, count, size, expiration)
    if not pos or not texture then return end
    count = count or 16
    size = size or 1.2
    expiration = expiration or 1.5
    for i = 1, count do
        minetest.add_particle({
            pos = {x = pos.x + (math.random() - 0.5) * 0.8, y = pos.y + (math.random() - 0.5) * 0.8, z = pos.z + (math.random() - 0.5) * 0.8},
            velocity = {x = (math.random() - 0.5) * 4, y = math.random() * 3 + 1, z = (math.random() - 0.5) * 4},
            acceleration = {x = 0, y = -6, z = 0},
            expirationtime = expiration * (0.6 + math.random() * 0.8),
            size = size * (0.7 + math.random() * 0.6),
            texture = texture,
            glow = 2,
        })
    end
end

local shake_state = {}  -- name -> {intensity, remaining, original_offset}

function core.effects.screen_shake(player, intensity, duration)
    if not player then return end
    local name = player:get_player_name()
    intensity = intensity or 0.4
    duration = duration or 0.4
    local original = player:get_eye_offset()
    shake_state[name] = {
        intensity = intensity,
        remaining = duration,
        original = original,
    }
end

-- Process screen shake in globalstep
local function process_screen_shakes(dtime)
    for name, state in pairs(shake_state) do
        local player = minetest.get_player_by_name(name)
        if not player or state.remaining <= 0 then
            if player and state.original then
                player:set_eye_offset(state.original, state.original)
            end
            shake_state[name] = nil
        else
            state.remaining = state.remaining - dtime
            local jitter = state.intensity * (state.remaining / 0.4)  -- fade out
            local ox = (math.random() - 0.5) * jitter * 2
            local oy = (math.random() - 0.5) * jitter * 1.5
            local oz = (math.random() - 0.5) * jitter * 2
            player:set_eye_offset({x = ox, y = oy, z = oz}, {x = ox, y = oy, z = oz})
        end
    end
end

minetest.register_on_joinplayer(function(player)
    local name = player:get_player_name()
    player:set_physics_override(PHYSICS)
    last_y[name] = player:get_pos().y
    is_falling[name] = false
    core.log("action", "[core] Applied physics overrides to " .. name)

    -- Day 28: Multiplayer join announcement
    minetest.chat_send_all("*** " .. name .. " joined the world ***")

    -- Day 7: Basic sky for time-of-day lighting (engine handles sunlight fade)
    player:set_sky({
        base_color = {r=135, g=206, b=235},
        type = "regular",
        clouds = true,
    })
    player:set_sun({
        visible = true,
        sunrise_visible = true,
    })
    player:set_moon({
        visible = true,
    })
    player:set_stars({
        visible = true,
        count = 1000,
    })

    -- Day 15: Init mana and simple text HUD
    get_mana(player)  -- ensure initialized
    local hud_id = player:hud_add({
        hud_elem_type = "text",
        position = {x = 0.5, y = 0.95},
        offset = {x = 0, y = -20},
        text = string.format("Mana: %d / %d", math.floor(get_mana(player)), MAX_MANA),
        alignment = {x = 0, y = 0},
        scale = {x = 100, y = 100},
        number = 0x00CCFF,
    })
    mana_hud[name] = hud_id
end)

minetest.register_on_leaveplayer(function(player)
    local name = player:get_player_name()
    last_y[name] = nil
    is_falling[name] = nil
    mana_hud[name] = nil
    shake_state[name] = nil
    player_buffs[name] = nil
    regen_accum[name] = nil
    -- Day 28: Multiplayer leave announcement
    minetest.chat_send_all("*** " .. name .. " left the world ***")
end)

-- Cancel default engine fall damage so we control it
minetest.register_on_player_hpchange(function(player, hp_change, reason)
    if reason and reason.type == "fall" then
        return 0  -- cancel
    end
    -- Day 26: Screen shake on damage
    if hp_change < 0 then
        core.effects.screen_shake(player, 0.6, 0.35)
    end
    return hp_change
end, true)

-- Track falls and apply custom damage on landing + mana regen + ambient cave effects + shake processing + buffs
minetest.register_globalstep(function(dtime)
    process_screen_shakes(dtime)
    process_buffs(dtime)

    for _, player in ipairs(minetest.get_connected_players()) do
        local name = player:get_player_name()
        if not last_y[name] then
            last_y[name] = player:get_pos().y
            is_falling[name] = false
        end

        local pos = player:get_pos()
        local vel = player:get_velocity()
        local y = pos.y

        if vel and vel.y < -1.0 then
            is_falling[name] = true
        elseif is_falling[name] and vel and math.abs(vel.y) < 0.5 then
            -- Landed
            local fall_dist = last_y[name] - y
            if fall_dist > SAFE_FALL then
                local damage = math.floor((fall_dist - SAFE_FALL) * DAMAGE_PER_BLOCK)
                if damage > 0 then
                    local hp = player:get_hp()
                    player:set_hp(math.max(0, hp - damage))
                    core.log("action", "[core] Fall damage " .. damage .. " to " .. name .. " (fell " .. math.floor(fall_dist) .. " blocks)")
                    -- Extra shake for hard landings
                    core.effects.screen_shake(player, 0.8, 0.5)
                    core.effects.particle_burst(pos, "nodes_soil.png", 12, 1.0, 1.2)
                end
            end
            is_falling[name] = false
        end

        last_y[name] = y

        -- Mana regeneration
        local current = get_mana(player)
        if current < MAX_MANA then
            local regen = MANA_REGEN_RATE * dtime
            set_mana(player, current + regen)
        end

        -- Day 24: Ambient cave dust particles when underground
        if y < 0 and math.random() < 0.05 then
            minetest.add_particle({
                pos = {x = pos.x + (math.random() - 0.5) * 2, y = pos.y + math.random(), z = pos.z + (math.random() - 0.5) * 2},
                velocity = {x = 0, y = 0.05, z = 0},
                acceleration = {x = 0, y = 0.01, z = 0},
                expirationtime = 3,
                size = 0.8,
                texture = "nodes_cragstone.png^[opacity:80",
                glow = 1,
            })
        end
    end
end)

-- Day 7: Ensure day/night cycle is active with reasonable speed
-- time_speed 72 ≈ full day cycle in about 20 minutes real time (engine default-ish)
-- 0 = midnight, 0.25 = sunrise, 0.5 = noon, 0.75 = sunset
minetest.settings:set("time_speed", "72")

-- Start new worlds near sunrise for visibility
minetest.register_on_newplayer(function(player)
    minetest.set_timeofday(0.25)
    core.log("action", "[core] Set initial timeofday to sunrise for new player")
end)

-- Also set on first join if time is still default midnight
minetest.register_on_joinplayer(function(player)
    local tod = minetest.get_timeofday()
    if tod < 0.01 or tod > 0.99 then
        minetest.set_timeofday(0.25)
    end
end)

-- Simple chat command for testing the cycle
minetest.register_chatcommand("time", {
    params = "[0.0-1.0]",
    description = "Get or set time of day (0=midnight, 0.5=noon)",
    func = function(name, param)
        if param == "" then
            local tod = minetest.get_timeofday()
            return true, string.format("Current time of day: %.3f", tod)
        end
        local t = tonumber(param)
        if t and t >= 0 and t <= 1 then
            minetest.set_timeofday(t)
            return true, string.format("Time of day set to %.3f", t)
        end
        return false, "Usage: /time [0.0 to 1.0]"
    end,
})

-- Day 15: Mana debug command
minetest.register_chatcommand("mana", {
    params = "[amount]",
    description = "Get or set your mana",
    func = function(name, param)
        local player = minetest.get_player_by_name(name)
        if not player then return false, "Player not found" end
        if param == "" then
            return true, string.format("Mana: %d / %d", math.floor(get_mana(player)), MAX_MANA)
        end
        local amt = tonumber(param)
        if amt then
            set_mana(player, amt)
            return true, string.format("Mana set to %d", math.floor(get_mana(player)))
        end
        return false, "Usage: /mana [0-100]"
    end,
})

-- Day 26: Test command for effects
minetest.register_chatcommand("testeffects", {
    description = "Trigger a particle burst and screen shake on yourself",
    func = function(name)
        local player = minetest.get_player_by_name(name)
        if not player then return false, "Player not found" end
        local pos = player:get_pos()
        core.effects.particle_burst(pos, "nodes_turf.png", 24, 1.5, 2.0)
        core.effects.screen_shake(player, 1.0, 0.6)
        return true, "Effects triggered"
    end,
})

-- Day 28: Multiplayer player list command
minetest.register_chatcommand("players", {
    description = "List currently connected players",
    func = function(name)
        local players = minetest.get_connected_players()
        if #players == 0 then
            return true, "No players connected."
        end
        local names = {}
        for _, p in ipairs(players) do
            table.insert(names, p:get_player_name())
        end
        return true, "Players online (" .. #players .. "): " .. table.concat(names, ", ")
    end,
})

-- Day 34: Debug command for buffs
minetest.register_chatcommand("buffs", {
    description = "List your active temporary buffs",
    func = function(name)
        local buffs = player_buffs[name]
        if not buffs or next(buffs) == nil then
            return true, "No active buffs."
        end
        local now = minetest.get_gametime()
        local list = {}
        for bn, et in pairs(buffs) do
            local remaining = math.max(0, math.floor(et - now))
            table.insert(list, bn .. " (" .. remaining .. "s)")
        end
        return true, "Active buffs: " .. table.concat(list, ", ")
    end,
})

core.log("action", "[core] Player physics tuning registered (Terraria-like 3D feel)")
core.log("action", "[core] Day/night cycle enabled with time_speed=72 and basic sky lighting")
core.log("action", "[core] Mana system registered (max 100, regen 5/s, HUD)")
core.log("action", "[core] Ambient cave dust particles enabled underground")
core.log("action", "[core] Effects API registered (particle bursts, screen shake)")
core.log("action", "[core] Multiplayer join/leave announcements and /players command registered")
core.log("action", "[core] Temporary buffs system registered (regeneration, swiftness)")
