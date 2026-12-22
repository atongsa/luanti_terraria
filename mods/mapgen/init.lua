-- Mapgen mod
-- Day 3: Custom mapgen - surface + underground + basic caves (Terraria-style vertical layers)
-- Day 9: Expanded with surface biomes (forest, desert, snow) + early-tier ore distribution
-- Day 17: Underworld / deep layer (ashrock solid + moltenflow lava pools)
-- Day 19: Hardmode ore placement (cobaline/mythral/adamantine) when hardmode is active
-- Day 24: Cave decorations and background walls placement
-- Day 35: Surface water pools in forest/snow for fishing
-- Original implementation: biome selection via large-scale noise, trees in forest, depth-based ores, deep underworld layer

core.log("action", "[mapgen] Custom mapgen mod loaded")

-- Force singlenode mapgen so we fully control generation
minetest.set_mapgen_setting("mg_name", "singlenode", true)
minetest.set_mapgen_setting("water_level", "-31000", true) -- effectively no water for now

local c_air = minetest.get_content_id("air")
local c_soil = minetest.get_content_id("nodes:soil")
local c_turf = minetest.get_content_id("nodes:turf")
local c_stone = minetest.get_content_id("nodes:cragstone")
local c_sand = minetest.get_content_id("nodes:sand")
local c_snow = minetest.get_content_id("nodes:snow")
local c_timber = minetest.get_content_id("nodes:timber")
local c_foliage = minetest.get_content_id("nodes:foliage")
local c_copral = minetest.get_content_id("nodes:copral_ore")
local c_ferrite = minetest.get_content_id("nodes:ferrite_ore")
local c_argentite = minetest.get_content_id("nodes:argentite_ore")
local c_aurite = minetest.get_content_id("nodes:aurite_ore")
local c_ashrock = minetest.get_content_id("nodes:ashrock")
local c_molten = minetest.get_content_id("nodes:moltenflow")
local c_cobaline = minetest.get_content_id("nodes:cobaline_ore")
local c_mythral = minetest.get_content_id("nodes:mythral_ore")
local c_adamantine = minetest.get_content_id("nodes:adamantine_ore")
local c_cavewall = minetest.get_content_id("nodes:cavewall")
local c_deepwall = minetest.get_content_id("nodes:deepwall")
local c_cragspike = minetest.get_content_id("nodes:cragspike")
local c_dampmoss = minetest.get_content_id("nodes:dampmoss")
local c_glintcrystal = minetest.get_content_id("nodes:glintcrystal")
local c_cavevine = minetest.get_content_id("nodes:cavevine")
local c_water = minetest.get_content_id("nodes:water")

-- Base surface height (Y level)
local BASE_SURFACE = 8
local DIRT_DEPTH = 4
local UNDERWORLD_TOP = -90  -- Deep layer starts here (Emberdeep-style underworld)

-- Simple large-scale biome noise (original, no external libs)
local function get_biome(x, z)
	local nx = math.sin(x * 0.008) + math.cos(z * 0.007) * 0.8
	local nz = math.cos(x * 0.006) + math.sin(z * 0.009)
	local val = (nx + nz) * 0.5
	if val > 0.35 then
		return "desert"
	elseif val < -0.35 then
		return "snow"
	else
		return "forest"
	end
end

