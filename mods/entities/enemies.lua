-- Entities: additional early-game enemies
-- Day 32: Gloombat (flying cave enemy) + Duskwalker (night surface enemy) + basic natural spawn
-- Day 37: Ripplemaw (swimming water predator that lurks in surface pools)
-- Day 40: Cragcrawler (slow tough deeper-cave enemy)
-- Original names and designs only

core.log("action", "[entities] Loading additional enemies (Gloombat, Duskwalker, Ripplemaw, Cragcrawler)")

-- Gloombat: small dark flying enemy that prefers underground caves
local GLOOMBAT_HP = 12
local GLOOMBAT_DAMAGE = 3
local GLOOMBAT_SPEED = 3.2
local GLOOMBAT_CONTACT = 1.2
local GLOOMBAT_AGGRO = 16

minetest.register_entity("entities:gloombat", {
    initial_properties = {
        physical = true,
        collide_with_objects = true,
        collisionbox = {-0.25, -0.15, -0.25, 0.25, 0.25, 0.25},
        visual = "cube",
        textures = {"nodes_cragstone.png"},  -- placeholder dark
        visual_size = {x = 0.5, y = 0.3, z = 0.5},
        makes_footstep_sound = false,
        automatic_rotate = math.pi / 3,
    },
    hp = GLOOMBAT_HP,
    timer = 0,
    damage_timer = 0,
    dying = false,
    death_timer = 0,

    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 100})
        self.hp = GLOOMBAT_HP
        self.timer = math.random() * 1.5
        self.damage_timer = 0
        self.dying = false
        self.death_timer = 0
        -- Light upward float
        self.object:set_velocity({x = 0, y = 1.5, z = 0})
    end,

    on_step = function(self, dtime)
        self.timer = self.timer + dtime
        self.damage_timer = math.max(0, self.damage_timer - dtime)

        local pos = self.object:get_pos()
        if not pos then return end

        if self.dying then
            self.death_timer = self.death_timer + dtime
            local scale = math.max(0.05, 0.5 - self.death_timer * 3)
            self.object:set_properties({visual_size = {x = scale, y = scale * 0.6, z = scale}})
            if self.death_timer > 0.35 then
                if core.effects and core.effects.particle_burst then
                    core.effects.particle_burst(pos, "nodes_cragstone.png", 14, 1.2, 1.2)
                end
                self.object:remove()
            end
            return
        end

        -- Gentle float / no strong gravity
        self.object:set_acceleration({x = 0, y = -1.5, z = 0})

        local nearest = nil
        local min_dist = GLOOMBAT_AGGRO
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
            if self.timer > 0.9 then
                local dir = vector.direction(pos, nearest:get_pos())
                -- Prefer slightly elevated path
                local target_y = nearest:get_pos().y + 1.2
                local dy = math.max(-1.5, math.min(1.5, (target_y - pos.y) * 0.8))
                local vel = {
                    x = dir.x * GLOOMBAT_SPEED,
                    y = dy,
                    z = dir.z * GLOOMBAT_SPEED,
                }
                self.object:set_velocity(vel)
                self.timer = 0
            end

            if min_dist < GLOOMBAT_CONTACT and self.damage_timer <= 0 then
                local hp = nearest:get_hp()
                nearest:set_hp(math.max(0, hp - GLOOMBAT_DAMAGE))
                local knock = vector.direction(pos, nearest:get_pos())
                nearest:add_velocity({x = knock.x * 3.5, y = 1.5, z = knock.z * 3.5})
                self.damage_timer = 0.8
                if sounds and sounds.play then
                    sounds.play("player_hurt", {pos = pos, gain = 0.5})
                end
                if core.effects and core.effects.particle_burst then
                    core.effects.particle_burst(nearest:get_pos(), "nodes_soil.png", 6, 0.6, 0.6)
                end
            end
        else
            -- Idle dart
            if self.timer > 2.2 then
                self.object:set_velocity({
                    x = (math.random() - 0.5) * 2.5,
                    y = (math.random() - 0.4) * 1.8,
                    z = (math.random() - 0.5) * 2.5,
                })
                self.timer = 0
            end
        end
    end,

    on_punch = function(self, puncher, time_from_last_punch, tool_capabilities, dir)
        if not puncher or not puncher:is_player() then return end
        if time_from_last_punch < 0.35 then return end
        if self.dying then return end

        local damage = 2
        if tool_capabilities and tool_capabilities.damage_groups and tool_capabilities.damage_groups.fleshy then
            damage = tool_capabilities.damage_groups.fleshy
        end

        self.hp = self.hp - damage
        local hit_pos = self.object:get_pos()
        if hit_pos and core.effects and core.effects.particle_burst then
            core.effects.particle_burst(hit_pos, "nodes_cragstone.png", 8, 0.8, 0.8)
        end
        if dir then
            local current = self.object:get_velocity() or {x=0,y=0,z=0}
            self.object:set_velocity({
                x = current.x + dir.x * 5,
                y = current.y + 2,
                z = current.z + dir.z * 5,
            })
        end
        if sounds and sounds.play then
            sounds.play("hit_entity", {pos = hit_pos, gain = 0.6})
        end

        if self.hp <= 0 then
            self.dying = true
            self.death_timer = 0
            -- Small chance of gel residue or nothing for variety
            if math.random() < 0.35 and hit_pos then
                minetest.add_item(hit_pos, "entities:gel_residue")
            end
        end
    end,
})

