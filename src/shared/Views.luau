-- Semua bentuk 3D: dermaga, mercusuar, penjaga, dan makhluk laut.
local Views = {}

Views.CELL_X = 8
Views.CELL_Z = 9
local LANES, COLS = 5, 9

local WOOD = { Color3.fromRGB(150, 104, 72), Color3.fromRGB(128, 88, 62) }
local AMBER = Color3.fromRGB(255, 176, 74)
local IRON = Color3.fromRGB(62, 66, 84)
local CREAM = Color3.fromRGB(242, 230, 206)
local CORAL = Color3.fromRGB(214, 92, 78)
local MIST = Color3.fromRGB(158, 140, 226)

-- posisi dunia dari jalur + petak (x boleh pecahan)
function Views.at(lane: number, x: number): Vector3
	return Vector3.new((x - 1) * Views.CELL_X, 1, (lane - (LANES + 1) / 2) * Views.CELL_Z)
end

local function part(parent: Instance, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material?, shape: Enum.PartType?): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Size = size
	p.CFrame = cf
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	if shape then
		p.Shape = shape
	end
	p.Parent = parent
	return p
end

local function solid(...): Part
	local p = part(...)
	p.CanCollide = true
	return p
end

-- silinder tegak
local function drum(parent: Instance, h: number, d: number, pos: Vector3, color: Color3, material: Enum.Material?): Part
	return part(parent, Vector3.new(h, d, d), CFrame.new(pos) * CFrame.Angles(0, 0, math.pi / 2), color, material, Enum.PartType.Cylinder)
end

local function ball(parent: Instance, d: number, pos: Vector3, color: Color3, material: Enum.Material?): Part
	return part(parent, Vector3.new(d, d, d), CFrame.new(pos), color, material, Enum.PartType.Ball)
end

local function newModel(name: string): (Model, Part)
	local model = Instance.new("Model")
	model.Name = name
	local root = part(model, Vector3.new(1, 0.2, 1), CFrame.new(), IRON)
	root.Name = "Akar"
	root.Transparency = 1
	model.PrimaryPart = root
	return model, root
end

local V = Vector3.new

local UNITS: { [string]: (Model) -> () } = {
	Tungku = function(m)
		drum(m, 0.5, 4.4, V(0, 0.25, 0), IRON, Enum.Material.Metal)
		drum(m, 2, 3.6, V(0, 1.5, 0), Color3.fromRGB(168, 82, 58), Enum.Material.Brick)
		drum(m, 0.4, 4.2, V(0, 2.6, 0), IRON, Enum.Material.Metal)
		local coal = ball(m, 2.4, V(0, 2.9, 0), AMBER, Enum.Material.Neon)
		local light = Instance.new("PointLight")
		light.Color = AMBER
		light.Range = 9
		light.Brightness = 0.6
		light.Parent = coal
	end,
	Meriam = function(m)
		part(m, V(3.6, 0.8, 3), CFrame.new(-0.3, 0.8, 0), WOOD[2], Enum.Material.Wood)
		for _, z in { -1.7, 1.7 } do
			part(m, V(0.5, 1.8, 1.8), CFrame.new(-0.6, 0.9, z) * CFrame.Angles(0, math.pi / 2, 0), IRON, Enum.Material.Metal, Enum.PartType.Cylinder)
		end
		part(m, V(4.4, 1.7, 1.7), CFrame.new(0.6, 2.2, 0) * CFrame.Angles(0, 0, 0.12), Color3.fromRGB(72, 132, 140), Enum.Material.Metal, Enum.PartType.Cylinder)
		part(m, V(0.6, 2.2, 2.2), CFrame.new(2.7, 2.45, 0) * CFrame.Angles(0, 0, 0.12), CREAM, nil, Enum.PartType.Cylinder)
		ball(m, 2, V(-1.5, 1.95, 0), Color3.fromRGB(72, 132, 140), Enum.Material.Metal)
	end,
	Genderang = function(m)
		drum(m, 2.6, 4, V(0, 1.6, 0), CORAL, Enum.Material.Wood)
		drum(m, 0.35, 4.4, V(0, 3, 0), CREAM)
		drum(m, 0.35, 4.4, V(0, 0.4, 0), CREAM)
		for i = 0, 5 do
			local a = i * math.pi / 3
			part(m, V(0.25, 2.4, 0.25), CFrame.new(math.cos(a) * 2.05, 1.7, math.sin(a) * 2.05), AMBER)
		end
	end,
	Jangkar = function(m)
		part(m, V(2.2, 1, 5.4), CFrame.new(0, 0.5, 0), IRON, Enum.Material.Metal)
		part(m, V(1, 5, 1), CFrame.new(0, 3.2, 0), Color3.fromRGB(96, 108, 134), Enum.Material.Metal)
		part(m, V(0.9, 0.9, 3.6), CFrame.new(0, 4.8, 0), Color3.fromRGB(96, 108, 134), Enum.Material.Metal)
		for _, s in { -1, 1 } do
			part(m, V(1, 2.8, 1), CFrame.new(0, 1.9, 1.5 * s) * CFrame.Angles(0.8 * s, 0, 0), Color3.fromRGB(96, 108, 134), Enum.Material.Metal)
		end
		ball(m, 1.5, V(0, 6, 0), AMBER, Enum.Material.Metal)
	end,
	KembangApi = function(m)
		part(m, V(3, 1, 3), CFrame.new(0, 0.5, 0), WOOD[1], Enum.Material.Wood)
		for i, c in { CORAL, AMBER, MIST } do
			local a = i * math.pi * 2 / 3
			local x, z = math.cos(a) * 0.8, math.sin(a) * 0.8
			drum(m, 2.8, 1.1, V(x, 2.3, z), c)
			ball(m, 1.1, V(x, 3.8, z), CREAM)
		end
		ball(m, 0.6, V(0, 4.6, 0), Color3.fromRGB(255, 236, 160), Enum.Material.Neon)
	end,
}

