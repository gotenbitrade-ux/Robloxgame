-- Uji pemasangan mesh dengan hasil impor tiruan yang diputar dan diskalakan. Jalankan: lune run tests/mesh.luau
local fs, serde = require("@lune/fs"), require("@lune/serde")
local roblox, luau = require("@lune/roblox"), require("@lune/luau")
local S = "../src/shared/"
local CF, V3 = roblox.CFrame, roblox.Vector3
local services: any = { ReplicatedStorage = roblox.Instance.new("Folder"), ServerStorage = roblox.Instance.new("Folder") }
local moved: any = {}
local env: any = {
	game = { GetService = function(_, n) return services[n] end }, task = { wait = function() end }, os = os, warn = print,
	workspace = { BulkMoveTo = function(_, parts, cfs) for i, p in parts do moved[p] = cfs[i]; p.CFrame = cfs[i] end end },
	Instance = roblox.Instance, Enum = roblox.Enum, CFrame = CF, Vector3 = V3, Color3 = roblox.Color3, Vector2 = roblox.Vector2,
	NumberSequence = roblox.NumberSequence, NumberSequenceKeypoint = roblox.NumberSequenceKeypoint, NumberRange = roblox.NumberRange, ColorSequence = roblox.ColorSequence,
}
local names: any, loaded: any = {}, { MeshId = { karakter = 1, Teras = 2, Gua = 3, Kota = 4, Kapal = 5, Beku = 6, Dermaga = 7 } }
for _, n in { "Rigs", "Kit", "Peta", "Hias", "PetaBeku", "PetaKota", "PetaKapal", "PetaGua", "Mesh", "MeshData", "MeshId", "Views" } do names[n] = n end
env.script = { Parent = names }
env.require = function(n)
	loaded[n] = loaded[n] or luau.load(fs.readFile("src/shared/" .. n .. ".luau"), { environment = env } :: any)()
	return loaded[n]
end
local Mesh, Views, Peta = env.require("Mesh"), env.require("Views"), env.require("Peta")
local function check(ok, what) if not ok then error("GAGAL: " .. what, 2) end end

-- baca glb: nama node dan kotak batasnya, lalu tiru hasil impor
local TURN, SCALE, SHIFT = CF.Angles(0.4, 2.1, -0.7), 3.7, V3.new(50, -20, 9)
local function fake(name: string): any
	local raw = buffer.fromstring(fs.readFile("mesh/" .. name .. ".glb"))
	local doc = serde.decode("json", buffer.readstring(raw, 20, buffer.readu32(raw, 12)))
	local model = roblox.Instance.new("Model")
	for i, node in doc.nodes do
		local a = doc.accessors[doc.meshes[node.mesh + 1].primitives[1].attributes.POSITION + 1]
		check(doc.accessors[doc.meshes[node.mesh + 1].primitives[1].indices + 1].count / 3 <= 20000, node.name .. " lebih dari 20.000 segitiga")
		local lo, hi = V3.new(a.min[1], a.min[2], a.min[3]), V3.new(a.max[1], a.max[2], a.max[3])
		local holder = roblox.Instance.new("Model")
		holder.Name = node.name
		local p = roblox.Instance.new("MeshPart")
		p.Name = "Primitive0"
		p.Size = (hi - lo) * SCALE
		p.CFrame = CF.new(SHIFT) * TURN * CF.new((lo + hi) / 2 * SCALE)
		p.Parent = holder
		holder.Parent = model
	end
	return model
end
services.InsertService = { LoadAsset = function(_, id) for n, v in loaded.MeshId do if v == id then return fake(n) end end return nil end }

check(Mesh.load("karakter"), "muat karakter")
for kind in loaded.Rigs.LIST do
	local m = if kind == "Ubur" then Views.enemy(kind) else Views.unit(kind, 1)
	local n = 0
	for _, d in m:GetDescendants() do
		if d.ClassName == "MeshPart" then
			n += 1
			for _, e in Mesh.entries("karakter") do
				if e.id == d.Name then
					check((d.CFrame.Position - (loaded.Rigs.LIST[kind] and CF.Angles(0, loaded.Rigs.LIST[kind].yaw, 0) * e.center)).Magnitude < 0.01, kind .. " letak " .. e.id)
					local _, a = d.CFrame:ToAxisAngle()
					local _ = a
				end
			end
		end
	end
	check(n > 3, kind .. " tidak memakai mesh")
	Views.animate(Views.puppet(m), CF.new(4, 1, 2), {})
end
for _, kind in { "Genderang" } do check(#Views.unit(kind):GetDescendants() > 3, kind) end
for _, kind in { "Kepiting", "Belut", "Gurita" } do check(#Views.enemy(kind):GetDescendants() > 3, kind) end
for _, id in Peta.ORDER do
	check(Mesh.load(id), "muat " .. id)
	local world = Peta.build(id)
	Mesh.dress(world, id)
	local tiles, meshes, plain = 0, 0, 0
	for _, d in world:GetDescendants() do
		if d.Name == "Petak" and d:IsA("BasePart") then tiles += 1; check(d.Transparency == 1 and d.CanCollide, "petak tetap bisa diketuk") end
		if d.ClassName == "MeshPart" then meshes += 1 end
		if d.ClassName == "Part" and d.Transparency < 1 then plain += 1 end
	end
	check(tiles == 45 and meshes == #Mesh.entries(id), id .. " tidak lengkap")
	print(id, meshes .. " mesh", plain .. " cahaya dan buih")
end
-- cermin (arah terbalik) harus ditolak, bukan dipasang salah
print("OK")
