-- Uji bentuk dan gerakan karakter. Jalankan: luau tests/anim.luau
local Config = require("../src/shared/Config") :: any
local Rigs = require("../src/shared/Rigs") :: any
local Anim = require("../src/shared/Anim") :: any

local function check(ok, what) if not ok then error("GAGAL: " .. what, 2) end end
local function finite(n) return type(n) == "number" and n == n and math.abs(n) < 100 end

for kind, rig in Rigs.LIST do
	check(Config.UNITS[kind] or Config.ENEMIES[kind], kind .. " tidak dikenal")
	local joints = { akar = true }
	for _, j in rig.joints do
		check(not joints[j.name], "sendi ganda " .. j.name)
		check(j.parent == nil or joints[j.parent], "induk harus lebih dulu: " .. j.name)
		joints[j.name] = true
	end
	for _, p in rig.parts do
		check(joints[p.joint] and p.joint ~= "akar", kind .. " sendi balok " .. p.joint)
		check(Rigs.COLORS[p.color], "warna " .. p.color)
		for i = 1, 3 do check(p.size[i] > 0.04 and finite(p.pos[i]) and finite(p.rot[i]), kind .. " ukuran/posisi") end
	end
	check(#rig.parts <= 80, kind .. " terlalu banyak balok")
	for name, clip in Anim.CLIPS[kind] do
		for t = 0, clip.length, 1 / 60 do
			for joint, o in clip.pose(t) do
				check(joints[joint], `{kind}.{name} menggerakkan sendi asing {joint}`)
				for _, n in o do check(finite(n), `{kind}.{name} angka rusak`) end
			end
		end
		if clip.loop then -- awal dan akhir gerakan berulang harus menyambung
			local a, b = clip.pose(0), clip.pose(clip.length - 1e-6)
			for joint, o in a do for i, n in o do
				check(math.abs(n - b[joint][i]) < 0.01, `{kind}.{name} tidak menyambung di {joint}`)
			end end
		end
	end
	local p = Anim.new(kind)
	for _ = 1, 120 do Anim.step(p, 1 / 60) end
	check(p.clip == "diam", "kembali ke gerakan dasar")
	print(kind, #rig.parts .. " balok", "OK")
end

local p = Anim.new("Ubur")
for _ = 1, 60 do Anim.step(p, 1 / 60) end
Anim.setBase(p, "serang"); check(p.clip == "serang", "mulai menyerang")
Anim.play(p, "mati")
for _ = 1, 120 do Anim.step(p, 1 / 60) end
check(p.clip == "mati", "tetap roboh")
