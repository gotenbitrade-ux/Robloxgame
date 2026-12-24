-- Bentuk karakter beranimasi, ditulis sebagai angka biasa (tanpa API Roblox) supaya bisa diuji.
-- Semua karakter menghadap +X. Tiap balok menempel ke satu sendi; sendi digerakkan oleh Anim.luau.
local Rigs = {}

export type Vec = { number }
export type Piece = {
	joint: string, shape: string, size: Vec, pos: Vec, rot: Vec,
	color: string, material: string?, transparency: number?, light: boolean?,
}
export type Joint = { name: string, parent: string?, pivot: Vec, scales: boolean? }
export type Rig = { joints: { Joint }, parts: { Piece }, yaw: number, height: number, muzzle: Vec? }

Rigs.COLORS = {
	kuningan = { 205, 145, 52 }, emas = { 240, 184, 78 }, perunggu = { 104, 74, 50 }, kaca = { 255, 190, 70 },
	cahaya = { 255, 226, 130 }, hitam = { 30, 24, 28 }, putih = { 255, 255, 255 },
	krem = { 244, 216, 184 }, koral = { 238, 150, 104 }, oranye = { 240, 104, 48 }, merah = { 206, 58, 40 },
	kayu = { 196, 172, 136 }, kayuTua = { 156, 132, 100 }, kelp = { 24, 104, 82 }, kelpTua = { 14, 68, 60 },
	kelpMuda = { 74, 146, 74 }, tali = { 190, 148, 84 }, teritip = { 232, 222, 200 }, mata = { 255, 186, 50 },
} :: { [string]: Vec }

local PI = math.pi

local function builder()
	local rig: Rig = { joints = {}, parts = {}, yaw = 0, height = 7 }
	local b = { rig = rig }
	function b.joint(name: string, parent: string?, x: number, y: number, z: number, scales: boolean?)
		table.insert(rig.joints, { name = name, parent = parent, pivot = { x, y, z }, scales = scales })
	end
	function b.add(joint: string, shape: string, size: Vec, pos: Vec, color: string, material: string?, rot: Vec?): Piece
		local p: Piece = { joint = joint, shape = shape, size = size, pos = pos, rot = rot or { 0, 0, 0 }, color = color, material = material }
		table.insert(rig.parts, p)
		return p
	end
	-- silinder tegak
	function b.drum(joint: string, h: number, d: number, pos: Vec, color: string, material: string?): Piece
		return b.add(joint, "tabung", { h, d, d }, pos, color, material, { 0, 0, PI / 2 })
	end
	-- batang dari titik a ke titik c
	function b.limb(joint: string, a: Vec, c: Vec, thick: number, color: string, shape: string?, material: string?, thin: number?): Piece
		local dx, dy, dz = c[1] - a[1], c[2] - a[2], c[3] - a[3]
		local len = math.sqrt(dx * dx + dy * dy + dz * dz)
		return b.add(joint, shape or "bola", { len, thin or thick, thick },
			{ (a[1] + c[1]) / 2, (a[2] + c[2]) / 2, (a[3] + c[3]) / 2 }, color, material,
			{ 0, math.atan2(-dz, dx), math.asin(math.clamp(dy / len, -1, 1)) })
	end
	return b
end

