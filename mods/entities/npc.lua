-- Day 13: Basic NPC (Wayseer - Guide equivalent)
-- Day 14: Integrated with housing/shelter system (prefers valid rooms)
-- Original name/design: tall standing figure that offers tips via dialog formspec.
-- Does not attack; right-click to talk. Spawns via command or naturally near surface on first join.
-- Will try to move into a valid shelter if one is nearby.

local WAYSEER_TIPS = {
    "Welcome, traveler. The world is vast and layered. Dig carefully.",
    "Gelblobs hop toward you and damage on contact. Punch them with a shortblade.",
    "Craft a Craftbench from timber to unlock better recipes.",
    "Hide armor reduces damage. Equip it with /equip after crafting from gel residue.",
    "The Timberbow fires pointed arrows. Aim carefully and keep ammunition stocked.",
    "At night, a Gloomseer may appear if you are wounded. Use a Gloom Lens to summon it deliberately.",
    "Explore different surface biomes: forests, deserts, and snowy lands.",
    "Deeper underground holds rarer ores. Bring a strong pickaxe.",
    "Build a small enclosed shelter with a Glowlantern and Timber Stool so I can stay nearby.",
}

minetest.register_entity("entities:wayseer", {
    initial_properties = {
        physical = true,
        collide_with_objects = true,
        collisionbox = {-0.3, 0, -0.3, 0.3, 1.7, 0.3},
        visual = "cube",
        textures = {"nodes_timber.png"},  -- placeholder brown for the figure
        visual_size = {x = 0.8, y = 1.8, z = 0.8},
        makes_footstep_sound = true,
        automatic_rotate = 0,
    },
    idle_timer = 0,
    house_timer = 0,
    housed = false,

    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 100})
        self.idle_timer = math.random() * 3
        self.house_timer = 0
        self.housed = false
        -- Slight hover so it stands on ground
        self.object:set_acceleration({x = 0, y = -9.8, z = 0})
        core.log("action", "[entities] Wayseer activated")
    end,

    on_step = function(self, dtime)
        self.idle_timer = self.idle_timer + dtime
        self.house_timer = self.house_timer + dtime
        local pos = self.object:get_pos()
        if not pos then return end

        -- Light gravity to stay grounded
        self.object:set_acceleration({x = 0, y = -9.8, z = 0})

        -- Check housing occasionally
        if self.house_timer > 8 then
            self.house_timer = 0
            if housing and housing.check_shelter then
                local ok, _ = housing.check_shelter(pos)
                if ok then
                    self.housed = true
                else
                    self.housed = false
                    -- Try to find and move to a nearby shelter
                    local shelter = housing.find_nearby_shelter(pos, 24)
                    if shelter then
                        -- Teleport into the shelter (simple for now)
                        shelter.y = shelter.y + 0.5
                        self.object:set_pos(shelter)
                        self.housed = true
                        core.log("action", "[entities] Wayseer moved into a shelter")
                    end
                end
            end
        end

        -- Idle slight bob or random look (simple velocity zero most of the time)
        if not self.housed and self.idle_timer > 4 then
            local vel = {
                x = (math.random() - 0.5) * 0.4,
                y = 0,
                z = (math.random() - 0.5) * 0.4,
            }
            self.object:set_velocity(vel)
            self.idle_timer = 0
        else
            -- Dampen horizontal velocity
            local vel = self.object:get_velocity()
            if vel then
                self.object:set_velocity({x = vel.x * 0.9, y = vel.y, z = vel.z * 0.9})
            end
        end
    end,

    on_rightclick = function(self, clicker)
        if not clicker or not clicker:is_player() then return end
        local name = clicker:get_player_name()
        local tip = WAYSEER_TIPS[math.random(#WAYSEER_TIPS)]
        local status = self.housed and " (housed)" or " (needs shelter)"
        local formspec = "size[8,6]" ..
            "label[0.5,0.5;Wayseer" .. status .. "]" ..
            "textarea[0.5,1.2;7,3.5;;" .. minetest.formspec_escape(tip) .. ";]" ..
            "button_exit[3,5;2,0.8;close;Close]"
        minetest.show_formspec(name, "entities:wayseer_dialog", formspec)
        core.log("action", "[entities] Wayseer dialog opened for " .. name)
    end,

    on_punch = function(self, puncher, time_from_last_punch, tool_capabilities, dir)
        -- Friendly: do not die or take meaningful damage from players
        if puncher and puncher:is_player() then
            minetest.chat_send_player(puncher:get_player_name(), "The Wayseer is friendly and does not fight.")
        end
    end,
})

-- Testing / spawn command
minetest.register_chatcommand("spawnwayseer", {
    description = "Spawn the Wayseer NPC near you",
    func = function(name)
        local player = minetest.get_player_by_name(name)
        if not player then return false, "Player not found" end
        local pos = player:get_pos()
        pos.y = pos.y + 1
        pos.x = pos.x + 2
        minetest.add_entity(pos, "entities:wayseer")
        return true, "Spawned Wayseer"
    end,
})

-- Natural spawn: once per world near the first player who joins (simple Guide-like arrival)
local wayseer_spawned = false
minetest.register_on_joinplayer(function(player)
    if wayseer_spawned then return end
    minetest.after(3, function()
        if wayseer_spawned then return end
        local pos = player:get_pos()
        if pos then
            local spawn_pos = {
                x = pos.x + math.random(-8, 8),
                y = pos.y + 2,
                z = pos.z + math.random(-8, 8),
            }
            -- Try to find a solid ground nearby (simple)
            local ground = minetest.find_node_near(spawn_pos, 8, {"nodes:turf", "nodes:soil", "nodes:cragstone", "nodes:sand"})
            if ground then
                ground.y = ground.y + 1
                minetest.add_entity(ground, "entities:wayseer")
                minetest.chat_send_all("A Wayseer has arrived to offer guidance.")
                core.log("action", "[entities] Natural Wayseer spawn")
                wayseer_spawned = true
            end
        end
    end)
end)

core.log("action", "[entities] Wayseer NPC registered (with housing integration)")
