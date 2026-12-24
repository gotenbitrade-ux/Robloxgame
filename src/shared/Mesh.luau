-- Mesh detail (high poly) hasil alat/pahat. Server memuat asetnya, klien memakai salinannya.
-- Bila aset belum diunggah atau gagal dimuat, game tetap memakai bentuk dasar.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Kit = require(script.Parent.Kit) :: any
local MeshData = require(script.Parent.MeshData) :: any
local MeshId = require(script.Parent.MeshId) :: any

local Mesh = {}

export type Entry = { id: string, joint: string, material: string, clear: number, group: string, color: Color3, center: Vector3 }

local MATERIALS: { [string]: Enum.Material } = { logam = Enum.Material.Metal, kayu = Enum.Material.Wood, batu = Enum.Material.Slate }
local function material(name: string): Enum.Material
	if MATERIALS[name] then
		return MATERIALS[name]
	end
	for _, m in Enum.Material:GetEnumItems() do
		if m.Name == name then
			return m
		end
	end
	return Enum.Material.SmoothPlastic
end

local parsed: { [string]: { Entry } } = {}
-- daftar bagian satu berkas mesh; tiap baris: id|sendi|bahan|bening|kelompok|r,g,b|x,y,z|gaya (hanya dipakai web)
function Mesh.entries(name: string): { Entry }
	if not parsed[name] then
		local list: { Entry } = {}
		for line in string.gmatch(MeshData[name] or "", "[^\n]+") do
			local f = string.split(line, "|")
			local c, p = string.split(f[6], ","), string.split(f[7], ",")
			table.insert(list, {
				id = f[1], joint = f[2], material = f[3], clear = tonumber(f[4]) or 0, group = f[5],
				color = Color3.fromRGB(tonumber(c[1]) :: number, tonumber(c[2]) :: number, tonumber(c[3]) :: number),
				center = Vector3.new(tonumber(p[1]) :: number, tonumber(p[2]) :: number, tonumber(p[3]) :: number),
			})
		end
		parsed[name] = list
	end
	return parsed[name]
end

-- Menyiapkan cetakan dari model hasil impor. Empat kubus penanda (KAL_*) memberi tahu skala dan arah hasil impor,
-- jadi hasilnya benar walau pengimpor memutar atau mengubah ukuran.
function Mesh.prepare(name: string, imported: Instance, folder: Instance): boolean
	local found: { [string]: BasePart } = {}
	for _, d in imported:GetDescendants() do
		if d:IsA("MeshPart") then
			local node: Instance? = d
			while node and node ~= imported do
				if not found[node.Name] and (string.sub(node.Name, 1, 4) == "KAL_" or string.find(node.Name, "_%d+$")) then
					found[node.Name] = d
					break
				end
				node = node.Parent
			end
		end
	end
	local o, x, y, z = found.KAL_O, found.KAL_X, found.KAL_Y, found.KAL_Z
	if not (o and x and y and z) then
		return false
	end
	local origin = o.CFrame.Position
	local dx, dy, dz = x.CFrame.Position - origin, y.CFrame.Position - origin, z.CFrame.Position - origin
	local scale = dx.Magnitude / (if name == "karakter" then 20 else 200)
	if scale < 1e-6 or dx:Cross(dy):Dot(dz) <= 0 then
		return false
	end
	local back = CFrame.fromMatrix(Vector3.zero, dx.Unit, dy.Unit, dz.Unit):Inverse()
	local group = Instance.new("Folder")
	group.Name = name
	for _, e in Mesh.entries(name) do
		local source = found[e.id]
		if not source then
			return false -- aset lama yang tidak cocok lagi dengan daftar
		end
		local p = source:Clone() :: any
		p:ClearAllChildren()
		p.Name = e.id
		p.Size = source.Size / scale
		p.CFrame = CFrame.new(e.center) * (back * source.CFrame.Rotation)
		p.Color = e.color
		p.Material = material(e.material)
		p.Transparency = e.clear
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = true
		p.Parent = group
	end
	group.Parent = folder
	return true
end

local function store(): Instance?
	return ReplicatedStorage:FindFirstChild("Mesh")
end

-- cetakan karakter dibutuhkan klien; cetakan peta cukup di server supaya hemat memori HP
local function vault(name: string): Instance?
	if name == "karakter" then
		return store()
	end
	local server = game:GetService("ServerStorage")
	local folder = server:FindFirstChild("Mesh")
	if not folder then
		folder = Instance.new("Folder");
		(folder :: Instance).Name = "Mesh";
		(folder :: Instance).Parent = server
	end
	return folder
end

function Mesh.ready(name: string): boolean
	local folder = store()
	return folder ~= nil and folder:GetAttribute(name) == true
end

-- server: muat satu berkas; hasilnya disimpan sehingga hanya sekali
local loading: { [string]: boolean } = {}
function Mesh.load(name: string): boolean
	local folder = store()
	if not folder then
		folder = Instance.new("Folder");
		(folder :: Instance).Name = "Mesh";
		(folder :: Instance).Parent = ReplicatedStorage
	end
	local root = folder :: Instance
	while loading[name] do
		task.wait(0.1)
	end
	if root:GetAttribute(name) ~= nil then
		return root:GetAttribute(name) == true
	end
	loading[name] = true
	local ok = false
	if MeshId[name] then
		for attempt = 1, 3 do
			local fine, result = pcall(function()
				local model = game:GetService("InsertService"):LoadAsset(MeshId[name])
				local good = Mesh.prepare(name, model, vault(name) :: Instance)
				model:Destroy()
				return good
			end)
			if fine then
				ok = result
				if not ok then
					warn("Mesh " .. name .. " tidak cocok, memakai bentuk dasar")
				end
				break
			end
			warn("Mesh " .. name .. " gagal dimuat (" .. attempt .. "):", result)
			task.wait(attempt)
		end
	end
	root:SetAttribute(name, ok)
	loading[name] = nil
	return ok
end

-- klien: tunggu keputusan server supaya kartu dan karakter langsung memakai bentuk yang benar
function Mesh.await(name: string, seconds: number): boolean
	local folder = ReplicatedStorage:WaitForChild("Mesh", seconds)
	local stop = os.clock() + seconds
	while folder and folder:GetAttribute(name) == nil and os.clock() < stop do
		task.wait(0.1)
	end
	if not folder or folder:GetAttribute(name) ~= true then
		return false
	end
	local group = folder:WaitForChild(name, seconds)
	return group ~= nil
end

function Mesh.clone(name: string, id: string): MeshPart?
	local folder = vault(name)
	local group = folder and folder:FindFirstChild(name)
	local p = group and group:FindFirstChild(id)
	return if p then p:Clone() :: MeshPart else nil
end

-- ganti benda dasar satu peta dengan mesh detail. Petak dan lantai tetap ada, hanya tak terlihat, untuk ketukan dan pijakan.
function Mesh.dress(world: Model, name: string)
	if not Mesh.ready(name) then
		return
	end
	for _, d in world:GetDescendants() do
		if d:IsA("BasePart") and Kit.carved(d) then
			if d.CanCollide or (d.Parent and d.Parent.Name == "Petak") then
				d.Transparency = 1
				d.CastShadow = false
			else
				d:Destroy()
			end
		end
	end
	local plain = Instance.new("Model")
	plain.Name = "Detail"
	local tower = world:FindFirstChild("Mercusuar") or plain
	for _, e in Mesh.entries(name) do
		local p = Mesh.clone(name, e.id)
		if p then
			p.Parent = if e.group == "m" then tower else plain
		end
	end
	plain.Parent = world
end

return Mesh
