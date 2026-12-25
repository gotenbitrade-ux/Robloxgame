-- Bentuk 3D penjaga dan makhluk laut. Peta ada di Peta.luau.
local Rigs = require(script.Parent.Rigs) :: any

local Kit = require(script.Parent.Kit) :: any
local Peta = require(script.Parent.Peta) :: any
local Mesh = require(script.Parent.Mesh) :: any

local Views = {}


local AMBER = Color3.fromRGB(255, 176, 74)
local IRON = Color3.fromRGB(62, 66, 84)
local CREAM = Color3.fromRGB(242, 230, 206)
local CORAL = Color3.fromRGB(214, 92, 78)

Views.at = Kit.at
local part, drum, ball = Kit.part, Kit.drum, Kit.ball

-- bentuk tanpa sendi (Genderang): pakai mesh bila ada
local function buildStatic(m: Model, kind: string, plain: (Model) -> ())
	plain(m)
	if not Mesh.ready("karakter") then
		return
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") and Kit.carved(d) then
			d:Destroy()
		end
	end
	for _, e in Mesh.entries("karakter") do
		if string.match(e.id, "^(.-)_%d+$") == kind then
			local b = Mesh.clone("karakter", e.id)
			if b then
				b.Parent = m
			end
		end
	end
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

---------------------------------------------------------------- karakter beranimasi (Rigs.luau)
local MATERIALS: { [string]: Enum.Material } = {
	logam = Enum.Material.Metal, kayu = Enum.Material.Wood, neon = Enum.Material.Neon, batu = Enum.Material.Slate, kaca = Enum.Material.Glass,
}

type JointView = { name: string, parent: string?, offset: Vector3, scales: boolean, grow: boolean, rest: number }
-- size hanya diisi bila ukurannya bisa berubah; spot + turn = letak balok terhadap sendinya
type PieceView = { joint: string, rel: CFrame, spot: Vector3, turn: CFrame, part: Part, size: Vector3?, light: PointLight? }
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
	local grown: { [string]: number } = {} -- pembesaran yang diwariskan ke isi sendi
	local own: { [string]: number } = {}
	local root = base * p.yaw * offset("akar")
	for _, joint in p.joints do
		local parent = if joint.parent then world[joint.parent] else root
		local inherited = if joint.parent then grown[joint.parent] else 1
		local o = pose[joint.name]
		local scale = if joint.scales then (o and o[7] or joint.rest) else 1
		world[joint.name] = parent * CFrame.new(joint.offset * inherited) * offset(joint.name)
		grown[joint.name] = if joint.grow then inherited * scale else inherited
		own[joint.name] = inherited * scale
	end
	p.frames[1] = base
	for i, piece in p.pieces do
		local k = grown[piece.joint]
		p.frames[i + 1] = world[piece.joint] * (if k == 1 then piece.rel else CFrame.new(piece.spot * k) * piece.turn)
		if piece.size then
			local scale = own[piece.joint]
			piece.part.Size = piece.size * scale
			if piece.light then
				piece.light.Brightness = math.min(0.6 * scale * scale, 2)
			end
		end
	end
end

-- lidah api dan bunga api kecil dengan partikel bawaan Roblox
function Views.flame(parent: BasePart, scale: number)
	local fire = Instance.new("ParticleEmitter")
	fire.Name = "Api"
	fire.Texture = "rbxasset://textures/particles/fire_main.dds"
	fire.Color = ColorSequence.new(Color3.fromRGB(255, 200, 110), Color3.fromRGB(230, 70, 15))
	fire.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1.3 * scale), NumberSequenceKeypoint.new(1, 0.2 * scale) })
	fire.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(0.2, 0.05), NumberSequenceKeypoint.new(1, 1) })
	fire.Lifetime = NumberRange.new(0.3, 0.55)
	fire.Rate = 16
	fire.Speed = NumberRange.new(2.2 * scale, 3.4 * scale)
	fire.SpreadAngle = Vector2.new(10, 10)
	fire.Rotation = NumberRange.new(-15, 15)
	fire.LightEmission = 0.8
	fire.LightInfluence = 0
	fire.Brightness = 2
	fire.LockedToPart = true
	fire.Parent = parent
	local spark = Instance.new("ParticleEmitter")
	spark.Name = "BungaApi"
	spark.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	spark.Color = ColorSequence.new(Color3.fromRGB(255, 190, 90), Color3.fromRGB(255, 80, 20))
	spark.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.2 * scale), NumberSequenceKeypoint.new(1, 0) })
	spark.Lifetime = NumberRange.new(0.5, 1)
	spark.Rate = 4
	spark.Speed = NumberRange.new(2 * scale, 5 * scale)
	spark.SpreadAngle = Vector2.new(25, 25)
	spark.LightEmission = 1
	spark.LightInfluence = 0
	spark.Brightness = 3
	spark.Parent = parent
end

local function buildRig(m: Model, root: Part, kind: string)
	local rig = Rigs.LIST[kind]
	local p: Puppet = { yaw = CFrame.Angles(0, rig.yaw, 0), height = rig.height, joints = {}, pieces = {}, parts = { root }, frames = {} }
	local pivots: { [string]: Vector3 } = {}
	local scales: { [string]: boolean } = {}
	for _, j in rig.joints do
		local pivot = vec(j.pivot)
		pivots[j.name] = pivot
		scales[j.name] = j.scales == true or (j.parent ~= nil and scales[j.parent] == true)
		table.insert(p.joints, { name = j.name, parent = j.parent, offset = if j.parent then pivot - pivots[j.parent] else pivot,
			scales = j.scales == true, grow = j.grow == true, rest = j.rest or 1 })
	end
	-- bila mesh detail tersedia, ia menggantikan semua bagian padat; cahaya, kaca, dan mata tetap bola halus bawaan
	local carved = Mesh.ready("karakter")
	if carved then
		for _, e in Mesh.entries("karakter") do
			if string.match(e.id, "^(.-)_%d+$") == kind then
				local b = Mesh.clone("karakter", e.id) :: any
				if b then
					local spot = e.center - pivots[e.joint]
					local turn = b.CFrame.Rotation
					b.Parent = m
					table.insert(p.pieces, {
						joint = e.joint, part = b, size = if scales[e.joint] then b.Size else nil,
						spot = spot, turn = turn, rel = CFrame.new(spot) * turn,
					})
					table.insert(p.parts, b)
				end
			end
		end
	end
	for _, d in rig.parts do
		if carved and not (d.material == "neon" or d.material == "kaca" or d.color == "hitam" or d.color == "putih") then
			continue
		end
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
		if kind == "Tungku" and d.light then
			-- isi lentera: bongkahan bara berkerak dengan lidah api di atasnya
			b.Material = Enum.Material.CrackedLava
			b.Color = Color3.fromRGB(255, 120, 40)
			Views.flame(b, 1)
		end
		table.insert(p.pieces, {
			joint = d.joint, part = b, light = light, size = if scales[d.joint] then size else nil,
			spot = vec(d.pos) - pivots[d.joint], turn = CFrame.Angles(d.rot[1], d.rot[2], d.rot[3]),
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
}

function Views.unit(kind: string, level: number?): Model
	local m, root = newModel(kind)
	if Rigs.LIST[kind] then
		buildRig(m, root, kind)
	else
		buildStatic(m, kind, UNITS[kind])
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
	buildRig(m, root, kind)
	return m
end

-- peta lengkap dengan petak yang bisa ditekan; lihat Peta.luau
function Views.world(id: string): Model
	return Peta.build(id)
end

return Views