-- Duskwalker: taller slow ground enemy that appears on the surface at night
local DUSKWALKER_HP = 22
local DUSKWALKER_DAMAGE = 4
local DUSKWALKER_SPEED = 1.6
local DUSKWALKER_CONTACT = 1.4
local DUSKWALKER_AGGRO = 18

minetest.register_entity("entities:duskwalker", {
    initial_properties = {
        physical = true,
        collide_with_objects = true,
        collisionbox = {-0.3, -0.5, -0.3, 0.3, 0.9, 0.3},
        visual = "cube",
        textures = {"nodes_cragstone.png"},  -- placeholder dark
        visual_size = {x = 0.6, y = 1.4, z = 0.6},
        makes_footstep_sound = false,
    },
    hp = DUSKWALKER_HP,
    timer = 0,
    damage_timer = 0,
    dying = false,
    death_timer = 0,

    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 100})
        self.hp = DUSKWALKER_HP
        self.timer = math.random() * 2
        self.damage_timer = 0
        self.dying = false
        self.death_timer = 0
    end,

    on_step = function(self, dtime)
        self.timer = self.timer + dtime
        self.damage_timer = math.max(0, self.damage_timer - dtime)

        local pos = self.object:get_pos()
        if not pos then return end

        if self.dying then
            self.death_timer = self.death_timer + dtime
            local scale = math.max(0.1, 1.0 - self.death_timer * 2)
            self.object:set_properties({visual_size = {x = 0.6 * scale, y = 1.4 * scale, z = 0.6 * scale}})
            if self.death_timer > 0.45 then
                if core.effects and core.effects.particle_burst then
                    core.effects.particle_burst(pos, "nodes_cragstone.png", 16, 1.3, 1.3)
                end
                self.object:remove()
            end
            return
        end

        -- Ground gravity
        self.object:set_acceleration({x = 0, y = -9, z = 0})

        local nearest = nil
        local min_dist = DUSKWALKER_AGGRO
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
            if self.timer > 1.1 then
                local dir = vector.direction(pos, nearest:get_pos())
                -- Keep mostly horizontal
                local vel = {
                    x = dir.x * DUSKWALKER_SPEED,
                    y = 0.5,
                    z = dir.z * DUSKWALKER_SPEED,
                }
                self.object:set_velocity(vel)
                self.timer = 0
            end

            if min_dist < DUSKWALKER_CONTACT and self.damage_timer <= 0 then
                local hp = nearest:get_hp()
                nearest:set_hp(math.max(0, hp - DUSKWALKER_DAMAGE))
                local knock = vector.direction(pos, nearest:get_pos())
                nearest:add_velocity({x = knock.x * 5, y = 2.5, z = knock.z * 5})
                self.damage_timer = 1.1
                if sounds and sounds.play then
                    sounds.play("player_hurt", {pos = pos, gain = 0.7})
                end
                if core.effects and core.effects.particle_burst then
                    core.effects.particle_burst(nearest:get_pos(), "nodes_soil.png", 10, 0.9, 0.9)
                end
            end
        else
            if self.timer > 3.0 then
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
        if time_from_last_punch < 0.4 then return end
        if self.dying then return end

        local damage = 2
        if tool_capabilities and tool_capabilities.damage_groups and tool_capabilities.damage_groups.fleshy then
            damage = tool_capabilities.damage_groups.fleshy
        end

        self.hp = self.hp - damage
        local hit_pos = self.object:get_pos()
        if hit_pos and core.effects and core.effects.particle_burst then
            core.effects.particle_burst(hit_pos, "nodes_cragstone.png", 10, 1.0, 1.0)
        end
        if dir then
            local current = self.object:get_velocity() or {x=0,y=0,z=0}
            self.object:set_velocity({
                x = current.x + dir.x * 4,
                y = current.y + 2.5,
                z = current.z + dir.z * 4,
            })
        end
        if sounds and sounds.play then
            sounds.play("hit_entity", {pos = hit_pos, gain = 0.7})
        end

        if self.hp <= 0 then
            self.dying = true
            self.death_timer = 0
            if hit_pos and math.random() < 0.5 then
                minetest.add_item(hit_pos, "entities:gel_residue")
            end
        end
    end,
})

