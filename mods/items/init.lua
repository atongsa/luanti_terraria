-- Items mod
-- Day 5: Basic tools - cragpick (pickaxe), timberaxe (axe), soilscoop (shovel), shortblade (sword)
-- With durability (uses) and proper groupcaps matching node groups
-- Day 10: Basic armor and accessory items (hide set + gel charm)
-- Day 11: Ranged weapon (timberbow) + pointed_arrow
-- Day 12: Gloom Lens summon item for Gloomseer boss (usable at night)
-- Day 15: Magic weapon prototype (sparkstaff)
-- Day 18: Ember Guide summon item for Embermaw hardmode boss (usable in underworld)
-- Day 19: Hardmode tools/weapons from new ores (cobaline pick, mythral blade, adamantine pick)
-- Day 21: Cog Lens summon item for Cogmaw mechanical boss (usable at night)
-- Day 23: Chroma Brush for painting timber planks (cycles original color variants)
-- Day 25: Sound hooks for weapons and summons
-- Day 29: Balance pass (higher early tool uses, stronger hide armor defense)
-- Day 33: Basic consumables - Mendbrew (heal) and Aethersip (mana restore)
-- Day 34: Buff potions - Vitaldraught (regeneration) and Swiftbrew (swiftness)
-- All names and designs original

core.log("action", "[items] Items mod loaded")

-- Helper to register a basic tool
local function register_basic_tool(name, desc, inventory_image, groupcaps, damage)
    minetest.register_tool("items:" .. name, {
        description = desc,
        inventory_image = inventory_image,
        tool_capabilities = {
            full_punch_interval = 1.0,
            max_drop_level = 0,
            groupcaps = groupcaps,
            damage_groups = {fleshy = damage or 2},
        },
        groups = {[name] = 1},
        sound = {breaks = "tool_break"},
    })
    core.log("action", "[items] Registered tool items:" .. name)
end

-- Cragpick (pickaxe) - digs cracky (stone)
register_basic_tool("cragpick", "Cragpick",
    "items_cragpick.png",
    {
        cracky = {times = {[3] = 1.50, [2] = 2.0}, uses = 60, maxlevel = 1},
    },
    3
)

-- Timberaxe (axe) - digs choppy (wood)
register_basic_tool("timberaxe", "Timberaxe",
    "items_timberaxe.png",
    {
        choppy = {times = {[2] = 1.40}, uses = 60, maxlevel = 1},
    },
    3
)

-- Soilscoop (shovel) - digs crumbly (soil/turf)
register_basic_tool("soilscoop", "Soilscoop",
    "items_soilscoop.png",
    {
        crumbly = {times = {[3] = 0.50}, uses = 60, maxlevel = 1},
    },
    2
)

-- Shortblade (sword) - digs snappy (leaves/foliage) + higher punch damage
register_basic_tool("shortblade", "Shortblade",
    "items_shortblade.png",
    {
        snappy = {times = {[3] = 0.40}, uses = 70, maxlevel = 1},
    },
    5
)

-- Day 10: Basic armor pieces (hide set from gel residue) + one accessory
-- Defense value stored in groups for the equipment system to read
local function register_armor(name, desc, inventory_image, slot, defense)
    minetest.register_tool("items:" .. name, {
        description = desc .. " (Defense: " .. defense .. ")",
        inventory_image = inventory_image,
        groups = {armor = 1, armor_slot = slot, defense = defense},
        tool_capabilities = {
            full_punch_interval = 1.0,
            damage_groups = {fleshy = 1},
        },
    })
    core.log("action", "[items] Registered armor items:" .. name .. " (slot=" .. slot .. ", def=" .. defense .. ")")
end

register_armor("hide_cap", "Hide Cap", "items_hide_cap.png", "head", 2)
register_armor("hide_tunic", "Hide Tunic", "items_hide_tunic.png", "chest", 3)
register_armor("hide_leggings", "Hide Leggings", "items_hide_leggings.png", "legs", 2)
register_armor("hide_boots", "Hide Boots", "items_hide_boots.png", "feet", 1)

-- Simple accessory (can go in either accessory slot)
register_armor("gel_charm", "Gel Charm", "items_gel_charm.png", "accessory", 1)

-- Day 11: Ranged - timberbow + pointed_arrow
minetest.register_craftitem("items:pointed_arrow", {
    description = "Pointed Arrow",
    inventory_image = "items_pointed_arrow.png",
    groups = {arrow = 1},
    stack_max = 99,
})