minetest.register_on_generated(function(minp, maxp, seed)
	local vm, emin, emax = minetest.get_mapgen_object("voxelmanip")
	local area = VoxelArea:new{MinEdge = emin, MaxEdge = emax}
	local data = vm:get_data()
	local pr = PseudoRandom(seed + minp.x + minp.z * 100)
	local is_hardmode = progression and progression.is_hardmode and progression.is_hardmode()

	-- Generate layered terrain with biomes
	for z = minp.z, maxp.z do
		for x = minp.x, maxp.x do
			local biome = get_biome(x, z)
			-- Simple height variation for natural surface (original math)
			local height_var = math.floor(math.sin(x * 0.15) * 3 + math.cos(z * 0.12) * 2.5)
			if biome == "desert" then
				height_var = height_var + math.floor(math.sin(x * 0.05) * 2) -- slightly higher dunes
			end
			local surface = BASE_SURFACE + height_var

			local surface_node = c_turf
			local under_node = c_soil
			if biome == "desert" then
				surface_node = c_sand
				under_node = c_sand -- thin sand layer
			elseif biome == "snow" then
				surface_node = c_snow
			end

			for y = minp.y, maxp.y do
				local vi = area:index(x, y, z)
				if y > surface then
					data[vi] = c_air
				elseif y == surface then
					data[vi] = surface_node
				elseif y > surface - DIRT_DEPTH then
					data[vi] = under_node
				else
					-- Underground / underworld
					if y < UNDERWORLD_TOP then
						-- Deep underworld layer: mostly ashrock, occasional molten source
						local under_roll = pr:next(1, 120)
						if under_roll <= 4 then
							data[vi] = c_molten
						else
							data[vi] = c_ashrock
						end
					else
						-- Normal underground stone with ore placement
						local ore_roll = pr:next(1, 200)
						if is_hardmode then
							-- Hardmode ores (original depth tiers: cobaline shallower, adamantine deeper)
							if y > -30 and ore_roll <= 5 then
								data[vi] = c_cobaline
							elseif y > -60 and y <= -15 and ore_roll <= 4 then
								data[vi] = c_mythral
							elseif y <= -40 and ore_roll <= 3 then
								data[vi] = c_adamantine
							else
								data[vi] = c_stone
							end
						else
							-- Early-tier ores (pre-hardmode)
							if y > -10 and ore_roll <= 3 then
								data[vi] = c_copral
							elseif y > -40 and y <= -5 and ore_roll <= 2 then
								data[vi] = c_ferrite
							elseif y > -80 and y <= -30 and ore_roll <= 1 then
								data[vi] = c_argentite
							elseif y <= -60 and ore_roll <= 1 then
								data[vi] = c_aurite
							else
								data[vi] = c_stone
							end
						end
					end
				end
			end

			-- Day 35: Occasional surface water pools in non-desert biomes
			if biome ~= "desert" and pr:next(1, 40) == 1 then
				local pool_r = pr:next(2, 4)
				for dx = -pool_r, pool_r do
					for dz = -pool_r, pool_r do
						if dx*dx + dz*dz <= pool_r * pool_r then
							local px, pz = x + dx, z + dz
							if px >= minp.x and px <= maxp.x and pz >= minp.z and pz <= maxp.z then
								local svi = area:index(px, surface, pz)
								data[svi] = c_water
								-- Shallow water: one layer below if possible
								if surface - 1 >= minp.y then
									local bvi = area:index(px, surface - 1, pz)
									data[bvi] = c_water
								end
							end
						end
					end
				end
			end

			-- Simple trees in forest biome (original placement)
			if biome == "forest" and pr:next(1, 25) == 1 then
				local trunk_h = pr:next(3, 5)
				for ty = 1, trunk_h do
					local tyy = surface + ty
					if tyy >= minp.y and tyy <= maxp.y then
						local tvi = area:index(x, tyy, z)
						data[tvi] = c_timber
					end
				end
				-- Simple foliage canopy
				for fy = 0, 2 do
					for fx = -1, 1 do
						for fz = -1, 1 do
							if not (fx == 0 and fz == 0 and fy < 2) then
								local fyy = surface + trunk_h + fy
								local fxx, fzz = x + fx, z + fz
								if fxx >= minp.x and fxx <= maxp.x and fyy >= minp.y and fyy <= maxp.y and fzz >= minp.z and fzz <= maxp.z then
									local fvi = area:index(fxx, fyy, fzz)
									if data[fvi] == c_air then
										data[fvi] = c_foliage
									end
								end
							end
						end
					end
			end
			end
		end
	end

	-- Basic caves: carve small random voids in the underground stone layer
	local cave_attempts = 15
	for i = 1, cave_attempts do
		local cx = pr:next(minp.x, maxp.x)
		local cz = pr:next(minp.z, maxp.z)
		local cy = pr:next(math.max(minp.y, -20), BASE_SURFACE - DIRT_DEPTH - 2)

		if cy < BASE_SURFACE - DIRT_DEPTH and cy >= UNDERWORLD_TOP then
			local radius = pr:next(2, 4)
			for dy = -radius, radius do
				for dx = -radius, radius do
					for dz = -radius, radius do
						if dx*dx + dy*dy + dz*dz <= radius * radius then
							local nx, ny, nz = cx + dx, cy + dy, cz + dz
							if nx >= minp.x and nx <= maxp.x and ny >= minp.y and ny <= maxp.y and nz >= minp.z and nz <= maxp.z then
								local vi = area:index(nx, ny, nz)
								if data[vi] == c_stone or data[vi] == c_copral or data[vi] == c_ferrite or data[vi] == c_argentite or data[vi] == c_aurite or
								   data[vi] == c_cobaline or data[vi] == c_mythral or data[vi] == c_adamantine then
									data[vi] = c_air
								end
							end
					end
				end
			end
		end
	end

	-- Underworld lava pools / open spaces (larger carves filled with moltenflow below UNDERWORLD_TOP)
	local under_attempts = 8
	for i = 1, under_attempts do
		local cx = pr:next(minp.x, maxp.x)
		local cz = pr:next(minp.z, maxp.z)
		local cy = pr:next(math.max(minp.y, UNDERWORLD_TOP - 30), UNDERWORLD_TOP - 2)

		if cy < UNDERWORLD_TOP then
			local radius = pr:next(3, 6)
			for dy = -radius, radius do
				for dx = -radius, radius do
					for dz = -radius, radius do
						if dx*dx + dy*dy + dz*dz <= radius * radius then
							local nx, ny, nz = cx + dx, cy + dy, cz + dz
							if nx >= minp.x and nx <= maxp.x and ny >= minp.y and ny <= maxp.y and nz >= minp.z and nz <= maxp.z and ny < UNDERWORLD_TOP then
								local vi = area:index(nx, ny, nz)
								if data[vi] == c_ashrock then
									-- Fill lower part of carve with molten, upper with air (pools)
									if ny < cy + 1 then
										data[vi] = c_molten
									else
										data[vi] = c_air
									end
								end
							end
					end
				end
			end
		end
	end

	-- Day 24: Place cave decorations and background walls
	local dec_attempts = 40
	for i = 1, dec_attempts do
		local dx = pr:next(minp.x, maxp.x)
		local dz = pr:next(minp.z, maxp.z)
		local dy = pr:next(math.max(minp.y, UNDERWORLD_TOP), BASE_SURFACE - 6)
		local vi = area:index(dx, dy, dz)
		if data[vi] == c_air then
			-- Place on floor if solid below
			local below_vi = area:index(dx, dy - 1, dz)
			if dy - 1 >= minp.y and data[below_vi] == c_stone then
				local roll = pr:next(1, 10)
				if roll <= 2 then
					data[vi] = c_cragspike
				elseif roll <= 4 then
					data[vi] = c_dampmoss
				elseif roll == 5 then
					data[vi] = c_glintcrystal
				end
			end
			-- Place hanging vine if solid above
			local above_vi = area:index(dx, dy + 1, dz)
			if dy + 1 <= maxp.y and data[above_vi] == c_stone and pr:next(1, 8) == 1 then
				data[vi] = c_cavevine
			end
		end
	end

	-- Place some background walls in cave air adjacent to solid
	local wall_attempts = 60
	for i = 1, wall_attempts do
		local wx = pr:next(minp.x, maxp.x)
		local wz = pr:next(minp.z, maxp.z)
		local wy = pr:next(math.max(minp.y, UNDERWORLD_TOP + 1), BASE_SURFACE - 8)
		local wvi = area:index(wx, wy, wz)
		if data[wvi] == c_air then
			local has_neighbor = false
			local dirs = {{1,0,0},{-1,0,0},{0,1,0},{0,-1,0},{0,0,1},{0,0,-1}}
			for _, d in ipairs(dirs) do
				local nx, ny, nz = wx + d[1], wy + d[2], wz + d[3]
				if nx >= minp.x and nx <= maxp.x and ny >= minp.y and ny <= maxp.y and nz >= minp.z and nz <= maxp.z then
					local nvi = area:index(nx, ny, nz)
					if data[nvi] == c_stone or data[nvi] == c_ashrock then
						has_neighbor = true
						break
					end
				end
			end
			if has_neighbor and pr:next(1, 3) == 1 then
				data[wvi] = (wy < -50) and c_deepwall or c_cavewall
			end
		end
	end

	vm:set_data(data)
	vm:set_lighting({day = 0, night = 0})
	vm:calc_lighting()
	vm:write_to_map()
end)

