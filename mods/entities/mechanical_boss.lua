-- Day 21: Second major boss - Cogmaw (multi-phase, mechanical style)
-- Original name/design: large hovering mechanical maw with gear-like behavior.
-- Multi-phase AI: phase 1 hover + periodic bolts, phase 2 faster dashes + more fire + minions,
-- phase 3 aggressive continuous attacks. Original implementation of classic mechanical boss patterns.
-- Day 29: Balance pass (HP 400, reduced contact damage)

local COGMAW_HP = 400
local PHASE2_HP = 260
local PHASE3_HP = 130
local BOSS_CONTACT_RANGE = 2.6
local BOSS_DAMAGE_P1 = 5
local BOSS_DAMAGE_P2 = 8
local BOSS_DAMAGE_P3 = 12
local BOSS_AGGRO = 40

minetest.register_entity("entities:cogmaw", {
    initial_properties = {
        physical = true,
        collide_with_objects = true,
        collisionbox = {-1.4, -1.0, -1.4, 1.4, 1.4, 1.4},
        visual = "cube",
        textures = {"nodes_cragstone.png"},  -- placeholder metallic/gray body
        visual_size = {x = 2.8, y = 2.2, z = 2.8},
        automatic_rotate = math.pi / 4,
        makes_footstep_sound = false,
        glow = 4,
    },
    hp = COGMAW_HP,
    phase = 1,
    timer = 0,
    shoot_timer = 0,
    dash_timer = 0,
    damage_timer = 0,
    minion_timer = 0,

    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 100})
        self.hp = COGMAW_HP
        self.phase = 1
        self.timer = 0
        self.shoot_timer = 2
        self.dash_timer = 5
        self.damage_timer = 0
        self.minion_timer = 8
        self.object:set_acceleration({x = 0, y = 0, z = 0})
        core.log("action", "[entities] Cogmaw activated (phase 1)")
        minetest.chat_send_all("The Cogmaw grinds to life...")
    end,

    on_step = function(self, dtime)
        self.timer = self.timer + dtime
        self.shoot_timer = self.shoot_timer + dtime
        self.dash_timer = self.dash_timer + dtime
        self.damage_timer = math.max(0, self.damage_timer - dtime)
        self.minion_timer = self.minion_timer + dtime

        local pos = self.object:get_pos()
        if not pos then return end

        -- Hover slightly
        self.object:set_acceleration({x = 0, y = 0, z = 0})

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
            local base_speed = (self.phase == 1) and 2.8 or ((self.phase == 2) and 4.2 or 6.0)

            -- Hover / orbit slowly, then dash periodically
            local is_dashing = false
            local dash_interval = (self.phase == 1) and 6.5 or ((self.phase == 2) and 4.0 or 2.5)
            if self.dash_timer > dash_interval then
                is_dashing = true
                self.object:set_velocity({
                    x = dir.x * base_speed * 2.2,
                    y = dir.y * base_speed * 0.8,
                    z = dir.z * base_speed * 2.2,
                })
                self.dash_timer = 0
                core.log("action", "[entities] Cogmaw dashed (phase " .. self.phase .. ")")
            else
                -- Gentle hover toward player
                self.object:set_velocity({
                    x = dir.x * base_speed * 0.6,
                    y = dir.y * base_speed * 0.3 + 0.4,
                    z = dir.z * base_speed * 0.6,
                })
            end

            -- Contact damage
            local dmg = (self.phase == 1) and BOSS_DAMAGE_P1 or ((self.phase == 2) and BOSS_DAMAGE_P2 or BOSS_DAMAGE_P3)
            if min_dist < BOSS_CONTACT_RANGE and self.damage_timer <= 0 then
                local hp = nearest:get_hp()
                nearest:set_hp(math.max(0, hp - dmg))
                local knock = vector.direction(pos, nearest_pos)
                nearest:add_velocity({x = knock.x * 8, y = 2.5, z = knock.z * 8})
                self.damage_timer = 1.0
                core.log("action", "[entities] Cogmaw damaged player for " .. dmg)
            end

            -- Shoot cogbolts
            local shoot_interval = (self.phase == 1) and 3.8 or ((self.phase == 2) and 2.4 or 1.4)
            if self.shoot_timer > shoot_interval then
                local bolt_pos = {
                    x = pos.x + dir.x * 1.8,
                    y = pos.y + 0.3,
                    z = pos.z + dir.z * 1.8,
                }
                local obj = minetest.add_entity(bolt_pos, "entities:cogbolt")
                if obj then
                    local bolt_vel = vector.multiply(dir, (self.phase == 1) and 10 or 14)
                    obj:set_velocity(bolt_vel)
                    local ent = obj:get_luaentity()
                    if ent then
                        ent.damage = (self.phase == 1) and 4 or ((self.phase == 2) and 6 or 8)
                    end
                end
                self.shoot_timer = 0
                core.log("action", "[entities] Cogmaw fired a cogbolt (phase " .. self.phase .. ")")
            end

            -- Spawn scrap minions (gelblobs) in later phases
            if self.phase >= 2 and self.minion_timer > 10 then
                local mpos = {
                    x = pos.x + (math.random() - 0.5) * 4,
                    y = pos.y - 0.5,
                    z = pos.z + (math.random() - 0.5) * 4,
                }
                minetest.add_entity(mpos, "entities:gelblob")
                self.minion_timer = 0
                core.log("action", "[entities] Cogmaw spawned a scrap minion")
            end
        else
            -- Idle slow drift
            if self.timer > 5 then
                self.object:set_velocity({
                    x = (math.random() - 0.5) * 1.2,
                    y = 0.3,
                    z = (math.random() - 0.5) * 1.2,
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
        core.log("action", "[entities] Cogmaw punched for " .. damage .. ", HP: " .. self.hp)

        if dir then
            local current = self.object:get_velocity() or {x=0,y=0,z=0}
            self.object:set_velocity({
                x = current.x + dir.x * 2.5,
                y = current.y + 0.8,
                z = current.z + dir.z * 2.5,
            })
        end

        -- Phase transitions
        if self.phase == 1 and self.hp <= PHASE2_HP then
            self.phase = 2
            self.object:set_properties({
                visual_size = {x = 3.2, y = 2.5, z = 3.2},
                textures = {"nodes_timber.png"},  -- switch to warmer for phase 2
                glow = 7,
            })
            core.log("action", "[entities] Cogmaw entered phase 2!")
            minetest.chat_send_all("The Cogmaw revs up and accelerates!")
        elseif self.phase == 2 and self.hp <= PHASE3_HP then
            self.phase = 3
            self.object:set_properties({
                visual_size = {x = 3.6, y = 2.8, z = 3.6},
                textures = {"nodes_turf.png"},  -- brighter enraged
                glow = 12,
            })
            core.log("action", "[entities] Cogmaw entered phase 3!")
            minetest.chat_send_all("The Cogmaw goes into overdrive!")
        end

        if self.hp <= 0 then
            local drop_pos = self.object:get_pos()
            if drop_pos then
                minetest.add_item(drop_pos, "entities:cog_core")
                minetest.add_item(drop_pos, "entities:gel_residue 4")
            end
            self.object:remove()
            minetest.chat_send_all("The Cogmaw has been dismantled!")
            core.log("action", "[entities] Cogmaw defeated")

            if progression and progression.mark_boss_defeated then
                progression.mark_boss_defeated("cogmaw")
            end
        end
    end,
})