minetest.register_tool("items:timberbow", {
    description = "Timberbow",
    inventory_image = "items_timberbow.png",
    tool_capabilities = {
        full_punch_interval = 1.2,
        max_drop_level = 0,
        damage_groups = {fleshy = 1},  -- weak melee fallback
    },
    groups = {weapon = 1, ranged = 1},
    on_use = function(itemstack, user, pointed_thing)
        if not user or not user:is_player() then return itemstack end
        local inv = user:get_inventory()
        if not inv:contains_item("main", "items:pointed_arrow") then
            return itemstack  -- no ammunition
        end
        -- Consume one arrow
        inv:remove_item("main", ItemStack("items:pointed_arrow 1"))
        -- Spawn projectile in look direction
        local pos = user:get_pos()
        if not pos then return itemstack end
        pos.y = pos.y + 1.5
        local dir = user:get_look_dir()
        local speed = 20
        local vel = vector.multiply(dir, speed)
        local obj = minetest.add_entity(pos, "entities:pointed_arrow")
        if obj then
            obj:set_velocity(vel)
            local ent = obj:get_luaentity()
            if ent then
                ent.owner = user:get_player_name()
                ent.damage = 6
            end
            -- Face the direction of travel
            obj:set_yaw(user:get_look_horizontal())
            obj:set_pitch(user:get_look_vertical())
        end
        -- Apply wear (durability)
        itemstack:add_wear(800)
        if sounds and sounds.play then
            sounds.play("bow_shoot", {pos = pos, gain = 0.8})
        end
        core.log("action", "[items] Timberbow fired by " .. user:get_player_name())
        return itemstack
    end,
})

-- Day 12: Gloom Lens - summon item for the first boss (only at night)
minetest.register_craftitem("items:gloom_lens", {
    description = "Gloom Lens\nUse at night to summon the Gloomseer",
    inventory_image = "items_gloom_lens.png",
    groups = {summon = 1},
    on_use = function(itemstack, user, pointed_thing)
        if not user or not user:is_player() then return itemstack end
        local tod = minetest.get_timeofday()
        local is_night = (tod < 0.25 or tod > 0.75)
        if not is_night then
            minetest.chat_send_player(user:get_player_name(), "The Gloom Lens only works at night.")
            return itemstack
        end
        -- Consume one
        itemstack:take_item(1)
        local pos = user:get_pos()
        if pos then
            pos.y = pos.y + 8
            pos.x = pos.x + (math.random() - 0.5) * 10
            pos.z = pos.z + (math.random() - 0.5) * 10
            minetest.add_entity(pos, "entities:gloomseer")
            minetest.chat_send_all("A Gloomseer has been summoned!")
            if sounds and sounds.play then
                sounds.play("boss_spawn", {pos = pos, gain = 1.0})
            end
            core.log("action", "[items] Gloomseer summoned by " .. user:get_player_name())
        end
        return itemstack
    end,
})

-- Day 15: Magic weapon prototype - Sparkstaff
-- Fires a sparkbolt projectile that costs mana
minetest.register_tool("items:sparkstaff", {
    description = "Sparkstaff\nCasts a spark bolt (costs 15 mana)",
    inventory_image = "items_sparkstaff.png",
    tool_capabilities = {
        full_punch_interval = 0.8,
        max_drop_level = 0,
        damage_groups = {fleshy = 3},  -- light melee
    },
    groups = {weapon = 1, magic = 1},
    on_use = function(itemstack, user, pointed_thing)
        if not user or not user:is_player() then return itemstack end
        if not core.consume_mana then
            minetest.chat_send_player(user:get_player_name(), "Mana system not available.")
            return itemstack
        end
        if not core.consume_mana(user, 15) then
            minetest.chat_send_player(user:get_player_name(), "Not enough mana!")
            return itemstack
        end
        -- Spawn magic projectile in look direction
        local pos = user:get_pos()
        if not pos then return itemstack end
        pos.y = pos.y + 1.5
        local dir = user:get_look_dir()
        local speed = 22
        local vel = vector.multiply(dir, speed)
        local obj = minetest.add_entity(pos, "entities:sparkbolt")
        if obj then
            obj:set_velocity(vel)
            local ent = obj:get_luaentity()
            if ent then
                ent.owner = user:get_player_name()
                ent.damage = 9
            end
            obj:set_yaw(user:get_look_horizontal())
            obj:set_pitch(user:get_look_vertical())
        end
        -- Apply wear (durability)
        itemstack:add_wear(500)
        if sounds and sounds.play then
            sounds.play("magic_cast", {pos = pos, gain = 0.75})
        end
        core.log("action", "[items] Sparkstaff cast by " .. user:get_player_name())
        return itemstack
    end,
})

