-- Crafting mod
-- Day 6: Simple crafting system + workbench (craftbench)
-- Day 10: Recipes for early hide armor and gel charm
-- Day 11: Recipes for timberbow and pointed arrows
-- Day 12: Recipe for Gloom Lens (boss summon)
-- Day 14: Recipes for shelter furniture (glowlantern, timber stool)
-- Day 15: Recipe for Sparkstaff magic weapon
-- Day 18: Recipe for Ember Guide (hardmode boss summon)
-- Day 19: Recipes for hardmode tools from new ores
-- Day 21: Recipe for Cog Lens (mechanical boss summon)
-- Day 23: Recipes for building blocks, chroma brush, and extra furniture
-- Day 33: Recipes for basic consumable potions (Mendbrew, Aethersip)
-- Day 34: Recipes for buff potions (Vitaldraught, Swiftbrew)
-- Day 35: Recipe for Timberrod
-- Day 36: Recipe for Tidecharm
-- Day 38: Recipes for fishing baits (gelbait, cragbait)
-- Day 39: Recipes for ashbrick, sandbrick, and timberbed
-- Day 42: Recipes for timberdoor and timberwindow
-- Day 45: Recipe for timbertrapdoor
-- Day 46: Recipes for timberbookshelf and timberfence
-- Original names and designs only

core.log("action", "[crafting] Crafting mod loaded")

local function get_craft_result_list(inv)
    local list = inv:get_list("craft") or {}
    -- Ensure 9 slots
    for i = 1, 9 do
        if not list[i] then list[i] = ItemStack() end
    end
    return minetest.get_craft_result({method = "normal", width = 3, items = list})
end

local function update_preview(pos)
    local meta = minetest.get_meta(pos)
    local inv = meta:get_inventory()
    local result = get_craft_result_list(inv)
    if result.item and not result.item:is_empty() then
        inv:set_stack("craftpreview", 1, result.item)
    else
        inv:set_stack("craftpreview", 1, ItemStack())
    end
end

local function consume_inputs(inv)
    local result = get_craft_result_list(inv)
    if result.replacements then
        for i, stack in ipairs(result.replacements) do
            inv:set_stack("craft", i, stack)
        end
    else
        -- Fallback: take 1 from each non-empty slot
        for i = 1, 9 do
            local stack = inv:get_stack("craft", i)
            if not stack:is_empty() then
                stack:take_item(1)
                inv:set_stack("craft", i, stack)
            end
        end
    end
end

minetest.register_node("crafting:craftbench", {
    description = "Craftbench",
    tiles = {"nodes_timber.png"},
    groups = {choppy = 2, oddly_breakable_by_hand = 2, flammable = 3},
    is_ground_content = false,
    on_construct = function(pos)
        local meta = minetest.get_meta(pos)
        meta:set_string("formspec",
            "size[8,9]" ..
            "label[0.5,0;Craftbench]" ..
            "list[context;craft;1.75,0.5;3,3;]" ..
            "list[context;craftpreview;5.75,1.5;1,1;]" ..
            "list[current_player;main;0,5;8,4;]" ..
            "listring[context;craft]" ..
            "listring[current_player;main]"
        )
        local inv = meta:get_inventory()
        inv:set_size("craft", 9)
        inv:set_size("craftpreview", 1)
    end,
    on_metadata_inventory_move = function(pos, from_list, from_index, to_list, to_index, count, player)
        if from_list == "craft" or to_list == "craft" then
            update_preview(pos)
        end
    end,
    on_metadata_inventory_put = function(pos, listname, index, stack, player)
        if listname == "craft" then
            update_preview(pos)
        end
    end,
    on_metadata_inventory_take = function(pos, listname, index, stack, player)
        if listname == "craftpreview" then
            local meta = minetest.get_meta(pos)
            local inv = meta:get_inventory()
            -- Only consume if there was a valid result
            local check = get_craft_result_list(inv)
            if check.item and not check.item:is_empty() then
                consume_inputs(inv)
            end
            update_preview(pos)
        elseif listname == "craft" then
            update_preview(pos)
        end
    end,
    allow_metadata_inventory_take = function(pos, listname, index, stack, player)
        if listname == "craftpreview" then
            local meta = minetest.get_meta(pos)
            local inv = meta:get_inventory()
            local result = get_craft_result_list(inv)
            if result.item and not result.item:is_empty() and result.item:get_name() == stack:get_name() then
                return stack:get_count()
            end
            return 0
        end
        return stack:get_count()
    end,
})