---------------------------------------------------------------- lentera
local function lentera(): Rig
	local b = builder()
	b.joint("badan", nil, 0, 1.3, 0)
	b.joint("cincin", "badan", 0, 5.2, 0)
	b.joint("cahaya", "badan", 0, 2.9, 0, true)
	b.joint("mata", "badan", 0, 2.9, 0, true)
	b.add("badan", "bola", { 3, 1.2, 3 }, { 0, 1.35, 0 }, "perunggu", "logam")
	b.drum("badan", 0.55, 3.9, { 0, 1.7, 0 }, "kuningan", "logam")
	local glass = b.drum("badan", 1.9, 3.4, { 0, 2.9, 0 }, "kaca", "kaca")
	glass.transparency = 0.45
	b.drum("badan", 0.55, 4.3, { 0, 4.05, 0 }, "kuningan", "logam")
	b.add("badan", "bola", { 3.7, 1.7, 3.7 }, { 0, 4.3, 0 }, "perunggu", "logam")
	b.drum("badan", 0.3, 1.6, { 0, 5.1, 0 }, "kuningan", "logam")
	for i = 0, 5 do
		local a = (i + 0.5) * PI / 3
		local c, s = math.cos(a), math.sin(a)
		b.limb("badan", { c * 1.72, 1.8, s * 1.72 }, { c * 1.72, 4, s * 1.72 }, 0.32, "kuningan", "tabung", "logam")
		b.add("badan", "bola", { 0.36, 0.36, 0.36 }, { c * 2.12, 4.05, s * 2.12 }, "emas", "logam")
	end
	local glow = b.add("cahaya", "bola", { 2, 2, 2 }, { 0, 2.9, 0 }, "cahaya", "neon")
	glow.light = true
	for _, s in { -1, 1 } do
		b.add("mata", "bola", { 0.22, 0.75, 0.48 }, { 1.7, 3, 0.42 * s }, "hitam")
		b.add("mata", "bola", { 0.12, 0.22, 0.18 }, { 1.81, 3.17, 0.42 * s - 0.05 }, "putih", "neon")
	end
	for i = 0, 7 do
		local a, c = i * PI / 4, (i + 1) * PI / 4
		b.limb("cincin", { 0, 5.85 + math.sin(a) * 0.62, math.cos(a) * 0.62 }, { 0, 5.85 + math.sin(c) * 0.62, math.cos(c) * 0.62 }, 0.27, "emas", "tabung", "logam")
	end
	for i = 1, 4 do
		local a = (i - 0.5) * PI / 2
		local c, s = math.cos(a), math.sin(a)
		local j = "kaki" .. i
		b.joint(j, nil, c * 1.1, 1.3, s * 1.1)
		b.limb(j, { c * 1.1, 1.3, s * 1.1 }, { c * 2.1, 0.9, s * 2.1 }, 0.6, "perunggu", "tabung", "logam")
		b.add(j, "bola", { 1.05, 1.05, 1.05 }, { c * 2.2, 0.8, s * 2.2 }, "perunggu", "logam")
		b.drum(j, 0.6, 1.25, { c * 2.3, 0.3, s * 2.3 }, "perunggu", "logam")
		b.add(j, "bola", { 0.42, 0.42, 0.42 }, { c * 2.65, 0.95, s * 2.65 }, "emas", "logam")
	end
	b.rig.yaw = -PI / 3 -- wajah agak menoleh ke kamera
	return b.rig
end