-- Day 19: Simple hardmode ore conversion for existing areas (called on hardmode start)
function mapgen.spawn_hardmode_ores_near(center, radius)
	if not center then return end
	radius = radius or 30
	local count = 0
	for dx = -radius, radius, 3 do
		for dz = -radius, radius, 3 do
			for dy = -40, 5 do
				local p = {x = center.x + dx, y = center.y + dy, z = center.z + dz}
				local node = minetest.get_node(p)
				if node.name == "nodes:cragstone" and math.random(1, 12) == 1 then
					local y = p.y
					if y > -25 then
						minetest.set_node(p, {name = "nodes:cobaline_ore"})
					elseif y > -55 then
						minetest.set_node(p, {name = "nodes:mythral_ore"})
					else
						minetest.set_node(p, {name = "nodes:adamantine_ore"})
					end
					count = count + 1
				end
			end
		end
	end
	core.log("action", "[mapgen] Spawned ~" .. count .. " hardmode ores near " .. minetest.pos_to_string(center))
	return count
end

minetest.register_chatcommand("spawnhardmodeores", {
	description = "Spawn hardmode ores near you (testing; requires hardmode)",
	func = function(name)
		if not progression or not progression.is_hardmode() then
			return false, "Hardmode is not active."
		end
		local player = minetest.get_player_by_name(name)
		if not player then return false, "Player not found." end
		local count = mapgen.spawn_hardmode_ores_near(player:get_pos(), 40)
		return true, "Spawned hardmode ores nearby (" .. (count or 0) .. " nodes). Dig with a hardmode pick."
	end,
})

core.log("action", "[mapgen] Expanded mapgen registered (biomes + ores + caves + underworld + hardmode ores + cave decorations + surface water pools)")
