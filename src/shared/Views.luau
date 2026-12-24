-- Bentuk 3D penjaga dan makhluk laut. Peta ada di Peta.luau.
local Rigs = require(script.Parent.Rigs) :: any

local Kit = require(script.Parent.Kit) :: any
local Peta = require(script.Parent.Peta) :: any

local Views = {}


local WOOD = { Color3.fromRGB(150, 104, 72), Color3.fromRGB(128, 88, 62) }
local AMBER = Color3.fromRGB(255, 176, 74)
local IRON = Color3.fromRGB(62, 66, 84)
local CREAM = Color3.fromRGB(242, 230, 206)
local CORAL = Color3.fromRGB(214, 92, 78)
local MIST = Color3.fromRGB(158, 140, 226)

Views.at = Kit.at
local part, drum, ball = Kit.part, Kit.drum, Kit.ball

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

---------------------------------------------------------------- karakter beranimasi (Rigs.luau)
local MATERIALS: { [string]: Enum.Material } = {
	logam = Enum.Material.Metal, kayu = Enum.Material.Wood, neon = Enum.Material.Neon, kaca = Enum.Material.Glass,
}

type JointView = { name: string, parent: string?, offset: CFrame }
type PieceView = { joint: string, rel: CFrame, part: Part, size: Vector3?, light: PointLight? }
export type Puppet = { yaw: CFrame, height: number, joints: { JointView }, pieces: { PieceView }, parts: { BasePart }, frames: { CFrame } }

local puppets: { [Model]: Puppet } = setmetatable({}, { __mode = "k" }) :: any

local function vec(v: { number }): Vector3
	return Vector3.new(v[1], v[2], v[3])
end

-- posisi semua balok untuk satu pose; juga mengubah ukuran sendi yang membesar-mengecil
local function solve(p: Puppet, base: CFrame, pose: any)
	local function offset(name: string): CFrame
		local o = pose[name]
		return if o then CFrame.new(o[1], o[2], o[3]) * CFrame.Angles(o[4], o[5], o[6]) else CFrame.identity
	end
	local world: { [string]: CFrame } = {}
	local root = base * p.yaw * offset("akar")
	for _, joint in p.joints do
		local parent = if joint.parent then world[joint.parent] else root
		world[joint.name] = parent * joint.offset * offset(joint.name)
	end
	p.frames[1] = base
	for i, piece in p.pieces do
		p.frames[i + 1] = world[piece.joint] * piece.rel
		if piece.size then
			local o = pose[piece.joint]
			local scale = if o then o[7] or 1 else 1
			piece.part.Size = piece.size * scale
			if piece.light then
				piece.light.Brightness = 0.6 * scale * scale
			end
		end
	end
end

local function buildRig(m: Model, root: Part, kind: string)
	local rig = Rigs.LIST[kind]
	local p: Puppet = { yaw = CFrame.Angles(0, rig.yaw, 0), height = rig.height, joints = {}, pieces = {}, parts = { root }, frames = {} }
	local pivots: { [string]: Vector3 } = {}
	local scales: { [string]: boolean } = {}
	for _, j in rig.joints do
		local pivot = vec(j.pivot)
		pivots[j.name], scales[j.name] = pivot, j.scales == true
		table.insert(p.joints, { name = j.name, parent = j.parent, offset = CFrame.new(if j.parent then pivot - pivots[j.parent] else pivot) })
	end
	for _, d in rig.parts do
		local size, c = vec(d.size), Rigs.COLORS[d.color]
		local shape = if d.shape == "tabung" then Enum.PartType.Cylinder else nil
		local b = part(m, size, CFrame.new(), Color3.fromRGB(c[1], c[2], c[3]), if d.material then MATERIALS[d.material] else nil, shape)
		b.Transparency = d.transparency or 0
		b.CastShadow = math.max(size.X, size.Y, size.Z) > 1.2 and d.material ~= "neon" and d.material ~= "kaca"
		if d.shape == "bola" then
			if size.X == size.Y and size.Y == size.Z then
				b.Shape = Enum.PartType.Ball
			else -- bola lonjong
				local mesh = Instance.new("SpecialMesh")
				mesh.MeshType = Enum.MeshType.Sphere
				mesh.Parent = b
			end
		end
		local light: PointLight? = nil
		if d.light then
			light = Instance.new("PointLight")
			light.Color = AMBER
			light.Range = 9
			light.Brightness = 0.6
			light.Parent = b
		end
		table.insert(p.pieces, {
			joint = d.joint, part = b, light = light, size = if scales[d.joint] then size else nil,
			rel = CFrame.new(vec(d.pos) - pivots[d.joint]) * CFrame.Angles(d.rot[1], d.rot[2], d.rot[3]),
		})
		table.insert(p.parts, b)
	end
	solve(p, CFrame.identity, {})
	for i, b in p.parts do
		b.CFrame = p.frames[i]
	end
	puppets[m] = p
end

-- nil untuk bentuk lama yang tidak punya animasi
function Views.puppet(model: Model): Puppet?
	return puppets[model]
end

-- hanya untuk model yang sudah ada di Workspace
function Views.animate(p: Puppet, base: CFrame, pose: any)
	solve(p, base, pose)
	workspace:BulkMoveTo(p.parts, p.frames, Enum.BulkMoveMode.FireCFrameChanged)
end

local UNITS: { [string]: (Model) -> () } = {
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
	local m, root = newModel(kind)
	if Rigs.LIST[kind] then
		buildRig(m, root, kind)
	else
		UNITS[kind](m)
	end
	-- cincin emas menandai level 2 dan 3
	for i = 2, level or 1 do
		local ring = drum(m, 0.25, 5.4 + (i - 2) * 1.2, V(0, 0.32 - i * 0.1, 0), AMBER, Enum.Material.Neon)
		ring.Transparency = 0.25
	end
	return m
end

function Views.enemy(kind: string): Model
	local m, root = newModel(kind)
	if Rigs.LIST[kind] then
		buildRig(m, root, kind)
	else
		ENEMIES[kind](m)
	end
	return m
end

-- peta lengkap dengan petak yang bisa ditekan; lihat Peta.luau
function Views.world(id: string): Model
	return Peta.build(id)
end

return Views
