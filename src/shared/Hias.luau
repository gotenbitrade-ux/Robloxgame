-- Perkakas hiasan yang dipakai semua peta: batu, dermaga, mercusuar, karang, es, cuaca.
local Kit = require(script.Parent.Kit) :: any

local Hias = {}
local part, solid, drum, ball, egg, stick = Kit.part, Kit.solid, Kit.drum, Kit.ball, Kit.egg, Kit.beam
local V = Vector3.new
local M = Enum.Material
local rgb = Color3.fromRGB
local LANES, COLS = Kit.LANES, Kit.COLS

Hias.WOOD = { rgb(150, 104, 72), rgb(128, 88, 62), rgb(98, 66, 50) }
Hias.AMBER, Hias.BRASS, Hias.IRON = rgb(255, 176, 74), rgb(214, 152, 56), rgb(62, 66, 84)
Hias.SNOW, Hias.ROPE, Hias.FOAM = rgb(236, 242, 252), rgb(190, 148, 84), rgb(232, 240, 246)
Hias.RED, Hias.CREAM = rgb(190, 62, 52), rgb(242, 230, 206)

-- petak yang bisa ditekan; warna dan bahan berselang-seling
function Hias.board(world: Model, gap: number, colors: { Color3 }, materials: { Enum.Material })
	local tiles = Instance.new("Folder")
	tiles.Name = "Petak"
	tiles.Parent = world
	for lane = 1, LANES do
		for col = 1, COLS do
			local pos = Kit.at(lane, col)
			local i = (lane + col) % 2 + 1
			local tile = solid(tiles, V(Kit.CELL_X - math.min(gap, 0.3), 1, Kit.CELL_Z - gap), CFrame.new(pos.X, 0.5, pos.Z), colors[i], materials[i] or materials[1])
			tile.Name = "Petak"
			tile:SetAttribute("Lane", lane)
			tile:SetAttribute("Col", col)
		end
	end
end

-- hiasan: ketukan menembusnya, dan benda kecil tidak berbayang supaya ringan
function Hias.finish(group: Model, world: Model)
	for _, d in group:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanQuery = false
			d.CastShadow = math.max(d.Size.X, d.Size.Y, d.Size.Z) > 1.5 and d.Transparency < 0.3
		end
	end
	group.Parent = world
end

-- sinar mercusuar, diputar di layar pemain
function Hias.lightBeam(world: Model, at: Vector3)
	local model = Instance.new("Model")
	model.Name = "Sinar"
	local hub = part(model, V(0.2, 0.2, 0.2), CFrame.new(at), Hias.AMBER)
	hub.Transparency = 1
	hub.CanQuery = false
	model.PrimaryPart = hub
	for _, s in { -1, 1 } do
		for _, wide in { 2.6, 5.2 } do
			local ray = part(model, V(90, wide, wide), hub.CFrame * CFrame.new(s * 47, 0, 0), rgb(255, 226, 150), M.Neon, Enum.PartType.Cylinder)
			ray.Transparency = if wide > 3 then 0.9 else 0.82
			ray.CastShadow = false
			ray.CanQuery = false
		end
	end
	model.Parent = world
end

