-- Day 18: Hardmode trigger boss - Embermaw
-- Original name/design: large ash-and-molten wall-like maw that advances through the underworld,
-- dealing contact damage and launching ember bolts. Defeating it triggers hardmode (world transformation flag).
-- Mechanics inspired by classic underworld wall boss but fully original names, design, and implementation.
-- Day 29: Balance pass (HP 280, reduced contact damage)

local EMBERMAW_HP = 280
local PHASE2_HP = 140
local BOSS_CONTACT_RANGE = 3.0
local BOSS_DAMAGE_P1 = 7
local BOSS_DAMAGE_P2 = 12
local BOSS_AGGRO = 48
local UNDERWORLD_THRESHOLD = -70  -- only relevant in deep layers

minetest.register_entity("entities:embermaw", {
    initial_properties = {
        physical = true,
        collide_with_objects = true,
        collisionbox = {-1.8, -1.2, -1.8, 1.8, 1.8, 1.8},
        visual = "cube",
        textures = {"nodes_cragstone.png"},  -- placeholder dark ash body
        visual_size = {x = 3.6, y = 2.8, z = 3.6},
        automatic_rotate = math.pi / 6,
        makes_footstep_sound = false,
        glow = 6,
    },
    hp = EMBERMAW_HP,
    phase = 1,
    timer = 0,
    shoot_timer = 0,
    damage_timer = 0,
    advancing = false,

    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 100})
        self.hp = EMBERMAW_HP
        self.phase = 1
        self.timer = 0
        self.shoot_timer = 3
        self.damage_timer = 0
        self.advancing = false
        self.object:set_acceleration({x = 0, y = 0, z = 0})
        core.log("action", "[entities] Embermaw activated (phase 1)")
        minetest.chat_send_all("The Embermaw stirs in the depths...")
    end,

    on_step = function(self, dtime)
        self.timer = self.timer + dtime
        self.shoot_timer = self.shoot_timer + dtime
        self.damage_timer = math.max(0, self.damage_timer - dtime)

        local pos = self.object:get_pos()
        if not pos then return end

        -- Prefer underworld behavior; slight upward float if too low
        self.object:set_acceleration({x = 0, y = 0, z = 0})
        if pos.y < UNDERWORLD_THRESHOLD - 20 then
            local vel = self.object:get_velocity() or {x=0,y=0,z=0}
            self.object:set_velocity({x = vel.x, y = 1.5, z = vel.z})
        end

        -- Find nearest player
        local nearest = nil
        local min_dist = BOSS_AGGRO
        local nearest_pos = nil
        for _, player in ipairs(minetest.get_connected_players()) do
            local ppos = player:get_pos()
            if ppos then
                local dist = vector.distance(pos, ppos)
                if dist < min_dist then
                    min_dist = dist
                    nearest = player
                    nearest_pos = ppos
                end
            end
        end

        if nearest and nearest_pos then
            local dir = vector.direction(pos, nearest_pos)
            local speed = (self.phase == 1) and 3.2 or 5.0

            -- Advance toward player (wall-like pursuit, more horizontal)
            self.object:set_velocity({
                x = dir.x * speed,
                y = dir.y * speed * 0.4,
                z = dir.z * speed,
            })
            self.advancing = true

            -- Contact damage
            local dmg = (self.phase == 1) and BOSS_DAMAGE_P1 or BOSS_DAMAGE_P2
            if min_dist < BOSS_CONTACT_RANGE and self.damage_timer <= 0 then
                local hp = nearest:get_hp()
                nearest:set_hp(math.max(0, hp - dmg))
                local knock = vector.direction(pos, nearest_pos)
                nearest:add_velocity({x = knock.x * 10, y = 3, z = knock.z * 10})
                self.damage_timer = 1.2
                core.log("action", "[entities] Embermaw damaged player for " .. dmg)
            end

            -- Shoot emberbolts periodically
            local shoot_interval = (self.phase == 1) and 4.0 or 2.2
            if self.shoot_timer > shoot_interval then
                local bolt_pos = {
                    x = pos.x + dir.x * 2,
                    y = pos.y + 0.5,
                    z = pos.z + dir.z * 2,
                }
                local obj = minetest.add_entity(bolt_pos, "entities:emberbolt")
                if obj then
                    local bolt_vel = vector.multiply(dir, 12)
                    obj:set_velocity(bolt_vel)
                    local ent = obj:get_luaentity()
                    if ent then
                        ent.damage = (self.phase == 1) and 5 or 8
                    end
                end
                self.shoot_timer = 0
                core.log("action", "[entities] Embermaw fired an emberbolt (phase " .. self.phase .. ")")
            end
        else
            -- Idle slow drift
            if self.timer > 4 then
                self.object:set_velocity({
                    x = (math.random() - 0.5) * 1.5,
                    y = (math.random() - 0.5) * 0.5,
                    z = (math.random() - 0.5) * 1.5,
                })
                self.timer = 0
            end
        end
    end,

    on_punch = function(self, puncher, time_from_last_punch, tool_capabilities, dir)
        if not puncher or not puncher:is_player() then return end
        if time_from_last_punch < 0.35 then return end

        local damage = 4
        if tool_capabilities and tool_capabilities.damage_groups and tool_capabilities.damage_groups.fleshy then
            damage = tool_capabilities.damage_groups.fleshy
        end

        self.hp = self.hp - damage
        core.log("action", "[entities] Embermaw punched for " .. damage .. ", HP: " .. self.hp)

        if dir then
            local current = self.object:get_velocity() or {x=0,y=0,z=0}
            self.object:set_velocity({
                x = current.x + dir.x * 3,
                y = current.y + 1,
                z = current.z + dir.z * 3,
            })
        end

        -- Phase transition
        if self.phase == 1 and self.hp <= PHASE2_HP then
            self.phase = 2
            self.object:set_properties({
                visual_size = {x = 4.0, y = 3.2, z = 4.0},
                textures = {"nodes_turf.png"},  -- switch to brighter for enraged phase
                glow = 10,
            })
            core.log("action", "[entities] Embermaw entered phase 2!")
            minetest.chat_send_all("The Embermaw roars and accelerates!")
        end

        if self.hp <= 0 then
            local drop_pos = self.object:get_pos()
            if drop_pos then
                minetest.add_item(drop_pos, "entities:ember_core")
                minetest.add_item(drop_pos, "entities:gel_residue 6")
            end
            self.object:remove()
            minetest.chat_send_all("The Embermaw has been defeated!")
            core.log("action", "[entities] Embermaw defeated")

            -- Mark boss and trigger hardmode / world transformation
            if progression and progression.mark_boss_defeated then
                progression.mark_boss_defeated("embermaw")
            end
            if progression and progression.set_hardmode then
                progression.set_hardmode(true)
            else
                core.log("warning", "[entities] progression.set_hardmode not available")
            end
        end
    end,
})

