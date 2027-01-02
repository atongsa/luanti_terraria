-- Day 39 (post-v0.1): Third town NPC - Hearthward (builder / building merchant)
-- Original name/design: sturdy mid-height cube figure that sells building materials and basic furniture.
-- Right-click to open shop formspec. Trades for Gel Residue.
-- Integrates with housing and happiness system (prefers forest, likes company).
-- Does not attack. Spawns via command or naturally near surface after a delay.
-- Day 42: Added timberdoor and timberwindow to trades.
-- Day 45: Added timbertrapdoor to trades.
-- Day 46: Added timberbookshelf and timberfence to trades.

local TRADES = {
    {
        id = "planks",
        label = "4 Timber Planks",
        cost = 2,
        give = "nodes:timberplank 4",
    },
    {
        id = "bricks",
        label = "4 Cragbricks",
        cost = 3,
        give = "nodes:cragbrick 4",
    },
    {
        id = "ashbricks",
        label = "4 Ashbricks",
        cost = 4,
        give = "nodes:ashbrick 4",
    },
    {
        id = "sandbricks",
        label = "4 Sandbricks",
        cost = 3,
        give = "nodes:sandbrick 4",
    },
    {
        id = "lantern",
        label = "Glowlantern",
        cost = 4,
        give = "housing:glowlantern 1",
    },
    {
        id = "stool",
        label = "Timber Stool",
        cost = 2,
        give = "housing:timberstool 1",
    },
    {
        id = "bed",
        label = "Timber Bed",
        cost = 5,
        give = "housing:timberbed 1",
    },
    {
        id = "door",
        label = "Timber Door",
        cost = 3,
        give = "housing:timberdoor 1",
    },
    {
        id = "window",
        label = "Timber Window",
        cost = 4,
        give = "housing:timberwindow 1",
    },
    {
        id = "trapdoor",
        label = "Timber Trapdoor",
        cost = 3,
        give = "housing:timbertrapdoor 1",
    },
    {
        id = "bookshelf",
        label = "Timber Bookshelf",
        cost = 4,
        give = "housing:timberbookshelf 1",
    },
    {
        id = "fence",
        label = "4 Timber Fences",
        cost = 3,
        give = "housing:timberfence 4",
    },
}

minetest.register_entity("entities:hearthward", {
    initial_properties = {
        physical = true,
        collide_with_objects = true,
        collisionbox = {-0.3, 0, -0.3, 0.3, 1.5, 0.3},
        visual = "cube",
        textures = {"nodes_timber.png"},  -- placeholder warm brown builder figure
        visual_size = {x = 0.95, y = 1.6, z = 0.95},
        makes_footstep_sound = true,
        automatic_rotate = 0,
    },
    idle_timer = 0,
    house_timer = 0,
    happiness_timer = 0,
    housed = false,
    happiness_score = 50,
    happiness_label = "neutral",
    current_biome = "forest",

    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 100})
        self.idle_timer = math.random() * 3
        self.house_timer = 0
        self.happiness_timer = 0
        self.housed = false
        self.happiness_score = 50
        self.happiness_label = "neutral"
        self.object:set_acceleration({x = 0, y = -9.8, z = 0})
        core.log("action", "[entities] Hearthward activated")
    end,

    on_step = function(self, dtime)
        self.idle_timer = self.idle_timer + dtime
        self.house_timer = self.house_timer + dtime
        self.happiness_timer = self.happiness_timer + dtime
        local pos = self.object:get_pos()
        if not pos then return end

        self.object:set_acceleration({x = 0, y = -9.8, z = 0})

        -- Housing check
        if self.house_timer > 8 then
            self.house_timer = 0
            if housing and housing.check_shelter then
                local ok, _ = housing.check_shelter(pos)
                if ok then
                    self.housed = true
                else
                    self.housed = false
                    local shelter = housing.find_nearby_shelter(pos, 24)
                    if shelter then
                        shelter.y = shelter.y + 0.5
                        self.object:set_pos(shelter)
                        self.housed = true
                        core.log("action", "[entities] Hearthward moved into a shelter")
                    end
                end
            end
        end

        -- Happiness
        if self.happiness_timer > 5 and biomes and biomes.calculate_happiness then
            self.happiness_timer = 0
            local score, label, biome = biomes.calculate_happiness("hearthward", pos, self.housed)
            self.happiness_score = score
            self.happiness_label = label
            self.current_biome = biome or "unknown"
        end

        -- Idle movement when not housed
        if not self.housed and self.idle_timer > 5 then
            local vel = {
                x = (math.random() - 0.5) * 0.25,
                y = 0,
                z = (math.random() - 0.5) * 0.25,
            }
            self.object:set_velocity(vel)
            self.idle_timer = 0
        else
            local vel = self.object:get_velocity()
            if vel then
                self.object:set_velocity({x = vel.x * 0.9, y = vel.y, z = vel.z * 0.9})
            end
        end
    end,

    on_rightclick = function(self, clicker)
        if not clicker or not clicker:is_player() then return end
        local name = clicker:get_player_name()

        local status = self.housed and " (housed)" or " (needs shelter)"
        local happy_status = string.format(" [%s: %d/100 in %s]", self.happiness_label, self.happiness_score, self.current_biome)

        local formspec = "size[8,9]" ..
            "label[0.5,0.3;Hearthward" .. status .. happy_status .. "]" ..
            "label[0.5,0.9;Building supplies (pay with Gel Residue):]"

        local y = 1.5
        for i, trade in ipairs(TRADES) do
            formspec = formspec ..
                "label[0.5," .. y .. ";" .. trade.label .. "  -  " .. trade.cost .. " Gel Residue]" ..
                "button[5.5," .. (y - 0.1) .. ";2,0.7;buy_" .. trade.id .. ";Buy]"
            y = y + 0.9
        end

        formspec = formspec .. "button_exit[3,8.2;2,0.8;close;Close]"
        minetest.show_formspec(name, "entities:hearthward_shop", formspec)
        core.log("action", "[entities] Hearthward shop opened for " .. name)
    end,

    on_punch = function(self, puncher, time_from_last_punch, tool_capabilities, dir)
        if puncher and puncher:is_player() then
            minetest.chat_send_player(puncher:get_player_name(), "The Hearthward is friendly and does not fight.")
        end
    end,
})