-- Ripplemaw: low-profile swimming predator that prefers surface water pools
local RIPPLEMAW_HP = 18
local RIPPLEMAW_DAMAGE = 4
local RIPPLEMAW_SPEED = 2.4
local RIPPLEMAW_CONTACT = 1.5
local RIPPLEMAW_AGGRO = 14

local function is_in_water(pos)
    local node = minetest.get_node(pos)
    return node and (node.name == "nodes:water" or node.name == "nodes:water_flowing")
end

minetest.register_entity("entities:ripplemaw", {
    initial_properties = {
        physical = true,
        collide_with_objects = true,
        collisionbox = {-0.4, -0.2, -0.4, 0.4, 0.15, 0.4},
        visual = "cube",
        textures = {"nodes_turf.png"},  -- placeholder; will become dark blue later
        visual_size = {x = 0.8, y = 0.3, z = 0.8},
        makes_footstep_sound = false,
        automatic_rotate = math.pi / 4,
    },
    hp = RIPPLEMAW_HP,
    timer = 0,
    damage_timer = 0,
    dying = false,
    death_timer = 0,

    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 100})
        self.hp = RIPPLEMAW_HP
        self.timer = math.random() * 1.5
        self.damage_timer = 0
        self.dying = false
        self.death_timer = 0
        self.object:set_velocity({x = 0, y = 0.5, z = 0})
    end,

    on_step = function(self, dtime)
        self.timer = self.timer + dtime
        self.damage_timer = math.max(0, self.damage_timer - dtime)

        local pos = self.object:get_pos()
        if not pos then return end

        if self.dying then
            self.death_timer = self.death_timer + dtime
            local scale = math.max(0.05, 0.8 - self.death_timer * 2.5)
            self.object:set_properties({visual_size = {x = scale, y = scale * 0.4, z = scale}})
            if self.death_timer > 0.4 then
                if core.effects and core.effects.particle_burst then
                    core.effects.particle_burst(pos, "nodes_turf.png", 12, 1.0, 1.0)
                end
                self.object:remove()
            end
            return
        end

        local in_water = is_in_water(pos)
        -- Reduced gravity / buoyancy in water
        if in_water then
            self.object:set_acceleration({x = 0, y = -1.0, z = 0})
        else
            self.object:set_acceleration({x = 0, y = -6, z = 0})
        end

        local nearest = nil
        local min_dist = RIPPLEMAW_AGGRO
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
            if self.timer > 0.7 then
                local dir = vector.direction(pos, nearest:get_pos())
                local speed = in_water and RIPPLEMAW_SPEED or (RIPPLEMAW_SPEED * 0.6)
                local vy = in_water and (math.random() - 0.5) * 1.2 or 1.5
                local vel = {
                    x = dir.x * speed,
                    y = vy,
                    z = dir.z * speed,
                }
                self.object:set_velocity(vel)
                self.timer = 0
            end

            if min_dist < RIPPLEMAW_CONTACT and self.damage_timer <= 0 then
                local hp = nearest:get_hp()
                nearest:set_hp(math.max(0, hp - RIPPLEMAW_DAMAGE))
                local knock = vector.direction(pos, nearest:get_pos())
                nearest:add_velocity({x = knock.x * 4, y = 2, z = knock.z * 4})
                self.damage_timer = 0.9
                if sounds and sounds.play then
                    sounds.play("player_hurt", {pos = pos, gain = 0.6})
                end
                if core.effects and core.effects.particle_burst then
                    core.effects.particle_burst(nearest:get_pos(), "nodes_turf.png", 8, 0.7, 0.7)
                end
            end
        else
            -- Idle swim / drift
            if self.timer > 2.5 then
                local speed = in_water and 1.8 or 0.8
                self.object:set_velocity({
                    x = (math.random() - 0.5) * speed,
                    y = in_water and (math.random() - 0.5) * 0.8 or 0.4,
                    z = (math.random() - 0.5) * speed,
                })
                self.timer = 0
            end
        end
    end,

    on_punch = function(self, puncher, time_from_last_punch, tool_capabilities, dir)
        if not puncher or not puncher:is_player() then return end
        if time_from_last_punch < 0.35 then return end
        if self.dying then return end

        local damage = 2
        if tool_capabilities and tool_capabilities.damage_groups and tool_capabilities.damage_groups.fleshy then
            damage = tool_capabilities.damage_groups.fleshy
        end

        self.hp = self.hp - damage
        local hit_pos = self.object:get_pos()
        if hit_pos and core.effects and core.effects.particle_burst then
            core.effects.particle_burst(hit_pos, "nodes_turf.png", 10, 0.9, 0.9)
        end
        if dir then
            local current = self.object:get_velocity() or {x=0,y=0,z=0}
            self.object:set_velocity({
                x = current.x + dir.x * 4.5,
                y = current.y + 2,
                z = current.z + dir.z * 4.5,
            })
        end
        if sounds and sounds.play then
            sounds.play("hit_entity", {pos = hit_pos, gain = 0.65})
        end

        if self.hp <= 0 then
            self.dying = true
            self.death_timer = 0
            if hit_pos and math.random() < 0.4 then
                minetest.add_item(hit_pos, "entities:gel_residue")
            end
        end
    end,
})