-- Day 18: Ember Guide - summon item for the Embermaw hardmode boss (only in underworld)
minetest.register_craftitem("items:ember_guide", {
    description = "Ember Guide\nUse in the underworld (deep below) to summon the Embermaw",
    inventory_image = "items_gloom_lens.png",  -- placeholder reuse until dedicated art
    groups = {summon = 1},
    on_use = function(itemstack, user, pointed_thing)
        if not user or not user:is_player() then return itemstack end
        local pos = user:get_pos()
        if not pos or pos.y > -70 then
            minetest.chat_send_player(user:get_player_name(), "The Ember Guide only works deep in the underworld.")
            return itemstack
        end
        -- Consume one
        itemstack:take_item(1)
        local spawn_pos = {
            x = pos.x + (math.random() - 0.5) * 12,
            y = pos.y + 4,
            z = pos.z + (math.random() - 0.5) * 12,
        }
        minetest.add_entity(spawn_pos, "entities:embermaw")
        minetest.chat_send_all("An Embermaw has been summoned in the depths!")
        if sounds and sounds.play then
            sounds.play("boss_spawn", {pos = spawn_pos, gain = 1.0})
        end
        core.log("action", "[items] Embermaw summoned by " .. user:get_player_name())
        return itemstack
    end,
})

-- Day 19: Hardmode tools (require higher maxlevel to mine hardmode ores efficiently)
-- Cobaline Pick - first hardmode pickaxe (mines hardmode ores)
register_basic_tool("cobaline_pick", "Cobaline Pick",
    "items_cragpick.png",  -- placeholder reuse
    {
        cracky = {times = {[3] = 0.80, [2] = 1.20, [1] = 1.80}, uses = 120, maxlevel = 2},
    },
    4
)

-- Mythral Blade - better melee weapon
register_basic_tool("mythral_blade", "Mythral Blade",
    "items_shortblade.png",  -- placeholder
    {
        snappy = {times = {[3] = 0.30, [2] = 0.50}, uses = 100, maxlevel = 2},
    },
    8
)

-- Adamantine Pick - top-tier hardmode pick
register_basic_tool("adamantine_pick", "Adamantine Pick",
    "items_cragpick.png",  -- placeholder
    {
        cracky = {times = {[3] = 0.50, [2] = 0.80, [1] = 1.20}, uses = 200, maxlevel = 3},
    },
    5
)

-- Day 21: Cog Lens - summon item for the Cogmaw mechanical boss (only at night)
minetest.register_craftitem("items:cog_lens", {
    description = "Cog Lens\nUse at night to summon the Cogmaw",
    inventory_image = "items_gloom_lens.png",  -- placeholder reuse until dedicated art
    groups = {summon = 1},
    on_use = function(itemstack, user, pointed_thing)
        if not user or not user:is_player() then return itemstack end
        local tod = minetest.get_timeofday()
        local is_night = (tod < 0.25 or tod > 0.75)
        if not is_night then
            minetest.chat_send_player(user:get_player_name(), "The Cog Lens only works at night.")
            return itemstack
        end
        -- Consume one
        itemstack:take_item(1)
        local pos = user:get_pos()
        if pos then
            pos.y = pos.y + 7
            pos.x = pos.x + (math.random() - 0.5) * 12
            pos.z = pos.z + (math.random() - 0.5) * 12
            minetest.add_entity(pos, "entities:cogmaw")
            minetest.chat_send_all("A Cogmaw has been summoned!")
            if sounds and sounds.play then
                sounds.play("boss_spawn", {pos = pos, gain = 1.0})
            end
            core.log("action", "[items] Cogmaw summoned by " .. user:get_player_name())
        end
        return itemstack
    end,
})