-- Handle shop button presses
minetest.register_on_player_receive_fields(function(player, formname, fields)
    if formname ~= "entities:hearthward_shop" then return end
    if not player or not player:is_player() then return end

    local name = player:get_player_name()
    local inv = player:get_inventory()

    for _, trade in ipairs(TRADES) do
        if fields["buy_" .. trade.id] then
            local cost_stack = ItemStack("entities:gel_residue " .. trade.cost)
            if inv:contains_item("main", cost_stack) then
                inv:remove_item("main", cost_stack)
                local leftover = inv:add_item("main", ItemStack(trade.give))
                if leftover:is_empty() then
                    minetest.chat_send_player(name, "Purchased " .. trade.label .. " for " .. trade.cost .. " Gel Residue.")
                    core.log("action", "[entities] " .. name .. " bought " .. trade.label)
                else
                    inv:add_item("main", cost_stack)
                    minetest.chat_send_player(name, "Inventory full. Purchase refunded.")
                end
            else
                minetest.chat_send_player(name, "Not enough Gel Residue (need " .. trade.cost .. ").")
            end
            return true
        end
    end
end)

-- Spawn command
minetest.register_chatcommand("spawnhearthward", {
    description = "Spawn the Hearthward builder NPC near you",
    func = function(name)
        local player = minetest.get_player_by_name(name)
        if not player then return false, "Player not found" end
        local pos = player:get_pos()
        pos.y = pos.y + 1
        pos.x = pos.x + 4
        minetest.add_entity(pos, "entities:hearthward")
        return true, "Spawned Hearthward"
    end,
})

-- Natural spawn: once per world near the first player (after longer delay)
local hearthward_spawned = false
minetest.register_on_joinplayer(function(player)
    if hearthward_spawned then return end
    minetest.after(15, function()
        if hearthward_spawned then return end
        local pos = player:get_pos()
        if pos then
            local spawn_pos = {
                x = pos.x + math.random(-12, 12),
                y = pos.y + 2,
                z = pos.z + math.random(-12, 12),
            }
            local ground = minetest.find_node_near(spawn_pos, 8, {"nodes:turf", "nodes:soil", "nodes:cragstone", "nodes:sand"})
            if ground then
                ground.y = ground.y + 1
                minetest.add_entity(ground, "entities:hearthward")
                minetest.chat_send_all("A Hearthward has arrived ready to help with building.")
                core.log("action", "[entities] Natural Hearthward spawn")
                hearthward_spawned = true
            end
        end
    end)
end)

core.log("action", "[entities] Hearthward builder NPC registered")