-- Testing commands
minetest.register_chatcommand("spawngloombat", {
    description = "Spawn a Gloombat (flying cave enemy) near you",
    func = function(name)
        local player = minetest.get_player_by_name(name)
        if not player then return false, "Player not found" end
        local pos = player:get_pos()
        pos.y = pos.y + 1.5
        minetest.add_entity(pos, "entities:gloombat")
        return true, "Spawned Gloombat"
    end,
})

minetest.register_chatcommand("spawnduskwalker", {
    description = "Spawn a Duskwalker (night surface enemy) near you",
    func = function(name)
        local player = minetest.get_player_by_name(name)
        if not player then return false, "Player not found" end
        local pos = player:get_pos()
        pos.y = pos.y + 1
        minetest.add_entity(pos, "entities:duskwalker")
        return true, "Spawned Duskwalker"
    end,
})

minetest.register_chatcommand("spawnripplemaw", {
    description = "Spawn a Ripplemaw (water predator) near you",
    func = function(name)
        local player = minetest.get_player_by_name(name)
        if not player then return false, "Player not found" end
        local pos = player:get_pos()
        pos.y = pos.y + 0.5
        minetest.add_entity(pos, "entities:ripplemaw")
        return true, "Spawned Ripplemaw"
    end,
})

-- Basic natural spawn system (lightweight, near players)
local spawn_timer = 0
local SPAWN_CHECK_INTERVAL = 12.0
local MAX_NEAR = 4

