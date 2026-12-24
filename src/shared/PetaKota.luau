-- Kota Tenggelam: reruntuhan marmer di dasar laut yang terang.
local Hias = require(script.Parent.Hias) :: any
local Kit = require(script.Parent.Kit) :: any
local V, rgb, M = Vector3.new, Color3.fromRGB, Enum.Material

return function(world: Model)
	local h = Hias.new(world, 57)
	local rnd = h.rnd
	local MARBLE = { rgb(206, 206, 204), rgb(186, 190, 192), rgb(222, 220, 212) }
	local ROCK = { rgb(132, 150, 164), rgb(112, 132, 150), rgb(152, 166, 174) }
	local SAND, TEAL = rgb(226, 192, 136), rgb(38, 168, 170)
	local PINK, PURPLE, ORANGE, BLUE = rgb(240, 78, 128), rgb(140, 84, 214), rgb(248, 134, 50), rgb(84, 146, 230)
	local KELP = { rgb(92, 168, 58), rgb(60, 140, 62), rgb(136, 196, 74) }
	local MOSS = { rgb(104, 146, 54), rgb(84, 126, 56) }
	local CORALS = { PINK, PURPLE, ORANGE, BLUE }

	Hias.board(world, 0.15, { rgb(222, 224, 222), TEAL }, { M.Marble, M.Cobblestone })
	h.ground(SAND, M.Sand, SAND, M.Sand)
	h.kerb(MARBLE, M.Marble)
	h.wall(MARBLE, M.Marble)
	-- hamparan pasir di sekeliling papan
	for _, s in { -1, 1 } do
		Kit.solid(world, V(130, 3, 60), CFrame.new(30, -1.1, s * 55), SAND, M.Sand)
	end
	Kit.solid(world, V(70, 3, 170), CFrame.new(-55, -1.1, 0), SAND, M.Sand)
	h.box(V(20, 3, 50), CFrame.new(79, -1.5, 0), SAND, M.Sand)
	for i = 0, 25 do
		local a = i * 2.4
		h.egg(V(rnd(16, 28), rnd(2, 4), rnd(12, 20)), CFrame.new(28 + math.cos(a) * rnd(62, 90), 0, math.sin(a) * rnd(44, 74)) * CFrame.Angles(0, a, 0), SAND, M.Sand)
	end

	local function column(x: number, z: number, tall: number, wide: number, broken: boolean)
		h.box(V(wide * 1.5, 1.4, wide * 1.5), CFrame.new(x, 0.9, z), MARBLE[2], M.Marble)
		h.drum(0.9, wide * 1.25, V(x, 2, z), MARBLE[3], M.Marble)
		h.drum(tall, wide, V(x, 2.4 + tall / 2, z), MARBLE[1], M.Marble)
		for i = 0, 7 do -- alur kolom
			local a = i * math.pi / 4
			h.drum(tall * 0.98, wide * 0.2, V(x + math.cos(a) * wide * 0.47, 2.4 + tall / 2, z + math.sin(a) * wide * 0.47), MARBLE[3], M.Marble)
		end
		local top = 2.4 + tall
		if broken then
			h.rock(x, top, z, wide * 0.9, MARBLE, 0.5, M.Marble)
		else
			h.drum(0.8, wide * 1.25, V(x, top + 0.3, z), MARBLE[3], M.Marble)
			h.box(V(wide * 1.7, 1.3, wide * 1.5), CFrame.new(x, top + 1.3, z), MARBLE[2], M.Marble)
			for _, s in { -1, 1 } do
				h.stick(V(x + s * wide * 0.8, top + 0.8, z - wide * 0.7), V(x + s * wide * 0.8, top + 0.8, z + wide * 0.7), wide * 0.42, MARBLE[1], M.Marble)
			end
		end
		h.bush(x + wide * 0.5, 2.2, z + wide * 0.4, wide * 0.6, MOSS)
	end
	local function house(x: number, z: number, wide: number, tall: number, turn: number)
		local at = CFrame.new(x, 0.4, z) * CFrame.Angles(0, turn, 0) -- pintu menghadap -Z
		h.box(V(wide, tall, wide * 0.8), at * CFrame.new(0, tall / 2, 0), MARBLE[2], M.Marble)
		h.box(V(wide * 1.12, 1.2, wide * 0.92), at * CFrame.new(0, tall, 0), MARBLE[3], M.Marble)
		h.box(V(wide * 0.5, tall * 0.5, wide * 0.5), at * CFrame.new(wide * 0.18, tall * 1.25, 0), MARBLE[1], M.Marble)
		h.box(V(wide * 0.6, 1, wide * 0.6), at * CFrame.new(wide * 0.18, tall * 1.5, 0), MARBLE[3], M.Marble)
		local front = at * CFrame.new(0, 0, -wide * 0.4)
		local face = CFrame.Angles(0, math.pi / 2, 0)
		local function disc(dx: number, dy: number, d: number, out: number, color: Color3, material: Enum.Material)
			Kit.part(h.group, V(0.5, d, d), front * CFrame.new(dx, dy, -out) * face, color, material, Enum.PartType.Cylinder)
		end
		disc(-wide * 0.2, tall * 0.42, wide * 0.42, 0.1, MARBLE[3], M.Marble)
		h.box(V(wide * 0.42, tall * 0.42, 0.5), front * CFrame.new(-wide * 0.2, tall * 0.21, -0.1), MARBLE[3], M.Marble)
		disc(-wide * 0.2, tall * 0.42, wide * 0.31, 0.3, Hias.WOOD[3], M.Wood)
		h.box(V(wide * 0.31, tall * 0.42, 0.5), front * CFrame.new(-wide * 0.2, tall * 0.21, -0.3), Hias.WOOD[3], M.Wood)
		disc(-wide * 0.14, tall * 0.32, 0.9, 0.5, Hias.BRASS, M.Metal)
		disc(wide * 0.27, tall * 0.6, wide * 0.26, 0.1, MARBLE[3], M.Marble)
		disc(wide * 0.27, tall * 0.6, wide * 0.19, 0.25, Hias.AMBER, M.Neon)
		h.box(V(wide * 0.19, 0.25, 0.3), front * CFrame.new(wide * 0.27, tall * 0.6, -0.5), MARBLE[2], M.Marble)
		h.box(V(0.25, wide * 0.19, 0.3), front * CFrame.new(wide * 0.27, tall * 0.6, -0.5), MARBLE[2], M.Marble)
		for i = 0, 4 do
			local p = (front * CFrame.new(-wide * 0.45 + i * wide * 0.22, tall + 0.4, -0.4)).Position
			h.blade(p, p - V(0, rnd(1.4, 3), 0), 1.3, 0.5, MOSS[i % 2 + 1])
		end
	end
	local function clam(x: number, z: number, size: number, turn: number)
		local at = CFrame.new(x, 0.6, z) * CFrame.Angles(0, turn, 0)
		for i = -2, 2 do -- cangkang bergelombang, bawah dan atas
			h.egg(V(size * 0.95, size * 0.34, size * 0.3), at * CFrame.Angles(0, i * 0.36, 0) * CFrame.new(size * 0.1, size * 0.12, 0), rgb(168, 152, 206))
			h.egg(V(size * 0.95, size * 0.26, size * 0.3), at * CFrame.new(-size * 0.36, size * 0.24, 0) * CFrame.Angles(0, i * 0.36, 0) * CFrame.Angles(0, 0, 1.15) * CFrame.new(size * 0.44, 0, 0), rgb(186, 172, 222))
		end
		h.egg(V(size * 0.9, size * 0.2, size * 0.9), at * CFrame.new(size * 0.08, size * 0.27, 0), rgb(250, 206, 196))
		Kit.glow(h.ball(size * 0.32, (at * CFrame.new(size * 0.12, size * 0.44, 0)).Position, rgb(255, 238, 226), M.Neon), 12, 0.8, rgb(255, 226, 210))
	end
	local function jar(x: number, z: number, size: number)
		local clay = rgb(196, 112, 74)
		h.egg(V(size * 0.9, size, size * 0.9), CFrame.new(x, 0.4 + size * 0.45, z), clay)
		h.drum(size * 0.3, size * 0.42, V(x, 0.4 + size * 0.98, z), clay)
		h.drum(size * 0.1, size * 0.6, V(x, 0.4 + size * 1.13, z), rgb(222, 142, 96))
		h.drum(size * 0.08, size * 0.91, V(x, 0.4 + size * 0.5, z), rgb(238, 190, 146))
		for _, s in { -1, 1 } do
			h.stick(V(x + s * size * 0.22, 0.4 + size, z), V(x + s * size * 0.5, 0.4 + size * 0.85, z), size * 0.1, clay)
			h.stick(V(x + s * size * 0.5, 0.4 + size * 0.85, z), V(x + s * size * 0.42, 0.4 + size * 0.6, z), size * 0.1, clay)
		end
	end
	local function arch(x: number, z: number, size: number, turn: number)
		local at = CFrame.new(x, 0, z) * CFrame.Angles(0, turn, 0)
		for i = 0, 8 do
			local a = i / 8 * math.pi
			h.box(V(size * 0.2, size * 0.27, size * 0.4), at * CFrame.new(math.cos(a) * size * 0.62, math.sin(a) * size * 0.62, 0) * CFrame.Angles(0, 0, a), MARBLE[i % 3 + 1], M.Marble)
		end
	end

	-- KIRI: kolom, gerbang runtuh, dan taman karang
	column(4, -34, 20, 5.4, false)
	column(30, -38, 17, 4.6, false)
	column(54, -36, 14, 4, true)
	column(72, -40, 11, 3.6, false)
	arch(17, -32, 9, 0.5)
	h.coral(18, 0.4, -29, 5, PINK)
	h.coral(24, 0.4, -33, 8, PINK)
	h.tubes(-3, 0.4, -28.5, 4.6, PURPLE)
	h.tubes(42, 0.4, -29.5, 4.6, ORANGE)
	h.coral(47, 0.4, -31, 4.6, PURPLE)
	h.coral(63, 0.4, -30, 4.4, PINK)
	-- KANAN: rumah batu, kerang mutiara, dan guci
	house(48, 41, 17, 12, 0.08)
	house(68, 44, 12, 9, -0.2)
	house(14, 50, 14, 10, 0.3)
	clam(27, 32, 7.4, -2.2)
	clam(60, 31, 5.4, -1.9)
	jar(36, 31.5, 5)
	jar(13, 31.5, 6)
	jar(7.5, 35, 4)
	h.coral(20, 0.4, 28, 4.2, PINK)
	h.coral(43, 0.4, 29, 4, ORANGE)
	h.tubes(2, 0.4, 28.6, 4.4, PURPLE)
	h.coral(-3, 0.4, 32, 5, BLUE)
	-- rumput laut tinggi dan batu di sela-selanya
	for _, k in { { -2, -40, 20 }, { 40, -44, 17 }, { 64, -46, 22 }, { 14, -46, 15 }, { 34, 46, 22 }, { 59, 49, 24 }, { 1, 44, 18 }, { 26, 48, 15 }, { 78, 36, 14 }, { 80, -34, 13 }, { -26, 34, 16 }, { -26, -34, 18 } } do
		h.kelp(k[1], 0, k[2], k[3], KELP)
	end
	for i = 0, 11 do
		for _, s in { -1, 1 } do
			local x = -4 + i * 7 + rnd(-2, 2)
			h.rock(x, 0.3, s * rnd(26.4, 27.6), rnd(1.6, 3), ROCK)
			if i % 2 == 0 then
				h.bush(x + 3, 0.5, s * rnd(26.5, 30), rnd(1.6, 2.6), KELP)
			end
			h.rock(x, 0, s * rnd(52, 66), rnd(5, 9), ROCK)
		end
	end
	h.star(-9.6, 0.8, 17, 1.6)
	h.star(58, 0.6, 27.5, 1.4)
	h.star(8, 0.6, -27, 1.4)

	-- BELAKANG PENJAGA: taman karang dan kuil
	for i = 0, 9 do
		local z = -29 + i * 6.4
		local pick = CORALS[i % 4 + 1]
		if i % 2 == 0 then
			h.coral(-19 - rnd(0, 3), 0.4, z, rnd(3.4, 5), pick)
		else
			h.tubes(-19 - rnd(0, 3), 0.4, z, rnd(3, 4.4), pick)
		end
		h.rock(-24.5 + rnd(-1, 1), 0, z + 3, rnd(3, 5), ROCK)
	end
	local TX, TZ = -56, -66 -- kuil agak ke samping supaya tidak menutupi kamera
	for i = 0, 2 do -- tangga kuil
		h.box(V(20 - i * 2, 1.2, 40 - i * 2), CFrame.new(TX, 0.8 + i * 1.2, TZ), MARBLE[i + 1], M.Marble)
	end
	for i = 0, 5 do
		for _, dx in { -6, 6 } do
			h.drum(16, 2.6, V(TX + dx, 11.8, TZ - 15 + i * 6), MARBLE[i % 3 + 1], M.Marble)
		end
	end
	h.box(V(18, 2.4, 38), CFrame.new(TX, 21, TZ), MARBLE[2], M.Marble)
	for _, s in { -1, 1 } do
		h.box(V(18.6, 1.4, 21), CFrame.new(TX, 25.2, TZ + 9.4 * s) * CFrame.Angles(0.32 * s, 0, 0), MARBLE[3], M.Marble)
	end

	-- DEPAN: palung gelap, reruntuhan jauh, dan mercusuar tumbang
	for i = 0, 10 do
		h.rock(88 + rnd(-2, 3), -1.6, -30 + i * 6, rnd(5, 8), ROCK)
	end
	h.box(V(60, 2, 150), CFrame.new(120, -3, 0), rgb(16, 62, 92), M.Slate)
	h.egg(V(44, 7, 34), CFrame.new(100, -1.6, 34), SAND, M.Sand)
	h.lighthouse(CFrame.new(100, 0, 34) * CFrame.Angles(0.5, 0, 0.12), 0.95)
	h.coral(90, 1, 26, 4, PINK)
	h.coral(92, 1, 44, 5, PURPLE)
	local FAR = { rgb(64, 128, 150), rgb(54, 114, 140) }
	for _, r in { { 150, -50, 20 }, { 166, -20, 26 }, { 158, 14, 18 }, { 150, 66, 24 }, { 120, -84, 22 }, { 110, 96, 26 }, { -130, 60, 30 }, { -126, -64, 26 }, { 20, -124, 24 }, { 36, 126, 26 } } do
		for i = 0, 2 do
			h.box(V(3, r[3] * (1 - i * 0.22), 3), CFrame.new(r[1], r[3] * (1 - i * 0.22) / 2 - 2, r[2] + (i - 1) * 9), FAR[i % 2 + 1], M.Slate)
		end
		h.box(V(4, 3, 13), CFrame.new(r[1], r[3] * 0.78, r[2] - 4.5) * CFrame.Angles(0.06, 0, 0), FAR[1], M.Slate)
		h.rock(r[1] - 6, -1, r[2] + 6, 12, FAR)
	end

	-- kawanan ikan
	for g, f in { { 62, 26, -18, rgb(255, 214, 70) }, { 76, 22, 14, rgb(90, 170, 240) }, { -40, 24, 26, rgb(255, 214, 70) }, { -44, 22, -30, rgb(90, 170, 240) } } do
		for i = 0, 6 do
			local x, y, z = f[1] + rnd(-4, 4), f[2] + rnd(-2.4, 2.4), f[3] + i * 2.2
			h.egg(V(0.8, 1.2, 2.2), CFrame.new(x, y, z), f[4])
			h.box(V(0.2, 1, 1), CFrame.new(x, y, z + (if g % 2 == 0 then -1.3 else 1.3)) * CFrame.Angles(math.pi / 4, 0, 0), f[4])
		end
	end
	-- permukaan laut di atas dan sinar matahari yang turun
	for i = 0, 1 do
		h.box(V(900, 0.6, 900), CFrame.new(30, 118 + i * 5, 0), rgb(150, 240, 250), M.Neon).Transparency = 0.72
	end
	for i = 0, 17 do
		local a = i * 2.4
		h.ribbon(30 + math.cos(a) * rnd(60, 130), 6, math.sin(a) * rnd(50, 110), rnd(8, 18), 106, rgb(190, 250, 255), 0.62, true)
	end
	h.weather("gelembung")
	h.done()
end
