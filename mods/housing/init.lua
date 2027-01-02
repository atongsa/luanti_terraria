-- Housing / Shelter system (Day 14)
-- Original room detection for NPCs: enclosed air volume with light and comfort item.
-- NPCs prefer to stay in valid shelters.
-- Day 23: Additional furniture (table, chair, chest)
-- Day 39: Timberbed furniture
-- Day 42: Timberdoor + Timberwindow (barriers that count as walls for shelter)
-- Day 43: Functional open/close Timber Door (still counts as barrier when open)
-- Day 44: Directional Timber Doors (paramtype2 = facedir so doors face correctly on placement; open/close preserves facing)
-- Day 45: Directional functional Timber Trapdoor (facedir; closed horizontal plate, open vertical; both barrier)
-- Day 46: Timber Bookshelf (storage) + Timber Fence (walkable barrier)

core.log("action", "[housing] Housing mod loaded")

local MIN_VOLUME = 12
local MAX_VOLUME = 250
local SEARCH_RADIUS = 10

-- Furniture / requirements (original names)
minetest.register_node("housing:glowlantern", {
    description = "Glowlantern",
    tiles = {"nodes_turf.png"},  -- placeholder green glow
    groups = {cracky = 1, oddly_breakable_by_hand = 1},
    light_source = 12,
    is_ground_content = false,
})

minetest.register_node("housing:timberstool", {
    description = "Timber Stool",
    tiles = {"nodes_timber.png"},
    groups = {choppy = 2, oddly_breakable_by_hand = 2, flammable = 2},
    drawtype = "nodebox",
    node_box = {
        type = "fixed",
        fixed = {
            {-0.3, -0.5, -0.3, 0.3, -0.4, 0.3},  -- seat
            {-0.05, -0.5, -0.05, 0.05, 0.2, 0.05},  -- leg
        },
    },
    is_ground_content = false,
})

-- Day 23: More furniture
minetest.register_node("housing:timbertable", {
    description = "Timber Table",
    tiles = {"nodes_timber.png"},
    drawtype = "nodebox",
    node_box = {
        type = "fixed",
        fixed = {
            {-0.5, 0.3, -0.5, 0.5, 0.5, 0.5}, -- tabletop
            {-0.1, -0.5, -0.1, 0.1, 0.3, 0.1}, -- center leg
        },
    },
    groups = {choppy = 2, flammable = 2, oddly_breakable_by_hand = 2},
    is_ground_content = false,
})

minetest.register_node("housing:timberchair", {
    description = "Timber Chair",
    tiles = {"nodes_timber.png"},
    drawtype = "nodebox",
    node_box = {
        type = "fixed",
        fixed = {
            {-0.3, -0.5, -0.3, 0.3, -0.4, 0.3}, -- seat
            {-0.3, -0.4, 0.2, 0.3, 0.5, 0.3}, -- backrest
            {-0.05, -0.5, -0.05, 0.05, -0.4, 0.05}, -- leg
        },
    },
    groups = {choppy = 2, flammable = 2, oddly_breakable_by_hand = 2},
    is_ground_content = false,
})

minetest.register_node("housing:timberchest", {
    description = "Timber Chest",
    tiles = {"nodes_timber.png"},
    groups = {choppy = 2, flammable = 2, oddly_breakable_by_hand = 1},
    is_ground_content = false,
    on_construct = function(pos)
        local meta = minetest.get_meta(pos)
        meta:set_string("formspec",
            "size[8,9]" ..
            "list[context;main;0,0;8,4;]" ..
            "list[current_player;main;0,5;8,4;]" ..
            "listring[context;main]" ..
            "listring[current_player;main]"
        )
        local inv = meta:get_inventory()
        inv:set_size("main", 8 * 4)
    end,
    on_metadata_inventory_move = function(pos, from_list, from_index, to_list, to_index, count, player)
        minetest.log("action", player:get_player_name() .. " moved items in timberchest at " .. minetest.pos_to_string(pos))
    end,
    on_metadata_inventory_put = function(pos, listname, index, stack, player)
        minetest.log("action", player:get_player_name() .. " put items in timberchest at " .. minetest.pos_to_string(pos))
    end,
    on_metadata_inventory_take = function(pos, listname, index, stack, player)
        minetest.log("action", player:get_player_name() .. " took items from timberchest at " .. minetest.pos_to_string(pos))
    end,
})