local function eyes(m: Model, x: number, y: number, z: number, d: number)
	for _, s in { -1, 1 } do
		ball(m, d, V(x, y, z * s), Color3.fromRGB(255, 244, 190), Enum.Material.Neon)
	end
end

local ENEMIES: { [string]: (Model) -> () } = {
	Ubur = function(m)
		local bell = ball(m, 3.6, V(0, 3.6, 0), MIST)
		bell.Transparency = 0.2
		drum(m, 0.6, 4, V(0, 2.9, 0), Color3.fromRGB(120, 104, 196))
		for i = 0, 4 do
			local a = i * math.pi * 2 / 5
			part(m, V(0.35, 2.2, 0.35), CFrame.new(math.cos(a) * 1.2, 1.6, math.sin(a) * 1.2), Color3.fromRGB(190, 176, 244))
		end
		eyes(m, -1.6, 3.9, 0.7, 0.7)
	end,
	Kepiting = function(m)
		part(m, V(3.4, 1.8, 5), CFrame.new(0, 1.9, 0), Color3.fromRGB(158, 84, 48), Enum.Material.CorrodedMetal)
		part(m, V(2.4, 0.8, 3.6), CFrame.new(0.2, 3.1, 0), Color3.fromRGB(118, 66, 44), Enum.Material.CorrodedMetal)
		for _, s in { -1, 1 } do
			part(m, V(2.4, 1.4, 1.4), CFrame.new(-2.4, 2, 2.4 * s) * CFrame.Angles(0, 0.3 * s, 0), CORAL, Enum.Material.CorrodedMetal)
			for i = -1, 1 do
				part(m, V(0.4, 1.8, 0.4), CFrame.new(i * 1.1, 0.9, 2.7 * s) * CFrame.Angles(-0.4 * s, 0, 0), IRON)
			end
		end
		eyes(m, -1.4, 3.8, 0.8, 0.6)
	end,
	Belut = function(m)
		for i = 0, 5 do
			ball(m, 1.9 - i * 0.2, V(i * 1.05 - 1.5, 1.4 + math.sin(i * 1.3) * 0.5, math.sin(i * 1.6) * 0.6), Color3.fromRGB(64, 196 - i * 14, 190))
		end
		part(m, V(3, 0.9, 0.2), CFrame.new(0.4, 2.5, 0), AMBER, Enum.Material.Neon)
		eyes(m, -2.3, 1.7, 0.5, 0.5)
	end,
	Gurita = function(m)
		ball(m, 6.5, V(0, 5.6, 0), Color3.fromRGB(74, 52, 116))
		ball(m, 5, V(0.8, 8, 0), Color3.fromRGB(92, 64, 140))
		for i = 0, 7 do
			local a = i * math.pi / 4
			part(m, V(1, 4.4, 1), CFrame.new(math.cos(a) * 2.7, 1.8, math.sin(a) * 2.7) * CFrame.Angles(math.sin(a) * -0.5, 0, math.cos(a) * 0.5), Color3.fromRGB(110, 78, 160))
		end
		eyes(m, -2.9, 6, 1.3, 1.3)
	end,
}

