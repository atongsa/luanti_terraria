-- Events mod
-- Day 20: Invasion / event system skeleton (Blood Moon style)
-- Day 32: Gloomtide now occasionally spawns Gloombat / Duskwalker for variety
-- Original name: Gloomtide — a rare night event with increased enemy spawns and red-tinted sky

core.log("action", "[events] Events mod loaded")

local EVENT_GLOOMTIDE = "gloomtide"
local active_event = nil
local spawn_timer = 0
local SPAWN_INTERVAL = 8.0  -- seconds between spawn attempts while active
local SPAWN_RADIUS = 12
local MAX_NEAR_ENEMIES = 6

-- Sky colors
local NORMAL_SKY = {r = 135, g = 206, b = 235}
local GLOOMTIDE_SKY = {r = 90, g = 20, b = 30}  -- dark red

local function is_night()
    local tod = minetest.get_timeofday()
    return tod < 0.25 or tod > 0.75
end

local function set_sky_for_all(color)
    for _, player in ipairs(minetest.get_connected_players()) do
        player:set_sky({
            base_color = color,
            type = "regular",
            clouds = true,
        })
    end
end

local function announce(msg)
    minetest.chat_send_all(msg)
    core.log("action", "[events] " .. msg)
end

local function start_gloomtide()
    if active_event == EVENT_GLOOMTIDE then return end
    active_event = EVENT_GLOOMTIDE
    announce("Gloomtide rises! The night grows thick with enemies...")
    set_sky_for_all(GLOOMTIDE_SKY)
    spawn_timer = 0
end

local function stop_gloomtide()
    if active_event ~= EVENT_GLOOMTIDE then return end
    active_event = nil
    announce("Gloomtide fades with the dawn.")
    set_sky_for_all(NORMAL_SKY)
end

local function count_enemies_near(pos, radius)
    local count = 0
    local objs = minetest.get_objects_inside_radius(pos, radius)
    for _, obj in ipairs(objs) do
        local ent = obj:get_luaentity()
        if ent and (ent.name == "entities:gelblob" or ent.name == "entities:gloombat" or ent.name == "entities:duskwalker") then
            count = count + 1
        end
    end
    return count
end

local function try_spawn_near_player(player)
    local ppos = player:get_pos()
    if not ppos then return end
    if count_enemies_near(ppos, SPAWN_RADIUS) >= MAX_NEAR_ENEMIES then return end

    -- Random offset on surface-ish
    local offset = {
        x = (math.random() - 0.5) * SPAWN_RADIUS * 2,
        y = 2,
        z = (math.random() - 0.5) * SPAWN_RADIUS * 2,
    }
    local spawn_pos = vector.add(ppos, offset)
    local node = minetest.get_node(spawn_pos)
    if node and node.name == "air" then
        -- Prefer gelblob, sometimes the new enemies
        local roll = math.random()
        local entity = "entities:gelblob"
        if roll < 0.25 then
            entity = "entities:gloombat"
        elseif roll < 0.45 then
            entity = "entities:duskwalker"
        end
        minetest.add_entity(spawn_pos, entity)
        core.log("action", "[events] Gloomtide spawned " .. entity .. " near " .. player:get_player_name())
    end
end

-- Main loop: manage event based on time + spawn
minetest.register_globalstep(function(dtime)
    local night = is_night()

    -- Auto-start chance at night (skeleton: low chance, once per night roughly)
    if night and active_event == nil then
        -- Simple probabilistic start (about 15% of nights, checked sparsely)
        if math.random() < 0.0008 then  -- tuned for ~once every few nights
            start_gloomtide()
        end
    end

    -- Auto-stop at day
    if not night and active_event == EVENT_GLOOMTIDE then
        stop_gloomtide()
    end

    -- While active, spawn enemies near players
    if active_event == EVENT_GLOOMTIDE then
        spawn_timer = spawn_timer + dtime
        if spawn_timer >= SPAWN_INTERVAL then
            spawn_timer = 0
            for _, player in ipairs(minetest.get_connected_players()) do
                if math.random() < 0.6 then  -- not every player every interval
                    try_spawn_near_player(player)
                end
            end
        end
    end
end)

-- Apply correct sky on join if event is active
minetest.register_on_joinplayer(function(player)
    if active_event == EVENT_GLOOMTIDE then
        player:set_sky({
            base_color = GLOOMTIDE_SKY,
            type = "regular",
            clouds = true,
        })
    end
end)

-- Testing / control commands
minetest.register_chatcommand("startgloomtide", {
    description = "Force start the Gloomtide event (Blood Moon style)",
    func = function(name)
        start_gloomtide()
        return true, "Gloomtide started"
    end,
})

minetest.register_chatcommand("stopgloomtide", {
    description = "Force stop the Gloomtide event",
    func = function(name)
        stop_gloomtide()
        return true, "Gloomtide stopped"
    end,
})

minetest.register_chatcommand("eventstatus", {
    description = "Show current event status",
    func = function(name)
        if active_event then
            return true, "Active event: " .. active_event .. " (night: " .. tostring(is_night()) .. ")"
        else
            return true, "No active event (night: " .. tostring(is_night()) .. ")"
        end
    end,
})

-- Export simple API for other mods if needed later
events = events or {}
events.is_active = function(event_name)
    if event_name then
        return active_event == event_name
    end
    return active_event ~= nil
end
events.get_active = function()
    return active_event
end

core.log("action", "[events] Gloomtide event skeleton registered (Blood Moon style)")
