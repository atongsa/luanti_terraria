-- Entities mod
-- Day 8: First enemy (gelblob - slime-like) + basic melee combat (melee hit detection)
-- Day 11: Pointed arrow projectile for timberbow
-- Day 12: First boss (Gloomseer) loaded from boss.lua
-- Day 13: Basic NPC (Wayseer) loaded from npc.lua
-- Day 15: Sparkbolt magic projectile
-- Day 18: Hardmode trigger boss (Embermaw) loaded from hardmode_boss.lua
-- Day 21: Second major boss (Cogmaw mechanical) loaded from mechanical_boss.lua
-- Day 25: Sound hooks for combat
-- Day 26: Particle effects and death animations for gelblob
-- Day 29: Balance pass (gelblob HP 16, cooldown 1.0) + bugfix (projectiles damage any entity)
-- Day 31: Barterwight merchant NPC loaded from merchant.lua
-- Day 32: Additional early-game enemies (Gloombat, Duskwalker) loaded from enemies.lua
-- Day 39: Hearthward builder NPC loaded from hearthward.lua
-- Day 40: CragCrawler tough deeper-cave enemy loaded from enemies.lua
-- Original name and design: green hopping blob that approaches players and damages on contact

core.log("action", "[entities] Entities mod loaded")

-- Simple residue drop item (original)
minetest.register_craftitem("entities:gel_residue", {
    description = "Gel Residue",
    inventory_image = "nodes_turf.png",  -- placeholder solid green
    groups = {gel = 1},
})

local GELBLOB_HP = 16
local GELBLOB_DAMAGE = 2
local GELBLOB_HOP_SPEED = 2.5
local CONTACT_RANGE = 1.3
local AGGRO_RANGE = 14
local DAMAGE_COOLDOWN = 1.0

minetest.register_entity("entities:gelblob", {
    initial_properties = {
        physical = true,
        collide_with_objects = true,
        collisionbox = {-0.35, -0.35, -0.35, 0.35, 0.35, 0.35},
        visual = "cube",
        textures = {"nodes_turf.png"},  -- placeholder green (turf texture)
        visual_size = {x = 0.7, y = 0.7, z = 0.7},
        makes_footstep_sound = false,
        automatic_rotate = math.pi / 2,
    },
    hp = GELBLOB_HP,
    timer = 0,
    damage_timer = 0,
    dying = false,
    death_timer = 0,

    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 100})
        self.hp = GELBLOB_HP
        self.timer = math.random() * 2
        self.damage_timer = 0
        self.dying = false
        self.death_timer = 0
        -- Give a small initial upward nudge so it starts hopping
        self.object:set_velocity({x = 0, y = 2, z = 0})
    end,

    on_step = function(self, dtime)
        self.timer = self.timer + dtime
        self.damage_timer = math.max(0, self.damage_timer - dtime)

        local pos = self.object:get_pos()
        if not pos then return end

        -- Death animation
        if self.dying then
            self.death_timer = self.death_timer + dtime
            local scale = math.max(0.1, 0.7 - self.death_timer * 2.5)
            self.object:set_properties({
                visual_size = {x = scale, y = scale, z = scale},
            })
            if self.death_timer > 0.4 then
                if core.effects and core.effects.particle_burst then
                    core.effects.particle_burst(pos, "nodes_turf.png", 20, 1.4, 1.8)
                end
                self.object:remove()
            end
            return
        end

        -- Apply light gravity so hops feel bouncy
        local vel = self.object:get_velocity()
        if vel then
            self.object:set_acceleration({x = 0, y = -8, z = 0})
        end

        -- Find nearest player
        local nearest = nil
        local min_dist = AGGRO_RANGE
        for _, player in ipairs(minetest.get_connected_players()) do
            local ppos = player:get_pos()
            if ppos then
                local dist = vector.distance(pos, ppos)
                if dist < min_dist then
                    min_dist = dist
                    nearest = player
                end
            end
        end

        if nearest then
            -- Hop toward the player periodically
            if self.timer > 1.4 then
                local dir = vector.direction(pos, nearest:get_pos())
                local hop_vel = {
                    x = dir.x * GELBLOB_HOP_SPEED,
                    y = 4.5,
                    z = dir.z * GELBLOB_HOP_SPEED,
                }
                self.object:set_velocity(hop_vel)
                self.timer = 0
            end

            -- Contact damage (melee-style on collision)
            if min_dist < CONTACT_RANGE and self.damage_timer <= 0 then
                local hp = nearest:get_hp()
                nearest:set_hp(math.max(0, hp - GELBLOB_DAMAGE))
                -- Small knockback
                local knock = vector.direction(pos, nearest:get_pos())
                nearest:add_velocity({x = knock.x * 4, y = 2, z = knock.z * 4})
                self.damage_timer = DAMAGE_COOLDOWN
                core.log("action", "[entities] Gelblob damaged player for " .. GELBLOB_DAMAGE)
                if sounds and sounds.play then
                    sounds.play("player_hurt", {pos = pos, gain = 0.6})
                end
                -- Hit particles on player
                if core.effects and core.effects.particle_burst then
                    core.effects.particle_burst(nearest:get_pos(), "nodes_soil.png", 8, 0.8, 0.8)
                end
            end
        else
            -- Idle random hop
            if self.timer > 2.8 then
                local hop_vel = {
                    x = (math.random() - 0.5) * 2,
                    y = 3.5,
                    z = (math.random() - 0.5) * 2,
                }
                self.object:set_velocity(hop_vel)
                self.timer = 0
            end
        end
    end,

    on_punch = function(self, puncher, time_from_last_punch, tool_capabilities, dir)
        if not puncher or not puncher:is_player() then return end
        if time_from_last_punch < 0.4 then return end  -- basic attack cooldown
        if self.dying then return end

        local damage = 2
        if tool_capabilities and tool_capabilities.damage_groups and tool_capabilities.damage_groups.fleshy then
            damage = tool_capabilities.damage_groups.fleshy
        end

        self.hp = self.hp - damage
        core.log("action", "[entities] Gelblob punched for " .. damage .. " damage, HP remaining: " .. self.hp)

        -- Hit particles
        local hit_pos = self.object:get_pos()
        if hit_pos and core.effects and core.effects.particle_burst then
            core.effects.particle_burst(hit_pos, "nodes_turf.png", 10, 1.0, 1.0)
        end

        -- Knockback from punch direction
        if dir then
            local current = self.object:get_velocity() or {x=0,y=0,z=0}
            self.object:set_velocity({
                x = current.x + dir.x * 6,
                y = current.y + 3,
                z = current.z + dir.z * 6,
            })
        end

        if sounds and sounds.play then
            sounds.play("hit_entity", {pos = self.object:get_pos(), gain = 0.7})
        end

        if self.hp <= 0 then
            self.dying = true
            self.death_timer = 0
            local drop_pos = self.object:get_pos()
            if drop_pos then
                minetest.add_item(drop_pos, "entities:gel_residue")
            end
            core.log("action", "[entities] Gelblob defeated (death animation starting)")
        end
    end,
})