-- Day 39: Timberbed (simple rest / comfort furniture)
minetest.register_node("housing:timberbed", {
    description = "Timber Bed",
    tiles = {"nodes_timber.png"},
    drawtype = "nodebox",
    node_box = {
        type = "fixed",
        fixed = {
            {-0.5, -0.5, -0.5, 0.5, -0.3, 0.5}, -- mattress
            {-0.5, -0.3, -0.5, 0.5, 0.1, -0.3}, -- headboard
        },
    },
    groups = {choppy = 2, flammable = 2, oddly_breakable_by_hand = 2, bed = 1},
    is_ground_content = false,
    on_rightclick = function(pos, node, clicker)
        if clicker and clicker:is_player() then
            minetest.chat_send_player(clicker:get_player_name(), "You rest for a moment on the Timber Bed.")
        end
    end,
})

-- Day 46: Timber Bookshelf (storage furniture with shelves; counts as solid barrier)
minetest.register_node("housing:timberbookshelf", {
    description = "Timber Bookshelf",
    tiles = {"nodes_timber.png"},
    drawtype = "nodebox",
    node_box = {
        type = "fixed",
        fixed = {
            {-0.5, -0.5, -0.4, 0.5, 0.5, 0.5}, -- back panel
            {-0.5, 0.25, -0.4, 0.5, 0.3, 0.5}, -- upper shelf
            {-0.5, -0.05, -0.4, 0.5, 0.0, 0.5}, -- middle shelf
            {-0.5, -0.35, -0.4, 0.5, -0.3, 0.5}, -- lower shelf
        },
    },
    groups = {choppy = 2, flammable = 2, oddly_breakable_by_hand = 2},
    is_ground_content = false,
    on_construct = function(pos)
        local meta = minetest.get_meta(pos)
        meta:set_string("formspec",
            "size[8,9]" ..
            "list[context;main;0,0;8,3;]" ..
            "list[current_player;main;0,5;8,4;]" ..
            "listring[context;main]" ..
            "listring[current_player;main]"
        )
        local inv = meta:get_inventory()
        inv:set_size("main", 8 * 3)
    end,
    on_metadata_inventory_move = function(pos, from_list, from_index, to_list, to_index, count, player)
        minetest.log("action", player:get_player_name() .. " moved items in timberbookshelf at " .. minetest.pos_to_string(pos))
    end,
    on_metadata_inventory_put = function(pos, listname, index, stack, player)
        minetest.log("action", player:get_player_name() .. " put items in timberbookshelf at " .. minetest.pos_to_string(pos))
    end,
    on_metadata_inventory_take = function(pos, listname, index, stack, player)
        minetest.log("action", player:get_player_name() .. " took items from timberbookshelf at " .. minetest.pos_to_string(pos))
    end,
})

-- Day 46: Timber Fence (thin walkable barrier for shelters and yards)
minetest.register_node("housing:timberfence", {
    description = "Timber Fence",
    tiles = {"nodes_timber.png"},
    drawtype = "nodebox",
    node_box = {
        type = "fixed",
        fixed = {
            {-0.5, -0.5, -0.1, 0.5, 0.5, 0.1}, -- horizontal rail
            {-0.1, -0.5, -0.1, 0.1, 0.5, 0.1}, -- center post
        },
    },
    groups = {choppy = 2, flammable = 2, oddly_breakable_by_hand = 2},
    is_ground_content = false,
    walkable = true,
    sunlight_propagates = true,
    paramtype = "light",
})

-- Day 42/43/44: Timberdoor (directional via facedir; closed by default; right-click to open/close; counts as barrier either way)
minetest.register_node("housing:timberdoor", {
    description = "Timber Door",
    tiles = {"nodes_timber.png"},
    drawtype = "nodebox",
    paramtype2 = "facedir",
    node_box = {
        type = "fixed",
        fixed = {
            {-0.5, -0.5, -0.1, 0.5, 0.5, 0.1}, -- closed thin slab (rotates with placement facing)
        },
    },
    selection_box = {
        type = "fixed",
        fixed = {-0.5, -0.5, -0.1, 0.5, 0.5, 0.1},
    },
    groups = {choppy = 2, flammable = 2, oddly_breakable_by_hand = 2, door = 1},
    is_ground_content = false,
    walkable = true,
    drop = "housing:timberdoor",
    on_rightclick = function(pos, node, clicker)
        minetest.swap_node(pos, {name = "housing:timberdoor_open", param2 = node.param2})
        if sounds and sounds.play then
            sounds.play("place_node", {pos = pos, gain = 0.45})
        end
        if clicker and clicker:is_player() then
            minetest.chat_send_player(clicker:get_player_name(), "You open the Timber Door.")
        end
    end,
})

