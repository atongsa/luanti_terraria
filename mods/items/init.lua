-- Items mod
-- Tools, weapons, armor, consumables (prior days)
-- Day 35: Timberrod fishing tool

core.log("action", "[items] Items mod loaded")

-- Note: Prior tools/weapons/armor (cragpick, timberaxe, soilscoop, shortblade, hide armor,
-- timberbow, sparkstaff, hardmode tools, potions, etc.) are registered from previous days.
-- Adding fishing rod here for Day 35.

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

		-- Simple catch table (original early items)
		local catches = {
			"entities:gel_residue",
			"entities:gel_residue",
			"nodes:timber",
			"nodes:foliage",
			"nodes:copral_ore",
			"",
			"",
		}
		local catch = catches[math.random(#catches)]
		if catch ~= "" then
			local inv = user:get_inventory()
			local leftover = inv:add_item("main", catch)
			if not leftover:is_empty() then
				minetest.add_item(user:get_pos(), leftover)
			end
			minetest.chat_send_player(user:get_player_name(), "You caught a " .. (minetest.registered_items[catch] and minetest.registered_items[catch].description or catch) .. "!")
			core.effects and core.effects.particle_burst(pos, "nodes_turf.png", 8, 0.8, 1.0)
		else
			minetest.chat_send_player(user:get_player_name(), "The line comes back empty...")
		end

		-- Small durability wear
		itemstack:add_wear(1000)
		return itemstack
	end,
})

core.log("action", "[items] Timberrod fishing tool registered")
