-- Nodes mod
-- Day 2: Basic nodes - soil (dirt), turf (grass), cragstone (stone), timber (wood), foliage (leaves)
-- Day 9: Added sand, snow, and early-tier ore nodes (original names)
-- Day 17: Added ashrock (underworld stone) and moltenflow (lava) for deep layer
-- Day 19: Hardmode ores (cobaline, mythral, adamantine) that appear after hardmode
-- Day 23: More building blocks (planks, bricks, clearpane, rails) + painted plank variants
-- Day 24: Cave decorations (cragspike, dampmoss, glintcrystal, cavevine) + background walls
-- Day 35: Added water and flowing water for surface pools / fishing
-- Day 39: Added ashbrick and sandbrick building blocks
-- All names and designs original

core.log("action", "[nodes] Nodes mod loaded")

-- Soil (dirt equivalent)
minetest.register_node("nodes:soil", {
	description = "Soil",
	tiles = {"nodes_soil.png"},
	groups = {crumbly = 3, soil = 1, oddly_breakable_by_hand = 1},
	is_ground_content = true,
})

-- Turf (grass equivalent)
minetest.register_node("nodes:turf", {
	description = "Turf",
	tiles = {"nodes_turf.png", "nodes_soil.png", "nodes_soil.png"},
	groups = {crumbly = 3, soil = 1, grass = 1, oddly_breakable_by_hand = 1},
	is_ground_content = true,
})

-- Cragstone (stone equivalent)
minetest.register_node("nodes:cragstone", {
	description = "Cragstone",
	tiles = {"nodes_cragstone.png"},
	groups = {cracky = 3, stone = 1},
	is_ground_content = true,
})

-- Timber (wood equivalent)
minetest.register_node("nodes:timber", {
	description = "Timber",
	tiles = {"nodes_timber.png"},
	groups = {choppy = 2, wood = 1, flammable = 2},
	is_ground_content = false,
})

-- Foliage (leaves equivalent)
minetest.register_node("nodes:foliage", {
	description = "Foliage",
	tiles = {"nodes_foliage.png"},
	groups = {snappy = 3, leaves = 1, flammable = 2},
	drawtype = "allfaces_optional",
	paramtype = "light",
	waving = 1,
	is_ground_content = false,
})

-- Sand (desert surface)
minetest.register_node("nodes:sand", {
	description = "Sand",
	tiles = {"nodes_soil.png"}, -- placeholder; original yellow sand texture later
	groups = {crumbly = 3, sand = 1, oddly_breakable_by_hand = 1},
	is_ground_content = true,
})

-- Snow (snow surface)
minetest.register_node("nodes:snow", {
	description = "Snow",
	tiles = {"nodes_turf.png"}, -- placeholder; original white snow texture later
	groups = {crumbly = 3, snow = 1, oddly_breakable_by_hand = 1},
	is_ground_content = true,
})

-- Early-tier ores (original names matching copper/iron/silver/gold progression feel)
-- Copral (copper-like, shallow)
minetest.register_node("nodes:copral_ore", {
	description = "Copral Ore",
	tiles = {"nodes_cragstone.png"}, -- placeholder; colored later
	groups = {cracky = 2, stone = 1, copral = 1},
	is_ground_content = true,
	drop = "nodes:copral_ore",
})

-- Ferrite (iron-like, mid-depth)
minetest.register_node("nodes:ferrite_ore", {
	description = "Ferrite Ore",
	tiles = {"nodes_cragstone.png"},
	groups = {cracky = 2, stone = 1, ferrite = 1},
	is_ground_content = true,
	drop = "nodes:ferrite_ore",
})

-- Argentite (silver-like, deeper)
minetest.register_node("nodes:argentite_ore", {
	description = "Argentite Ore",
	tiles = {"nodes_cragstone.png"},
	groups = {cracky = 2, stone = 1, argentite = 1},
	is_ground_content = true,
	drop = "nodes:argentite_ore",
})

-- Aurite (gold-like, deepest early)
minetest.register_node("nodes:aurite_ore", {
	description = "Aurite Ore",
	tiles = {"nodes_cragstone.png"},
	groups = {cracky = 1, stone = 1, aurite = 1},
	is_ground_content = true,
	drop = "nodes:aurite_ore",
})

-- Ashrock (underworld / deep stone)
minetest.register_node("nodes:ashrock", {
	description = "Ashrock",
	tiles = {"nodes_cragstone.png"}, -- placeholder; darker/redder later
	groups = {cracky = 3, stone = 1, ashrock = 1},
	is_ground_content = true,
})