local function count_near(pos, radius, entity_name)
    local count = 0
    local objs = minetest.get_objects_inside_radius(pos, radius)
    for _, obj in ipairs(objs) do
        local ent = obj:get_luaentity()
        if ent and ent.name == entity_name then
            count = count + 1
        end
    end
    return count
end

local function is_night()
    local tod = minetest.get_timeofday()
    return tod < 0.25 or tod > 0.75
end

minetest.register_globalstep(function(dtime)
    spawn_timer = spawn_timer + dtime
    if spawn_timer < SPAWN_CHECK_INTERVAL then return end
    spawn_timer = 0

    for _, player in ipairs(minetest.get_connected_players()) do
        local ppos = player:get_pos()
        if not ppos then goto continue end

        -- Gloombat: underground preference (y < 6), air near solid
        if ppos.y < 8 and count_near(ppos, 18, "entities:gloombat") < 3 and math.random() < 0.45 then
            local offset = {
                x = (math.random() - 0.5) * 14,
                y = math.random(-2, 3),
                z = (math.random() - 0.5) * 14,
            }
            local spawn_pos = vector.add(ppos, offset)
            local node = minetest.get_node(spawn_pos)
            if node and node.name == "air" then
                local below = minetest.get_node({x = spawn_pos.x, y = spawn_pos.y - 1, z = spawn_pos.z})
                if below and below.name ~= "air" and below.name ~= "ignore" then
                    minetest.add_entity(spawn_pos, "entities:gloombat")
                    core.log("action", "[entities] Natural Gloombat spawn near " .. player:get_player_name())
                end
            end
        end

        -- Duskwalker: night only, surface-ish
        if is_night() and ppos.y > 2 and count_near(ppos, 20, "entities:duskwalker") < 2 and math.random() < 0.35 then
            local offset = {
                x = (math.random() - 0.5) * 16,
                y = 1,
                z = (math.random() - 0.5) * 16,
            }
            local spawn_pos = vector.add(ppos, offset)
            local node = minetest.get_node(spawn_pos)
            if node and node.name == "air" then
                local below = minetest.get_node({x = spawn_pos.x, y = spawn_pos.y - 1, z = spawn_pos.z})
                if below and (below.name == "nodes:turf" or below.name == "nodes:sand" or below.name == "nodes:snow" or below.name == "nodes:soil") then
                    minetest.add_entity(spawn_pos, "entities:duskwalker")
                    core.log("action", "[entities] Natural Duskwalker spawn near " .. player:get_player_name())
                end
            end
        end

        -- Ripplemaw: near surface water pools
        if ppos.y > 0 and count_near(ppos, 22, "entities:ripplemaw") < 2 and math.random() < 0.3 then
            -- Look for nearby water
            local found_water = false
            local water_pos = nil
            for dx = -8, 8, 4 do
                for dz = -8, 8, 4 do
                    local check = {x = ppos.x + dx, y = ppos.y, z = ppos.z + dz}
                    if is_in_water(check) or is_in_water({x=check.x, y=check.y-1, z=check.z}) then
                        found_water = true
                        water_pos = check
                        break
                    end
                end
                if found_water then break end
            end
            if found_water and water_pos then
                local spawn_pos = {
                    x = water_pos.x + (math.random() - 0.5) * 3,
                    y = water_pos.y + 0.2,
                    z = water_pos.z + (math.random() - 0.5) * 3,
                }
                minetest.add_entity(spawn_pos, "entities:ripplemaw")
                core.log("action", "[entities] Natural Ripplemaw spawn near water by " .. player:get_player_name())
            end
        end

        ::continue::
    end
end)