-- kumpulan alat untuk satu peta. snowy = benda di luar ruangan diberi topi salju
function Hias.new(world: Model, seed: number, snowy: boolean?)
	local rnd = Kit.random(seed)
	local group = Instance.new("Model")
	group.Name = "Hiasan"
	local h = { rnd = rnd, group = group }

	function h.box(size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?): Part
		return part(group, size, cf, color, material)
	end
	function h.egg(size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?): Part
		return egg(group, size, cf, color, material)
	end
	function h.drum(tall: number, d: number, pos: Vector3, color: Color3, material: Enum.Material?): Part
		return drum(group, tall, d, pos, color, material)
	end
	function h.ball(d: number, pos: Vector3, color: Color3, material: Enum.Material?): Part
		return ball(group, d, pos, color, material)
	end
	function h.stick(a: Vector3, c: Vector3, thick: number, color: Color3, material: Enum.Material?): Part
		return stick(group, a, c, thick, color, material)
	end
	-- pita pipih dari a ke c
	function h.blade(a: Vector3, c: Vector3, wide: number, thin: number, color: Color3)
		local cf, len = Kit.span(a, c)
		egg(group, V(len * 1.1, thin, wide), cf, color)
	end
	function h.snow(x: number, y: number, z: number, w: number, tall: number, d: number)
		egg(group, V(w, tall, d), CFrame.new(x, y, z) * CFrame.Angles(0, if math.abs(w - d) < 0.8 then rnd(0, 1) else 0, 0), Hias.SNOW, M.Snow)
	end

	-- lantai di bawah papan dan halaman di belakang penjaga (tempat pemain berjalan)
	function h.ground(color: Color3, material: Enum.Material, yard: Color3, yardMaterial: Enum.Material)
		solid(world, V(COLS * Kit.CELL_X + 4, 5, LANES * Kit.CELL_Z + 5), CFrame.new((COLS - 1) * Kit.CELL_X / 2, -1.75, 0), color, material)
		solid(world, V(16, 2, 61), CFrame.new(-12.5, -0.5, 0), yard, yardMaterial)
	end
	-- bibir batu di kedua sisi papan
	function h.kerb(colors: { Color3 }, material: Enum.Material)
		for _, s in { -1, 1 } do
			for i = 0, 13 do
				part(group, V(5.1, rnd(1.5, 1.9), 1.9), CFrame.new(-1.5 + i * 5.3, 0.6, s * 23.7) * CFrame.Angles(0, rnd(-0.05, 0.05), 0), colors[i % #colors + 1], material)
				if snowy then
					h.snow(-1.5 + i * 5.3, 1.5, s * 23.8, 5.6, 0.8, 2.4)
				end
			end
		end
	end
	-- dinding tempat terompet berdiri
	function h.wall(colors: { Color3 }, material: Enum.Material)
		for i = 0, 11 do
			local z = -23 + i * 4.2
			part(group, V(3.6, rnd(2, 2.5), 4.3), CFrame.new(-6.9, 1.1, z) * CFrame.Angles(0, rnd(-0.06, 0.06), 0), colors[i % #colors + 1], material)
			if snowy then
				h.snow(-8.2, 2.2, z, 2.6, 0.7, 4.8)
				for k = 0, 1 do
					h.blade(V(-8.8, 2, z - 1 + k * 2), V(-8.8, rnd(0.2, 1), z - 1 + k * 2), 0.3, 0.3, rgb(170, 220, 246))
				end
			end
		end
	end

	-- bongkah batu bersudut dari dua balok yang saling menembus
	function h.rock(x: number, y: number, z: number, size: number, colors: { Color3 }, tall: number?, material: Enum.Material?)
		local color = colors[math.floor(rnd(1, #colors + 0.99))]
		local k = tall or 0.9
		for i = 1, 2 do
			part(group, V(size * rnd(0.85, 1.2), size * k * rnd(0.85, 1.1), size * rnd(0.85, 1.2)),
				CFrame.new(x, y, z) * CFrame.Angles(rnd(-0.25, 0.25), rnd(0, 1.5) + i * 0.8, rnd(-0.25, 0.25)), color, material or M.Slate)
		end
		if snowy then
			h.snow(x, y + size * k * 0.48, z, size * 1.35, size * 0.4, size * 1.3)
		end
	end
	-- menara karang runcing
	function h.stack(x: number, z: number, size: number, high: number, colors: { Color3 }, material: Enum.Material?)
		for i = 0, 3 do
			local k = 1 - i * 0.23
			part(group, V(size * k * rnd(0.85, 1.1), high * 0.42, size * k * rnd(0.85, 1.1)),
				CFrame.new(x + rnd(-1, 1) * size * 0.08, -4 + high * (0.14 + i * 0.25), z + rnd(-1, 1) * size * 0.08) * CFrame.Angles(rnd(-0.12, 0.12), rnd(0, 1.5), rnd(-0.12, 0.12)),
				colors[i % #colors + 1], material or M.Slate)
		end
		if snowy then
			h.snow(x, -4 + high * 1.1, z, size * 0.6, size * 0.25, size * 0.6)
		end
	end
	function h.foam(x: number, z: number, w: number, d: number, clear: number?)
		for _ = 1, 2 do
			egg(group, V(w * rnd(0.6, 1), 0.3, d * rnd(0.6, 1)), CFrame.new(x + rnd(-0.16, 0.16) * w, -2, z + rnd(-0.16, 0.16) * d) * CFrame.Angles(0, rnd(-0.5, 0.5), 0), Hias.FOAM).Transparency = clear or 0.68
		end
	end
	-- kabut lembut dari partikel asap
	function h.haze(x: number, y: number, z: number, size: number, color: Color3)
		local p = part(group, V(size, 4, size), CFrame.new(x, y, z), color)
		p.Name = "Kabut"
		p.Transparency = 1
		local e = Instance.new("ParticleEmitter")
		e.Texture = "rbxasset://textures/particles/smoke_main.dds"
		e.Color = ColorSequence.new(color)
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
	-- pita cahaya tegak yang memudar ke atas (aurora) atau ke bawah (sinar matahari dalam laut)
	function h.ribbon(x: number, y: number, z: number, wide: number, tall: number, color: Color3, clear: number, down: boolean?)
		local p = part(group, V(wide, tall, 1), CFrame.new(x, y + tall / 2, z), color)
		p.Name = "Pita"
		p.Transparency = 1
		p:SetAttribute("Turun", down == true)
		p:SetAttribute("Bening", clear)
		local low, high = Instance.new("Attachment"), Instance.new("Attachment")
		low.Position, high.Position = V(0, -tall / 2, 0), V(0, tall / 2, 0)
		low.Parent, high.Parent = p, p
		local b = Instance.new("Beam")
		b.Attachment0, b.Attachment1 = low, high
		b.Width0, b.Width1 = wide, wide
		b.FaceCamera = true
		b.LightEmission = 1
		b.LightInfluence = 0
		b.Color = ColorSequence.new(color)
		b.Transparency = if down then NumberSequence.new(1, clear) else NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.12, clear), NumberSequenceKeypoint.new(1, 1),
		})
		b.Parent = p
	end

	function h.lantern(at: Vector3, bright: number?)
		drum(group, 0.35, 2, at - V(0, 1.3, 0), Hias.BRASS, M.Metal)
		Kit.glow(ball(group, 1.5, at, Hias.AMBER, M.Neon), 20, bright or 1.2, Hias.AMBER)
		for i = 0, 3 do
			local a = i * math.pi / 2 + math.pi / 4
			drum(group, 2.4, 0.2, at + V(math.cos(a) * 0.8, 0, math.sin(a) * 0.8), Hias.BRASS, M.Metal)
		end
		drum(group, 0.35, 2.2, at + V(0, 1.3, 0), Hias.BRASS, M.Metal)
		egg(group, V(1.6, 1, 1.6), CFrame.new(at + V(0, 1.6, 0)), if snowy then Hias.SNOW else Hias.BRASS, M.Metal)
	end
	-- tiang gantungan dengan lentera; dir = arah lengan pada sumbu Z
	function h.gallows(x: number, y: number, z: number, tall: number, dir: number)
		part(group, V(1.4, tall, 1.4), CFrame.new(x, y + tall / 2, z), Hias.WOOD[2], M.Wood)
		part(group, V(1.1, 1.1, 6), CFrame.new(x, y + tall - 0.8, z + dir * 2), Hias.WOOD[1], M.Wood)
		drum(group, 1.4, 0.2, V(x, y + tall - 2, z + dir * 4.2), Hias.IRON, M.Metal)
		h.lantern(V(x, y + tall - 4.6, z + dir * 4.2))
		if snowy then
			h.snow(x, y + tall, z + dir * 2, 1.7, 0.7, 6.4)
		end
	end
	function h.barrel(p: Vector3, size: number?)
		local k = size or 1
		drum(group, 2.6 * k, 2 * k, p + V(0, 1.3 * k, 0), Hias.WOOD[1], M.Wood)
		for _, up in { 0.6, 2 } do
			drum(group, 0.25 * k, 2.16 * k, p + V(0, up * k, 0), Hias.IRON, M.Metal)
		end
		if snowy then
			h.snow(p.X, p.Y + 2.7 * k, p.Z, 2.1 * k, 0.6, 2.1 * k)
		end
	end
	function h.crate(p: Vector3, size: number, turn: number)
		local cf = CFrame.new(p + V(0, size / 2, 0)) * CFrame.Angles(0, turn, 0)
		part(group, V(size, size, size), cf, Hias.WOOD[1], M.WoodPlanks)
		for _, s in { -1, 1 } do
			part(group, V(size * 1.06, size * 0.14, size * 1.06), cf * CFrame.new(0, s * size * 0.45, 0), Hias.WOOD[2], M.Wood)
		end
		if snowy then
			h.snow(p.X, p.Y + size + 0.1, p.Z, size * 1.1, 0.6, size * 1.1)
		end
	end
	-- dermaga kayu memanjang pada sumbu X
	function h.pier(x: number, z: number, len: number, wide: number, top: number)
		local n = math.floor(len / 2.7)
		for i = 0, n - 1 do
			part(group, V(2.5, 0.6, wide), CFrame.new(x + 1.35 + i * 2.7, top + rnd(-0.08, 0.08), z) * CFrame.Angles(0, rnd(-0.03, 0.03), 0), Hias.WOOD[i % 2 + 1], M.WoodPlanks)
			if snowy and i % 2 == 0 then
				h.snow(x + 1.35 + i * 2.7, top + 0.3, z + rnd(-0.3, 0.3) * wide, 4, 0.35, wide * 0.4)
			end
		end
		local posts = math.floor(len / 8)
		for i = 0, posts do
			for _, s in { -1, 1 } do
				local px, pz = x + i * len / posts, z + s * (wide / 2 - 0.4)
				drum(group, 9, 1.5, V(px, top - 2.6, pz), Hias.WOOD[2], M.Wood)
				drum(group, 0.5, 1.7, V(px, top + 1.1, pz), Hias.ROPE)
				if snowy then
					h.snow(px, top + 2, pz, 1.8, 0.8, 1.8)
				end
				if i < posts then
					local mid = V(px + len / posts / 2, top + 0.7, pz)
					stick(group, V(px, top + 1.4, pz), mid, 0.3, Hias.ROPE)
					stick(group, mid, V(px + len / posts, top + 1.4, pz), 0.3, Hias.ROPE)
				end
			end
		end
	end
	function h.boat(at: CFrame, color: Color3)
		part(group, V(10, 0.6, 3.6), at, Hias.WOOD[1], M.Wood)
		for _, e in { -1, 1 } do
			part(group, V(10.4, 1.9, 0.4), at * CFrame.new(0, 0.9, 1.9 * e) * CFrame.Angles(0.25 * e, 0, 0), color, M.Wood)
			part(group, V(10.6, 0.35, 0.6), at * CFrame.new(0, 1.9, 2.1 * e), Hias.CREAM, M.Wood)
			part(group, V(0.4, 2, 3.8), at * CFrame.new(5 * e, 0.9, 0), Hias.WOOD[2], M.Wood)
			part(group, V(1.2, 0.3, 3.4), at * CFrame.new(2.2 * e, 1.2, 0), Hias.WOOD[2], M.Wood)
			if snowy then
				egg(group, V(10.6, 0.8, 1.1), at * CFrame.new(0, 2.1, 2.1 * e), Hias.SNOW, M.Snow)
			end
		end
	end
	-- jaring ikan dari a ke c
	function h.net(a: Vector3, c: Vector3, drop: number)
		for i = 0, 6 do
			local k = i / 6
			local sag = 4 * k * (1 - k) * 1.6
			local top = a:Lerp(c, k) - V(0, sag, 0)
			stick(group, top, top - V(0, drop * (0.6 + 1.6 * k * (1 - k)), 0), 0.14, Hias.ROPE)
			if i < 6 then
				local k2 = (i + 1) / 6
				local nextTop = a:Lerp(c, k2) - V(0, 4 * k2 * (1 - k2) * 1.6, 0)
				for row = 0, 2 do
					stick(group, top - V(0, row * drop * 0.3, 0), nextTop - V(0, row * drop * 0.3, 0), if row == 0 then 0.24 else 0.14, Hias.ROPE)
				end
			end
		end
	end

	-- mercusuar garis merah putih; base boleh miring, k = skala
	function h.lighthouse(base: CFrame, k: number)
		local tower = Instance.new("Model")
		tower.Name = "Mercusuar"
		local up = CFrame.Angles(0, 0, math.pi / 2)
		local function ring(y: number, tall: number, d: number, color: Color3, material: Enum.Material?): Part
			return part(tower, V(tall, d, d) * k, base * CFrame.new(0, y * k, 0) * up, color, material, Enum.PartType.Cylinder)
		end
		ring(0, 1.4, 12, rgb(150, 146, 156), M.Slate)
		for i = 0, 4 do
			ring(3 + i * 5.2, 5.2, 9.6 - i * 0.85, if i % 2 == 0 then Hias.RED else Hias.CREAM)
		end
		ring(26.8, 0.9, 8.6, Hias.IRON, M.Metal)
		local lamp = ring(29.1, 3.6, 4, Hias.AMBER, M.Neon)
		lamp.Name = "Lampu"
		Kit.glow(lamp, 40, 1.4, Hias.AMBER)
		for i = 0, 7 do
			local a = i * math.pi / 4
			local c, s = math.cos(a), math.sin(a)
			part(tower, V(1.6, 0.22, 0.22) * k, base * CFrame.new(c * 4 * k, 27.8 * k, s * 4 * k) * up, Hias.IRON, M.Metal, Enum.PartType.Cylinder)
			part(tower, V(0.24, 0.24, 3.2) * k, base * CFrame.Angles(0, a + math.pi / 8, 0) * CFrame.new(3.75 * k, 28.6 * k, 0), Hias.IRON, M.Metal)
			part(tower, V(3.6, 0.35, 0.35) * k, base * CFrame.new(c * 2.2 * k, 29.1 * k, s * 2.2 * k) * up, Hias.RED, nil, Enum.PartType.Cylinder)
		end
		ring(31.2, 0.6, 5.6, Hias.IRON, M.Metal)
		egg(tower, V(5, 4, 5) * k, base * CFrame.new(0, 31.4 * k, 0), if snowy then Hias.SNOW else Hias.RED)
		egg(tower, V(1, 1, 1) * k, base * CFrame.new(0, 33.8 * k, 0), Hias.IRON, M.Metal)
		if snowy then
			ring(27.4, 0.5, 8.9, Hias.SNOW, M.Snow)
		end
		part(tower, V(1, 4, 2.6) * k, base * CFrame.Angles(0, 0.2, 0) * CFrame.new(-4.5 * k, 2.6 * k, 0), Hias.WOOD[2], M.Wood)
		for i = 1, 3 do
			part(tower, V(0.6, 2, 1.3) * k, base * CFrame.new(0, (2 + i * 6.4) * k, 0) * CFrame.Angles(0, 1.9 + i * 0.75, 0) * CFrame.new((4.6 - i * 0.5) * k, 0, 0), Hias.AMBER, M.Neon)
		end
		tower.Parent = world
		Hias.lightBeam(world, (base * CFrame.new(0, 29.1 * k, 0)).Position)
	end

	-- karang bercabang
	function h.coral(x: number, y: number, z: number, size: number, color: Color3)
		local turn = rnd(0, 6)
		stick(group, V(x, y - 0.3, z), V(x, y + size * 0.4, z), size * 0.24, color)
		for i = 0, 4 do
			local a = turn + i * math.pi * 2 / 5
			local c, s = math.cos(a), math.sin(a)
			local elbow = V(x + c * size * 0.38, y + size * rnd(0.45, 0.62), z + s * size * 0.38)
			stick(group, V(x, y + size * 0.22, z), elbow, size * 0.17, color)
			local tip = elbow + V(c * size * 0.1, size * rnd(0.32, 0.5), s * size * 0.1)
			stick(group, elbow, tip, size * 0.13, color)
			ball(group, size * 0.16, tip, color)
			if i % 2 == 0 then
				stick(group, elbow, elbow + V(-s * size * 0.26, size * 0.28, c * size * 0.26), size * 0.11, color)
			end
		end
	end
	-- spons tabung
	function h.tubes(x: number, y: number, z: number, size: number, color: Color3)
		for i = 0, 3 do
			local a = i * 1.7
			local far = if i == 0 then 0 else size * 0.42
			local tall = size * (if i == 0 then 1 else rnd(0.5, 0.8))
			local from = V(x + math.cos(a) * far * 0.6, y - 0.3, z + math.sin(a) * far * 0.6)
			local to = V(x + math.cos(a) * far * 1.3, y + tall, z + math.sin(a) * far * 1.3)
			stick(group, from, to, size * 0.36, color)
			ball(group, size * 0.4, to, color)
			ball(group, size * 0.27, to + V(0, size * 0.1, 0), rgb(70, 34, 60))
		end
	end
	-- rumput laut tinggi yang meliuk
	function h.kelp(x: number, y: number, z: number, tall: number, colors: { Color3 })
		for s = 0, 2 do
			local bx, bz = x + math.cos(s * 2.1) * tall * 0.09, z + math.sin(s * 2.1) * tall * 0.09
			local last = V(bx, y, bz)
			local high = tall * (1 - s * 0.22)
			for i = 1, 5 do
				local k = i / 5
				local at = V(bx + math.sin(i * 1.9 + s) * tall * 0.07, y + high * k, bz + math.cos(i * 1.6 + s) * tall * 0.07)
				h.blade(last:Lerp(at, -0.2), last:Lerp(at, 1.15), tall * 0.11 * (1.25 - k * 0.7), 0.3, colors[(i + s) % #colors + 1])
				last = at
			end
		end
	end
	function h.bush(x: number, y: number, z: number, size: number, colors: { Color3 })
		local turn = rnd(0, 6)
		for i = 0, 6 do
			local a = turn + i * math.pi * 2 / 7
			local far, high = size * rnd(0.6, 1), size * rnd(0.5, 1)
			h.blade(V(x, y, z), V(x + math.cos(a) * far, y + high, z + math.sin(a) * far), size * 0.32, size * 0.1, colors[i % #colors + 1])
		end
	end
	function h.star(x: number, y: number, z: number, size: number)
		for i = 0, 4 do
			local a = i * math.pi * 2 / 5
			h.blade(V(x, y, z), V(x + math.cos(a) * size, y, z + math.sin(a) * size), size * 0.5, size * 0.3, rgb(240, 120, 60))
		end
	end

	-- bongkah dan gunung es
	function h.ice(x: number, y: number, z: number, size: number, tall: number)
		local tone = { rgb(120, 196, 232), rgb(150, 214, 242), rgb(94, 172, 218) }
		for i = 1, 3 do
			local k = 1 - (i - 1) * 0.27
			part(group, V(size * k * rnd(0.85, 1.1), tall * (0.5 + i * 0.17), size * k * rnd(0.7, 1)),
				CFrame.new(x + rnd(-0.15, 0.15) * size, y + tall * (0.12 + i * 0.12), z + rnd(-0.15, 0.15) * size) * CFrame.Angles(rnd(-0.18, 0.18), rnd(0, 1.5), rnd(-0.18, 0.18)), tone[i], M.Ice)
		end
		h.snow(x, y + tall * 0.42, z, size * 1.2, tall * 0.18, size * 1.05)
	end
	function h.floe(x: number, z: number, size: number)
		for i = 0, 1 do
			part(group, V(size, 1.1, size * 0.75), CFrame.new(x, -1.8, z) * CFrame.Angles(0, i * 0.8 + rnd(0, 0.5), 0), rgb(150, 214, 242), M.Ice)
		end
		h.snow(x, -1.2, z, size * 1.05, 0.5, size * 0.85)
	end
	function h.pine(x: number, y: number, z: number, tall: number)
		drum(group, tall * 0.3, tall * 0.09, V(x, y + tall * 0.12, z), Hias.WOOD[3], M.Wood)
		for i = 0, 4 do
			local k = 1 - i * 0.19
			local at = y + tall * (0.27 + i * 0.16)
			egg(group, V(tall * 0.56 * k, tall * 0.2, tall * 0.56 * k), CFrame.new(x, at, z), rgb(34, 92, 72))
			egg(group, V(tall * 0.5 * k, tall * 0.15, tall * 0.5 * k), CFrame.new(x, at + tall * 0.05, z), Hias.SNOW, M.Snow)
		end
	end

	-- kristal bersudut dengan ujung runcing, condong ke arah (lx, lz)
	function h.crystal(x: number, y: number, z: number, tall: number, wide: number, color: Color3, lx: number, lz: number)
		local cf = CFrame.new(x, y, z) * CFrame.Angles(lz, 0, -lx)
		for i = 0, 1 do
			part(group, V(wide, tall, wide), cf * CFrame.new(0, tall * 0.42, 0) * CFrame.Angles(0, i * math.pi / 4, 0), color, M.Glass).Transparency = 0.12
		end
		part(group, V(wide, wide, wide) * 0.86, cf * CFrame.new(0, tall * 0.92, 0) * CFrame.Angles(-0.6155, 0, 0.7854), color, M.Glass).Transparency = 0.12
	end
	function h.crystals(x: number, y: number, z: number, size: number, colors: { Color3 })
		h.crystal(x, y, z, size, size * 0.3, colors[1], 0.05, 0)
		for i = 1, 4 do
			local a = i * 1.57 + rnd(0, 0.6)
			local c, s = math.cos(a), math.sin(a)
			h.crystal(x + c * size * 0.25, y, z + s * size * 0.25, size * rnd(0.45, 0.7), size * 0.2, colors[i % #colors + 1], c * 0.5, s * 0.5)
		end
		local heart = ball(group, 0.4, V(x, y + size * 0.5, z), colors[1], M.Neon)
		Kit.glow(heart, size * 2.4, 1.3, colors[1])
	end
	function h.mushroom(x: number, y: number, z: number, size: number, color: Color3)
		stick(group, V(x, y - 0.3, z), V(x + size * 0.06, y + size * 0.8, z), size * 0.22, color:Lerp(Color3.new(1, 1, 1), 0.55), M.Glass)
		egg(group, V(size * 1.2, size * 0.62, size * 1.2), CFrame.new(x + size * 0.06, y + size * 0.86, z), color, M.Glass)
		local under = drum(group, 0.12, size * 0.98, V(x + size * 0.06, y + size * 0.78, z), color:Lerp(Color3.new(1, 1, 1), 0.4), M.Neon)
		Kit.glow(under, size * 3, 1, color)
	end

	-- salju, hujan, atau gelembung dari partikel di atas papan
	function h.weather(kind: string)
		local size = if kind == "gelembung" then V(110, 1, 90) else V(170, 1, 130)
		local p = part(group, size, CFrame.new(30, if kind == "gelembung" then -1 else 62, 0), Hias.SNOW)
		p.Name = "Cuaca"
		p.Transparency = 1
		local e = Instance.new("ParticleEmitter")
		e.EmissionDirection = if kind == "gelembung" then Enum.NormalId.Top else Enum.NormalId.Bottom
		if kind == "hujan" then
			e.Texture = "rbxasset://textures/particles/smoke_main.dds"
			e.Rate, e.Lifetime, e.Speed = 170, NumberRange.new(0.7, 0.8), NumberRange.new(85, 95)
			e.Size = NumberSequence.new(0.9)
			e.Squash = NumberSequence.new(3)
			e.Orientation = Enum.ParticleOrientation.VelocityParallel
			e.Color = ColorSequence.new(rgb(170, 200, 235))
			e.Transparency = NumberSequence.new(0.45)
		elseif kind == "salju" then
			e.Rate, e.Lifetime, e.Speed = 55, NumberRange.new(11, 14), NumberRange.new(4, 6)
			e.Size = NumberSequence.new(0.5)
			e.Acceleration = V(0.4, 0, 0.3)
			e.SpreadAngle = Vector2.new(14, 14)
			e.Transparency = NumberSequence.new(0.1)
		else
			e.Rate, e.Lifetime, e.Speed = 14, NumberRange.new(8, 12), NumberRange.new(4, 6)
			e.Size = NumberSequence.new(0.4, 0.9)
			e.SpreadAngle = Vector2.new(8, 8)
			e.Color = ColorSequence.new(rgb(210, 250, 255))
			e.Transparency = NumberSequence.new(0.35)
		end
		e.Parent = p
	end
	function h.done()
		Hias.finish(group, world)
	end
	return h
end

return Hias