-- Moltenflow (lava source for underworld)
minetest.register_node("nodes:moltenflow", {
	description = "Moltenflow",
	tiles = {"nodes_cragstone.png"}, -- placeholder; bright orange/red later
	drawtype = "liquid",
	paramtype = "light",
	light_source = 12,
	liquidtype = "source",
	liquid_alternative_flowing = "nodes:moltenflow_flowing",
	liquid_alternative_source = "nodes:moltenflow",
	liquid_viscosity = 7,
	liquid_renewable = false,
	groups = {liquid = 1, lava = 1, hot = 1},
	damage_per_second = 8,
	post_effect_color = {a = 192, r = 255, g = 64, b = 0},
	walkable = false,
	pointable = false,
	diggable = false,
	buildable_to = true,
	is_ground_content = false,
})

-- Flowing moltenflow
minetest.register_node("nodes:moltenflow_flowing", {
	description = "Flowing Moltenflow",
	tiles = {"nodes_cragstone.png"},
	drawtype = "flowingliquid",
	paramtype = "light",
	paramtype2 = "flowingliquid",
	light_source = 12,
	liquidtype = "flowing",
	liquid_alternative_flowing = "nodes:moltenflow_flowing",
	liquid_alternative_source = "nodes:moltenflow",
	liquid_viscosity = 7,
	liquid_renewable = false,
	groups = {liquid = 1, lava = 1, hot = 1, not_in_creative_inventory = 1},
	damage_per_second = 8,
	walkable = false,
	pointable = false,
	diggable = false,
	buildable_to = true,
	is_ground_content = false,
})

-- Day 35: Water for surface pools and fishing
minetest.register_node("nodes:water", {
	description = "Water",
	tiles = {"nodes_turf.png"}, -- placeholder; blue water texture later
	drawtype = "liquid",
	paramtype = "light",
	liquidtype = "source",
	liquid_alternative_flowing = "nodes:water_flowing",
	liquid_alternative_source = "nodes:water",
	liquid_viscosity = 1,
	liquid_renewable = false,
	groups = {liquid = 1, water = 1},
	walkable = false,
	pointable = false,
	diggable = false,
	buildable_to = true,
	is_ground_content = false,
	post_effect_color = {a = 128, r = 30, g = 60, b = 120},
})

minetest.register_node("nodes:water_flowing", {
	description = "Flowing Water",
	tiles = {"nodes_turf.png"},
	drawtype = "flowingliquid",
	paramtype = "light",
	paramtype2 = "flowingliquid",
	liquidtype = "flowing",
	liquid_alternative_flowing = "nodes:water_flowing",
	liquid_alternative_source = "nodes:water",
	liquid_viscosity = 1,
	liquid_renewable = false,
	groups = {liquid = 1, water = 1, not_in_creative_inventory = 1},
	walkable = false,
	pointable = false,
	diggable = false,
	buildable_to = true,
	is_ground_content = false,
})

-- Day 19: Hardmode ores (original names; appear after hardmode / Embermaw defeat)
-- Cobaline (cobalt-like, first hardmode tier)
minetest.register_node("nodes:cobaline_ore", {
	description = "Cobaline Ore",
	tiles = {"nodes_cragstone.png"}, -- placeholder; blue-tinted later
	groups = {cracky = 2, stone = 1, cobaline = 1, hardmode_ore = 1},
	is_ground_content = true,
	drop = "nodes:cobaline_ore",
})

-- Mythral (mythril-like, mid hardmode tier)
minetest.register_node("nodes:mythral_ore", {
	description = "Mythral Ore",
	tiles = {"nodes_cragstone.png"}, -- placeholder; green-tinted later
	groups = {cracky = 2, stone = 1, mythral = 1, hardmode_ore = 1},
	is_ground_content = true,
	drop = "nodes:mythral_ore",
})

-- Adamantine (adamantite-like, high hardmode tier)
minetest.register_node("nodes:adamantine_ore", {
	description = "Adamantine Ore",
	tiles = {"nodes_cragstone.png"}, -- placeholder; red-tinted later
	groups = {cracky = 2, stone = 1, adamantine = 1, hardmode_ore = 1},
	is_ground_content = true,
	drop = "nodes:adamantine_ore",
})

-- Day 23: More building blocks
minetest.register_node("nodes:timberplank", {
	description = "Timber Plank",
	tiles = {"nodes_timber.png"},
	groups = {choppy = 2, wood = 1, flammable = 2, plank = 1},
	is_ground_content = false,
})