-- Testing command to spawn a gelblob
minetest.register_chatcommand("spawnblob", {
    description = "Spawn a gelblob (slime-like enemy) near you",
    func = function(name)
        local player = minetest.get_player_by_name(name)
        if not player then return false, "Player not found" end
        local pos = player:get_pos()
        pos.y = pos.y + 1.5
        minetest.add_entity(pos, "entities:gelblob")
        return true, "Spawned gelblob"
    end,
})

-- Day 11: Pointed arrow projectile entity
minetest.register_entity("entities:pointed_arrow", {
    initial_properties = {
        physical = false,
        collide_with_objects = false,
        collisionbox = {-0.1, -0.1, -0.1, 0.1, 0.1, 0.1},
        visual = "sprite",
        textures = {"nodes_timber.png"},  -- placeholder brown shaft
        visual_size = {x = 0.4, y = 0.4},
        automatic_face_movement_dir = true,
        automatic_face_movement_max_rotation_per_sec = 360,
    },
    damage = 6,
    owner = nil,
    timer = 0,
    lifetime = 4.0,

    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 100})
        self.timer = 0
        if staticdata and staticdata ~= "" then
            local data = minetest.deserialize(staticdata)
            if data then
                self.owner = data.owner
                self.damage = data.damage or 6
            end
        end
    end,

    get_staticdata = function(self)
        return minetest.serialize({owner = self.owner, damage = self.damage})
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

        -- Check for solid node collision
        local node = minetest.get_node(pos)
        if node and node.name ~= "air" and node.name ~= "ignore" then
            -- Stick briefly then remove (or just remove)
            if core.effects and core.effects.particle_burst then
                core.effects.particle_burst(pos, "nodes_timber.png", 6, 0.6, 0.6)
            end
            self.object:remove()
            return
        end

        -- Check for object collisions (entities and players)
        local objs = minetest.get_objects_inside_radius(pos, 0.6)
        for _, obj in ipairs(objs) do
            if obj ~= self.object then
                local hit = false
                if obj:is_player() then
                    local pname = obj:get_player_name()
                    if pname ~= self.owner then
                        local hp = obj:get_hp()
                        obj:set_hp(math.max(0, hp - self.damage))
                        core.log("action", "[entities] Pointed arrow hit player " .. pname .. " for " .. self.damage)
                        hit = true
                    end
                else
                    local ent = obj:get_luaentity()
                    if ent then
                        -- Punch any entity so it uses its on_punch logic (bosses, gelblobs, etc.)
                        obj:punch(self.object, 1.0, {
                            full_punch_interval = 1.0,
                            damage_groups = {fleshy = self.damage},
                        }, nil)
                        core.log("action", "[entities] Pointed arrow hit entity " .. (ent.name or "unknown") .. " for " .. self.damage)
                        hit = true
                    end
                end
                if hit then
                    if core.effects and core.effects.particle_burst then
                        core.effects.particle_burst(pos, "nodes_timber.png", 8, 0.8, 0.8)
                    end
                    self.object:remove()
                    return
                end
            end
        end
    end,
})

