-- Items mod
-- Tools, weapons, armor, consumables (prior days)
-- Day 35: Timberrod fishing tool
-- Day 36: Fishing expansion - weighted loot table, rare Tidepearl catch, Tidecharm accessory
-- Day 38: Fishing bait system (gelbait + cragbait) - consume for improved loot weights

core.log("action", "[items] Items mod loaded")

-- Note: Prior tools/weapons/armor (cragpick, timberaxe, soilscoop, shortblade, hide armor,
-- timberbow, sparkstaff, hardmode tools, potions, etc.) are registered from previous days.
-- Adding fishing rod, related items, and baits here.

-- Day 36: Rare fishing catch
minetest.register_craftitem("items:tidepearl", {
	description = "Tidepearl",
	inventory_image = "nodes_glintcrystal.png", -- placeholder glowing
	groups = {pearl = 1},
})

-- Day 36: Tidecharm - on use applies a short regeneration buff
minetest.register_tool("items:tidecharm", {
	description = "Tidecharm",
	inventory_image = "nodes_glintcrystal.png",
	tool_capabilities = {
		full_punch_interval = 1.0,
		max_drop_level = 0,
		groupcaps = {},
		damage_groups = {fleshy = 0},
	},
	on_use = function(itemstack, user, pointed_thing)
		if not user then return itemstack end
		if core.apply_buff then
			core.apply_buff(user, "regeneration", 20)
			minetest.chat_send_player(user:get_player_name(), "The Tidecharm pulses with calming energy.")
			itemstack:take_item(1)
		end
		return itemstack
	end,
})

-- Day 38: Baits (consumed on successful cast for better catches)
minetest.register_craftitem("items:gelbait", {
	description = "Gelbait",
	inventory_image = "nodes_turf.png", -- placeholder soft green
	groups = {bait = 1},
})

minetest.register_craftitem("items:cragbait", {
	description = "Cragbait",
	inventory_image = "nodes_cragstone.png", -- placeholder rocky
	groups = {bait = 1},
})

-- Helper: pick from weighted table
local function weighted_pick(catches)
	local total = 0
	for _, c in ipairs(catches) do total = total + c.weight end
	local roll = math.random(1, total)
	for _, c in ipairs(catches) do
		roll = roll - c.weight
		if roll <= 0 then
			return c.item
		end
	end
	return ""
end

minetest.register_tool("items:timberrod", {
	description = "Timberrod",
	inventory_image = "nodes_timber.png", -- placeholder
	tool_capabilities = {
		full_punch_interval = 1.5,
		max_drop_level = 0,
		groupcaps = {},
		damage_groups = {fleshy = 1},
	},
	on_use = function(itemstack, user, pointed_thing)
		if not user or not pointed_thing then return itemstack end
		local pos = pointed_thing.under or user:get_pos()
		local node = minetest.get_node(pos)
		local above = minetest.get_node({x = pos.x, y = pos.y + 1, z = pos.z})
		local is_water = (node.name == "nodes:water" or node.name == "nodes:water_flowing" or
		                  above.name == "nodes:water" or above.name == "nodes:water_flowing")
		if not is_water then
			minetest.chat_send_player(user:get_player_name(), "You need to be near water to fish.")
			return itemstack
		end

		-- Simple anti-spam: check last cast time via player meta
		local meta = user:get_meta()
		local last = meta:get_float("last_fish") or 0
		local now = minetest.get_gametime()
		if now - last < 2 then
			minetest.chat_send_player(user:get_player_name(), "The line is still settling...")
			return itemstack
		end
		meta:set_float("last_fish", now)

		-- Check for bait in inventory (prefer better bait)
		local inv = user:get_inventory()
		local bait_used = nil
		local bait_stack = inv:remove_item("main", "items:cragbait")
		if not bait_stack:is_empty() then
			bait_used = "cragbait"
		else
			bait_stack = inv:remove_item("main", "items:gelbait")
			if not bait_stack:is_empty() then
				bait_used = "gelbait"
			end
		end

		-- Base weighted catch table
		local catches = {
			{item = "entities:gel_residue", weight = 30},
			{item = "entities:gel_residue", weight = 20},
			{item = "nodes:timber", weight = 15},
			{item = "nodes:foliage", weight = 15},
			{item = "nodes:copral_ore", weight = 8},
			{item = "items:mendbrew", weight = 5},
			{item = "items:aethersip", weight = 4},
			{item = "items:tidepearl", weight = 3},
			{item = "", weight = 10},  -- empty
		}

		-- Enhanced tables when bait is consumed
		if bait_used == "gelbait" then
			catches = {
				{item = "entities:gel_residue", weight = 25},
				{item = "nodes:timber", weight = 18},
				{item = "nodes:foliage", weight = 15},
				{item = "nodes:copral_ore", weight = 12},
				{item = "items:mendbrew", weight = 10},
				{item = "items:aethersip", weight = 8},
				{item = "items:tidepearl", weight = 7},
				{item = "", weight = 5},
			}
			minetest.chat_send_player(user:get_player_name(), "The Gelbait attracts more activity...")
		elseif bait_used == "cragbait" then
			catches = {
				{item = "entities:gel_residue", weight = 15},
				{item = "nodes:timber", weight = 12},
				{item = "nodes:copral_ore", weight = 20},
				{item = "nodes:ferrite_ore", weight = 10},
				{item = "items:mendbrew", weight = 12},
				{item = "items:aethersip", weight = 10},
				{item = "items:tidepearl", weight = 12},
				{item = "", weight = 3},
			}
			minetest.chat_send_player(user:get_player_name(), "The Cragbait stirs the depths...")
		end

		local catch = weighted_pick(catches)

		if catch ~= "" then
			local leftover = inv:add_item("main", catch)
			if not leftover:is_empty() then
				minetest.add_item(user:get_pos(), leftover)
			end
			local desc = minetest.registered_items[catch] and minetest.registered_items[catch].description or catch
			minetest.chat_send_player(user:get_player_name(), "You caught a " .. desc .. "!")
			if core.effects and core.effects.particle_burst then
				core.effects.particle_burst(pos, "nodes_turf.png", 10, 1.0, 1.2)
			end
		else
			minetest.chat_send_player(user:get_player_name(), "The line comes back empty...")
		end

		-- Small durability wear
		itemstack:add_wear(800)
		return itemstack
	end,
})

core.log("action", "[items] Timberrod, Tidepearl, Tidecharm, Gelbait, and Cragbait registered")
