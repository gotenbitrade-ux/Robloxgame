-- Semua peta permainan. Ukuran papan (5 jalur x 9 petak) sama di tiap peta, jadi aturan tidak berubah.
-- Menambah peta: tulis satu fungsi pembangun, lalu daftarkan di Peta.LIST paling bawah.
local Kit = require(script.Parent.Kit) :: any

local Peta = {}
local LANES, COLS = Kit.LANES, Kit.COLS
local part, solid, drum, ball, egg = Kit.part, Kit.solid, Kit.drum, Kit.ball, Kit.egg
local V = Vector3.new

local WOOD = { Color3.fromRGB(150, 104, 72), Color3.fromRGB(128, 88, 62) }
local AMBER = Color3.fromRGB(255, 176, 74)
local IRON = Color3.fromRGB(62, 66, 84)
local CREAM = Color3.fromRGB(242, 230, 206)
local CORAL = Color3.fromRGB(214, 92, 78)
local MIST = Color3.fromRGB(158, 140, 226)

---------------------------------------------------------------- bagian yang dipakai semua peta
-- petak yang bisa ditekan
local function board(world: Model, gap: number, colors: { Color3 }, material: Enum.Material)
	local tiles = Instance.new("Folder")
	tiles.Name = "Petak"
	tiles.Parent = world
	for lane = 1, LANES do
		for col = 1, COLS do
			local pos = Kit.at(lane, col)
			local tile = solid(tiles, V(Kit.CELL_X - math.min(gap, 0.3), 1, Kit.CELL_Z - gap), CFrame.new(pos.X, 0.5, pos.Z), colors[(lane + col) % 2 + 1], material)
			tile.Name = "Petak"
			tile:SetAttribute("Lane", lane)
			tile:SetAttribute("Col", col)
		end
	end
end

-- hiasan: ketukan menembusnya, dan benda kecil tidak berbayang supaya ringan
local function finish(group: Model, world: Model)
	for _, d in group:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanQuery = false
			d.CastShadow = math.max(d.Size.X, d.Size.Y, d.Size.Z) > 1.5 and d.Transparency < 0.3
		end
	end
	group.Parent = world
end

-- sinar mercusuar, diputar di layar pemain
local function lightBeam(world: Model, at: Vector3)
	local beam = Instance.new("Model")
	beam.Name = "Sinar"
	local hub = part(beam, V(0.2, 0.2, 0.2), CFrame.new(at), AMBER)
	hub.Transparency = 1
	hub.CanQuery = false
	beam.PrimaryPart = hub
	for _, s in { -1, 1 } do
		for _, wide in { 2.6, 5.2 } do
			local ray = part(beam, V(90, wide, wide), hub.CFrame * CFrame.new(s * 47, 0, 0), Color3.fromRGB(255, 226, 150), Enum.Material.Neon, Enum.PartType.Cylinder)
			ray.Transparency = if wide > 3 then 0.9 else 0.82
			ray.CastShadow = false
			ray.CanQuery = false
		end
	end
	beam.Parent = world
end