-- Open variant (not walkable; still a shelter barrier; nodebox rotates with same facedir)
minetest.register_node("housing:timberdoor_open", {
    description = "Timber Door (open)",
    tiles = {"nodes_timber.png"},
    drawtype = "nodebox",
    paramtype2 = "facedir",
    node_box = {
        type = "fixed",
        fixed = {
            {-0.5, -0.5, -0.5, -0.3, 0.5, 0.5}, -- swung open to one side (relative to facing)
        },
    },
    selection_box = {
        type = "fixed",
        fixed = {-0.5, -0.5, -0.5, -0.3, 0.5, 0.5},
    },
    groups = {choppy = 2, flammable = 2, oddly_breakable_by_hand = 2, door = 1, not_in_creative_inventory = 1},
    is_ground_content = false,
    walkable = false,
    drop = "housing:timberdoor",
    on_rightclick = function(pos, node, clicker)
        minetest.swap_node(pos, {name = "housing:timberdoor", param2 = node.param2})
        if sounds and sounds.play then
            sounds.play("place_node", {pos = pos, gain = 0.45})
        end
        if clicker and clicker:is_player() then
            minetest.chat_send_player(clicker:get_player_name(), "You close the Timber Door.")
        end
    end,
})

-- Day 42: Timberwindow (placeholder textures; acts as wall, light propagates)
minetest.register_node("housing:timberwindow", {
    description = "Timber Window",
    tiles = {"nodes_turf.png", "nodes_timber.png", "nodes_timber.png"}, -- placeholder; clear center later
    drawtype = "nodebox",
    paramtype2 = "facedir",
    node_box = {
        type = "fixed",
        fixed = {
            {-0.5, -0.5, -0.05, 0.5, 0.5, 0.05}, -- thin pane (rotates with placement)
        },
    },
    groups = {choppy = 2, flammable = 1, oddly_breakable_by_hand = 2, window = 1},
    is_ground_content = false,
    walkable = true,
    sunlight_propagates = true,
    paramtype = "light",
})

-- Day 45: Timbertrapdoor (directional via facedir; closed is horizontal floor plate; open is vertical; both count as barrier)
minetest.register_node("housing:timbertrapdoor", {
    description = "Timber Trapdoor",
    tiles = {"nodes_timber.png"},
    drawtype = "nodebox",
    paramtype2 = "facedir",
    node_box = {
        type = "fixed",
        fixed = {
            {-0.5, -0.5, -0.5, 0.5, -0.4, 0.5}, -- closed thin horizontal slab (rotates with facing)
        },
    },
    selection_box = {
        type = "fixed",
        fixed = {-0.5, -0.5, -0.5, 0.5, -0.4, 0.5},
    },
    groups = {choppy = 2, flammable = 2, oddly_breakable_by_hand = 2, door = 1},
    is_ground_content = false,
    walkable = true,
    drop = "housing:timbertrapdoor",
    on_rightclick = function(pos, node, clicker)
        minetest.swap_node(pos, {name = "housing:timbertrapdoor_open", param2 = node.param2})
        if sounds and sounds.play then
            sounds.play("place_node", {pos = pos, gain = 0.45})
        end
        if clicker and clicker:is_player() then
            minetest.chat_send_player(clicker:get_player_name(), "You open the Timber Trapdoor.")
        end
    end,
})

minetest.register_node("housing:timbertrapdoor_open", {
    description = "Timber Trapdoor (open)",
    tiles = {"nodes_timber.png"},
    drawtype = "nodebox",
    paramtype2 = "facedir",
    node_box = {
        type = "fixed",
        fixed = {
            {-0.5, -0.5, -0.5, -0.4, 0.5, 0.5}, -- swung open vertically to one side (relative to facing)
        },
    },
    selection_box = {
        type = "fixed",
        fixed = {-0.5, -0.5, -0.5, -0.4, 0.5, 0.5},
    },
    groups = {choppy = 2, flammable = 2, oddly_breakable_by_hand = 2, door = 1, not_in_creative_inventory = 1},
    is_ground_content = false,
    walkable = false,
    drop = "housing:timbertrapdoor",
    on_rightclick = function(pos, node, clicker)
        minetest.swap_node(pos, {name = "housing:timbertrapdoor", param2 = node.param2})
        if sounds and sounds.play then
            sounds.play("place_node", {pos = pos, gain = 0.45})
        end
        if clicker and clicker:is_player() then
            minetest.chat_send_player(clicker:get_player_name(), "You close the Timber Trapdoor.")
        end
    end,
})