---------------------------------------------------------------- kepiting meriam
local function kepiting(): Rig
	local b = builder()
	b.joint("badan", nil, 0, 1.3, 0)
	b.joint("mata", "badan", 0.9, 2, 0)
	b.joint("cangkang", "badan", -0.8, 1.4, 0)
	b.joint("laras", "cangkang", -0.4, 4.2, 0)
	b.add("badan", "bola", { 2.8, 1.8, 2.6 }, { 0.5, 1.5, 0 }, "oranye")
	b.add("badan", "bola", { 2.6, 1, 2.4 }, { -0.8, 1.1, 0 }, "merah")
	for _, s in { -1, 1 } do
		b.limb("mata", { 0.95, 1.9, 0.5 * s }, { 1.35, 2.95, 0.6 * s }, 0.36, "oranye")
		b.add("mata", "bola", { 0.85, 0.85, 0.85 }, { 1.45, 3.05, 0.6 * s }, "hitam")
		b.add("mata", "bola", { 0.26, 0.26, 0.26 }, { 1.72, 3.32, 0.6 * s + 0.12 }, "putih", "neon")
	end
	-- cangkang: badan besar, garis koral, lalu lingkaran mengecil di kedua sisi
	b.add("cangkang", "bola", { 4.4, 4.2, 3.4 }, { -1.5, 2.75, 0 }, "krem")
	for _, s in { -1, 1 } do
		b.add("cangkang", "bola", { 4.42, 4.22, 0.7 }, { -1.5, 2.75, 0.5 * s }, "koral")
		for i, d in { 3.3, 2.5, 1.7, 0.9 } do
			b.add("cangkang", "bola", { d, d, 1 }, { -1.5 - i * 0.07, 2.75 + i * 0.05, (0.98 + i * 0.2) * s }, if i % 2 == 1 then "koral" else "krem")
		end
	end
	local tilt = 0.3
	local ux, uy = math.cos(tilt), math.sin(tilt)
	local function barrel(at: number, h: number, d: number, color: string, material: string?)
		b.add("laras", "tabung", { h, d, d }, { -0.6 + ux * at, 4.2 + uy * at, 0 }, color, material, { 0, 0, tilt })
	end
	barrel(0.1, 0.7, 2.2, "perunggu", "logam")
	barrel(1.1, 1.9, 1.45, "kuningan", "logam")
	barrel(1.2, 0.3, 1.75, "emas", "logam")
	barrel(2.2, 0.55, 1.9, "emas", "logam")
	barrel(2.46, 0.08, 1.3, "hitam")
	b.rig.muzzle = { 2.1, 5, 0 }
	for i, s in { -1, 1 } do
		local j, f = "capit" .. i, "jari" .. i
		b.joint(j, "badan", 1, 1.4, 1.1 * s)
		b.joint(f, j, 2.7, 1.2, 1.2 * s)
		b.limb(j, { 0.9, 1.4, 1 * s }, { 2, 1.15, 1.75 * s }, 0.7, "merah")
		b.add(j, "bola", { 1.7, 1.2, 1.35 }, { 2.35, 1.2, 1.6 * s }, "oranye")
		b.limb(j, { 2.6, 1.2, 2 * s }, { 3.8, 1.1, 1.5 * s }, 0.6, "oranye")
		b.limb(f, { 2.6, 1.2, 1.2 * s }, { 3.6, 1.1, 0.95 * s }, 0.5, "merah")
	end
	for i = 1, 6 do
		local s = if i <= 3 then -1 else 1
		local x = ({ 0.4, -0.7, -1.8 })[(i - 1) % 3 + 1]
		local out = x + (x + 0.7) * 0.4
		local j = "kaki" .. i
		b.joint(j, nil, x, 1.3, 0.9 * s)
		b.limb(j, { x, 1.2, 0.8 * s }, { out, 1.55, 2.2 * s }, 0.7, "merah")
		b.limb(j, { out, 1.65, 2.1 * s }, { out + (x + 0.7) * 0.2, 0, 2.85 * s }, 0.62, "oranye")
	end
	return b.rig
end