---------------------------------------------------------------- peta 1: teras karang saat senja
local function teras(world: Model)
	local rnd = Kit.random(23)
	local group = Instance.new("Model")
	group.Name = "Hiasan"
	local metal, wood, neon = Enum.Material.Metal, Enum.Material.Wood, Enum.Material.Neon
	local STONE = { Color3.fromRGB(104, 98, 114), Color3.fromRGB(84, 80, 98), Color3.fromRGB(124, 114, 122), Color3.fromRGB(70, 68, 88) }
	local LEAF = { Color3.fromRGB(78, 128, 62), Color3.fromRGB(54, 104, 62), Color3.fromRGB(112, 150, 70) }
	local BRASS, ROPE = Color3.fromRGB(214, 152, 56), Color3.fromRGB(190, 148, 84)
	local SAND, TEAL = Color3.fromRGB(214, 176, 134), Color3.fromRGB(88, 130, 122)
	local FOAM, HAZE = Color3.fromRGB(232, 236, 246), Color3.fromRGB(190, 172, 206)
	local RED = Color3.fromRGB(190, 62, 52)
	local halfZ = LANES * Kit.CELL_Z / 2
	local endX = (COLS - 0.5) * Kit.CELL_X

	-- bongkah batu bersudut dari dua balok yang saling menembus
	local function boulder(x: number, y: number, z: number, size: number, tall: number?)
		local color = STONE[math.floor(rnd(1, 4.99))]
		for i = 1, 2 do
			part(group, V(size * rnd(0.85, 1.2), size * (tall or 0.9) * rnd(0.85, 1.1), size * rnd(0.85, 1.2)),
				CFrame.new(x, y, z) * CFrame.Angles(rnd(-0.35, 0.35), rnd(0, 1.5) + i * 0.8, rnd(-0.35, 0.35)), color, Enum.Material.Slate)
		end
	end
	-- semak berdaun lebar
	local function bush(x: number, y: number, z: number, size: number)
		local turn = rnd(0, 6)
		for i = 0, 7 do
			local a = turn + i * math.pi / 4
			local far, up = size * rnd(0.8, 1.15), size * (if i % 2 == 0 then rnd(0.75, 1) else rnd(0.3, 0.5))
			local cf, len = Kit.span(V(x, y, z), V(x + math.cos(a) * far, y + up, z + math.sin(a) * far))
			egg(group, V(len * 1.1, size * 0.1, size * 0.36), cf, LEAF[i % 3 + 1])
		end
	end
	-- kabut lembut: partikel asap yang melayang pelan
	local function haze(x: number, y: number, z: number, size: number)
		local p = part(group, V(size, 4, size), CFrame.new(x, y, z), HAZE)
		p.Name = "Kabut"
		p.Transparency = 1
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/smoke_main.dds"
		e.Color = ColorSequence.new(HAZE)
		e.Size = NumberSequence.new(size * 0.8, size * 1.1)
		e.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.8),
			NumberSequenceKeypoint.new(0.7, 0.8), NumberSequenceKeypoint.new(1, 1),
		})
		e.Lifetime = NumberRange.new(12, 16)
		e.Rate = 0.35
		e.Speed = NumberRange.new(0.4, 1.2)
		e.RotSpeed = NumberRange.new(-4, 4)
		e.LightInfluence = 0.6
		e.Parent = p
	end
	-- buih: beberapa pulau tipis yang bertumpuk tidak rata
	local function foam(x: number, z: number, w: number, d: number)
		for _ = 1, 2 do
			egg(group, V(w * rnd(0.6, 1), 0.3, d * rnd(0.6, 1)), CFrame.new(x + rnd(-0.16, 0.16) * w, -2, z + rnd(-0.16, 0.16) * d) * CFrame.Angles(0, rnd(-0.5, 0.5), 0), FOAM).Transparency = 0.68
		end
	end
	-- menara karang runcing di laut
	local function stack(x: number, z: number, size: number, high: number)
		for i = 0, 3 do
			local k = 1 - i * 0.23
			part(group, V(size * k * rnd(0.85, 1.1), high * 0.42, size * k * rnd(0.85, 1.1)),
				CFrame.new(x + rnd(-1, 1) * size * 0.08, -4 + high * (0.14 + i * 0.25), z + rnd(-1, 1) * size * 0.08) * CFrame.Angles(rnd(-0.12, 0.12), rnd(0, 1.5), rnd(-0.12, 0.12)),
				STONE[i % 2 * 2 + 2], Enum.Material.Slate)
		end
		boulder(x + size * 0.7, -2, z + size * 0.4, size * 0.6)
		foam(x, z, size * 2.3, size * 2)
	end
	local function lantern(at: Vector3)
		drum(group, 0.35, 2, at - V(0, 1.3, 0), BRASS, metal)
		Kit.glow(ball(group, 1.5, at, AMBER, neon), 18, 1, AMBER)
		for i = 0, 3 do
			local a = i * math.pi / 2 + math.pi / 4
			drum(group, 2.4, 0.2, at + V(math.cos(a) * 0.8, 0, math.sin(a) * 0.8), BRASS, metal)
		end
		drum(group, 0.35, 2.2, at + V(0, 1.3, 0), BRASS, metal)
		egg(group, V(1.6, 1, 1.6), CFrame.new(at + V(0, 1.6, 0)), BRASS, metal)
	end

	-- lantai teras: petak pasir dan batu toska tanpa celah
	board(world, 0.15, { SAND, TEAL }, Enum.Material.Sandstone)
	solid(world, V(COLS * Kit.CELL_X + 4, 5, LANES * Kit.CELL_Z + 5), CFrame.new((COLS - 1) * Kit.CELL_X / 2, -1.75, 0), Color3.fromRGB(178, 142, 110), Enum.Material.Sandstone)
	for _, s in { -1, 1 } do -- tepi pasir tidak rata
		for i = 0, 11 do
			egg(group, V(rnd(8, 11), 1.5, rnd(4, 7)), CFrame.new(-1 + i * 6.2, 0.35, s * (halfZ + 1.8)), SAND, Enum.Material.Sand)
		end
	end

	-- KANAN dan KIRI: karang bertingkat turun ke laut, diselingi semak
	for _, s in { -1, 1 } do
		for i = 0, 14 do
			local x = -5 + i * 5.6
			boulder(x + rnd(-1, 1), 0.6, s * (halfZ + 5 + rnd(-0.6, 0.8)), rnd(3.4, 5.2))
			boulder(x + rnd(-2, 2), -0.8, s * (halfZ + 9.5 + rnd(-1, 1)), rnd(5, 7.5))
			if i % 2 == 0 then
				boulder(x + rnd(-2, 2), -2.4, s * (halfZ + 14.5 + rnd(-1, 2)), rnd(5, 8))
				foam(x, s * (halfZ + 18), rnd(10, 14), rnd(5, 8))
			end
			if i % 3 ~= 2 then
				bush(x + 2.6, 1.6, s * (halfZ + 3.6 + rnd(-0.4, 0.8)), rnd(2.6, 3.8))
			end
			if i % 3 == 1 then
				bush(x, 2.4, s * (halfZ + 8.5), rnd(3.2, 4.4))
			end
		end
	end

	-- BELAKANG PENJAGA: dinding batu dengan lima terompet kabut, lalu halaman karang
	solid(world, V(16, 2, 61), CFrame.new(-12.5, -0.5, 0), Color3.fromRGB(120, 108, 112), Enum.Material.Slate)
	for i = 0, 11 do
		part(group, V(3.6, rnd(2, 2.6), 4.2), CFrame.new(-6.9 + rnd(-0.2, 0.2), 1.1, -23 + i * 4.2) * CFrame.Angles(0, rnd(-0.08, 0.08), 0), STONE[i % 3 + 1], Enum.Material.Slate)
	end
	for lane = 1, LANES do
		local z = Kit.at(lane, 1).Z
		part(group, V(2.8, 1.8, 3.4), CFrame.new(-6.9, 3, z), WOOD[2], wood)
		for _, e in { -1, 1 } do
			part(group, V(3, 0.5, 0.5), CFrame.new(-6.9, 3.8, z + 1.5 * e), BRASS, metal)
			part(group, V(0.3, 0.8, 0.8), CFrame.new(-5.4, 3, z + 0.9 * e), BRASS, metal, Enum.PartType.Cylinder)
		end
		local horn = CFrame.new(-7, 4.9, z) * CFrame.Angles(0, 0, 0.5)
		part(group, V(0.9, 2.2, 2.2), horn * CFrame.new(-1.5, 0, 0), BRASS, metal, Enum.PartType.Cylinder)
		for i, d in { 1.5, 1.5, 1.9, 2.5, 3.2 } do
			part(group, V(0.62, d, d), horn * CFrame.new(-1.4 + i * 0.6, 0, 0), BRASS, metal, Enum.PartType.Cylinder)
		end
		part(group, V(0.3, 3.5, 3.5), horn * CFrame.new(1.95, 0, 0), AMBER, metal, Enum.PartType.Cylinder)
		part(group, V(0.1, 2.7, 2.7), horn * CFrame.new(2.12, 0, 0), Color3.fromRGB(110, 70, 30), metal, Enum.PartType.Cylinder)
	end
	for i = 0, 15 do
		local z = -36 + i * 4.8
		boulder(-22 + rnd(-1, 1), -0.6, z, rnd(4, 6))
		boulder(-27.5 + rnd(-1.5, 1.5), -2.2, z + rnd(-2, 2), rnd(5, 8))
		if i % 2 == 0 then
			bush(-20.5, 1, z + 2, rnd(2.6, 3.6))
			foam(-33, z, 9, 11)
		end
	end
	for _, p in { V(-10.5, 0.5, -13), V(-10.5, 0.5, 14), V(-16, 0.5, 4), V(-17, 0.5, -20) } do
		bush(p.X, p.Y, p.Z, rnd(2, 2.8))
	end
	for _, z in { -21, 21 } do -- tiang lentera halaman
		drum(group, 8, 0.8, V(-12, 4.5, z), WOOD[2], wood)
		Kit.beam(group, V(-12, 8, z), V(-9, 8, z), 0.5, WOOD[2], wood)
		drum(group, 1, 0.15, V(-9.3, 7.4, z), IRON, metal)
		lantern(V(-9.3, 5.2, z))
	end

	-- KIRI JAUH: mercusuar merah putih di pulau karang
	local tx, tz, y = 62, -56, 5
	drum(group, 12, 20, V(tx, -1.4, tz), STONE[2], Enum.Material.Slate)
	for i = 0, 15 do
		local a = i * math.pi / 8
		boulder(tx + math.cos(a) * 11, rnd(0, 2), tz + math.sin(a) * 11, rnd(6, 8.5), 1.2)
		boulder(tx + math.cos(a + 0.2) * 16.5, -1.8, tz + math.sin(a + 0.2) * 16.5, rnd(5, 8))
		if i % 2 == 0 then
			bush(tx + math.cos(a) * 8.4, 4.6, tz + math.sin(a) * 8.4, rnd(2.4, 3.4))
			foam(tx + math.cos(a) * 20, tz + math.sin(a) * 20, 13, 9)
		end
	end
	local tower = Instance.new("Model")
	tower.Name = "Mercusuar"
	drum(tower, 1.4, 12, V(tx, y, tz), Color3.fromRGB(150, 140, 142), Enum.Material.Slate)
	for i = 0, 4 do
		drum(tower, 5.2, 9.6 - i * 0.85, V(tx, y + 3 + i * 5.2, tz), if i % 2 == 0 then RED else CREAM)
	end
	local top = y + 26.4
	drum(tower, 0.9, 8.6, V(tx, top + 0.4, tz), IRON, metal)
	local lamp = drum(tower, 3.6, 4, V(tx, top + 2.7, tz), AMBER, neon)
	lamp.Name = "Lampu"
	Kit.glow(lamp, 40, 1.2, AMBER)
	for i = 0, 7 do
		local a, b = i * math.pi / 4, (i + 1) * math.pi / 4
		local p, q = V(tx + math.cos(a) * 4, top + 2, tz + math.sin(a) * 4), V(tx + math.cos(b) * 4, top + 2, tz + math.sin(b) * 4)
		drum(tower, 1.6, 0.22, p - V(0, 0.8, 0), IRON, metal)
		Kit.beam(tower, p, q, 0.24, IRON, metal)
		drum(tower, 3.6, 0.35, V(tx + math.cos(a) * 2.2, top + 2.7, tz + math.sin(a) * 2.2), RED)
	end
	drum(tower, 0.6, 5.6, V(tx, top + 4.8, tz), IRON, metal)
	egg(tower, V(5, 4, 5), CFrame.new(tx, top + 5, tz), RED)
	ball(tower, 1, V(tx, top + 7.4, tz), IRON, metal)
	part(tower, V(1, 4, 2.6), CFrame.new(tx - 4.5, y + 2.6, tz + 1) * CFrame.Angles(0, 0.2, 0), WOOD[2], wood)
	for i = 1, 3 do
		local a = 1.9 + i * 0.75
		part(tower, V(0.6, 2, 1.3), CFrame.new(tx, y + 2 + i * 6.4, tz) * CFrame.Angles(0, a, 0) * CFrame.new(4.6 - i * 0.5, 0, 0), AMBER, neon)
	end
	tower.Parent = world
	lightBeam(world, V(tx, top + 2.7, tz))

	-- KANAN JAUH: dermaga kayu dengan lentera gantung dan perahu
	for i = 0, 9 do
		part(group, V(2.5, 0.6, 10), CFrame.new(48 + i * 2.7, 2.2 + rnd(-0.08, 0.08), 45) * CFrame.Angles(0, rnd(-0.04, 0.04), 0), WOOD[i % 2 + 1], Enum.Material.WoodPlanks)
	end
	for i = 0, 5 do
		part(group, V(8, 0.6, 2.5), CFrame.new(70, 1.4, 51.5 + i * 2.7), WOOD[i % 2 + 1], Enum.Material.WoodPlanks)
	end
	for i = 0, 3 do
		for _, z in { 40.6, 49.4 } do
			drum(group, 10, 1.5, V(48 + i * 8, -0.6, z), WOOD[2], wood)
			if i < 3 then
				Kit.beam(group, V(48 + i * 8, 3.8, z), V(52 + i * 8, 3, z), 0.32, ROPE)
				Kit.beam(group, V(52 + i * 8, 3, z), V(56 + i * 8, 3.8, z), 0.32, ROPE)
			end
		end
	end
	for _, z in { 58, 66 } do
		for _, x in { 66.5, 73.5 } do
			drum(group, 9, 1.4, V(x, -1, z), WOOD[2], wood)
		end
	end
	part(group, V(1.7, 15, 1.7), CFrame.new(56, 8, 41), WOOD[2], wood)
	part(group, V(9, 1.3, 1.3), CFrame.new(53, 14.6, 41), WOOD[1], wood)
	Kit.beam(group, V(55.6, 10.6, 41), V(52, 14.2, 41), 0.8, WOOD[2], wood)
	drum(group, 1.8, 0.2, V(49.8, 13.2, 41), IRON, metal)
	lantern(V(49.8, 10.4, 41))
	local boat = CFrame.new(60, -1.2, 59) * CFrame.Angles(0, 0.5, 0.04)
	part(group, V(9, 0.6, 3.4), boat, WOOD[1], wood)
	for _, e in { -1, 1 } do
		part(group, V(9.4, 1.8, 0.4), boat * CFrame.new(0, 0.9, 1.8 * e) * CFrame.Angles(0.25 * e, 0, 0), RED, wood)
		part(group, V(0.4, 1.8, 3.6), boat * CFrame.new(4.6 * e, 0.9, 0), WOOD[2], wood)
	end
	for _, p in { V(66, 2.5, 43), V(68.4, 2.5, 43.6) } do
		drum(group, 2.6, 2, p + V(0, 1.3, 0), WOOD[1], wood)
		drum(group, 0.25, 2.15, p + V(0, 0.7, 0), IRON, metal)
		drum(group, 0.25, 2.15, p + V(0, 1.9, 0), IRON, metal)
	end

	-- DEPAN: bibir karang tempat musuh naik dari ombak
	for lane = 1, LANES do
		local z = Kit.at(lane, 1).Z
		foam(endX + 8, z, rnd(11, 15), 11)
		for _ = 1, 9 do -- pecahan ombak
			local size = rnd(1.2, 3.4)
			egg(group, V(size, size * 0.6, size * 1.5), CFrame.new(endX + rnd(3, 9), rnd(-2, -1.1), z + rnd(-4.5, 4.5)), FOAM).Transparency = rnd(0.15, 0.4)
		end
	end
	for _, s in { -1, 1 } do
		boulder(endX + 3, 0.4, s * (halfZ + 2.5), 6)
		boulder(endX + 8, -1.6, s * (halfZ + 6), 7)
		bush(endX + 1, 2.4, s * (halfZ + 4), 3.4)
	end

	-- laut di segala arah: menara karang, batu lepas, dan kabut
	for _, k in {
		{ 150, 44, 20, 38 }, { 178, 74, 26, 52 }, { 140, 92, 15, 24 }, { 196, 24, 14, 22 }, { 188, -58, 18, 30 }, { 146, -104, 22, 36 },
		{ 60, -130, 24, 34 }, { 4, -112, 16, 24 }, { -58, -88, 20, 30 }, { -96, -30, 17, 24 }, { -102, 34, 22, 34 }, { -52, 92, 18, 28 },
		{ 14, 118, 24, 36 }, { 70, 128, 16, 24 },
	} do
		stack(k[1], k[2], k[3], k[4])
	end
	for i = 0, 11 do
		local a = i / 12 * math.pi * 2 + 0.2
		local x, z = 34 + math.cos(a) * rnd(92, 118), math.sin(a) * rnd(70, 92)
		local size = rnd(4, 8)
		boulder(x, -2, z, size)
		foam(x, z, size * 2.4, size * 2)
	end
	for i = 0, 25 do
		local a = i / 26 * math.pi * 2
		local far = if i % 2 == 0 then 1 else 1.5
		haze(34 + math.cos(a) * 104 * far, rnd(2, 6), math.sin(a) * 84 * far, rnd(30, 48))
	end
	finish(group, world)
