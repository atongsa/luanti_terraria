-- Biomes mod
-- Day 22: Biome detection helper + NPC happiness / biome preference system
-- Day 31: Added Barterwight preference and updated crowding to include both NPCs
-- Day 39: Added Hearthward preference and updated crowding for three NPCs
-- Original implementation matching the mapgen biome noise so NPCs can evaluate their surroundings.

core.log("action", "[biomes] Biomes mod loaded")

-- Match the large-scale noise used in mapgen so happiness sees the same biomes
function biomes.get_biome(x, z)
    local nx = math.sin(x * 0.008) + math.cos(z * 0.007) * 0.8
    local nz = math.cos(x * 0.006) + math.sin(z * 0.009)
    local val = (nx + nz) * 0.5
    if val > 0.35 then
        return "desert"
    elseif val < -0.35 then
        return "snow"
    else
        return "forest"
    end
end

-- Biome preference modifiers for NPCs (original names)
-- Positive = likes, negative = dislikes, 0 = neutral
biomes.preferences = {
    wayseer = {
        forest = 25,
        snow = 0,
        desert = -20,
    },
    barterwight = {
        forest = 15,
        snow = -5,
        desert = 5,
    },
    hearthward = {
        forest = 20,
        snow = 5,
        desert = -10,
    },
}

-- Calculate happiness score (0-100) for an NPC type at a position
-- Factors: biome preference, whether currently in a valid shelter, nearby crowding
function biomes.calculate_happiness(npc_type, pos, is_housed)
    if not pos then return 50, "unknown" end

    local biome = biomes.get_biome(pos.x, pos.z)
    local prefs = biomes.preferences[npc_type] or {}
    local biome_mod = prefs[biome] or 0

    local score = 50 + biome_mod

    -- Shelter bonus
    if is_housed then
        score = score + 18
    else
        score = score - 12
    end

    -- Simple crowding: count other friendly NPCs nearby
    local nearby = 0
    local objs = minetest.get_objects_inside_radius(pos, 12)
    for _, obj in ipairs(objs) do
        local ent = obj:get_luaentity()
        if ent and ent.name and ent.name ~= "entities:" .. npc_type then
            if ent.name == "entities:wayseer" or ent.name == "entities:barterwight" or ent.name == "entities:hearthward" then
                nearby = nearby + 1
            end
        end
    end
    if nearby >= 2 then
        score = score - 15  -- crowded
    elseif nearby == 1 then
        score = score + 5   -- likes company (for now)
    end

    score = math.max(0, math.min(100, score))

    local label
    if score >= 85 then
        label = "ecstatic"
    elseif score >= 70 then
        label = "happy"
    elseif score >= 50 then
        label = "neutral"
    elseif score >= 30 then
        label = "unhappy"
    else
        label = "miserable"
    end

    return score, label, biome
end

core.log("action", "[biomes] Biome helper and happiness system ready (three NPCs)")