core.log("action", "[crafting] Registered craftbench node")

-- Recipes (shaped, original)
-- Craftbench itself (2x2, can be made in player inventory)
minetest.register_craft({
    output = "crafting:craftbench",
    recipe = {
        {"nodes:timber", "nodes:timber"},
        {"nodes:timber", "nodes:timber"},
    }
})

-- Tools require the 3x3 craftbench
minetest.register_craft({
    output = "items:cragpick",
    recipe = {
        {"nodes:cragstone", "nodes:cragstone", "nodes:cragstone"},
        {"", "nodes:timber", ""},
        {"", "nodes:timber", ""},
    }
})

minetest.register_craft({
    output = "items:timberaxe",
    recipe = {
        {"nodes:timber", "nodes:timber"},
        {"nodes:timber", "nodes:timber"},
        {"", "nodes:timber", ""},
    }
})

minetest.register_craft({
    output = "items:soilscoop",
    recipe = {
        {"nodes:soil", "nodes:soil"},
        {"", "nodes:timber", ""},
        {"", "nodes:timber", ""},
    }
})

minetest.register_craft({
    output = "items:shortblade",
    recipe = {
        {"nodes:cragstone"},
        {"nodes:cragstone"},
        {"nodes:timber"},
    }
})

-- Day 10: Early hide armor (gel residue + timber)
minetest.register_craft({
    output = "items:hide_cap",
    recipe = {
        {"entities:gel_residue", "entities:gel_residue", "entities:gel_residue"},
        {"entities:gel_residue", "", "entities:gel_residue"},
    }
})

minetest.register_craft({
    output = "items:hide_tunic",
    recipe = {
        {"entities:gel_residue", "", "entities:gel_residue"},
        {"entities:gel_residue", "entities:gel_residue", "entities:gel_residue"},
        {"entities:gel_residue", "entities:gel_residue", "entities:gel_residue"},
    }
})

minetest.register_craft({
    output = "items:hide_leggings",
    recipe = {
        {"entities:gel_residue", "entities:gel_residue", "entities:gel_residue"},
        {"entities:gel_residue", "", "entities:gel_residue"},
        {"entities:gel_residue", "", "entities:gel_residue"},
    }
})

minetest.register_craft({
    output = "items:hide_boots",
    recipe = {
        {"entities:gel_residue", "", "entities:gel_residue"},
        {"entities:gel_residue", "", "entities:gel_residue"},
    }
})

minetest.register_craft({
    output = "items:gel_charm",
    recipe = {
        {"entities:gel_residue", "nodes:timber"},
        {"nodes:timber", "entities:gel_residue"},
    }
})

-- Day 11: Timberbow and pointed arrows
minetest.register_craft({
    output = "items:timberbow",
    recipe = {
        {"nodes:timber", "", "nodes:timber"},
        {"nodes:timber", "nodes:timber", "nodes:timber"},
        {"", "nodes:timber", ""},
    }
})

minetest.register_craft({
    output = "items:pointed_arrow 8",
    recipe = {
        {"nodes:cragstone"},
        {"nodes:timber"},
        {"nodes:timber"},
    }
})

-- Day 12: Gloom Lens (boss summon item)
minetest.register_craft({
    output = "items:gloom_lens",
    recipe = {
        {"entities:gel_residue", "nodes:cragstone", "entities:gel_residue"},
        {"nodes:cragstone", "entities:gel_residue", "nodes:cragstone"},
        {"entities:gel_residue", "nodes:cragstone", "entities:gel_residue"},
    }
})

-- Day 14: Shelter furniture
minetest.register_craft({
    output = "housing:glowlantern",
    recipe = {
        {"nodes:timber", "entities:gel_residue"},
        {"entities:gel_residue", "nodes:timber"},
    }
})

minetest.register_craft({
    output = "housing:timberstool",
    recipe = {
        {"nodes:timber"},
        {"nodes:timber"},
    }
})