core.log("action", "[entities] Gloombat, Duskwalker, Ripplemaw, and natural spawn system registered")

-- CragCrawler: slow, tough ground enemy that prefers deeper caves (Day 40)
local CRAGCRAWLER_HP = 28
local CRAGCRAWLER_DAMAGE = 5
local CRAGCRAWLER_SPEED = 1.1
local CRAGCRAWLER_CONTACT = 1.3
local CRAGCRAWLER_AGGRO = 12

minetest.register_entity("entities:cragcrawler", {
    initial_properties = {
        physical = true,
        collide_with_objects = true,
        collisionbox = {-0.4, -0.3, -0.4, 0.4, 0.2, 0.4},
        visual = "cube",
        textures = {"nodes_cragstone.png"},  -- placeholder gray stone
        visual_size = {x = 0.8, y = 0.4, z = 0.8},
        makes_footstep_sound = true,
    },
    hp = CRAGCRAWLER_HP,
    timer = 0,
    damage_timer = 0,
    dying = false,
    death_timer = 0,

    on_activate = function(self, staticdata)
        self.object:set_armor_groups({fleshy = 80})  -- slightly tougher
        self.hp = CRAGCRAWLER_HP
        self.timer = math.random() * 2
        self.damage_timer = 0
        self.dying = false
        self.death_timer = 0
    end,

    on_step = function(self, dtime)
        self.timer = self.timer + dtime
        self.damage_timer = math.max(0, self.damage_timer - dtime)

        local pos = self.object:get_pos()
        if not pos then return end

        if self.dying then
            self.death_timer = self.death_timer + dtime
            local scale = math.max(0.1, 0.8 - self.death_timer * 2)
            self.object:set_properties({visual_size = {x = scale, y = scale * 0.5, z = scale}})
            if self.death_timer > 0.5 then
                if core.effects and core.effects.particle_burst then
                    core.effects.particle_burst(pos, "nodes_cragstone.png", 18, 1.4, 1.4)
                end
                self.object:remove()
            end
            return
        end

        -- Ground gravity
        self.object:set_acceleration({x = 0, y = -10, z = 0})

        local nearest = nil
        local min_dist = CRAGCRAWLER_AGGRO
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
            if self.timer > 1.4 then
                local dir = vector.direction(pos, nearest:get_pos())
                local vel = {
                    x = dir.x * CRAGCRAWLER_SPEED,
                    y = 0.8,
                    z = dir.z * CRAGCRAWLER_SPEED,
                }
                self.object:set_velocity(vel)
                self.timer = 0
            end

            if min_dist < CRAGCRAWLER_CONTACT and self.damage_timer <= 0 then
                local hp = nearest:get_hp()
                nearest:set_hp(math.max(0, hp - CRAGCRAWLER_DAMAGE))
                local knock = vector.direction(pos, nearest:get_pos())
                nearest:add_velocity({x = knock.x * 6, y = 1.5, z = knock.z * 6})
                self.damage_timer = 1.2
                if sounds and sounds.play then
                    sounds.play("player_hurt", {pos = pos, gain = 0.75})
                end
                if core.effects and core.effects.particle_burst then
                    core.effects.particle_burst(nearest:get_pos(), "nodes_soil.png", 12, 1.0, 1.0)
                end
            end
        else
            if self.timer > 3.5 then
                self.object:set_velocity({
                    x = (math.random() - 0.5) * 0.8,
                    y = 0.4,
                    z = (math.random() - 0.5) * 0.8,
                })
                self.timer = 0
            end
        end
    end,

    on_punch = function(self, puncher, time_from_last_punch, tool_capabilities, dir)
        if not puncher or not puncher:is_player() then return end
        if time_from_last_punch < 0.45 then return end
        if self.dying then return end

        local damage = 2
        if tool_capabilities and tool_capabilities.damage_groups and tool_capabilities.damage_groups.fleshy then
            damage = tool_capabilities.damage_groups.fleshy
        end

        self.hp = self.hp - damage
        local hit_pos = self.object:get_pos()
        if hit_pos and core.effects and core.effects.particle_burst then
            core.effects.particle_burst(hit_pos, "nodes_cragstone.png", 12, 1.1, 1.1)
        end
        if dir then
            local current = self.object:get_velocity() or {x=0,y=0,z=0}
            self.object:set_velocity({
                x = current.x + dir.x * 3,
                y = current.y + 1.5,
                z = current.z + dir.z * 3,
            })
        end
        if sounds and sounds.play then
            sounds.play("hit_entity", {pos = hit_pos, gain = 0.75})
        end

        if self.hp <= 0 then
            self.dying = true
            self.death_timer = 0
            if hit_pos then
                minetest.add_item(hit_pos, "entities:gel_residue")
                if math.random() < 0.25 then
                    minetest.add_item(hit_pos, "nodes:cragstone")  -- occasional stone drop
                end
            end
        end
    end,
})

