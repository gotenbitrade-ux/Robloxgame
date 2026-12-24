-- Mengambil semua bentuk dasar dari kode game (karakter dan peta) menjadi bentuk.json untuk dipahat.
-- Jalankan dari folder ini: lune run ambil.luau <berkas keluaran>
local fs, serde, process = require("@lune/fs"), require("@lune/serde"), require("@lune/process")
local roblox, luau = require("@lune/roblox"), require("@lune/luau")
local S = "../../src/shared/"
local env: any = {
	workspace = {}, Instance = roblox.Instance, Enum = roblox.Enum, CFrame = roblox.CFrame, Vector3 = roblox.Vector3, Color3 = roblox.Color3,
	NumberSequence = roblox.NumberSequence, NumberSequenceKeypoint = roblox.NumberSequenceKeypoint, NumberRange = roblox.NumberRange,
	ColorSequence = roblox.ColorSequence, Vector2 = roblox.Vector2,
}
local names: any, loaded: any = {}, { Mesh = { DATA = { rigs = {}, maps = {} }, ready = function() return false end } }
for _, n in { "Rigs", "Kit", "Peta", "Hias", "PetaBeku", "PetaKota", "PetaKapal", "PetaGua", "Mesh", "Views" } do
	names[n] = n
end
env.script = { Parent = names }
env.require = function(n)
	loaded[n] = loaded[n] or luau.load(fs.readFile(S .. n .. ".luau"), { environment = env } :: any)()
	return loaded[n]
end
local Rigs, Kit, Peta, Views = env.require("Rigs"), env.require("Kit"), env.require("Peta"), env.require("Views")

local function dump(d: any, group: string): any
	local c = d.CFrame
	local ok, n = pcall(function() return d.Shape.Name end)
	local x, y, z, a, b, e, f, g, h, i, j, k = c:GetComponents()
	return {
		p = { x, y, z }, r = { a, b, e, f, g, h, i, j, k }, s = { d.Size.X, d.Size.Y, d.Size.Z },
		c = { math.round(d.Color.R * 255), math.round(d.Color.G * 255), math.round(d.Color.B * 255) },
		m = d.Material.Name, t = d.Transparency, g = group,
		b = if d:FindFirstChildOfClass("SpecialMesh") then "bola" elseif ok and n == "Cylinder" then "tabung" elseif ok and n == "Ball" then "bola" else "kotak",
	}
end
local out: any = { rigs = Rigs.LIST, colors = Rigs.COLORS, statis = {}, maps = {} }
for _, kind in { "Genderang", "Kepiting", "Belut", "Gurita" } do
	local model = if kind == "Genderang" then Views.unit(kind) else Views.enemy(kind)
	local list = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and Kit.carved(d) then table.insert(list, dump(d, "")) end
	end
	out.statis[kind] = list
end
for _, id in Peta.ORDER do
	local list = {}
	local tw = Peta.LIST[id].tower
	for _, d in Peta.build(id):GetDescendants() do
		if d:IsA("BasePart") and Kit.carved(d) then
			local near = d.Parent.Name == "Hiasan" and math.sqrt((d.CFrame.X - tw[1]) ^ 2 + (d.CFrame.Z - tw[2]) ^ 2) < 5.5
			table.insert(list, dump(d, if near or d.Parent.Name == "Mercusuar" then "m" elseif d.Parent.Name == "Petak" then "p" else ""))
		end
	end
	out.maps[id] = list
	print(id, #list)
end
fs.writeFile(process.args[1], serde.encode("json", out))
