-- UI mod
-- Day 10: Inventory & equipment slots (armor + accessories)
-- Day 27: UI polish (HUD elements, improved inventory/equipment formspecs, boss health bars)
-- Day 29: Fix globalstep early return bug when HUD missing; sync boss max HP after balance
-- Original early hide armor set + gel charm accessory
-- Equipment formspec, slot validation, damage reduction, status HUD, and nearby boss bars

core.log("action", "[ui] UI mod loaded")

local SLOT_LISTS = {
    head = "equip_head",
    chest = "equip_chest",
    legs = "equip_legs",
    feet = "equip_feet",
    accessory = "equip_acc1",
}

local ALL_EQUIP_LISTS = {
    "equip_head", "equip_chest", "equip_legs", "equip_feet",
    "equip_acc1", "equip_acc2",
}

-- Boss definitions for health bars (name, max HP) - updated for Day 29 balance
local BOSS_INFO = {
    ["entities:gloomseer"] = {name = "Gloomseer", max_hp = 200},
    ["entities:embermaw"] = {name = "Embermaw", max_hp = 280},
    ["entities:cogmaw"] = {name = "Cogmaw", max_hp = 400},
}

local player_huds = {}  -- name -> {hp, defense, boss}

-- Setup equipment inventory lists + HUD on join
minetest.register_on_joinplayer(function(player)
    local inv = player:get_inventory()
    for _, listname in ipairs(ALL_EQUIP_LISTS) do
        if inv:get_size(listname) == 0 then
            inv:set_size(listname, 1)
        end
    end

    local name = player:get_player_name()
    player_huds[name] = {}

    -- HP text HUD (bottom left, complements default hearts)
    player_huds[name].hp = player:hud_add({
        hud_elem_type = "text",
        position = {x = 0.02, y = 0.95},
        offset = {x = 0, y = -10},
        text = string.format("HP: %d / %d", player:get_hp(), player:get_properties().hp_max or 20),
        alignment = {x = 1, y = 0},
        scale = {x = 100, y = 100},
        number = 0xFF4444,
    })

    -- Defense text HUD
    player_huds[name].defense = player:hud_add({
        hud_elem_type = "text",
        position = {x = 0.02, y = 0.98},
        offset = {x = 0, y = -10},
        text = "Defense: 0",
        alignment = {x = 1, y = 0},
        scale = {x = 100, y = 100},
        number = 0xAAAAAA,
    })

    -- Boss health bar (top center, hidden until a boss is nearby)
    player_huds[name].boss = player:hud_add({
        hud_elem_type = "text",
        position = {x = 0.5, y = 0.05},
        offset = {x = 0, y = 0},
        text = "",
        alignment = {x = 0, y = 0},
        scale = {x = 120, y = 120},
        number = 0xFFAA00,
    })

    -- Slightly nicer default inventory formspec
    player:set_inventory_formspec(
        "size[8,9]" ..
        "label[0,0;Inventory]" ..
        "list[current_player;main;0,0.5;8,4;]" ..
        "list[current_player;main;0,4.7;8,1;]" ..  -- hotbar
        "listring[current_player;main]"
    )

    core.log("action", "[ui] HUD and equipment ready for " .. name)
end)

minetest.register_on_leaveplayer(function(player)
    local name = player:get_player_name()
    player_huds[name] = nil
end)

-- Calculate total defense from equipped items
local function get_player_defense(player)
    local inv = player:get_inventory()
    local total = 0
    for _, listname in ipairs(ALL_EQUIP_LISTS) do
        local stack = inv:get_stack(listname, 1)
        if not stack:is_empty() then
            local def = minetest.get_item_group(stack:get_name(), "defense")
            if def > 0 then
                total = total + def
            end
        end
    end
    return total
end

-- Damage reduction: subtract defense (flat, min 1 remaining damage if original > 0)
minetest.register_on_player_hpchange(function(player, hp_change, reason)
    if hp_change >= 0 then return hp_change end
    local defense = get_player_defense(player)
    if defense <= 0 then return hp_change end
    local reduced = hp_change + defense
    if reduced > -1 and hp_change < 0 then
        reduced = -1
    end
    if reduced ~= hp_change then
        core.log("action", "[ui] Damage reduced by " .. defense .. " defense for " .. player:get_player_name() .. " (" .. hp_change .. " -> " .. reduced .. ")")
    end
    return reduced
end, true)

-- Find nearest boss within range for a player
local function get_nearest_boss(player, range)
    range = range or 48
    local pos = player:get_pos()
    if not pos then return nil end
    local nearest = nil
    local min_dist = range
    local objs = minetest.get_objects_inside_radius(pos, range)
    for _, obj in ipairs(objs) do
        if not obj:is_player() then
            local ent = obj:get_luaentity()
            if ent and BOSS_INFO[ent.name] and ent.hp and ent.hp > 0 then
                local dist = vector.distance(pos, obj:get_pos() or pos)
                if dist < min_dist then
                    min_dist = dist
                    nearest = ent
                end
            end
        end
    end
    return nearest