-- Unique drop
minetest.register_craftitem("entities:ember_core", {
    description = "Ember Core",
    inventory_image = "nodes_cragstone.png",  -- placeholder
    groups = {boss_drop = 1},
})

-- Emberbolt projectile (fired by the boss)
minetest.register_entity("entities:emberbolt", {
    initial_properties = {
        physical = false,
        collide_with_objects = false,
        collisionbox = {-0.2, -0.2, -0.2, 0.2, 0.2, 0.2},
        visual = "sprite",
        textures = {"nodes_foliage.png"},  -- placeholder glowing ember
        visual_size = {x = 0.6, y = 0.6},
        automatic_face_movement_dir = true,
        glow = 12,
    },
    damage = 5,
    timer = 0,
    lifetime = 4.5,

    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 100})
        self.timer = 0
        if staticdata and staticdata ~= "" then
            local data = minetest.deserialize(staticdata)
            if data then
                self.damage = data.damage or 5
            end
        end
    end,

    get_staticdata = function(self)
        return minetest.serialize({damage = self.damage})
    end,

    on_step = function(self, dtime)
        self.timer = self.timer + dtime
        if self.timer > self.lifetime then
            self.object:remove()
            return
        end

        local pos = self.object:get_pos()
        if not pos then
            self.object:remove()
            return
        end

        -- Remove on solid nodes
        local node = minetest.get_node(pos)
        if node and node.name ~= "air" and node.name ~= "ignore" then
            self.object:remove()
            return
        end

        -- Damage players on contact
        local objs = minetest.get_objects_inside_radius(pos, 0.8)
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                local hp = obj:get_hp()
                obj:set_hp(math.max(0, hp - self.damage))
                core.log("action", "[entities] Emberbolt hit player for " .. self.damage)
                self.object:remove()
                return
            end
        end
    end,
})

-- Testing / summon command (usable anytime for debug; intended for underworld)
minetest.register_chatcommand("spawnembermaw", {
    description = "Spawn the Embermaw hardmode boss near you (for testing)",
    func = function(name)
        local player = minetest.get_player_by_name(name)
        if not player then return false, "Player not found" end
        local pos = player:get_pos()
        pos.y = math.max(pos.y, UNDERWORLD_THRESHOLD + 5)
        pos.x = pos.x + 10
        minetest.add_entity(pos, "entities:embermaw")
        minetest.chat_send_all("An Embermaw has appeared in the depths!")
        return true, "Spawned Embermaw"
    end,
})

core.log("action", "[entities] Embermaw hardmode boss registered")