end

---------------------------------------------------------------- peta 2: dermaga kayu
-- hiasan di segala arah supaya peta enak dilihat dari kamera mana pun
local function pierDecor(world: Model, halfZ: number, top: number)
	local rnd = Kit.random(11)
	local group = Instance.new("Model")
	group.Name = "Hiasan"
	local ROCK = { Color3.fromRGB(98, 96, 116), Color3.fromRGB(80, 78, 98), Color3.fromRGB(122, 118, 138) }
	local LEAF = { Color3.fromRGB(58, 122, 78), Color3.fromRGB(84, 150, 86) }
	local BRASS, ROPE = Color3.fromRGB(205, 145, 52), Color3.fromRGB(190, 148, 84)
	local metal, wood, slate, neon = Enum.Material.Metal, Enum.Material.Wood, Enum.Material.Slate, Enum.Material.Neon

	local function beam(a: Vector3, c: Vector3, thick: number, color: Color3, material: Enum.Material?)
		Kit.beam(group, a, c, thick, color, material)
	end
	local function rock(x: number, y: number, z: number, size: number)
		part(group, V(size * rnd(0.8, 1.3), size * rnd(0.7, 1.4), size * rnd(0.8, 1.3)), CFrame.new(x, y, z) * CFrame.Angles(rnd(-0.4, 0.4), rnd(0, 3), rnd(-0.4, 0.4)), ROCK[math.floor(rnd(1, 3.99))], slate)
	end
	local function lamp(x: number, z: number)
		drum(group, 7, 0.6, V(x, 3.5, z), IRON, metal)
		drum(group, 0.3, 2, V(x, 7, z), BRASS, metal)
		local light = Instance.new("PointLight")
		light.Color = AMBER
		light.Range = 14
		light.Brightness = 0.6
		light.Parent = ball(group, 1.6, V(x, 7.9, z), AMBER, neon)
		drum(group, 0.4, 2.2, V(x, 8.9, z), BRASS, metal)
	end

	-- tepi dermaga: tiang, tali, dan lentera di kedua sisi
	for _, s in { -1, 1 } do
		local z = s * (halfZ + 0.6)
		part(group, V(COLS * Kit.CELL_X, 1.2, 1), CFrame.new((COLS - 1) * Kit.CELL_X / 2, 0.4, z), WOOD[2], wood)
		for i = 0, 6 do
			local x = -3 + i * 12
			drum(group, 9, 1.2, V(x, -1.6, z), WOOD[2], wood)
			drum(group, 0.4, 1.5, V(x, 3, z), WOOD[1], wood)
			if i < 6 then
				beam(V(x, 2.4, z), V(x + 6, 1.5, z), 0.3, ROPE)
				beam(V(x + 6, 1.5, z), V(x + 12, 2.4, z), 0.3, ROPE)
			end
		end
		for _, x in { -6, 21, 45, 71 } do
			lamp(x, z + s * 1.4)
		end
	end
	-- terompet kabut di pangkal tiap jalur (hiasan)
	for lane = 1, LANES do
		local z = Kit.at(lane, 1).Z
		part(group, V(2, 1.4, 2), CFrame.new(-6, 1.2, z), WOOD[2], wood)
		part(group, V(2.6, 1, 1), CFrame.new(-5.4, 2.7, z) * CFrame.Angles(0, 0, 0.25), BRASS, metal, Enum.PartType.Cylinder)
		part(group, V(0.6, 1.8, 1.8), CFrame.new(-4.1, 3.05, z) * CFrame.Angles(0, 0, 0.25), BRASS, metal, Enum.PartType.Cylinder)
		part(group, V(0.4, 2.5, 2.5), CFrame.new(-3.7, 3.15, z) * CFrame.Angles(0, 0, 0.25), AMBER, metal, Enum.PartType.Cylinder)
	end

	-- mercusuar: pintu, jendela di sekeliling, dan pagar balkon
	part(group, V(0.6, 4.4, 2.8), CFrame.new(-8.5, 2.7, 0), WOOD[2], wood)
	ball(group, 0.4, V(-8.1, 2.7, 0.9), BRASS, metal)
	for i = 1, 4 do
		local a = i * 1.7
		local r = 4.5 - i * 0.45
		part(group, V(0.5, 1.9, 1.3), CFrame.new(-13, i * 5 + 3, 0) * CFrame.Angles(0, a, 0) * CFrame.new(r, 0, 0), AMBER, neon)
		part(group, V(0.7, 0.35, 1.8), CFrame.new(-13, i * 5 + 1.9, 0) * CFrame.Angles(0, a, 0) * CFrame.new(r, 0, 0), IRON, metal)
	end
	for i = 0, 11 do
		local a, b = i * math.pi / 6, (i + 1) * math.pi / 6
		local p, q = V(-13 + math.cos(a) * 3.8, top + 2, math.sin(a) * 3.8), V(-13 + math.cos(b) * 3.8, top + 2, math.sin(b) * 3.8)
		drum(group, 1.6, 0.2, p - V(0, 0.8, 0), IRON, metal)
		beam(p, q, 0.22, IRON, metal)
	end

	-- pulau: batu, semak, dan rumah penjaga
	for i = 1, 26 do
		local z = -31 + i * 2.35
		rock(-20.5 + rnd(-1, 1), -1 + rnd(-0.6, 0.8), z, rnd(3, 5.5))
	end
	for _, z in { -30, 30 } do
		for x = -19, -5, 3 do
			rock(x, -1, z + rnd(-1, 1), rnd(3, 4.5))
		end
	end
	for _, spot in { V(-17, 0.6, 14), V(-16, 0.6, -13), V(-9, 0.6, 27), V(-17, 0.6, -26), V(-8, 0.6, -27), V(-17, 0.6, 25) } do
		for i = 0, 6 do
			local a = i * math.pi * 2 / 7 + rnd(0, 0.5)
			local far = rnd(1.4, 2.4)
			beam(spot, spot + V(math.cos(a) * far, rnd(1.6, 3), math.sin(a) * far), 0.5, LEAF[i % 2 + 1])
		end
	end
	part(group, V(6, 4, 7), CFrame.new(-14, 2.5, 20), CREAM, Enum.Material.Brick)
	for _, s in { -1, 1 } do
		part(group, V(4.6, 0.5, 8), CFrame.new(-14 + 1.7 * s, 5.5, 20) * CFrame.Angles(0, 0, -0.75 * s), CORAL, wood)
	end
	part(group, V(0.3, 2.6, 1.6), CFrame.new(-10.95, 1.9, 21), WOOD[2], wood)
	part(group, V(0.3, 1.3, 1.3), CFrame.new(-10.95, 2.9, 18.4), AMBER, neon)

	-- tong, peti, dan gulungan tali
	for _, p in { V(-8, 0.5, 11), V(-9.6, 0.5, 12.4), V(-8, 0.5, -12) } do
		drum(group, 2.6, 2, p + V(0, 1.3, 0), WOOD[1], wood)
		drum(group, 0.25, 2.15, p + V(0, 0.7, 0), IRON, metal)
		drum(group, 0.25, 2.15, p + V(0, 1.9, 0), IRON, metal)
	end
	for i, p in { V(-9, 1.6, -15), V(-11.4, 1.6, -15.4), V(-10, 3.7, -15.2) } do
		part(group, V(2.1, 2.1, 2.1), CFrame.new(p) * CFrame.Angles(0, i * 0.3, 0), WOOD[i % 2 + 1], Enum.Material.WoodPlanks)
	end
	for i = 0, 2 do
		drum(group, 0.35, 2.4 - i * 0.4, V(-8, 0.7 + i * 0.35, 16), ROPE)
	end

	-- perahu kecil di kedua sisi
	for _, s in { -1, 1 } do
		local at = CFrame.new(14 + 22 * s, -1.4, s * (halfZ + 9)) * CFrame.Angles(0, 0.25 * s, 0.04)
		part(group, V(9, 0.6, 3.4), at, WOOD[1], wood)
		for _, e in { -1, 1 } do
			part(group, V(9.4, 1.8, 0.4), at * CFrame.new(0, 0.9, 1.8 * e) * CFrame.Angles(0.25 * e, 0, 0), if s == 1 then CORAL else Color3.fromRGB(58, 118, 132), wood)
			part(group, V(0.4, 1.8, 3.6), at * CFrame.new(4.6 * e, 0.9, 0), WOOD[2], wood)
		end
		part(group, V(1.2, 0.3, 3.2), at * CFrame.new(-1, 1.2, 0), WOOD[2], wood)
	end

	-- bangkai kapal di belakang tempat musuh muncul
	for i = 0, 5 do
		local x = 92 + i * 3.4
		local h = 13 - math.abs(i - 2) * 2
		for _, s in { -1, 1 } do
			beam(V(x, -3, 2 * s), V(x + 1, h * 0.45, 8 * s), 1.1, WOOD[2], wood)
			beam(V(x + 1, h * 0.45, 8 * s), V(x + 1.6, h, 6.4 * s), 0.9, WOOD[2], wood)
		end
	end
	beam(V(88, -1.5, 0), V(114, 0, 0), 1.6, WOOD[2], wood)
	beam(V(99, -2, 0), V(103, 24, -3), 1.2, WOOD[1], wood)
	beam(V(101.6, 17, -9), V(102.4, 18.4, 5), 0.7, WOOD[1], wood)
	for i = 0, 3 do -- layar sobek
		part(group, V(0.25, 7 - i * 1.3, 2.9), CFrame.new(102.4, 14 - 0.2 * i + i * 0.65, -7.4 + i * 3.1) * CFrame.Angles(0, 0, 0.1), if i % 2 == 0 then CORAL else CREAM, Enum.Material.Fabric)
	end

	-- batu laut di sekeliling peta
	for i = 0, 27 do
		local a = i / 28 * math.pi * 2
		local far = rnd(1, 1.6)
		local x, z = 32 + math.cos(a) * 88 * far, math.sin(a) * 66 * far
		if math.abs(z) > 34 or x > 116 or x < -40 then
			local size = rnd(5, 13)
			rock(x, -2, z, size)
			rock(x + size * 0.7, -3, z + rnd(-4, 4), size * 0.6)
			drum(group, 0.15, size * 2.4, V(x, -1.95, z), Color3.fromRGB(226, 238, 240)).Transparency = 0.6
		end
	end
	finish(group, world)
	lightBeam(world, V(-13, top + 2.5, 0))
