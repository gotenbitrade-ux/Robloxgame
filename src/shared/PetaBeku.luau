-- Teluk Beku: pelabuhan es di bawah aurora.
local Hias = require(script.Parent.Hias) :: any
local V, rgb, M = Vector3.new, Color3.fromRGB, Enum.Material

return function(world: Model)
	local h = Hias.new(world, 41, true)
	local rnd = h.rnd
	local STONE = { rgb(112, 124, 148), rgb(92, 104, 130), rgb(134, 146, 168) }
	local ICE = rgb(112, 214, 238)
	local HAZE = rgb(150, 180, 220)

	Hias.board(world, 0.15, { rgb(230, 238, 250), ICE }, { M.Snow, M.Ice })
	h.ground(rgb(128, 146, 176), M.Slate, rgb(224, 234, 248), M.Snow)
	h.kerb(STONE, M.Slate)
	h.wall(STONE, M.Slate)

	-- KIRI: tebing es dengan mercusuar, pinus, dan gerbang batu
	local lx, lz = 60, -56
	h.drum(12, 24, V(lx, -1.4, lz), STONE[2], M.Slate)
	h.snow(lx, 4.8, lz, 25, 2.4, 25)
	for i = 0, 13 do
		local a = i * math.pi / 7
		local c, s = math.cos(a), math.sin(a)
		if i % 2 == 0 then
			h.rock(lx + c * 13, rnd(0, 1.6), lz + s * 13, rnd(6, 8), STONE, 1.2)
		else
			h.ice(lx + c * 14, -2, lz + s * 14, rnd(6, 8), rnd(8, 11))
		end
	end
	h.lighthouse(CFrame.new(lx, 6, lz), 1)
	h.pine(48, 5, -49, 12)
	h.pine(70, 5.6, -47, 10)
	h.pine(52, 5, -65, 11)
	h.drum(7, 20, V(14, -1.2, -43), STONE[1], M.Slate)
	h.snow(14, 2.4, -43, 21, 1.8, 21)
	h.pine(8, 2.6, -46, 17)
	h.pine(20, 2.6, -49, 12)
	for i = 0, 6 do -- gerbang batu lengkung
		local a = i / 6 * math.pi
		h.box(V(2.6, 3, 3.4), CFrame.new(33 + math.cos(a) * 5.4, 0.6 + math.sin(a) * 6.4, -35) * CFrame.Angles(0, 0, a - math.pi / 2), STONE[i % 3 + 1], M.Slate)
	end
	h.snow(33, 8.4, -35, 9, 1.4, 4.4)
	h.coral(33, -0.6, -31.5, 4, rgb(240, 92, 120))
	h.coral(1, 0.4, -29.5, 4.6, rgb(246, 128, 84))
	h.coral(47, 0, -29, 3.6, rgb(240, 92, 120))

	-- KANAN: dermaga nelayan, pondok hangat, jaring, dan perahu beku
	h.pier(8, 42, 54, 14, 2.4)
	local cx, cz = 48, 44
	h.box(V(15, 8, 9), CFrame.new(cx, 6.6, cz), Hias.WOOD[2], M.WoodPlanks)
	for i = 0, 3 do
		h.box(V(15.4, 0.3, 9.4), CFrame.new(cx, 4 + i * 1.9, cz), Hias.WOOD[3], M.Wood)
	end
	for _, s in { -1, 1 } do
		h.box(V(17.5, 0.8, 7.6), CFrame.new(cx, 12.6, cz + 2.7 * s) * CFrame.Angles(0.72 * s, 0, 0), Hias.WOOD[3], M.WoodPlanks)
		h.box(V(18, 1, 7.4), CFrame.new(cx, 13.4, cz + 2.7 * s) * CFrame.Angles(0.72 * s, 0, 0), Hias.SNOW, M.Snow)
		h.box(V(0.6, 5, 5), CFrame.new(cx + 7.3 * s, 11, cz) * CFrame.Angles(math.pi / 4, 0, 0), Hias.WOOD[2], M.Wood)
		for i = 0, 6 do
			h.blade(V(cx - 8 + i * 2.6, 10.6, cz + 5.5 * s), V(cx - 8 + i * 2.6, 10.6 - rnd(1, 2.4), cz + 5.5 * s), 0.4, 0.4, rgb(176, 224, 248))
		end
	end
	h.snow(cx, 15.7, cz, 18, 1.4, 2.6)
	h.box(V(2.4, 5, 2.4), CFrame.new(cx + 4, 15.6, cz + 2.4), rgb(120, 84, 80), M.Brick)
	h.snow(cx + 4, 18.2, cz + 2.4, 3, 0.9, 3)
	h.haze(cx + 4, 23, cz + 2.4, 5, rgb(214, 220, 236))
	for _, dx in { -4.4, 4.4 } do
		h.box(V(3, 3, 0.4), CFrame.new(cx + dx, 6.8, cz - 4.7), Hias.AMBER, M.Neon)
		h.box(V(3.4, 0.35, 0.6), CFrame.new(cx + dx, 6.8, cz - 4.8), Hias.WOOD[3], M.Wood)
		h.box(V(0.35, 3.4, 0.6), CFrame.new(cx + dx, 6.8, cz - 4.8), Hias.WOOD[3], M.Wood)
	end
	h.box(V(3, 5, 0.5), CFrame.new(cx, 5.2, cz - 4.7), Hias.WOOD[3], M.Wood)
	h.box(V(0.4, 3.2, 3), CFrame.new(cx - 7.6, 6.8, cz), Hias.AMBER, M.Neon)
	h.gallows(60, 2.4, 47, 13, -1)
	h.lantern(V(10, 5.2, 36.2))
	h.lantern(V(34, 5.2, 36.2))
	h.net(V(17, 11, 45), V(38, 9, 45), 5)
	h.box(V(1.6, 11, 1.6), CFrame.new(17, 7, 45), Hias.WOOD[2], M.Wood)
	h.snow(17, 12.6, 45, 2.2, 0.9, 2.2)
	h.barrel(V(37, 2.7, 39))
	h.barrel(V(35, 2.7, 41.4), 0.85)
	h.crate(V(26, 2.7, 46), 2.8, 0.3)
	h.crate(V(22.6, 2.7, 46.6), 2.2, 0.8)
	h.boat(CFrame.new(20, -1, 30.6) * CFrame.Angles(0, 0.22, 0.05), Hias.RED)
	h.floe(6, 33, 6)
	h.floe(36, 30.5, 5)

	-- tepi papan: bongkah es dan batu bersalju
	for i = 0, 6 do
		h.ice(-4 + i * 12.5, -2.4, -28.5 - rnd(0, 2), rnd(4.6, 6), rnd(4, 6))
		if i ~= 1 and i ~= 2 then
			h.rock(-3 + i * 12.5, -0.6, 28 + rnd(0, 1.4), rnd(3.6, 4.8), STONE)
		end
	end
	-- BELAKANG PENJAGA: batu salju, tiang lentera, lalu laut dengan gunung es
	for i = 0, 13 do
		local z = -34 + i * 5.3
		h.rock(-21.5 + rnd(-1, 1), -0.8, z, rnd(4, 5.6), STONE)
		if i % 2 == 0 then
			h.ice(-28 + rnd(-2, 1), -3, z + 2, rnd(6, 9), rnd(5, 8))
		end
	end
	for _, z in { -25.5, 25.5 } do
		h.box(V(4.4, 4.6, 4.4), CFrame.new(-7, 1.6, z), STONE[1], M.Slate)
		h.snow(-7, 4, z, 4.8, 1, 4.8)
		h.lantern(V(-7, 6.4, z))
	end
	-- DEPAN: bibir batu bersalju, es retak, dan air gelap
	for i = 0, 8 do
		h.box(V(3.4, 2.2, 5), CFrame.new(70, -0.4, -21 + i * 5.2) * CFrame.Angles(0, rnd(-0.1, 0.1), 0), STONE[i % 3 + 1], M.Slate)
		h.snow(70, 0.7, -21 + i * 5.2, 4, 0.8, 5.6)
	end
	for _, f in { { 79, -14, 9 }, { 81, 3, 7 }, { 78, 18, 8 }, { 92, -5, 8 }, { 95, 14, 10 }, { 96, -22, 9 }, { 110, 2, 12 }, { 116, 30, 11 }, { 118, -30, 13 }, { -46, 20, 10 }, { -50, -14, 12 }, { -62, 2, 11 }, { 30, 72, 9 }, { -8, 60, 10 }, { 24, -70, 10 } } do
		h.floe(f[1], f[2], f[3])
	end
	for _, b in {
		{ 150, -44, 34, 40 }, { 168, -20, 20, 22 }, { 172, 34, 26, 26 }, { 156, 62, 36, 34 }, { 120, -96, 26, 28 }, { 104, 100, 28, 30 },
		{ 30, 124, 34, 34 }, { -50, 96, 30, 30 }, { -110, 40, 38, 38 }, { -118, -30, 32, 30 }, { -60, -96, 34, 36 }, { 20, -122, 30, 32 },
	} do
		h.ice(b[1], -4, b[2], b[3], b[4])
		h.haze(b[1] * 0.9 + 3, 3, b[2] * 0.9, 34, HAZE)
	end

	-- aurora hijau dan ungu melingkari langit
	for band = 0, 3 do
		local start = band * 1.57 - 0.55
		local color = if band % 2 == 0 then rgb(60, 255, 150) else rgb(214, 70, 240)
		for i = 0, 15 do
			local a = start + i * 0.1
			local far = 330 + math.sin(i * 0.7 + band) * 34
			local tone = if i > 9 and band % 2 == 0 then rgb(190, 80, 236) elseif i > 9 then rgb(60, 255, 150) else color
			h.ribbon(30 + math.cos(a) * far, 34 + math.sin(i * 0.55 + band * 2) * 14, math.sin(a) * far, 44, 100 + math.sin(i * 1.3) * 34, tone, 0.35)
		end
	end
	h.weather("salju")
	h.done()
end