minetest.register_node("nodes:cragbrick", {
	description = "Cragbrick",
	tiles = {"nodes_cragstone.png"},
	groups = {cracky = 2, stone = 1, brick = 1},
	is_ground_content = false,
})

minetest.register_node("nodes:clearpane", {
	description = "Clearpane",
	tiles = {"nodes_turf.png"}, -- placeholder; transparent glass texture later
	drawtype = "glasslike",
	paramtype = "light",
	sunlight_propagates = true,
	groups = {cracky = 3, oddly_breakable_by_hand = 3, glass = 1},
	is_ground_content = false,
})

minetest.register_node("nodes:timberrail", {
	description = "Timber Rail",
	tiles = {"nodes_timber.png"},
	drawtype = "fencelike",
	paramtype = "light",
	groups = {choppy = 2, flammable = 2, wood = 1},
	is_ground_content = false,
})

-- Day 39: Additional themed building blocks
minetest.register_node("nodes:ashbrick", {
	description = "Ashbrick",
	tiles = {"nodes_cragstone.png"}, -- placeholder; darker underworld brick later
	groups = {cracky = 2, stone = 1, brick = 1, ashbrick = 1},
	is_ground_content = false,
})

minetest.register_node("nodes:sandbrick", {
	description = "Sandbrick",
	tiles = {"nodes_soil.png"}, -- placeholder; tan desert brick later
	groups = {cracky = 2, stone = 1, brick = 1, sandbrick = 1},
	is_ground_content = false,
})

-- Painted plank variants (original color names; textures are placeholders until dedicated art)
local paint_variants = {
	{name = "crimson", desc = "Crimson Timber Plank"},
	{name = "azure", desc = "Azure Timber Plank"},
	{name = "verdant", desc = "Verdant Timber Plank"},
	{name = "gilded", desc = "Gilded Timber Plank"},
}

for _, v in ipairs(paint_variants) do
	minetest.register_node("nodes:timberplank_" .. v.name, {
		description = v.desc,
		tiles = {"nodes_timber.png"}, -- placeholder; will tint or replace later
		groups = {choppy = 2, wood = 1, flammable = 2, plank = 1, painted = 1},
		is_ground_content = false,
	})
end

-- Day 24: Cave decorations and background walls
minetest.register_node("nodes:cavewall", {
	description = "Cave Wall",
	tiles = {"nodes_cragstone.png"},
	groups = {cracky = 3, wall = 1, not_in_creative_inventory = 1},
	walkable = false,
	pointable = true,
	diggable = true,
	buildable_to = false,
	is_ground_content = false,
	paramtype = "light",
})

minetest.register_node("nodes:deepwall", {
	description = "Deep Wall",
	tiles = {"nodes_cragstone.png"},
	groups = {cracky = 3, wall = 1, not_in_creative_inventory = 1},
	walkable = false,
	pointable = true,
	diggable = true,
	buildable_to = false,
	is_ground_content = false,
	paramtype = "light",
})

minetest.register_node("nodes:cragspike", {
	description = "Cragspike",
	tiles = {"nodes_cragstone.png"},
	groups = {cracky = 3, decoration = 1},
	drawtype = "nodebox",
	node_box = {
		type = "fixed",
		fixed = {-0.25, -0.5, -0.25, 0.25, 0.5, 0.25},
	},
	paramtype = "light",
	is_ground_content = false,
})

minetest.register_node("nodes:dampmoss", {
	description = "Dampmoss",
	tiles = {"nodes_turf.png"},
	groups = {snappy = 3, decoration = 1, flammable = 1},
	drawtype = "nodebox",
	node_box = {
		type = "fixed",
		fixed = {-0.5, -0.5, -0.5, 0.5, -0.4, 0.5},
	},
	paramtype = "light",
	is_ground_content = false,
})

minetest.register_node("nodes:glintcrystal", {
	description = "Glintcrystal",
	tiles = {"nodes_cragstone.png"},
	groups = {cracky = 2, decoration = 1},
	light_source = 7,
	paramtype = "light",
	is_ground_content = false,
})

minetest.register_node("nodes:cavevine", {
	description = "Cavevine",
	tiles = {"nodes_foliage.png"},
	groups = {snappy = 3, decoration = 1, flammable = 1},
	drawtype = "plantlike",
	paramtype = "light",
	waving = 1,
	walkable = false,
	is_ground_content = false,
})

core.log("action", "[nodes] Building blocks, painted variants, cave decorations, background walls, water, ashbrick, and sandbrick registered")