-- Day 15: Sparkstaff magic weapon
minetest.register_craft({
    output = "items:sparkstaff",
    recipe = {
        {"entities:gel_residue"},
        {"nodes:timber"},
        {"nodes:timber"},
    }
})

-- Day 18: Ember Guide (hardmode boss summon item)
minetest.register_craft({
    output = "items:ember_guide",
    recipe = {
        {"entities:gloom_shard", "nodes:ashrock", "entities:gloom_shard"},
        {"nodes:ashrock", "entities:gel_residue", "nodes:ashrock"},
        {"entities:gloom_shard", "nodes:ashrock", "entities:gloom_shard"},
    }
})

-- Day 19: Hardmode tools from hardmode ores
minetest.register_craft({
    output = "items:cobaline_pick",
    recipe = {
        {"nodes:cobaline_ore", "nodes:cobaline_ore", "nodes:cobaline_ore"},
        {"", "nodes:timber", ""},
        {"", "nodes:timber", ""},
    }
})

minetest.register_craft({
    output = "items:mythral_blade",
    recipe = {
        {"nodes:mythral_ore"},
        {"nodes:mythral_ore"},
        {"nodes:timber"},
    }
})

minetest.register_craft({
    output = "items:adamantine_pick",
    recipe = {
        {"nodes:adamantine_ore", "nodes:adamantine_ore", "nodes:adamantine_ore"},
        {"", "nodes:timber", ""},
        {"", "nodes:timber", ""},
    }
})

-- Day 21: Cog Lens (mechanical boss summon item)
minetest.register_craft({
    output = "items:cog_lens",
    recipe = {
        {"entities:ember_core", "nodes:cobaline_ore", "entities:ember_core"},
        {"nodes:cobaline_ore", "entities:gel_residue", "nodes:cobaline_ore"},
        {"entities:ember_core", "nodes:cobaline_ore", "entities:ember_core"},
    }
})

-- Day 23: Building blocks
minetest.register_craft({
    output = "nodes:timberplank 4",
    recipe = {
        {"nodes:timber", "nodes:timber"},
        {"nodes:timber", "nodes:timber"},
    }
})

minetest.register_craft({
    output = "nodes:cragbrick 4",
    recipe = {
        {"nodes:cragstone", "nodes:cragstone"},
        {"nodes:cragstone", "nodes:cragstone"},
    }
})

minetest.register_craft({
    output = "nodes:clearpane 4",
    recipe = {
        {"nodes:sand", "nodes:sand"},
        {"nodes:sand", "nodes:sand"},
    }
})

minetest.register_craft({
    output = "nodes:timberrail 4",
    recipe = {
        {"nodes:timberplank", "nodes:timberplank"},
        {"nodes:timberplank", "nodes:timberplank"},
    }
})

-- Day 39: Themed building blocks
minetest.register_craft({
    output = "nodes:ashbrick 4",
    recipe = {
        {"nodes:ashrock", "nodes:ashrock"},
        {"nodes:ashrock", "nodes:ashrock"},
    }
})

minetest.register_craft({
    output = "nodes:sandbrick 4",
    recipe = {
        {"nodes:sand", "nodes:sand"},
        {"nodes:sand", "nodes:cragstone"},
    }
})

-- Chroma Brush
minetest.register_craft({
    output = "items:chromabrush",
    recipe = {
        {"entities:gel_residue", "nodes:timber"},
        {"nodes:timber", "entities:gel_residue"},
    }
})

-- Extra furniture
minetest.register_craft({
    output = "housing:timbertable",
    recipe = {
        {"nodes:timberplank", "nodes:timberplank", "nodes:timberplank"},
        {"", "nodes:timber", ""},
        {"", "nodes:timber", ""},
    }
})

minetest.register_craft({
    output = "housing:timberchair",
    recipe = {
        {"", "nodes:timberplank", ""},
        {"nodes:timberplank", "nodes:timberplank", "nodes:timberplank"},
        {"nodes:timber", "", "nodes:timber"},
    }
})

minetest.register_craft({
    output = "housing:timberchest",
    recipe = {
        {"nodes:timberplank", "nodes:timberplank", "nodes:timberplank"},
        {"nodes:timberplank", "", "nodes:timberplank"},
        {"nodes:timberplank", "nodes:timberplank", "nodes:timberplank"},
    }
})