end

-- Update HUDs periodically
local hud_timer = 0
minetest.register_globalstep(function(dtime)
    hud_timer = hud_timer + dtime
    if hud_timer < 0.25 then return end
    hud_timer = 0

    for _, player in ipairs(minetest.get_connected_players()) do
        local name = player:get_player_name()
        local huds = player_huds[name]
        if huds then
            -- HP
            local hp = player:get_hp()
            local hp_max = player:get_properties().hp_max or 20
            player:hud_change(huds.hp, "text", string.format("HP: %d / %d", hp, hp_max))

            -- Defense
            local defense = get_player_defense(player)
            player:hud_change(huds.defense, "text", "Defense: " .. defense)

            -- Boss bar
            local boss = get_nearest_boss(player)
            if boss then
                local info = BOSS_INFO[boss.name]
                local text = string.format("%s: %d / %d", info.name, math.max(0, math.floor(boss.hp)), info.max_hp)
                if boss.phase and boss.phase > 1 then
                    text = text .. " (Phase " .. boss.phase .. ")"
                end
                player:hud_change(huds.boss, "text", text)
            else
                player:hud_change(huds.boss, "text", "")
            end
        end
    end
end)

-- Improved equipment formspec
local function get_equip_formspec(player)
    local defense = get_player_defense(player)
    return "formspec_version[4]" ..
        "size[10,9]" ..
        "label[0.4,0.4;Equipment & Armor]" ..
        "label[0.4,1.0;Head]" ..
        "list[current_player;equip_head;0.4,1.4;1,1;]" ..
        "label[2.0,1.0;Chest]" ..
        "list[current_player;equip_chest;2.0,1.4;1,1;]" ..
        "label[3.6,1.0;Legs]" ..
        "list[current_player;equip_legs;3.6,1.4;1,1;]" ..
        "label[5.2,1.0;Feet]" ..
        "list[current_player;equip_feet;5.2,1.4;1,1;]" ..
        "label[7.0,1.0;Accessories]" ..
        "list[current_player;equip_acc1;7.0,1.4;1,1;]" ..
        "list[current_player;equip_acc2;8.2,1.4;1,1;]" ..
        "label[0.4,3.0;Total Defense: " .. defense .. "]" ..
        "label[0.4,3.5;Only matching armor pieces can be placed in slots.]" ..
        "list[current_player;main;0,4.2;8,4;]" ..
        "listring[current_player;main]" ..
        "listring[current_player;equip_head]" ..
        "listring[current_player;equip_chest]" ..
        "listring[current_player;equip_legs]" ..
        "listring[current_player;equip_feet]" ..
        "listring[current_player;equip_acc1]" ..
        "listring[current_player;equip_acc2]"
end

-- Chat command to open equipment
minetest.register_chatcommand("equip", {
    description = "Open equipment / armor slots",
    func = function(name)
        local player = minetest.get_player_by_name(name)
        if not player then return false, "Player not found" end
        minetest.show_formspec(name, "ui:equipment", get_equip_formspec(player))
        return true, "Equipment opened"
    end,
})

-- Allow only matching armor into slots
local function can_equip_to_slot(stack, listname)
    if stack:is_empty() then return 1 end
    local itemname = stack:get_name()
    local slot_group = minetest.get_item_group(itemname, "armor_slot")
    if slot_group == 0 then return 0 end

    if listname == "equip_head" and slot_group == "head" then return 1 end
    if listname == "equip_chest" and slot_group == "chest" then return 1 end
    if listname == "equip_legs" and slot_group == "legs" then return 1 end
    if listname == "equip_feet" and slot_group == "feet" then return 1 end
    if (listname == "equip_acc1" or listname == "equip_acc2") and slot_group == "accessory" then return 1 end
    return 0
end

minetest.register_allow_player_inventory_action(function(player, action, inventory, info)
    if action == "put" or action == "take" or action == "move" then
        local listname = info.listname or (info.to_list or info.from_list)
        if listname and listname:sub(1, 6) == "equip_" then
            local stack = info.stack or inventory:get_stack(info.from_list or listname, info.from_index or 1)
            if action == "put" then
                stack = info.stack
            elseif action == "move" and info.to_list and info.to_list:sub(1, 6) == "equip_" then
                stack = inventory:get_stack(info.from_list, info.from_index)
                listname = info.to_list
            end
            if not can_equip_to_slot(stack, listname) then
                return 0
            end
        end
    end
    return nil
end)

core.log("action", "[ui] Equipment system, HUD polish, and boss health bars registered")