minetest.register_chatcommand("spawncragcrawler", {
    description = "Spawn a CragCrawler (tough cave enemy) near you",
    func = function(name)
        local player = minetest.get_player_by_name(name)
        if not player then return false, "Player not found" end
        local pos = player:get_pos()
        pos.y = pos.y + 1
        minetest.add_entity(pos, "entities:cragcrawler")
        return true, "Spawned CragCrawler"
    end,
})

-- Additional spawn logic for CragCrawler (deeper caves)
local function count_near_crag(pos, radius, entity_name)
    local count = 0
    local objs = minetest.get_objects_inside_radius(pos, radius)
    for _, obj in ipairs(objs) do
        local ent = obj:get_luaentity()
        if ent and ent.name == entity_name then
            count = count + 1
        end
    end
    return count
end

local crag_spawn_timer = 0
minetest.register_globalstep(function(dtime)
    crag_spawn_timer = crag_spawn_timer + dtime
    if crag_spawn_timer < 15.0 then return end
    crag_spawn_timer = 0

    for _, player in ipairs(minetest.get_connected_players()) do
        local ppos = player:get_pos()
        if not ppos then goto continue_crag end

        -- CragCrawler: deeper underground (y < 2), near solid stone/soil
        if ppos.y < 2 and count_near_crag(ppos, 16, "entities:cragcrawler") < 2 and math.random() < 0.4 then
            local offset = {
                x = (math.random() - 0.5) * 12,
                y = math.random(-1, 2),
                z = (math.random() - 0.5) * 12,
            }
            local spawn_pos = vector.add(ppos, offset)
            local node = minetest.get_node(spawn_pos)
            if node and node.name == "air" then
                local below = minetest.get_node({x = spawn_pos.x, y = spawn_pos.y - 1, z = spawn_pos.z})
                if below and (below.name == "nodes:cragstone" or below.name == "nodes:soil" or below.name == "nodes:ashrock") then
                    minetest.add_entity(spawn_pos, "entities:cragcrawler")
                    core.log("action", "[entities] Natural CragCrawler spawn near " .. player:get_player_name())
                end
            end
        end

        ::continue_crag::
    end
end)

core.log("action", "[entities] CragCrawler (tough deeper-cave enemy) registered")