end

-- dermaga, mercusuar, dan petak yang bisa ditekan
local function dermaga(world: Model)
	board(world, 1.2, WOOD, Enum.Material.WoodPlanks)
	local halfZ = LANES * Kit.CELL_Z / 2
	for lane = 1, LANES do
		-- jalur kabut tempat makhluk muncul
		local edge = Kit.at(lane, COLS + 1.2)
		local mist = part(world, V(8, 0.6, 6), CFrame.new(edge.X, 0.3, edge.Z), MIST, Enum.Material.Neon)
		mist.Transparency = 0.45
		-- tiang dan lentera di ujung jalur
		for _, col in { 0.4, COLS + 0.6 } do
			local p = Kit.at(lane, col)
			drum(world, 7, 1.1, V(p.X, -2.6, p.Z + Kit.CELL_Z / 2), WOOD[2], Enum.Material.Wood)
		end
	end
	-- balok bawah supaya sela antar jalur tidak bolong
	solid(world, V(COLS * Kit.CELL_X, 0.6, LANES * Kit.CELL_Z), CFrame.new((COLS - 1) * Kit.CELL_X / 2, 0, 0), Color3.fromRGB(78, 56, 50), Enum.Material.Wood)

	-- pulau mercusuar
	solid(world, V(16, 2, LANES * Kit.CELL_Z + 16), CFrame.new(-12, -0.5, 0), Color3.fromRGB(98, 96, 116), Enum.Material.Slate)
	local tower = Instance.new("Model")
	tower.Name = "Mercusuar"
	tower.Parent = world
	local y = 0.5
	for i = 0, 4 do
		local ring = drum(tower, 5, 9 - i * 0.9, V(-13, y + 2.5, 0), if i % 2 == 0 then CREAM else Color3.fromRGB(58, 118, 132))
		ring.CanCollide = true
		y += 5
	end
	drum(tower, 0.8, 8, V(-13, y + 0.4, 0), IRON, Enum.Material.Metal)
	local lamp = drum(tower, 3.4, 4, V(-13, y + 2.5, 0), AMBER, Enum.Material.Neon)
	lamp.Name = "Lampu"
	local glow = Instance.new("PointLight")
	glow.Color = AMBER
	glow.Range = 28
	glow.Brightness = 0.7
	glow.Parent = lamp
	drum(tower, 1.2, 5.6, V(-13, y + 4.8, 0), CORAL)
	ball(tower, 1.6, V(-13, y + 5.8, 0), IRON, Enum.Material.Metal)

	-- pagar batu
	for i = -3, 3 do
		solid(world, V(1.6, 1.6, 2.6), CFrame.new(-19, 1.2, i * (halfZ / 3.4)), Color3.fromRGB(122, 118, 138), Enum.Material.Slate)
	end
	pierDecor(world, halfZ, y)