minetest.register_craft({
    output = "housing:timberbed",
    recipe = {
        {"nodes:timberplank", "nodes:timberplank", "nodes:timberplank"},
        {"nodes:timberplank", "entities:gel_residue", "nodes:timberplank"},
        {"nodes:timber", "", "nodes:timber"},
    }
})

-- Day 42: Doors and windows
minetest.register_craft({
    output = "housing:timberdoor 2",
    recipe = {
        {"nodes:timberplank", "nodes:timberplank"},
        {"nodes:timberplank", "nodes:timberplank"},
        {"nodes:timber", "nodes:timber"},
    }
})

minetest.register_craft({
    output = "housing:timberwindow 2",
    recipe = {
        {"nodes:timberplank", "nodes:clearpane", "nodes:timberplank"},
        {"nodes:clearpane", "nodes:clearpane", "nodes:clearpane"},
        {"nodes:timberplank", "nodes:clearpane", "nodes:timberplank"},
    }
})

-- Day 45: Trapdoors
minetest.register_craft({
    output = "housing:timbertrapdoor 2",
    recipe = {
        {"nodes:timberplank", "nodes:timberplank", "nodes:timberplank"},
        {"nodes:timber", "", "nodes:timber"},
    }
})

-- Day 46: Bookshelf and Fence
minetest.register_craft({
    output = "housing:timberbookshelf",
    recipe = {
        {"nodes:timberplank", "nodes:timberplank", "nodes:timberplank"},
        {"nodes:timberplank", "nodes:timberplank", "nodes:timberplank"},
        {"nodes:timber", "nodes:timber", "nodes:timber"},
    }
})

minetest.register_craft({
    output = "housing:timberfence 4",
    recipe = {
        {"nodes:timberplank", "", "nodes:timberplank"},
        {"nodes:timberplank", "", "nodes:timberplank"},
        {"nodes:timber", "", "nodes:timber"},
    }
})

-- Day 33: Basic consumable potions
minetest.register_craft({
    output = "items:mendbrew 2",
    recipe = {
        {"entities:gel_residue", "entities:gel_residue"},
        {"nodes:timber", ""},
    }
})

minetest.register_craft({
    output = "items:aethersip 2",
    recipe = {
        {"entities:gel_residue", "entities:gel_residue"},
        {"nodes:foliage", ""},
    }
})

-- Day 34: Buff potions
minetest.register_craft({
    output = "items:vitaldraught 2",
    recipe = {
        {"entities:gel_residue", "entities:gel_residue", "entities:gel_residue"},
        {"nodes:turf", "", ""},
    }
})

minetest.register_craft({
    output = "items:swiftbrew 2",
    recipe = {
        {"entities:gel_residue", "entities:gel_residue"},
        {"nodes:foliage", "nodes:timber"},
    }
})

-- Day 35: Timberrod
minetest.register_craft({
    output = "items:timberrod",
    recipe = {
        {"nodes:timber", "nodes:timber"},
        {"entities:gel_residue", "nodes:timber"},
        {"", "nodes:timber"},
    }
})

-- Day 36: Tidecharm
minetest.register_craft({
    output = "items:tidecharm",
    recipe = {
        {"items:tidepearl", "entities:gel_residue"},
        {"nodes:timber", "entities:gel_residue"},
    }
})

-- Day 38: Fishing baits
minetest.register_craft({
    output = "items:gelbait 4",
    recipe = {
        {"entities:gel_residue", "entities:gel_residue"},
        {"nodes:foliage", ""},
    }
})

minetest.register_craft({
    output = "items:cragbait 3",
    recipe = {
        {"nodes:cragstone", "entities:gel_residue"},
        {"nodes:soil", "entities:gel_residue"},
    }
})

core.log("action", "[crafting] Basic recipes registered for craftbench, tools, early armor, ranged gear, gloom lens, shelter furniture, sparkstaff, ember guide, hardmode tools, cog lens, building blocks, chromabrush, extra furniture, consumable potions, buff potions, timberrod, tidecharm, fishing baits, ashbrick, sandbrick, timberbed, timberdoor, timberwindow, timbertrapdoor, timberbookshelf, and timberfence")