function Views.unit(kind: string, level: number?): Model
	local m = newModel(kind)
	UNITS[kind](m)
	-- cincin emas menandai level 2 dan 3
	for i = 2, level or 1 do
		local ring = drum(m, 0.25, 5.4 + (i - 2) * 1.2, V(0, 0.32 - i * 0.1, 0), AMBER, Enum.Material.Neon)
		ring.Transparency = 0.25
	end
	return m
end

function Views.enemy(kind: string): Model
	local m = newModel(kind)
	ENEMIES[kind](m)
	return m
end

-- dermaga, mercusuar, dan petak yang bisa ditekan
function Views.world(): Model
	local world = Instance.new("Model")
	world.Name = "Dunia"
	local tiles = Instance.new("Folder")
	tiles.Name = "Petak"
	tiles.Parent = world

	local halfZ = LANES * Views.CELL_Z / 2
	for lane = 1, LANES do
		for col = 1, COLS do
			local pos = Views.at(lane, col)
			local tile = solid(tiles, V(Views.CELL_X - 0.3, 1, Views.CELL_Z - 1.2), CFrame.new(pos.X, 0.5, pos.Z), WOOD[(lane + col) % 2 + 1], Enum.Material.WoodPlanks)
			tile.Name = "Petak"
			tile:SetAttribute("Lane", lane)
			tile:SetAttribute("Col", col)
		end
		-- jalur kabut tempat makhluk muncul
		local edge = Views.at(lane, COLS + 1.2)
		local mist = part(world, V(8, 0.6, 6), CFrame.new(edge.X, 0.3, edge.Z), MIST, Enum.Material.Neon)
		mist.Transparency = 0.45
		-- tiang dan lentera di ujung jalur
		for _, col in { 0.4, COLS + 0.6 } do
			local p = Views.at(lane, col)
			drum(world, 7, 1.1, V(p.X, -2.6, p.Z + Views.CELL_Z / 2), WOOD[2], Enum.Material.Wood)
		end
	end
	-- balok bawah supaya sela antar jalur tidak bolong
	solid(world, V(COLS * Views.CELL_X, 0.6, LANES * Views.CELL_Z), CFrame.new((COLS - 1) * Views.CELL_X / 2, 0, 0), Color3.fromRGB(78, 56, 50), Enum.Material.Wood)

	-- pulau mercusuar
	solid(world, V(16, 2, LANES * Views.CELL_Z + 16), CFrame.new(-12, -0.5, 0), Color3.fromRGB(98, 96, 116), Enum.Material.Slate)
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

	-- pagar batu dan lentera pinggir
	for i = -3, 3 do
		solid(world, V(1.6, 1.6, 2.6), CFrame.new(-19, 1.2, i * (halfZ / 3.4)), Color3.fromRGB(122, 118, 138), Enum.Material.Slate)
	end
	for _, z in { -halfZ - 3, halfZ + 1 } do
		drum(world, 6, 0.6, V(-6, 3.5, z), IRON, Enum.Material.Metal)
		local lantern = ball(world, 1.8, V(-6, 7, z), AMBER, Enum.Material.Neon)
		local light = Instance.new("PointLight")
		light.Color = AMBER
		light.Range = 14
		light.Brightness = 0.6
		light.Parent = lantern
	end
	return world
end

return Views