end


---------------------------------------------------------------- daftar peta
-- tower: posisi mercusuar (x, z). light, air, water, clouds: suasana, dipasang oleh server.
Peta.LIST = {
	Teras = {
		name = "Teras Karang", build = teras, tower = { 62, -56 },
		light = {
			ClockTime = 6.75, Brightness = 2.3, ExposureCompensation = 0.1,
			Ambient = Color3.fromRGB(134, 116, 146), OutdoorAmbient = Color3.fromRGB(146, 126, 158),
			ColorShift_Top = Color3.fromRGB(255, 176, 112), FogColor = Color3.fromRGB(150, 126, 162),
		},
		air = {
			Density = 0.32, Offset = 0.1, Glare = 0.6, Haze = 1.8,
			Color = Color3.fromRGB(214, 160, 158), Decay = Color3.fromRGB(104, 84, 140),
		},
		water = Color3.fromRGB(44, 74, 116),
		clouds = { Cover = 0.62, Density = 0.55, Color = Color3.fromRGB(190, 150, 186) },
	},
	Dermaga = {
		name = "Dermaga Kayu", build = dermaga, tower = { -13, 0 },
		light = {
			ClockTime = 16.8, Brightness = 2.2, Ambient = Color3.fromRGB(143, 135, 168), OutdoorAmbient = Color3.fromRGB(153, 145, 179),
			FogColor = Color3.fromRGB(128, 115, 153),
		},
	},
} :: { [string]: any }

function Peta.build(id: string): Model
	local world = Instance.new("Model")
	world.Name = "Dunia"
	world:SetAttribute("Peta", id) -- dibaca klien untuk kamera
	Peta.LIST[id].build(world)
	return world
end

return Peta