-- Unique drop
minetest.register_craftitem("entities:cog_core", {
    description = "Cog Core",
    inventory_image = "nodes_cragstone.png",  -- placeholder
    groups = {boss_drop = 1},
})

-- Cogbolt projectile (fired by the boss)
minetest.register_entity("entities:cogbolt", {
    initial_properties = {
        physical = false,
        collide_with_objects = false,
        collisionbox = {-0.18, -0.18, -0.18, 0.18, 0.18, 0.18},
        visual = "sprite",
        textures = {"nodes_cragstone.png"},  -- placeholder metallic bolt
        visual_size = {x = 0.55, y = 0.55},
        automatic_face_movement_dir = true,
        glow = 8,
    },
    damage = 4,
    timer = 0,
    lifetime = 4.0,

    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 100})
        self.timer = 0
        if staticdata and staticdata ~= "" then
            local data = minetest.deserialize(staticdata)
            if data then
                self.damage = data.damage or 4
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

        local node = minetest.get_node(pos)
        if node and node.name ~= "air" and node.name ~= "ignore" then
            self.object:remove()
            return
        end

        local objs = minetest.get_objects_inside_radius(pos, 0.7)
        for _, obj in ipairs(objs) do
            if obj:is_player() then
                local hp = obj:get_hp()
                obj:set_hp(math.max(0, hp - self.damage))
                core.log("action", "[entities] Cogbolt hit player for " .. self.damage)
                self.object:remove()
                return
            end
        end
    end,
})

-- Testing / summon command
minetest.register_chatcommand("spawncogmaw", {
    description = "Spawn the Cogmaw mechanical boss near you (for testing)",
    func = function(name)
        local player = minetest.get_player_by_name(name)
        if not player then return false, "Player not found" end
        local pos = player:get_pos()
        pos.y = pos.y + 6
        pos.x = pos.x + 8
        minetest.add_entity(pos, "entities:cogmaw")
        minetest.chat_send_all("A Cogmaw has appeared!")
        return true, "Spawned Cogmaw"
    end,
})

core.log("action", "[entities] Cogmaw mechanical boss registered")