-- Day 23: Chroma Brush - cycles paint colors on timber planks (non-consumable)
minetest.register_tool("items:chromabrush", {
    description = "Chroma Brush\nUse on timber plank to cycle paint colors (crimson, azure, verdant, gilded)",
    inventory_image = "items_shortblade.png", -- placeholder until dedicated art
    on_use = function(itemstack, user, pointed_thing)
        if not user or not user:is_player() then return itemstack end
        if pointed_thing.type ~= "node" then return itemstack end
        local pos = pointed_thing.under
        if not pos then return itemstack end
        local node = minetest.get_node(pos)
        local sequence = {
            "nodes:timberplank",
            "nodes:timberplank_crimson",
            "nodes:timberplank_azure",
            "nodes:timberplank_verdant",
            "nodes:timberplank_gilded",
        }
        local current_idx = 1
        for i, name in ipairs(sequence) do
            if node.name == name then
                current_idx = i
                break
            end
        end
        local next_idx = (current_idx % #sequence) + 1
        minetest.set_node(pos, {name = sequence[next_idx]})
        core.log("action", "[items] Chroma Brush painted node at " .. minetest.pos_to_string(pos) .. " by " .. user:get_player_name())
        return itemstack
    end,
})

-- Day 33: Basic consumables - Mendbrew (heal) and Aethersip (mana restore)
minetest.register_craftitem("items:mendbrew", {
    description = "Mendbrew\nRestores 8 health",
    inventory_image = "nodes_turf.png",  -- placeholder green
    groups = {consumable = 1, potion = 1},
    stack_max = 20,
    on_use = function(itemstack, user, pointed_thing)
        if not user or not user:is_player() then return itemstack end
        local hp = user:get_hp()
        local props = user:get_properties()
        local max_hp = (props and props.hp_max) or 20
        if hp >= max_hp then
            minetest.chat_send_player(user:get_player_name(), "You are already at full health.")
            return itemstack
        end
        local heal = 8
        user:set_hp(math.min(max_hp, hp + heal))
        itemstack:take_item(1)
        if sounds and sounds.play then
            sounds.play("place_node", {to_player = user:get_player_name(), gain = 0.5})
        end
        if core.effects and core.effects.particle_burst then
            local pos = user:get_pos()
            if pos then
                core.effects.particle_burst(pos, "nodes_turf.png", 10, 1.0, 1.0)
            end
        end
        core.log("action", "[items] " .. user:get_player_name() .. " used Mendbrew")
        return itemstack
    end,
})

minetest.register_craftitem("items:aethersip", {
    description = "Aethersip\nRestores 40 mana",
    inventory_image = "nodes_foliage.png",  -- placeholder bright
    groups = {consumable = 1, potion = 1},
    stack_max = 20,
    on_use = function(itemstack, user, pointed_thing)
        if not user or not user:is_player() then return itemstack end
        if not core.get_mana or not core.set_mana or not core.max_mana then
            minetest.chat_send_player(user:get_player_name(), "Mana system not available.")
            return itemstack
        end
        local cur = core.get_mana(user)
        if cur >= core.max_mana then
            minetest.chat_send_player(user:get_player_name(), "Your mana is already full.")
            return itemstack
        end
        core.set_mana(user, cur + 40)
        itemstack:take_item(1)
        if sounds and sounds.play then
            sounds.play("magic_cast", {to_player = user:get_player_name(), gain = 0.4})
        end
        if core.effects and core.effects.particle_burst then
            local pos = user:get_pos()
            if pos then
                core.effects.particle_burst(pos, "nodes_foliage.png", 10, 1.0, 1.0)
            end
        end
        core.log("action", "[items] " .. user:get_player_name() .. " used Aethersip")
        return itemstack
    end,
})

-- Day 34: Buff potions - Vitaldraught (regeneration over time) and Swiftbrew (movement speed boost)
minetest.register_craftitem("items:vitaldraught", {
    description = "Vitaldraught\nGrants regeneration for 15 seconds (heals over time)",
    inventory_image = "nodes_turf.png",  -- placeholder green
    groups = {consumable = 1, potion = 1},
    stack_max = 20,
    on_use = function(itemstack, user, pointed_thing)
        if not user or not user:is_player() then return itemstack end
        if not core.apply_buff then
            minetest.chat_send_player(user:get_player_name(), "Buff system not available.")
            return itemstack
        end
        core.apply_buff(user, "regeneration", 15)
        itemstack:take_item(1)
        if sounds and sounds.play then
            sounds.play("place_node", {to_player = user:get_player_name(), gain = 0.5})
        end
        if core.effects and core.effects.particle_burst then
            local pos = user:get_pos()
            if pos then
                core.effects.particle_burst(pos, "nodes_turf.png", 12, 1.1, 1.2)
            end
        end
        core.log("action", "[items] " .. user:get_player_name() .. " used Vitaldraught")
        return itemstack
    end,
})

minetest.register_craftitem("items:swiftbrew", {
    description = "Swiftbrew\nGrants swiftness for 20 seconds (increased movement speed)",
    inventory_image = "nodes_foliage.png",  -- placeholder bright
    groups = {consumable = 1, potion = 1},
    stack_max = 20,
    on_use = function(itemstack, user, pointed_thing)
        if not user or not user:is_player() then return itemstack end
        if not core.apply_buff then
            minetest.chat_send_player(user:get_player_name(), "Buff system not available.")
            return itemstack
        end
        core.apply_buff(user, "swiftness", 20)
        itemstack:take_item(1)
        if sounds and sounds.play then
            sounds.play("magic_cast", {to_player = user:get_player_name(), gain = 0.4})
        end
        if core.effects and core.effects.particle_burst then
            local pos = user:get_pos()
            if pos then
                core.effects.particle_burst(pos, "nodes_foliage.png", 12, 1.1, 1.2)
            end
        end
        core.log("action", "[items] " .. user:get_player_name() .. " used Swiftbrew")
        return itemstack
    end,
})

core.log("action", "[items] Basic tools, early armor/accessories, timberbow, gloom_lens, sparkstaff, ember_guide, hardmode tools, cog_lens, chromabrush, mendbrew, aethersip, vitaldraught, and swiftbrew registered")