local function is_walkable(node_name)
    if not node_name or node_name == "air" or node_name == "ignore" then return false end
    local def = minetest.registered_nodes[node_name]
    return def and def.walkable ~= false
end

local function is_barrier(node_name)
    return node_name == "housing:timberdoor" or node_name == "housing:timberdoor_open" or node_name == "housing:timberwindow" or node_name == "housing:timbertrapdoor" or node_name == "housing:timbertrapdoor_open"
end

-- Flood-fill air space starting from pos. Returns volume, has_light, has_stool, success
function housing.check_shelter(start_pos)
    if not start_pos then return false, "invalid position" end

    local visited = {}
    local queue = {vector.round(start_pos)}
    local volume = 0
    local has_light = false
    local has_stool = false
    local leaked = false

    local dirs = {
        {x=1,y=0,z=0}, {x=-1,y=0,z=0},
        {x=0,y=1,z=0}, {x=0,y=-1,z=0},
        {x=0,y=0,z=1}, {x=0,y=0,z=-1},
    }

    while #queue > 0 and volume <= MAX_VOLUME + 5 do
        local pos = table.remove(queue, 1)
        local key = minetest.pos_to_string(pos)
        if visited[key] then goto continue end
        visited[key] = true

        if vector.distance(start_pos, pos) > SEARCH_RADIUS then
            leaked = true
            break
        end

        local node = minetest.get_node(pos)
        local name = node.name

        if name == "air" or name == "ignore" then
            volume = volume + 1
            for _, d in ipairs(dirs) do
                local npos = vector.add(pos, d)
                table.insert(queue, npos)
            end
        elseif name == "housing:glowlantern" then
            has_light = true
        elseif name == "housing:timberstool" then
            has_stool = true
        elseif is_barrier(name) then
            -- doors (open or closed), windows, and trapdoors (open or closed) count as solid walls for shelter (do not expand through)
        elseif not is_walkable(name) then
            -- non-solid non-air: treat as open for now or continue
            volume = volume + 1
            for _, d in ipairs(dirs) do
                table.insert(queue, vector.add(pos, d))
            end
        end
        -- else: walkable solids act as walls (no action)
        ::continue::
    end

    if leaked or volume > MAX_VOLUME then
        return false, "too open or large (vol=" .. volume .. ")"
    end
    if volume < MIN_VOLUME then
        return false, "too small (vol=" .. volume .. ")"
    end
    if not has_light then
        return false, "missing glowlantern"
    end
    if not has_stool then
        return false, "missing timber stool"
    end

    return true, "valid shelter (vol=" .. volume .. ")"
end

-- Chat command to test the room the player is standing in
minetest.register_chatcommand("checkshelter", {
    description = "Check if the space around you is a valid NPC shelter",
    func = function(name)
        local player = minetest.get_player_by_name(name)
        if not player then return false, "Player not found" end
        local pos = player:get_pos()
        local ok, reason = housing.check_shelter(pos)
        if ok then
            return true, "Valid shelter! " .. reason
        else
            return false, "Not a valid shelter: " .. reason
        end
    end,
})

-- Find a nearby valid shelter for an NPC (simple scan)
function housing.find_nearby_shelter(origin, radius)
    radius = radius or 20
    for x = -radius, radius, 4 do
        for z = -radius, radius, 4 do
            for y = -4, 6, 2 do
                local test = {
                    x = origin.x + x,
                    y = origin.y + y,
                    z = origin.z + z,
                }
                local node = minetest.get_node(test)
                if node.name == "air" then
                    local ok, _ = housing.check_shelter(test)
                    if ok then
                        return test
                    end
                end
            end
        end
    end
    return nil
end

core.log("action", "[housing] Shelter detection and furniture registered (including directional functional timberdoor + timberwindow + timbertrapdoor + timberbookshelf + timberfence)")
