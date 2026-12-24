-- Gua Kristal: danau bawah tanah dengan kristal dan jamur bercahaya.
-- Dinding gua berada di luar jangkauan kamera (radius sekitar 125), langit-langitnya di atas 118.
local Hias = require(script.Parent.Hias) :: any
local Kit = require(script.Parent.Kit) :: any
local V, rgb, M = Vector3.new, Color3.fromRGB, Enum.Material

return function(world: Model)
	local h = Hias.new(world, 91)
	local rnd = h.rnd
	local ROCK = { rgb(74, 70, 104), rgb(60, 58, 90), rgb(90, 84, 118) }
	local WALL = { rgb(50, 46, 78), rgb(40, 38, 68), rgb(60, 54, 88) }
	local VIOLET, CYAN, GLOW = rgb(158, 92, 255), rgb(70, 206, 250), rgb(60, 236, 236)
	local MOSS = { rgb(98, 130, 44), rgb(70, 104, 48) }
	local HAZE = rgb(110, 120, 190)

	Hias.board(world, 0.15, { rgb(122, 222, 184), rgb(70, 80, 106) }, { M.Slate })
	h.ground(rgb(56, 58, 88), M.Slate, ROCK[1], M.Slate)
	h.kerb(ROCK, M.Slate)
	h.wall(ROCK, M.Slate)
	-- celah bercahaya di antara petak
	for i = 1, 4 do
		h.box(V(71.6, 0.08, 0.14), CFrame.new(32, 1, -22.5 + i * 9), GLOW, M.Neon).Transparency = 0.35
	end
	for i = 1, 8 do
		h.box(V(0.14, 0.08, 44.6), CFrame.new(-4 + i * 8, 1, 0), GLOW, M.Neon).Transparency = 0.35
	end
	for i = 0, 8 do
		for lane = 0, 5 do
			if (i + lane) % 2 == 0 then
				h.egg(V(0.7, 0.2, 0.7), CFrame.new(-4 + i * 8, 1.02, -22.5 + lane * 9), rgb(170, 255, 250), M.Neon)
			end
		end
	end

	-- KIRI: tebing bertingkat, air terjun, kristal, dan jamur
	for i = 0, 9 do
		local x = -2 + i * 8.2
		h.rock(x, -0.8, -30.5 - rnd(0, 2), rnd(5, 7.4), ROCK)
		h.rock(x + 3, 1.6, -39 - rnd(0, 2), rnd(9, 12), ROCK, 1.1)
		h.rock(x, 5, -50 - rnd(0, 3), rnd(12, 16), ROCK, 1.2)
		if i % 2 == 1 then
			for k = 0, 3 do
				h.blade(V(x + k * 1.2, 7.4, -33.6), V(x + k * 1.2 + rnd(-0.4, 0.4), rnd(2.4, 5), -32.8), 1.2, 0.4, MOSS[k % 2 + 1])
			end
		end
	end
	h.crystals(14, 7, -41, 17, { VIOLET, CYAN, VIOLET })
	h.crystals(25, 6.6, -38, 9, { CYAN, VIOLET })
	h.crystals(62, 7, -40, 10, { VIOLET, CYAN })
	h.crystals(-2, 5, -39, 8, { CYAN, CYAN, VIOLET })
	h.box(V(12, 1.2, 14), CFrame.new(42, 12.4, -47), rgb(96, 210, 244), M.Glass)
	for i = 0, 4 do -- air terjun
		h.box(V(2.1, 14, 0.7), CFrame.new(37.8 + i * 2.1, 5.6, -39.6 + (i % 2) * 0.35) * CFrame.Angles(-0.08, 0, 0), if i % 2 == 0 then rgb(130, 226, 250) else rgb(190, 244, 255), M.Glass)
	end
	for i = 0, 9 do
		local d = rnd(1, 2.6)
		h.egg(V(d, d * 0.7, d), CFrame.new(42 + rnd(-6, 6), -1.4 + rnd(0, 1), -36.6 + rnd(-1.5, 1.8)), Hias.FOAM).Transparency = 0.25
	end
	Kit.glow(h.ball(0.4, V(42, 3, -36), CYAN, M.Neon), 26, 1.4, CYAN)
	for _, m in { { 31, 1.6, -29.5, 6.4 }, { 27, 1.4, -28, 3 }, { 48.5, 4.6, -33, 5 }, { 53, 1.4, -29.5, 3.4 }, { 8, 1.6, -29, 4 }, { 70, 3, -33, 4.4 } } do
		h.mushroom(m[1], m[2], m[3], m[4], VIOLET)
	end
	h.mushroom(35, 0.6, -27.4, 2.2, CYAN)
	h.tubes(1, 1.2, -28.6, 4, rgb(240, 112, 78))
	h.star(-9.4, 1, -18, 1.6)

	-- KANAN: dermaga tambang dengan lentera, jaring, dan perahu
	h.pier(10, 42, 56, 14, 2.4)
	for _, x in { 20, 36, 52 } do
		h.box(V(1.8, 15, 1.8), CFrame.new(x, 9.6, 47), Hias.WOOD[2], M.Wood)
		h.box(V(1.4, 1.4, 14), CFrame.new(x, 16.4, 41.6), Hias.WOOD[1], M.Wood)
		h.stick(V(x, 11, 47), V(x, 16, 42.6), 0.9, Hias.WOOD[2], M.Wood)
		h.drum(1.8, 0.2, V(x, 14.8, 36.4), Hias.IRON, M.Metal)
		h.lantern(V(x, 12, 36.4), 1.7)
		for i = 0, 1 do
			h.drum(0.7, 2.5, V(x, 15 + i * 0.8, 47), Hias.ROPE)
		end
	end
	h.box(V(36, 1.4, 1.4), CFrame.new(36, 17.6, 42), Hias.WOOD[1], M.Wood)
	h.net(V(21, 17, 42), V(35, 17, 42), 5)
	h.net(V(37, 17, 42), V(51, 17, 42), 5)
	h.crate(V(27, 2.7, 45), 3.2, 0.2)
	h.crate(V(30.8, 2.7, 46), 2.6, 0.6)
	h.crate(V(28.4, 5.9, 45.4), 2.2, 0.5)
	h.crate(V(44, 2.7, 45.4), 3, 0.1)
	h.barrel(V(47.5, 2.7, 45), 1.2)
	h.barrel(V(15, 2.7, 45), 1.2)
	h.lantern(V(59, 5, 38), 1.5)
	h.boat(CFrame.new(28, -1, 30.8) * CFrame.Angles(0, 0.16, 0.04), Hias.WOOD[2])
	for i = 0, 6 do
		if i ~= 2 then
			h.rock(-3 + i * 12, -1.2, 28.6 + rnd(0, 1), rnd(3.6, 5), ROCK)
		end
		h.rock(-4 + i * 13, 2, 58 + rnd(0, 3), rnd(11, 15), ROCK, 1.3)
	end
	h.mushroom(-2, 0.8, 28.4, 3.4, CYAN)
	h.mushroom(1.6, 0.6, 29.4, 2, CYAN)
	h.crystals(70, 0, 34, 8, { CYAN, VIOLET })
	h.lantern(V(-3.4, 3.6, 33.4), 1.4)
	h.rock(-3.4, 0, 33.4, 4.4, ROCK)

	-- BELAKANG PENJAGA: batu, kristal, danau, dan lorong biru terang
	for i = 0, 12 do
		local z = -33 + i * 5.5
		h.rock(-21.5 + rnd(-1, 1), -0.8, z, rnd(4, 6), ROCK)
		if i % 4 == 1 then
			h.crystals(-25, 0, z, rnd(5, 7), { if i % 8 == 1 then VIOLET else CYAN, CYAN, VIOLET })
		elseif i % 4 == 3 then
			h.mushroom(-22, 2, z, 3.4, VIOLET)
		end
		h.blade(V(-9.4, 2.4, z * 0.7), V(-9.8, 0.4 + (i % 3) * 0.5, z * 0.7 + 0.3), 0.6, 0.4, MOSS[i % 2 + 1])
	end
	for _, c in { { -60, -30, 12 }, { -66, 34, 13 }, { -84, 12, 9 }, { -80, -14, 8 } } do
		h.rock(c[1], -2, c[2], c[3], ROCK)
		h.crystals(c[1], 1.5, c[2], c[3], { if c[2] > 0 then VIOLET else CYAN, CYAN, VIOLET })
	end

	-- dinding gua mengelilingi danau; terbuka lebar di depan dan lorong kecil di belakang
	local CX = 30
	for i = 0, 35 do
		local a = i / 36 * math.pi * 2
		local front = math.abs((a + math.pi) % (math.pi * 2) - math.pi) -- 0 = tepat di depan
		local back = math.abs(a - math.pi)
		local x, z = CX + math.cos(a) * 134, math.sin(a) * 134
		if front > 0.42 and back > 0.12 then
			for row = 0, 3 do
				local lean = row * 5
				h.box(V(30, 38, 26) * rnd(0.9, 1.15), CFrame.new(x - math.cos(a) * lean, 6 + row * 31, z - math.sin(a) * lean) * CFrame.Angles(rnd(-0.2, 0.2), -a + rnd(-0.3, 0.3), rnd(-0.2, 0.2)), WALL[(i + row) % 3 + 1], M.Slate)
			end
		else -- ambang lengkung di atas bukaan
			local lift = if front <= 0.42 then 66 + (1 - (front / 0.42) ^ 2) * 26 else 44
			for row = 0, 2 do
				h.box(V(30, 34, 26), CFrame.new(x, lift + 14 + row * 28, z) * CFrame.Angles(rnd(-0.2, 0.2), -a, rnd(-0.2, 0.2)), WALL[(i + row) % 3 + 1], M.Slate)
			end
		end
		if i % 3 == 0 and front > 0.5 and back > 0.2 then
			h.crystals(CX + math.cos(a) * 112, 0, math.sin(a) * 112, rnd(14, 22), { if i % 6 == 0 then VIOLET else CYAN, CYAN, VIOLET })
			h.rock(CX + math.cos(a + 0.1) * 108, -2, math.sin(a + 0.1) * 108, rnd(12, 18), ROCK)
		end
	end
	-- langit-langit dan stalaktit
	for i = 0, 4 do
		for k = 0, 4 do
			h.box(V(64, 16, 64), CFrame.new(CX - 116 + i * 58, 132 + rnd(-4, 4), -116 + k * 58) * CFrame.Angles(rnd(-0.08, 0.08), rnd(0, 0.5), rnd(-0.08, 0.08)), WALL[(i + k) % 3 + 1], M.Slate)
		end
	end
	for i = 0, 43 do
		local a = i * 2.4
		local far = 62 + (i % 11) * 6.4
		local x, z = CX + math.cos(a) * far, math.sin(a) * far
		local long = rnd(16, 34)
		h.egg(V(long * 0.34, long, long * 0.34), CFrame.new(x, 126 - long * 0.36, z), WALL[i % 3 + 1])
		h.egg(V(long * 0.18, long * 0.9, long * 0.18), CFrame.new(x, 124 - long * 0.62, z), WALL[(i + 1) % 3 + 1])
		if i % 3 == 0 then
			h.egg(V(1.2, 3, 1.2), CFrame.new(x, 124 - long * 1.08, z), CYAN, M.Neon)
		end
	end
	-- lorong biru di belakang
	for i = 0, 2 do
		h.egg(V(4, 40 - i * 9, 46 - i * 10), CFrame.new(CX - 150 + i * 3, 12, 0), rgb(40 + i * 40, 150 + i * 40, 240), M.Neon).Transparency = 0.35 - i * 0.1
	end

	-- DEPAN: laut malam, bulan, menara karang, dan mercusuar jauh
	h.ball(34, V(470, 84, -54), rgb(236, 240, 255), M.Neon)
	for _, c in { { 454, 90, -48, 8 }, { 453, 78, -58, 6 }, { 454, 82, -45, 5 }, { 454, 92, -60, 4 } } do
		h.egg(V(2, c[4], c[4]), CFrame.new(c[1], c[2], c[3]), rgb(200, 206, 232), M.Neon)
	end
	for _, r in { { 176, -34, 14, 30 }, { 196, -18, 10, 18 }, { 210, 8, 8, 12 }, { 232, 46, 14, 22 } } do
		h.stack(r[1], r[2], r[3], r[4], WALL)
	end
	h.drum(9, 30, V(206, -2, 32), WALL[3], M.Slate)
	for i = 0, 7 do
		local a = i * math.pi / 4
		h.rock(206 + math.cos(a) * 16, -1, 32 + math.sin(a) * 16, rnd(7, 10), WALL)
	end
	h.lighthouse(CFrame.new(206, 2.6, 32), 1)
	for i = 0, 11 do
		local a = i / 12 * math.pi * 2
		h.haze(CX + math.cos(a) * 88, 3, math.sin(a) * 74, 40, HAZE)
	end
	-- plankton bercahaya melayang
	for i = 0, 39 do
		local a = i * 2.4
		local d = rnd(0.25, 0.55)
		h.ball(d, V(CX + math.cos(a) * rnd(44, 104), rnd(6, 60), math.sin(a) * rnd(32, 100)), GLOW, M.Neon)
	end
	h.done()
end
