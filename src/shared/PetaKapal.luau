-- Kapal Karam: geladak kapal di tengah badai petir.
local Hias = require(script.Parent.Hias) :: any
local Kit = require(script.Parent.Kit) :: any
local V, rgb, M = Vector3.new, Color3.fromRGB, Enum.Material

return function(world: Model)
	local h = Hias.new(world, 73)
	local rnd = h.rnd
	local LIGHT, DARK = rgb(178, 124, 82), rgb(84, 62, 66)
	local HULL = { rgb(104, 70, 58), rgb(88, 58, 52), rgb(120, 82, 64) }
	local STEEL, MOSS = rgb(92, 104, 126), { rgb(110, 142, 44), rgb(84, 118, 46) }
	local ROCK = { rgb(66, 78, 100), rgb(54, 64, 86), rgb(82, 94, 114) }
	local SEA, SPRAY = rgb(38, 104, 132), rgb(214, 238, 246)
	local ROPE, BRASS = Hias.ROPE, Hias.BRASS

	Hias.board(world, 0.15, { LIGHT, DARK }, { M.WoodPlanks })
	for lane = 1, 5 do -- paku kuningan di sudut petak
		for col = 1, 9 do
			local p = Kit.at(lane, col)
			for _, s in { -1, 1 } do
				h.egg(V(0.5, 0.3, 0.5), CFrame.new(p.X + 3.4 * s, 1.02, p.Z + 3.9 * s), BRASS, M.Metal)
			end
		end
	end
	-- geladak
	Kit.solid(world, V(104, 2, 62), CFrame.new(28, -0.45, 0), HULL[1], M.WoodPlanks)
	Kit.solid(world, V(18, 2, 62), CFrame.new(-31, -0.45, 0), HULL[1], M.WoodPlanks)
	h.box(V(9, 2, 46), CFrame.new(84, -0.6, 0), HULL[2], M.WoodPlanks)
	h.box(V(8, 2, 26), CFrame.new(92, -0.7, 0), HULL[1], M.WoodPlanks)
	for i = 0, 11 do -- pagar tempat terompet
		h.box(V(3.2, 2, 4.3), CFrame.new(-6.9, 1, -23 + i * 4.2), HULL[i % 2 + 1], M.Wood)
	end
	h.box(V(3.8, 0.4, 51), CFrame.new(-6.9, 2.1, 0), HULL[3], M.WoodPlanks)
	for i = 0, 5 do
		local z = -24.5 + i * 9.8
		h.box(V(1.8, 4, 1.8), CFrame.new(-9.2, 1.8, z), HULL[3], M.Wood)
		h.drum(0.7, 2.2, V(-9.2, 2.6, z), ROPE)
		if i < 5 then
			local mid = V(-9.4, 1.2, z + 4.9)
			h.stick(V(-9.4, 2.6, z), mid, 0.45, ROPE)
			h.stick(mid, V(-9.4, 2.6, z + 9.8), 0.45, ROPE)
		end
	end

	-- lambung dan pagar samping
	for _, s in { -1, 1 } do
		local z = 31.5 * s
		for row = 0, 2 do
			h.box(V(120, 2.6, 1.6), CFrame.new(20, -0.6 - row * 2.4, z - row * 0.9 * s) * CFrame.Angles(0.24 * s, 0, 0), HULL[row + 1], M.WoodPlanks)
		end
		for i = 0, 19 do
			local x = -38 + i * 6
			local cut = i % 7 == 4 -- sebagian pagar patah
			h.box(V(1.3, if cut then 2.6 else 4.6, 1.3), CFrame.new(x, if cut then 1.6 else 2.6, z) * CFrame.Angles(0, 0, if cut then 0.3 else 0), HULL[3], M.Wood)
			if not cut and (i + 1) % 7 ~= 4 then
				h.box(V(6.4, 0.7, 1.6), CFrame.new(x + 3, 4.9, z), HULL[3], M.WoodPlanks)
				h.box(V(6.2, 0.5, 0.6), CFrame.new(x + 3, 3, z), HULL[1], M.Wood)
			elseif cut then
				h.box(V(5, 0.6, 1.3), CFrame.new(x + 1.5, 2, z) * CFrame.Angles(0, 0.2, -0.5), HULL[3], M.WoodPlanks)
			end
			if i % 5 == 2 then
				for k = 0, 2 do
					h.blade(V(x + k, 4.8, z + 0.9 * s), V(x + k, rnd(1, 3), z + 1 * s), 1.1, 0.4, MOSS[k % 2 + 1])
				end
			end
		end
		-- haluan melengkung dengan papan patah
		local last = V(80, 4.6, 31 * s)
		for i = 1, 5 do
			local k = i / 5
			local at = V(80 + 22 * math.sin(k * math.pi / 2), 4.6 + k * k * 4, 31 * math.cos(k * math.pi / 2) * s)
			local cf, len = Kit.span(last, at)
			h.box(V(len * 1.05, 1.1, 1.6), cf, HULL[3], M.WoodPlanks)
			h.box(V(len * 1.1, 7, 1.2), cf * CFrame.new(0, -5.2, 0), HULL[i % 3 + 1], M.WoodPlanks)
			h.box(V(1.4, rnd(4, 8), 1.4), CFrame.new(at.X, at.Y + 1, at.Z) * CFrame.Angles(0.2 * s, 0, rnd(-0.3, 0.3)), HULL[2], M.Wood)
			last = at
		end
	end
	for i = 0, 6 do -- linggi haluan
		local k = i / 6
		h.box(V(3.4, 3.4, 2.4), CFrame.new(101 + math.sin(k * 2) * 4, -2 + i * 2.8, 0) * CFrame.Angles(0, 0, -0.5 * k), HULL[i % 3 + 1], M.Wood)
	end
	h.box(V(7, 1.6, 2.2), CFrame.new(101, 17, 0) * CFrame.Angles(0, 0, 0.35), HULL[3], M.Wood)

	-- KIRI: tiang layar miring, layar sobek, tangga tali
	local foot, head = V(10, 0, -28), V(4, 46, -42)
	h.stick(foot, head, 4.2, HULL[3], M.Wood)
	for _, k in { 0.05, 0.12, 0.42, 0.72 } do
		local at = foot:Lerp(head, k)
		for i = 0, 2 do
			h.drum(0.7, 4.9, at + V(0, i * 0.7, 0), ROPE)
		end
	end
	local yardA, yardB = V(-8, 38, -40), V(40, 33, -36)
	h.stick(yardA, yardB, 1.5, HULL[2], M.Wood)
	for i = 0, 8 do
		local at = yardA:Lerp(yardB, (i + 0.5) / 9)
		local tall = 9 + math.sin(i * 2.1) * 3 + (if i == 4 then -3 else 0)
		local color = if i % 2 == 0 then Hias.RED else Hias.CREAM
		h.box(V(5.3, tall, 0.35), CFrame.new(at.X, at.Y - tall / 2 - 0.5, at.Z + 0.6) * CFrame.Angles(0.08, 0.08, 0), color, M.Fabric)
		h.box(V(2.6, tall * 0.4, 0.3), CFrame.new(at.X + rnd(-1.2, 1.2), at.Y - tall * 1.1, at.Z + 1.2) * CFrame.Angles(0.12, 0.08, rnd(-0.25, 0.25)), color, M.Fabric)
	end
	for _, off in { -3, 3 } do
		h.stick(V(20 + off, 4.8, -31.4), V(7 + off * 0.4, 36, -39.5), 0.4, ROPE)
	end
	for i = 1, 10 do
		local k = i / 11
		local at = V(20, 4.8, -31.4):Lerp(V(7, 36, -39.5), k)
		h.stick(at - V(3 - k * 1.8, 0, 0), at + V(3 - k * 1.8, 0, 0), 0.32, ROPE)
	end
	h.barrel(V(28, 0.6, -27.4), 1.5)
	h.barrel(V(32.4, 0.6, -28), 1.3)
	h.crate(V(37, 0.6, -27.6), 3.4, 0.2)
	h.crate(V(1, 0.6, -27.4), 3.8, 0.4)
	h.crate(V(42, 0.6, -28), 2.6, 0.7)
	h.barrel(V(60, 0.6, -28), 1.3)
	h.lantern(V(22, 2.6, -26.4), 1.6)
	h.lantern(V(52, 2.6, -27), 1.6)

	-- KANAN: meriam, peti harta, kemudi, dan jangkar gantung
	local function cannon(x: number)
		local at = CFrame.new(x, 0.6, 28) * CFrame.Angles(0, -math.pi / 2, 0) -- moncong ke laut (+Z)
		h.box(V(5, 1.2, 2.8), at * CFrame.new(-0.4, 1.4, 0), Hias.WOOD[2], M.Wood)
		h.box(V(2.6, 1, 2.6), at * CFrame.new(-1.4, 2.3, 0), Hias.WOOD[1], M.Wood)
		for _, dx in { -2, 1.4 } do
			for _, s in { -1, 1 } do
				Kit.part(h.group, V(0.5, 1.5, 1.5), at * CFrame.new(dx, 0.75, 1.6 * s) * CFrame.Angles(0, math.pi / 2, 0), Hias.WOOD[3], M.Wood, Enum.PartType.Cylinder)
			end
		end
		local gun = at * CFrame.new(0.4, 3.4, 0) * CFrame.Angles(0, 0, 0.1)
		local function tube(dx: number, len: number, d: number, color: Color3)
			Kit.part(h.group, V(len, d, d), gun * CFrame.new(dx, 0, 0), color, M.Metal, Enum.PartType.Cylinder)
		end
		tube(0, 6.4, 1.8, STEEL)
		tube(-2.2, 1, 2.4, STEEL)
		tube(0.4, 0.5, 2.1, STEEL)
		tube(3, 0.8, 2.4, STEEL)
		tube(3.42, 0.1, 1.4, rgb(24, 26, 34))
		h.ball(1.3, (gun * CFrame.new(-3.3, 0, 0)).Position, STEEL, M.Metal)
	end
	cannon(58)
	cannon(44)
	for i, p in { V(0, 0, 0), V(1.3, 0, 0), V(0.65, 0, 1.1), V(0.65, 1, 0.4), V(-0.65, 0, 1.1), V(2, 0, 1.1) } do
		h.ball(1.3, V(35.5, 1.3, 26.4) + p, rgb(58 + i * 4, 66, 88), M.Metal)
	end
	local chest = CFrame.new(28, 0.6, 27.6) * CFrame.Angles(0, 0.2, 0)
	h.box(V(5.6, 2.6, 3.6), chest * CFrame.new(0, 1.3, 0), Hias.WOOD[2], M.WoodPlanks)
	Kit.part(h.group, V(5.6, 3.6, 3.6), chest * CFrame.new(0, 2.7, 0), Hias.WOOD[1], M.Wood, Enum.PartType.Cylinder)
	for _, dx in { -2.5, 0, 2.5 } do
		h.box(V(0.6, 2.8, 3.9), chest * CFrame.new(dx, 1.3, 0), BRASS, M.Metal)
		Kit.part(h.group, V(0.6, 3.9, 3.9), chest * CFrame.new(dx, 2.7, 0), BRASS, M.Metal, Enum.PartType.Cylinder)
	end
	h.box(V(1.2, 1.4, 0.5), chest * CFrame.new(0, 2.5, -2), Hias.AMBER, M.Metal)
	h.crate(V(18, 0.6, 28), 3, 0.3)
	h.drum(0.6, 3.4, V(22, 0.9, 27.6), ROPE)
	h.drum(0.6, 2.6, V(22, 1.4, 27.6), ROPE)
	local wheel = V(4, 5.4, 28)
	h.box(V(2, 5, 2), CFrame.new(4, 2.6, 29), Hias.WOOD[3], M.Wood)
	for i = 0, 7 do
		local a, c = i * math.pi / 4, (i + 1) * math.pi / 4
		local rim, nextRim = wheel + V(math.cos(a) * 3, math.sin(a) * 3, 0), wheel + V(math.cos(c) * 3, math.sin(c) * 3, 0)
		h.stick(rim, nextRim, 0.6, Hias.WOOD[1], M.Wood)
		h.stick(wheel, wheel + V(math.cos(a) * 4.2, math.sin(a) * 4.2, 0), 0.34, Hias.WOOD[2], M.Wood)
	end
	h.ball(1.5, wheel, BRASS, M.Metal)
	h.stick(V(72, 0, 30), V(68, 25, 32), 1.8, HULL[3], M.Wood)
	h.stick(V(76, 22, 34), V(50, 27, 37), 1.6, HULL[3], M.Wood)
	h.stick(V(54, 26, 36.6), V(54, 18, 36.6), 0.4, ROPE)
	h.stick(V(54, 18.4, 36.6), V(54, 9, 36.6), 1, STEEL, M.CorrodedMetal)
	h.stick(V(51, 17, 36.6), V(57, 17, 36.6), 0.8, STEEL, M.CorrodedMetal)
	for _, s in { -1, 1 } do
		h.stick(V(54, 9, 36.6), V(54 + 3.4 * s, 10.6, 36.6), 1, STEEL, M.CorrodedMetal)
		h.stick(V(54 + 3.4 * s, 10.6, 36.6), V(54 + 4.4 * s, 13, 36.6), 0.9, STEEL, M.CorrodedMetal)
	end

	-- BELAKANG PENJAGA: kabin buritan dengan jendela menyala
	h.box(V(16, 8, 48), CFrame.new(-31, 4.4, 0), HULL[2], M.WoodPlanks)
	h.box(V(17.4, 0.8, 50), CFrame.new(-31, 8.6, 0), HULL[3], M.WoodPlanks)
	h.box(V(0.8, 6, 5), CFrame.new(-22.8, 3.6, 0), Hias.WOOD[3], M.Wood)
	Kit.part(h.group, V(0.8, 5, 5), CFrame.new(-22.8, 6, 0), Hias.WOOD[3], M.Wood, Enum.PartType.Cylinder)
	h.ball(0.6, V(-22.2, 3.6, 1.6), BRASS, M.Metal)
	for _, z in { -18, -10, 10, 18 } do
		h.box(V(0.6, 3.4, 2.8), CFrame.new(-22.8, 4.8, z), Hias.AMBER, M.Neon)
		h.box(V(0.8, 0.35, 3), CFrame.new(-22.7, 4.8, z), HULL[3], M.Wood)
		h.box(V(0.8, 3.6, 0.35), CFrame.new(-22.7, 4.8, z), HULL[3], M.Wood)
	end
	for i = 0, 10 do
		h.box(V(0.8, 2.4, 0.8), CFrame.new(-23, 10, -24 + i * 4.8), HULL[3], M.Wood)
	end
	h.box(V(1.1, 0.6, 50), CFrame.new(-23, 11.3, 0), HULL[3], M.WoodPlanks)
	for _, s in { -1, 1 } do
		h.lantern(V(-9.2, 5.6, 27.4 * s), 1.6)
		h.box(V(2.4, 3.6, 2.4), CFrame.new(-9.2, 2.2, 27.4 * s), HULL[3], M.Wood)
		h.lantern(V(-24, 13.6, 24 * s), 1.6)
	end
	h.box(V(20, 8, 40), CFrame.new(-41, -3, 0), HULL[1], M.WoodPlanks)

	-- laut bergelora
	local function wave(x: number, z: number, size: number, turn: number)
		local at = CFrame.new(x, -2.4, z) * CFrame.Angles(0, turn, 0)
		h.egg(V(size * 0.5, size * 0.42, size * 1.6), at, SEA).Transparency = 0.12
		h.egg(V(size * 0.24, size * 0.2, size * 1.2), at * CFrame.new(-size * 0.06, size * 0.17, 0), SPRAY).Transparency = 0.25
		for _ = 1, 5 do
			local d = size * rnd(0.05, 0.12)
			h.egg(V(d, d, d), at * CFrame.new(rnd(-0.2, 0.1) * size, size * rnd(0.2, 0.42), rnd(-0.6, 0.6) * size), SPRAY).Transparency = 0.2
		end
	end
	for i = 0, 27 do
		local a = i / 28 * math.pi * 2
		local far = if i % 2 == 0 then 1 else 1.5
		wave(32 + math.cos(a) * 96 * far, math.sin(a) * 62 * far, rnd(12, 24), -a)
	end
	for i = 0, 8 do
		for _, s in { -1, 1 } do
			h.foam(-34 + i * 14, s * rnd(36, 39), 14, 6, 0.4)
		end
	end
	for _, s in { -1, 1 } do
		wave(92, 25 * s, 13, 0.7 * s)
		wave(104, 12 * s, 14, 0.3 * s)
	end
	for _, r in { { 132, 62, 14, 26 }, { 150, 84, 18, 34 }, { 112, 78, 10, 18 }, { 140, -70, 16, 28 }, { 60, -104, 18, 30 }, { -40, -92, 16, 26 }, { -112, -20, 20, 34 }, { -96, 50, 15, 24 }, { 20, 104, 18, 28 }, { 160, -14, 14, 20 } } do
		h.stack(r[1], r[2], r[3], r[4], ROCK)
		h.foam(r[1], r[2], r[3] * 2.4, r[3] * 2.2, 0.45)
	end
	-- mercusuar jauh di pulau karang
	h.drum(9, 28, V(168, -2, 40), ROCK[1], M.Slate)
	for i = 0, 8 do
		local a = i * math.pi * 2 / 9
		h.rock(168 + math.cos(a) * 15, -1, 40 + math.sin(a) * 15, rnd(7, 10), ROCK)
	end
	h.lighthouse(CFrame.new(168, 2.6, 40), 0.9)
	for i = 0, 13 do
		local a = i / 14 * math.pi * 2
		h.haze(32 + math.cos(a) * 150, 4, math.sin(a) * 120, 46, rgb(110, 132, 164))
	end
	h.weather("hujan")
	h.done()
end
