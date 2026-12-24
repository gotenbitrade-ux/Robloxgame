-- Mengambil bentuk, gerakan, efek, kamera, dan peta dari kode game untuk versi web.
-- Dipanggil oleh bangun.mjs dari folder utama repo: lune run alat/web/ambil.luau <folder keluaran>
local process = require("@lune/process")
math.randomseed(1) -- hasil selalu sama, jadi versi web hanya berubah bila game berubah
local fs, serde = require("@lune/fs"), require("@lune/serde")
local roblox, luau = require("@lune/roblox"), require("@lune/luau")
local S, OUT = "src/shared/", process.args[1] .. "/"
local Rigs, Anim = require("../../src/shared/Rigs") :: any, require("../../src/shared/Anim") :: any
local function r(n) return math.round(n * 1000) / 1000 end
local out: any = { colors = Rigs.COLORS, rigs = {}, clips = {} }
for kind, rig in Rigs.LIST do
	out.rigs[kind] = rig
	out.clips[kind] = {}
	for name, clip in Anim.CLIPS[kind] do
		local n = math.round(clip.length * 30)
		local tracks: any = {}
		for i = 0, n do
			local t = math.min(i / n * clip.length, clip.length - 1e-6)
			for joint, o in clip.pose(t) do
				tracks[joint] = tracks[joint] or {}
				local f = {}
				for k = 1, 7 do f[k] = r(o[k] or (if k == 7 then 1 else 0)) end
				tracks[joint][i + 1] = f
			end
		end
		out.clips[kind][name] = { length = clip.length, loop = clip.loop, n = n, tracks = tracks }
	end
