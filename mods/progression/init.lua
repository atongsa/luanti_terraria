-- Day 16: World progression flags (bosses defeated stored in world meta / mod storage)
-- Uses core.get_mod_storage() for persistent per-world flags.

progression = progression or {}

local storage = core.get_mod_storage()

-- Early-game known bosses (expand later for hardmode etc.)
local KNOWN_BOSSES = {"gloomseer"}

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
    description = "Show world progression flags (defeated bosses)",
    func = function(name)
        local defeated = progression.get_defeated_list()
        if #defeated == 0 then
            return true, "No bosses defeated yet. Known early bosses: " .. table.concat(KNOWN_BOSSES, ", ")
        else
            return true, "Defeated bosses: " .. table.concat(defeated, ", ")
        end
    end,
})

-- Reset for testing
minetest.register_chatcommand("resetprogression", {
    description = "Reset all progression flags (testing)",
    func = function(name)
        for _, id in ipairs(KNOWN_BOSSES) do
            storage:set_string("boss_" .. id, "")
        end
        return true, "Progression flags reset."
    end,
})

core.log("action", "[progression] World progression flags system loaded")