---------------------------------------------------------------- monster rumput laut
local function monster(): Rig
	local b = builder()
	b.joint("badan", nil, 0, 2, 0)
	b.joint("kepala", "badan", 0.5, 4.8, 0)
	b.joint("helai", "badan", -0.2, 5.4, 0)
	b.add("badan", "bola", { 2.5, 3.8, 3.1 }, { 0, 3.5, 0 }, "kelpTua")
	b.drum("badan", 0.4, 2.75, { 0, 2.4, 0 }, "tali")
	b.add("badan", "bola", { 0.6, 0.7, 0.7 }, { 1.4, 2.4, 0 }, "tali")
	for _, s in { -1, 1 } do
		b.limb("badan", { 1.45, 2.3, 0.12 * s }, { 1.55, 1.3, 0.25 * s }, 0.26, "tali", "tabung")
	end
	for i = 0, 6 do
		local a = (i + 0.5) * PI * 2 / 7
		local c, s = math.cos(a), math.sin(a)
		b.limb("badan", { c * 1.1, 2.4, s * 1.2 }, { c * 1.45, 1.1, s * 1.6 }, 0.85, if i % 2 == 0 then "kelp" else "kelpTua", nil, nil, 0.35)
	end
	-- kepala kayu dengan mata menyala dan mulut retak
	b.add("kepala", "bola", { 1.8, 2.3, 1.9 }, { 1.05, 5.1, 0 }, "kayu", "kayu")
	for _, s in { -1, 1 } do
		b.add("kepala", "bola", { 0.24, 0.36, 0.52 }, { 1.82, 5.25, 0.38 * s }, "mata", "neon", { 0.4 * s, 0, 0 })
	end
	for i = -1, 2 do
		local z = (i - 0.5) * 0.28
		b.add("kepala", "kotak", { 0.14, 0.13, 0.36 }, { 1.83, 4.62, z }, "hitam", nil, { if i % 2 == 0 then 0.6 else -0.6, 0, 0 })
	end
	-- rumput laut: rambut tebal yang membingkai wajah
	local greens = { "kelp", "kelpTua", "kelpMuda" }
	b.add("kepala", "bola", { 2.3, 1.1, 2.3 }, { 0.75, 6.1, 0 }, "kelp")
	for i = 0, 6 do
		local a = 0.8 + i * (PI * 2 - 1.6) / 6
		local c, s = math.cos(a), math.sin(a)
		local color = greens[i % 3 + 1]
		b.limb("kepala", { 0.7 + c * 0.4, 6.4, s * 0.4 }, { 0.6 + c * 1.35, 5.1, s * 1.5 }, 1.2, color, nil, nil, 0.5)
		b.joint("rambut" .. (i + 1), "kepala", 0.6 + c * 1.2, 5.4, s * 1.35)
		b.limb("rambut" .. (i + 1), { 0.6 + c * 1.2, 5.5, s * 1.35 }, { 0.6 + c * 1.6, 3.5, s * 1.75 }, 1, color, nil, nil, 0.4)
	end
	b.limb("kepala", { 1.1, 6.5, 0.15 }, { 1.85, 5.75, -0.35 }, 0.6, "kelpMuda", nil, nil, 0.35)
	b.limb("kepala", { 1.1, 6.5, -0.1 }, { 1.8, 5.85, 0.45 }, 0.55, "kelp", nil, nil, 0.35)
	-- helai panjang di bahu dan punggung
	for i = 0, 5 do
		local a = PI / 2 + (i + 0.5) * PI / 6
		local c, s = math.cos(a), math.sin(a)
		b.limb("helai", { c * 0.7, 5, s * 1.1 }, { c * 1.9, if i % 2 == 0 then 1.9 else 2.6, s * 2.1 }, 1.25, greens[(i + 1) % 3 + 1], nil, nil, 0.45)
	end
	for _, s in { -1, 1 } do
		b.limb("helai", { 0.1, 5.1, 0.8 * s }, { 0.35, 3.5, 2.5 * s }, 1.5, "kelp", nil, nil, 0.7)
	end
	for i, s in { -1, 1 } do
		local u, f = "lengan" .. i, "tangan" .. i
		b.joint(u, "badan", 0.2, 4.4, 1.4 * s)
		b.joint(f, u, 0.5, 3.1, 2.4 * s)
		b.limb(u, { 0.1, 4.7, 1.1 * s }, { 0.5, 2.9, 2.5 * s }, 1.05, "kayuTua", nil, "kayu")
		b.limb(f, { 0.4, 3.3, 2.35 * s }, { 1, 1.3, 2.65 * s }, 1.25, "kayu", nil, "kayu")
		b.add(f, "bola", { 1.3, 1.2, 1.3 }, { 1.1, 1.35, 2.65 * s }, "kayu", "kayu")
		for k = -1, 1 do
			b.limb(f, { 1.3, 1.2, (2.65 + k * 0.4) * s }, { 1.75, 0.35, (2.6 + k * 0.4) * s }, 0.45, "kayuTua", nil, "kayu")
		end
		b.limb(f, { 0.75, 2.4, 2.9 * s }, { 0.8, 2.45, 3.3 * s }, 0.5, "teritip", "tabung")
		local l = "kaki" .. i
		b.joint(l, nil, 0, 2, 0.8 * s)
		b.limb(l, { 0, 2.3, 0.75 * s }, { 0, 0.3, 1 * s }, 1.3, "kayu", nil, "kayu")
		b.add(l, "bola", { 1.9, 0.9, 1.4 }, { 0.3, 0.42, 1 * s }, "kayuTua", "kayu")
	end
	-- bintang laut di bahu kiri
	for i = 0, 4 do
		local a = i * PI * 2 / 5 + PI / 2
		b.limb("lengan1", { 0.35, 4.3, -2.35 }, { 0.35 + math.cos(a) * 0.65, 4.3 + math.sin(a) * 0.55, -2.35 + math.sin(a) * 0.4 }, 0.36, "oranye")
	end
	b.rig.yaw = PI + 0.4
	b.rig.height = 7.8
	return b.rig
end

Rigs.LIST = { Tungku = lentera(), Meriam = kepiting(), Ubur = monster() } :: { [string]: Rig }

return Rigs