end
-- jalankan Views.luau asli dengan datatype Roblox dari Lune
local moved = 0
local ws = { BulkMoveTo = function(_, parts, cfs) moved = #parts; for i, p in parts do p.CFrame = cfs[i] end end }
local env: any = { workspace = ws, Instance = roblox.Instance, Enum = roblox.Enum, CFrame = roblox.CFrame, Vector3 = roblox.Vector3, Color3 = roblox.Color3,
	NumberSequence = roblox.NumberSequence, NumberSequenceKeypoint = roblox.NumberSequenceKeypoint, NumberRange = roblox.NumberRange, ColorSequence = roblox.ColorSequence, Vector2 = roblox.Vector2 }
local names = {}
for _, n in { "Rigs", "Kit", "Peta", "Hias", "PetaBeku", "PetaKota", "PetaKapal", "PetaGua", "Mesh" } do names[n] = n end
env.script = { Parent = names }
local loaded: any = { Rigs = Rigs, Mesh = { DATA = { rigs = {}, maps = {} }, ready = function() return false end } }
env.require = function(n) loaded[n] = loaded[n] or luau.load(fs.readFile(S .. n .. ".luau"), { environment = env } :: any)(); return loaded[n] end
local Views, Peta = luau.load(fs.readFile(S .. "Views.luau"), { environment = env } :: any)(), env.require("Peta")
-- karakter tanpa sendi: satu sendi "badan" berisi cahaya bawaannya; geraknya sama seperti di klien Roblox
for _, kind in { "Genderang", "Kepiting", "Belut", "Gurita" } do
	local foe = kind ~= "Genderang"
	local model = if foe then Views.enemy(kind) else Views.unit(kind)
	local parts = {}
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") and d.Material.Name == "Neon" then
			local c, name = d.CFrame, kind .. #parts
			local a, b, g = c:ToEulerAnglesXYZ()
			local ok, n = pcall(function() return (d :: any).Shape.Name end)
			out.colors[name] = { math.round(d.Color.R * 255), math.round(d.Color.G * 255), math.round(d.Color.B * 255) }
			table.insert(parts, {
				joint = "badan", color = name, material = "neon", pos = { c.X, c.Y, c.Z }, rot = { a, b, g }, size = { d.Size.X, d.Size.Y, d.Size.Z },
				shape = if ok and n == "Ball" then "bola" elseif ok and n == "Cylinder" then "tabung" else "kotak",
			})
		end
	end
	out.rigs[kind] = { joints = { { name = "badan", pivot = { 0, 0, 0 } } }, parts = parts, yaw = 0, height = if kind == "Gurita" then 12 elseif foe then 6 else 7 }
	local track, length = {}, math.pi * 2
	for i = 0, 180 do
		local t = i / 180 * length
		track[i + 1] = if foe then { 0, r(math.sin(t * 3) * 0.35 + 0.35), 0, 0, r(math.sin(t * 2) * 0.12), 0, 1 } else { 0, 0, 0, 0, 0, 0, 1 }
	end
	out.clips[kind] = { diam = { length = length, loop = true, n = 180, tracks = { akar = track } } }
end
out.maps, out.order = {}, Peta.ORDER
for _, id in Peta.ORDER do
	local world, list, mist, pita, cuaca = Views.world(id), {}, {}, {}, ""
	local tw = Peta.LIST[id].tower
	for _, d in world:GetDescendants() do
		if d:IsA("BasePart") then
			local c = d.CFrame
			local rgb = { math.round(d.Color.R * 255), math.round(d.Color.G * 255), math.round(d.Color.B * 255) }
			if d.Name == "Kabut" then
				table.insert(mist, { r(c.X), r(c.Y), r(c.Z), r(d.Size.X), rgb[1], rgb[2], rgb[3] })
			elseif d.Name == "Pita" then
				table.insert(pita, { r(c.X), r(c.Y - d.Size.Y / 2), r(c.Z), r(d.Size.X), r(d.Size.Y), rgb[1], rgb[2], rgb[3], if d:GetAttribute("Turun") then 1 else 0, d:GetAttribute("Bening") })
			elseif d.Name == "Cuaca" then
				local rate = d:FindFirstChildOfClass("ParticleEmitter").Rate
				cuaca = if rate > 100 then "hujan" elseif rate > 30 then "salju" else "gelembung"
			elseif d.Transparency < 1 and not env.require("Kit").carved(d) then
				local a, b, g = c:ToEulerAnglesXYZ()
				local top = d.Parent.Name
				local flat = math.sqrt((c.X - tw[1]) ^ 2 + (c.Z - tw[2]) ^ 2)
				local group = if top == "Sinar" then "s" elseif top == "Mercusuar" or (top == "Hiasan" and flat < 5.5) then "m" elseif top == "Petak" then "p" else ""
				local ok, n = pcall(function() return (d :: any).Shape.Name end)
				local shape = if d:FindFirstChildOfClass("SpecialMesh") then "Ball" elseif ok then n else "Block"
				local function q(n) return math.round(n * 100) / 100 end
				table.insert(list, { q(c.X), q(c.Y), q(c.Z), r(a), r(b), r(g), q(d.Size.X), q(d.Size.Y), q(d.Size.Z), rgb[1], rgb[2], rgb[3], d.Material.Name, shape, r(d.Transparency), group })
			end
		end
	end
	local hub = world:FindFirstChild("Sinar").PrimaryPart.CFrame
	out.maps[id] = { name = Peta.LIST[id].name, tower = tw, horn = Peta.LIST[id].horn, zoom = Peta.LIST[id].zoom or 1.6, storm = Peta.LIST[id].storm == true, hub = { r(hub.X), r(hub.Z) } }
	fs.writeFile(OUT .. "map-" .. string.lower(id) .. ".json", serde.encode("json", { parts = list, mist = mist, pita = pita, cuaca = cuaca }))
end
local Efek, Kamera = require("../../src/shared/Efek") :: any, require("../../src/shared/Kamera") :: any
out.fx = { JEJAK = Efek.JEJAK, TRAIL = Efek.TRAIL, GAP = Efek.TRAIL_GAP, SWEEP = Efek.SWEEP_GAP, LEDAKAN = Efek.LEDAKAN }
for _, n in Efek.NAMES do out.fx[n] = {}; for i = 1, 5 do
	local l = Efek.make(n)
	for _, g in l do for k = 1, 3 do g.vel[k] = r(g.vel[k]) end; g.from = r(g.from); g.to = r(g.to); g.life = r(g.life) end
	out.fx[n][i] = l
end end
out.cam = Kamera.VIEWS
fs.writeFile(OUT .. "data.json", serde.encode("json", out))