-- Day 15: Sparkbolt magic projectile entity
minetest.register_entity("entities:sparkbolt", {
    initial_properties = {
        physical = false,
        collide_with_objects = false,
        collisionbox = {-0.15, -0.15, -0.15, 0.15, 0.15, 0.15},
        visual = "sprite",
        textures = {"nodes_foliage.png"},  -- placeholder bright green spark
        visual_size = {x = 0.5, y = 0.5},
        automatic_face_movement_dir = true,
        automatic_face_movement_max_rotation_per_sec = 360,
        glow = 10,
    },
    damage = 9,
    owner = nil,
    timer = 0,
    lifetime = 3.5,

    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 100})
        self.timer = 0
        if staticdata and staticdata ~= "" then
            local data = minetest.deserialize(staticdata)
            if data then
                self.owner = data.owner
                self.damage = data.damage or 9
            end
        end
    end,

    get_staticdata = function(self)
        return minetest.serialize({owner = self.owner, damage = self.damage})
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

        -- Check for solid node collision
        local node = minetest.get_node(pos)
        if node and node.name ~= "air" and node.name ~= "ignore" then
            if core.effects and core.effects.particle_burst then
                core.effects.particle_burst(pos, "nodes_foliage.png", 10, 1.0, 1.0)
            end
            self.object:remove()
            return
        end

        -- Check for object collisions (entities and players)
        local objs = minetest.get_objects_inside_radius(pos, 0.7)
        for _, obj in ipairs(objs) do
            if obj ~= self.object then
                local hit = false
                if obj:is_player() then
                    local pname = obj:get_player_name()
                    if pname ~= self.owner then
                        local hp = obj:get_hp()
                        obj:set_hp(math.max(0, hp - self.damage))
                        core.log("action", "[entities] Sparkbolt hit player " .. pname .. " for " .. self.damage)
                        hit = true
                    end
                else
                    local ent = obj:get_luaentity()
                    if ent then
                        obj:punch(self.object, 1.0, {
                            full_punch_interval = 1.0,
                            damage_groups = {fleshy = self.damage},
                        }, nil)
                        core.log("action", "[entities] Sparkbolt hit entity " .. (ent.name or "unknown") .. " for " .. self.damage)
                        hit = true
                    end
                end
                if hit then
                    if core.effects and core.effects.particle_burst then
                        core.effects.particle_burst(pos, "nodes_foliage.png", 12, 1.2, 1.2)
                    end
                    self.object:remove()
                    return
                end
            end
        end
    end,
})

-- Load the first boss
dofile(minetest.get_modpath("entities") .. "/boss.lua")

-- Load the basic NPC
dofile(minetest.get_modpath("entities") .. "/npc.lua")

-- Load the hardmode trigger boss
dofile(minetest.get_modpath("entities") .. "/hardmode_boss.lua")

-- Load the mechanical boss
dofile(minetest.get_modpath("entities") .. "/mechanical_boss.lua")

-- Load the merchant NPC
dofile(minetest.get_modpath("entities") .. "/merchant.lua")

-- Load additional early-game enemies
dofile(minetest.get_modpath("entities") .. "/enemies.lua")

-- Load the Hearthward builder NPC
dofile(minetest.get_modpath("entities") .. "/hearthward.lua")

core.log("action", "[entities] Gelblob enemy, basic melee combat, pointed_arrow projectile, Gloomseer boss, Wayseer NPC, sparkbolt, Embermaw hardmode boss, Cogmaw mechanical boss, Barterwight merchant, Gloombat, Duskwalker, Ripplemaw, CragCrawler, and Hearthward loaded")
