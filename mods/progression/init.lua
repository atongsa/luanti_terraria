-- Day 16: World progression flags (bosses defeated stored in world meta / mod storage)
-- Day 18: Hardmode flag + Embermaw boss tracking
-- Day 19: Trigger hardmode ore conversion on hardmode activation
-- Day 21: Track Cogmaw mechanical boss
-- Uses core.get_mod_storage() for persistent per-world flags.

progression = progression or {}

local storage = core.get_mod_storage()

-- Early-game known bosses (expand later for hardmode etc.)
local KNOWN_BOSSES = {"gloomseer", "embermaw", "cogmaw"}

function progression.is_boss_defeated(boss_id)
    if not boss_id or boss_id == "" then return false end
    return storage:get_string("boss_" .. boss_id) == "true"
end

function progression.mark_boss_defeated(boss_id)
    if not boss_id or boss_id == "" then return end
    if progression.is_boss_defeated(boss_id) then
        return  -- already marked
    end
    storage:set_string("boss_" .. boss_id, "true")
    core.log("action", "[progression] Marked boss defeated: " .. boss_id)
    minetest.chat_send_all("World progression updated: " .. boss_id .. " defeated!")
end

function progression.is_hardmode()
    return storage:get_string("hardmode") == "true"
end

function progression.set_hardmode(enabled)
    if enabled then
        storage:set_string("hardmode", "true")
        core.log("action", "[progression] Hardmode activated")
        minetest.chat_send_all("Hardmode has begun! The world transforms...")
        -- Day 19: Spawn hardmode ores near players
        if mapgen and mapgen.spawn_hardmode_ores_near then
            for _, player in ipairs(minetest.get_connected_players()) do
                local pos = player:get_pos()
                if pos then
                    mapgen.spawn_hardmode_ores_near(pos, 50)
                end
            end
            minetest.chat_send_all("Hardmode ores are appearing underground near you! Use /spawnhardmodeores if needed.")
        end
    else
        storage:set_string("hardmode", "")
        core.log("action", "[progression] Hardmode deactivated")
    end
end

function progression.get_defeated_list()
    local list = {}
    for _, id in ipairs(KNOWN_BOSSES) do
        if progression.is_boss_defeated(id) then
            table.insert(list, id)
        end
    end
    return list
end

-- Inspect current flags
minetest.register_chatcommand("progression", {
    description = "Show world progression flags (defeated bosses and hardmode)",
    func = function(name)
        local defeated = progression.get_defeated_list()
        local hard = progression.is_hardmode() and "Yes" or "No"
        local msg = "Hardmode: " .. hard
        if #defeated == 0 then
            msg = msg .. ". No bosses defeated yet. Known: " .. table.concat(KNOWN_BOSSES, ", ")
        else
            msg = msg .. ". Defeated bosses: " .. table.concat(defeated, ", ")
        end
        return true, msg
    end,
})

-- Reset for testing
minetest.register_chatcommand("resetprogression", {
    description = "Reset all progression flags (testing)",
    func = function(name)
        for _, id in ipairs(KNOWN_BOSSES) do
            storage:set_string("boss_" .. id, "")
        end
        storage:set_string("hardmode", "")
        return true, "Progression flags and hardmode reset."
    end,
})

core.log("action", "[progression] World progression flags system loaded (with hardmode)")
