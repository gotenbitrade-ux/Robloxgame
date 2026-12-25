-- Bentuk karakter beranimasi, ditulis sebagai angka biasa (tanpa API Roblox) supaya bisa diuji.
-- Semua karakter menghadap +X. Tiap balok menempel ke satu sendi; sendi digerakkan oleh Anim.luau.
local Rigs = {}

export type Vec = { number }
export type Piece = {
	joint: string, shape: string, size: Vec, pos: Vec, rot: Vec,
	color: string, material: string?, transparency: number?, light: boolean?,
}
-- scales: ukuran baloknya bisa berubah. grow: seluruh isi sendi ikut membesar dari porosnya. rest: skala saat tidak digerakkan.
export type Joint = { name: string, parent: string?, pivot: Vec, scales: boolean?, grow: boolean?, rest: number? }
export type Rig = { joints: { Joint }, parts: { Piece }, yaw: number, height: number, muzzle: Vec? }

Rigs.COLORS = {
	kuningan = { 205, 145, 52 }, emas = { 240, 184, 78 }, perunggu = { 104, 74, 50 }, kaca = { 255, 190, 70 },
	cahaya = { 255, 226, 130 }, hitam = { 30, 24, 28 }, putih = { 255, 255, 255 },
	krem = { 244, 216, 184 }, koral = { 238, 150, 104 }, oranye = { 240, 104, 48 }, merah = { 206, 58, 40 },
	kayu = { 196, 172, 136 }, kayuTua = { 156, 132, 100 }, kelp = { 24, 104, 82 }, kelpTua = { 14, 68, 60 },
	kelpMuda = { 74, 146, 74 }, ungu = { 92, 58, 132 }, unguTua = { 58, 36, 92 }, magenta = { 255, 96, 200 },
	pasir = { 222, 184, 140 }, batu = { 128, 120, 132 }, batuTua = { 92, 86, 102 }, batuMuda = { 158, 148, 154 }, lumut = { 96, 138, 62 },
	toska = { 54, 170, 176 }, toskaTua = { 30, 112, 132 }, perut = { 250, 236, 206 }, retak = { 46, 40, 52 }, bara = { 255, 140, 60 }, tali = { 190, 148, 84 }, teritip = { 232, 222, 200 }, mata = { 255, 186, 50 },
	hantu = { 92, 224, 188 }, hantuMuda = { 158, 246, 218 }, hantuMata = { 96, 246, 255 }, jas = { 52, 56, 104 }, jasTua = { 40, 40, 66 }, topi = { 222, 208, 184 }, karat = { 148, 78, 46 },
	jeli = { 156, 92, 236 }, jeliMuda = { 186, 104, 236 }, tembaga = { 224, 128, 48 }, karangMerah = { 232, 72, 100 }, karangOranye = { 246, 140, 40 }, karangUngu = { 180, 62, 200 },
} :: { [string]: Vec }

local PI = math.pi

local function builder()
	local rig: Rig = { joints = {}, parts = {}, yaw = 0, height = 7 }
	local b = { rig = rig }
	function b.joint(name: string, parent: string?, x: number, y: number, z: number, scales: boolean?, grow: boolean?, rest: number?)
		table.insert(rig.joints, { name = name, parent = parent, pivot = { x, y, z }, scales = scales, grow = grow, rest = rest })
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

---------------------------------------------------------------- landak laut (ranjau)
local function landak(): Rig
	local b = builder()
	b.joint("badan", nil, 0, 1.4, 0)
	b.joint("duri", "badan", 0, 1.4, 0, true, true)
	b.joint("ujung", "duri", 0, 1.4, 0, true)
	b.joint("mata", "badan", 1, 1.7, 0, true)
	b.add("badan", "bola", { 2.7, 2.4, 2.7 }, { 0, 1.4, 0 }, "ungu")
	for ring, info in { { 0.12, 8 }, { 0.62, 7 }, { 1.12, 5 } } do
		local up, count = info[1], info[2]
		for i = 1, count do
			local a = (i + ring * 0.5) / count * PI * 2
			local x, y, z = math.cos(a) * math.cos(up), math.sin(up), math.sin(a) * math.cos(up)
			local long = if (i + ring) % 2 == 0 then 2.9 else 2.45
			b.limb("duri", { x * 0.9, 1.4 + y * 0.8, z * 0.9 }, { x * long, 1.4 + y * long, z * long }, 0.5, if i % 2 == 0 then "ungu" else "unguTua")
			if (i + ring) % 2 == 0 then
				b.add("ujung", "bola", { 0.4, 0.4, 0.4 }, { x * long * 0.97, 1.4 + y * long * 0.97, z * long * 0.97 }, "magenta", "neon")
			end
		end
	end
	b.limb("duri", { 0, 2, 0 }, { 0, 4.3, 0 }, 0.5, "unguTua")
	local tip = b.add("ujung", "bola", { 0.55, 0.55, 0.55 }, { 0, 4.25, 0 }, "magenta", "neon")
	tip.light = true
	for _, s in { -1, 1 } do
		b.add("mata", "bola", { 0.3, 0.66, 0.6 }, { 1.22, 1.75, 0.42 * s }, "putih")
		b.add("mata", "bola", { 0.16, 0.34, 0.3 }, { 1.37, 1.78, 0.4 * s }, "hitam")
	end
	-- gundukan pasir tempat ia mengubur diri; diam di lantai
	b.joint("pasir", nil, 0, 0, 0)
	b.add("pasir", "bola", { 5.4, 1.2, 5.4 }, { 0, 0.1, 0 }, "pasir")
	for i = 1, 7 do
		local a = i / 7 * PI * 2
		b.add("pasir", "bola", { 1.1, 0.65, 0.9 }, { math.cos(a) * 2.5, 0.25, math.sin(a) * 2.5 }, if i % 2 == 0 then "batu" else "pasir", nil, { 0, a, 0 })
	end
	b.rig.yaw = -PI / 4
	return b.rig
end

---------------------------------------------------------------- batu kantuk (penghalang)
local function batu(): Rig
	local b = builder()
	b.joint("badan", nil, 0, 0, 0)
	b.joint("kepala", "badan", 0, 2.4, 0)
	b.joint("kelopak", "kepala", 1.7, 4.3, 0)
	b.joint("dagu", "badan", 1.4, 1.6, 0)
	b.joint("retak", "badan", 0, 3, 0, true, false, 0.01)
	b.add("badan", "kotak", { 3.4, 2.6, 4.4 }, { 0, 1.2, 0 }, "batuTua", "batu", { 0.05, 0.15, 0.04 })
	b.add("badan", "kotak", { 3.7, 2.2, 3.6 }, { -0.1, 1.2, 0 }, "batu", "batu", { -0.06, -0.5, 0.05 })
	b.add("kepala", "kotak", { 3, 3.2, 3.5 }, { 0, 3.9, 0 }, "batu", "batu", { 0.04, 0.08, 0.05 })
	b.add("kepala", "kotak", { 3, 2.8, 2.8 }, { 0, 4, 0 }, "batuMuda", "batu", { 0.1, 0.75, -0.08 })
	b.add("dagu", "kotak", { 1.5, 1.7, 2.1 }, { 1.4, 1.7, 0 }, "batuMuda", "batu", { 0.1, 0.12, 0.1 })
	b.add("dagu", "kotak", { 0.2, 0.18, 1.1 }, { 2.16, 2.2, 0 }, "retak", nil, { 0.05, 0.12, 0 })
	for i, s in { -1, 1 } do
		b.add("badan", "kotak", { 1.7, 1.7, 1.5 }, { 0.6, 0.8, 2.2 * s }, "batuMuda", "batu", { 0.3 * s, 0.4 * i, 0.2 })
		b.add("badan", "kotak", { 1.5, 1.4, 1.4 }, { -1.3, 0.7, 1.9 * s }, "batuTua", "batu", { 0.2, 0.6 * s, 0.3 })
		b.add("kepala", "bola", { 0.6, 1.05, 1.15 }, { 1.62, 4.05, 0.8 * s }, "putih")
		b.add("kepala", "bola", { 0.3, 0.42, 0.42 }, { 1.86, 3.92, 0.74 * s }, "hitam")
		b.add("kelopak", "kotak", { 0.66, 0.72, 1.4 }, { 1.72, 4.42, 0.82 * s }, "batuTua", "batu", { 0.08 * s, 0, 0.05 })
	end
	-- lumut dan rumput laut
	b.add("kepala", "bola", { 2.9, 0.8, 3 }, { -0.1, 5.55, 0 }, "lumut")
	for i = 1, 6 do
		local a = i / 6 * PI * 2 + 0.3
		b.limb("kepala", { 0, 5.6, 0 }, { math.cos(a) * 1.5, 6.4 + (i % 2) * 0.4, math.sin(a) * 1.5 }, 0.5, if i % 2 == 0 then "kelpMuda" else "lumut", nil, nil, 0.18)
	end
	for _, p in { { 1.5, 0.4, 2.6 }, { 1.7, 0.4, -2.3 }, { -0.6, 0.4, 2.9 } } do
		b.add("badan", "bola", { 1.4, 0.8, 1.3 }, p, "lumut")
	end
	-- retakan: hanya tampak saat nyawanya tinggal separuh
	for _, c in { { 1.5, 3.2, 0.2, 0.7 }, { 1.5, 2.75, 0.5, -0.6 }, { 1.62, 4.9, -0.2, 0.5 }, { 1.6, 5.2, 0.15, -0.7 }, { 1.72, 1.3, 1.5, 0.6 }, { 1.72, 0.85, 1.25, -0.6 } } do
		b.add("retak", "kotak", { 0.5, 0.15, 0.95 }, { c[1], c[2], c[3] }, "retak", nil, { c[4], 0, 0 })
	end
	b.rig.yaw = -PI / 4
	return b.rig
end

---------------------------------------------------------------- buntal petasan (bom)
local function buntal(): Rig
	local b = builder()
	b.joint("badan", nil, 0, 2.3, 0, true, true)
	b.joint("duri", "badan", 0, 2.3, 0, true, true)
	b.joint("sumbu", "badan", 0, 4, 0)
	b.joint("api", "sumbu", 0.6, 5.3, 0, true)
	b.joint("ekor", "badan", -1.8, 2.3, 0)
	b.add("badan", "bola", { 3.8, 3.7, 3.8 }, { 0, 2.3, 0 }, "toska")
	b.add("badan", "bola", { 3.6, 3, 3.6 }, { 0.15, 1.85, 0 }, "perut")
	for _, p in { { -0.7, 3.8, 0.8 }, { -1.1, 3.4, -1 }, { 0.3, 4, -0.7 } } do
		b.add("badan", "bola", { 1, 0.5, 0.9 }, p, "toskaTua")
	end
	for _, up in { -0.35, 0.3, 0.9 } do
		local count = if up > 0.5 then 6 else 9
		for i = 1, count do
			local a = (i + up) / count * PI * 2
			if up > 0.5 or math.cos(a) < 0.75 then -- wajah dibiarkan bersih
				local x, y, z = math.cos(a) * math.cos(up), math.sin(up), math.sin(a) * math.cos(up)
				b.limb("duri", { x * 1.7, 2.3 + y * 1.65, z * 1.7 }, { x * 2.5, 2.3 + y * 2.45, z * 2.5 }, 0.42, if up < 0 then "krem" else "bara")
			end
		end
	end
	for _, s in { -1, 1 } do
		b.add("badan", "bola", { 0.7, 1.2, 1.15 }, { 1.55, 2.95, 0.72 * s }, "putih")
		b.add("badan", "bola", { 0.34, 0.6, 0.55 }, { 1.86, 2.95, 0.66 * s }, "hitam")
		b.add("badan", "bola", { 0.14, 0.2, 0.2 }, { 2.02, 3.12, 0.58 * s }, "putih", "neon")
		b.add("badan", "bola", { 0.3, 0.5, 0.7 }, { 1.72, 2.05, 1.1 * s }, "koral")
		local j = if s == -1 then "sirip1" else "sirip2"
		b.joint(j, "badan", 0, 2.2, 1.7 * s)
		for k = -1, 1 do
			b.limb(j, { 0, 2.2, 1.7 * s }, { -0.5 + k * 0.5, 2.3 + k * 0.45, 3.1 * s }, 0.6, if k == 0 then "bara" else "koral", nil, nil, 0.22)
		end
	end
	b.add("badan", "bola", { 0.5, 0.62, 0.8 }, { 1.9, 2, 0 }, "koral")
	b.add("badan", "bola", { 0.3, 0.34, 0.44 }, { 2.08, 2, 0 }, "retak")
	for k = -1, 1 do
		b.limb("ekor", { -1.7, 2.3, 0 }, { -3.1, 2.4 + k * 0.75, 0 }, 0.7, if k == 0 then "bara" else "koral", nil, nil, 0.4)
	end
	b.drum("sumbu", 0.35, 1.1, { 0, 4.15, 0 }, "tali")
	b.limb("sumbu", { 0, 4.2, 0 }, { 0.15, 4.85, 0 }, 0.3, "tali", "tabung")
	b.limb("sumbu", { 0.15, 4.8, 0 }, { 0.6, 5.3, 0 }, 0.28, "tali", "tabung")
	local spark = b.add("api", "bola", { 0.75, 0.75, 0.75 }, { 0.62, 5.35, 0 }, "cahaya", "neon")
	spark.light = true
	b.add("api", "bola", { 0.4, 0.4, 0.4 }, { 0.72, 5.6, 0.1 }, "bara", "neon")
	b.rig.yaw = -PI / 4
	return b.rig
end

---------------------------------------------------------------- terompet kabut (penyapu jalur, satu per jalur)
local function terompet(): Rig
	local b = builder()
	b.joint("alas", nil, 0, 0, 0)
	b.joint("corong", nil, -0.6, 2.2, 0, true, true)
	b.joint("mata", "corong", 0, 3.6, 0, true)
	b.add("alas", "kotak", { 2.8, 1.5, 3.2 }, { -0.4, 0.75, 0 }, "kayuTua", "kayu")
	for _, s in { -1, 1 } do
		b.add("alas", "kotak", { 3, 0.4, 0.45 }, { -0.4, 1.5, 1.4 * s }, "kuningan", "logam")
		b.add("alas", "kotak", { 0.7, 1.9, 0.4 }, { -0.6, 2.1, 1.15 * s }, "perunggu", "logam")
		b.add("alas", "tabung", { 0.3, 0.8, 0.8 }, { 1.05, 0.8, 0.8 * s }, "emas", "logam")
	end
	local tilt = 0.4
	local ux, uy = math.cos(tilt), math.sin(tilt)
	local function bell(at: number, h: number, d: number, color: string, material: string?)
		b.add("corong", "tabung", { h, d, d }, { -0.6 + ux * at, 2.6 + uy * at, 0 }, color, material, { 0, 0, tilt })
	end
	b.add("corong", "bola", { 1.8, 1.9, 1.9 }, { -1.5, 2.25, 0 }, "perunggu", "logam")
	bell(0, 1.9, 1.5, "kuningan", "logam")
	bell(0.5, 0.3, 1.85, "emas", "logam")
	for i, d in { 1.75, 2.1, 2.6, 3.2 } do
		bell(0.9 + i * 0.4, 0.46, d, "kuningan", "logam")
	end
	bell(2.75, 0.3, 3.7, "emas", "logam")
	bell(2.88, 0.1, 3, "perunggu")
	b.rig.muzzle = { 2.1, 3.8, 0 }
	for _, s in { -1, 1 } do -- mata lentera di punggung corong
		b.drum("corong", 0.5, 0.5, { -0.35, 3.45, 0.55 * s }, "perunggu", "logam")
		b.add("mata", "bola", { 0.95, 0.95, 0.95 }, { -0.35, 4, 0.55 * s }, "cahaya", "neon")
		b.add("mata", "bola", { 0.3, 0.5, 0.4 }, { 0.05, 4.1, 0.55 * s }, "hitam")
	end
	-- lilitan rumput laut, teritip, dan bintang laut seperti teman-temannya
	b.limb("alas", { -1.6, 1.6, 1.3 }, { -1.5, 0.2, 2 }, 0.7, "kelp", nil, nil, 0.3)
	b.limb("alas", { -0.8, 1.6, 1.5 }, { -0.7, 0.4, 1.95 }, 0.6, "kelpMuda", nil, nil, 0.3)
	b.limb("alas", { -1.5, 1.6, -1.3 }, { -1.7, 0.3, -1.9 }, 0.7, "kelpTua", nil, nil, 0.3)
	for _, p in { { 0.6, 1.65, -1.2 }, { 0.2, 1.65, -1.35 } } do
		b.drum("alas", 0.4, 0.5, p, "teritip")
	end
	for i = 0, 4 do
		local a = i * PI * 2 / 5 + PI / 2
		b.limb("alas", { 0.2, 0.8, 1.68 }, { 0.2 + math.cos(a) * 0.6, 0.8 + math.sin(a) * 0.6, 1.72 }, 0.32, "oranye")
	end
	return b.rig
end

---------------------------------------------------------------- hantu pelaut (tembus Batu Kantuk)
local function hantu(): Rig
	local b = builder()
	b.joint("badan", nil, 0, 3.6, 0, true, true)
	b.joint("kepala", "badan", 0.2, 5.2, 0)
	b.joint("ekor", "badan", 0, 2.6, 0)
	b.joint("ekor2", "ekor", -0.4, 1.25, 0)
	-- jas pelaut dengan dada hantu yang mengintip di bukaannya
	b.add("badan", "bola", { 2.8, 3.4, 3.3 }, { 0, 3.95, 0 }, "jas")
	b.drum("badan", 1.1, 3.3, { 0, 2.7, 0 }, "jas")
	b.add("badan", "bola", { 1, 2.8, 1.2 }, { 1.02, 3.9, 0 }, "hantu")
	for i = 0, 8 do
		local a = 0.38 + i * (PI * 2 - 0.76) / 8
		local c, s = math.cos(a), math.sin(a)
		b.limb("badan", { c * 1.4, 2.9, s * 1.4 }, { c * 1.8, if i % 2 == 0 then 1.35 else 1.75, s * 1.8 }, 1.05, "jas", nil, nil, 0.4)
	end
	b.drum("badan", 0.9, 2.9, { -0.15, 5.2, 0 }, "jas").rot = { 0, 0, PI / 2 + 0.16 }
	b.drum("badan", 0.2, 3.1, { -0.22, 5.62, 0 }, "emas", "logam").rot = { 0, 0, PI / 2 + 0.16 }
	b.drum("badan", 0.42, 3.4, { 0, 3.1, 0 }, "tali")
	b.add("badan", "bola", { 0.75, 0.8, 0.8 }, { 1.65, 3.1, 0.1 }, "tali")
	b.limb("badan", { 1.75, 3, 0.05 }, { 1.95, 1.95, -0.25 }, 0.32, "tali", "tabung")
	b.limb("badan", { 1.75, 3, 0.2 }, { 1.95, 2.15, 0.5 }, 0.32, "tali", "tabung")
	for _, s in { -1, 1 } do
		b.limb("badan", { 1.05, 5.15, 0.95 * s }, { 1.42, 3.25, 0.6 * s }, 0.3, "emas", nil, "logam")
		for _, y in { 4.45, 3.8 } do
			b.add("badan", "bola", { 0.36, 0.5, 0.5 }, { 1.1, y, 1.05 * s }, "emas", "logam")
		end
	end
	b.add("badan", "bola", { 0.36, 0.5, 0.5 }, { 1.55, 2.5, -0.8 }, "emas", "logam")
	-- kepala
	b.add("kepala", "bola", { 2.6, 2.8, 2.6 }, { 0.35, 6.05, 0 }, "hantu")
	b.add("kepala", "bola", { 1.8, 1.4, 2 }, { 0.65, 5.05, 0 }, "hantu")
	b.add("kepala", "bola", { 0.5, 0.5, 0.55 }, { 1.72, 5.95, 0 }, "hantu")
	b.add("kepala", "bola", { 0.46, 0.8, 1.15 }, { 1.4, 5.02, 0 }, "hitam")
	for _, t in { { 5.32, 0.18 }, { 5.32, -0.2 }, { 4.72, 0.3 }, { 4.72, -0.25 } } do
		b.add("kepala", "kotak", { 0.16, 0.26, 0.28 }, { 1.5, t[1], t[2] }, "putih")
	end
	for _, s in { -1, 1 } do
		b.add("kepala", "bola", { 0.5, 0.9, 0.95 }, { 1.36, 6.32, 0.62 * s }, "hitam", nil, { 0.35 * s, 0, 0 })
		b.add("kepala", "bola", { 0.3, 0.5, 0.48 }, { 1.54, 6.28, 0.58 * s }, "hantuMata", "neon")
		b.limb("kepala", { 1.68, 6.55, 0.2 * s }, { 1.3, 7, 1.12 * s }, 0.42, "hantu")
		b.limb("kepala", { 1.78, 5.66, 0.04 * s }, { 1.66, 5.42, 1 * s }, 0.56, "hantuMuda")
		b.limb("kepala", { 1.66, 5.42, 0.85 * s }, { 1.3, 5.6, 1.6 * s }, 0.42, "hantuMuda")
		b.limb("kepala", { 1.3, 5.55, 1.55 * s }, { 1.25, 6.05, 1.62 * s }, 0.28, "hantuMuda")
	end
	-- topi pelaut miring
	b.drum("kepala", 0.7, 2.75, { 0.25, 7.25, 0 }, "jas").rot = { 0.1, 0, PI / 2 }
	b.add("kepala", "bola", { 2, 0.34, 2.7 }, { 1.4, 6.98, 0 }, "jasTua", nil, { 0.1, 0, -0.28 })
	b.add("kepala", "bola", { 3.9, 1.5, 3.8 }, { 0, 7.95, 0 }, "topi", nil, { 0.14, 0, 0.16 })
	b.add("kepala", "bola", { 2.6, 1.3, 2.8 }, { 0.6, 8.15, 0 }, "topi", nil, { 0.1, 0, 0.2 })
	b.add("kepala", "bola", { 0.3, 0.5, 0.5 }, { 1.35, 7.28, 0.95 }, "emas", "logam", { 0, -0.7, 0 })
	b.limb("kepala", { -0.6, 8.5, 1.3 }, { -0.5, 6.4, 2.1 }, 0.85, "kelpMuda", nil, nil, 0.2)
	b.limb("kepala", { -1.1, 8.4, 1.1 }, { -1.2, 6.7, 1.9 }, 0.75, "lumut", nil, nil, 0.2)
	for i, p in { { -0.7, 8.62, 0.9 }, { -0.25, 8.68, 0.65 }, { -0.5, 8.7, 0.35 } } do
		b.drum("kepala", 0.4, 0.5 - i * 0.04, p, "teritip")
	end
	-- lengan: jas gombrong, manset emas, tangan hantu
	for i, s in { -1, 1 } do
		local u, f = "lengan" .. i, "tangan" .. i
		b.joint(u, "badan", 0, 4.8, 1.3 * s)
		b.joint(f, u, 0.95, 3.7, 2.6 * s)
		b.limb(u, { -0.1, 4.85, 1 * s }, { 0.75, 3.85, 2.45 * s }, 1.45, "jas")
		b.limb(u, { 0.55, 4.1, 2.1 * s }, { 0.98, 3.65, 2.7 * s }, 1.7, "jas", "tabung")
		b.limb(u, { 0.9, 3.75, 2.55 * s }, { 1.02, 3.62, 2.74 * s }, 1.84, "emas", "tabung", "logam")
		b.add(f, "bola", { 1.35, 1.2, 1.3 }, { 1.3, 3.25, 2.95 * s }, "hantu")
		for k = -1, 2 do
			local z = 2.95 * s + (k - 0.5) * 0.34
			b.limb(f, { 1.5, 3.2, z }, { 2, 2.75, z }, 0.44, "hantu")
			b.limb(f, { 1.95, 2.85, z }, { 1.8, 2.35, z }, 0.38, "hantu")
		end
		b.drum(u, 0.42, 0.52, { 0.1, 5.5, 1.75 * s }, "teritip")
		b.drum(u, 0.36, 0.44, { 0.45, 5.3, 1.95 * s }, "teritip")
	end
	-- jangkar berkarat di tangan kanan
	b.joint("jangkar", "tangan2", 1.65, 2.7, 2.95)
	local function iron(a: Vec, c: Vec, d: number, shape: string?, thin: number?)
		b.limb("jangkar", { a[1], a[2], a[3] }, { c[1], c[2], c[3] }, d, "karat", shape, "logam", thin)
	end
	for i = 0, 5 do
		local a, c = i * PI / 3, (i + 1) * PI / 3
		iron({ 1.65, 2.55 + math.sin(a) * 0.42, 2.95 + math.cos(a) * 0.42 }, { 1.65, 2.55 + math.sin(c) * 0.42, 2.95 + math.cos(c) * 0.42 }, 0.26, "tabung")
	end
	iron({ 1.65, 2.2, 2.95 }, { 1.65, 0.1, 2.95 }, 0.5, "tabung")
	iron({ 1.65, 1.75, 2.3 }, { 1.65, 1.75, 3.6 }, 0.34, "tabung")
	for _, s in { -1, 1 } do
		iron({ 1.65, 0.05, 2.95 }, { 1.65, 0.42, 2.95 + 0.95 * s }, 0.56)
		iron({ 1.65, 0.35, 2.95 + 0.85 * s }, { 1.65, 1.1, 2.95 + 1.2 * s }, 0.42)
		iron({ 1.65, 0.75, 2.95 + 0.75 * s }, { 1.65, 1.1, 2.95 + 1.35 * s }, 0.5)
	end
	b.drum("jangkar", 0.4, 0.42, { 1.95, 0.35, 3.3 }, "teritip")
	-- ekor kabut
	b.add("ekor", "bola", { 2.3, 2.2, 2.4 }, { 0, 2.35, 0 }, "hantu")
	b.limb("ekor", { 0.05, 2.2, 0 }, { -0.5, 0.95, 0 }, 1.5, "hantu")
	b.limb("ekor2", { -0.2, 1.45, 0 }, { -1.1, 0.55, 0 }, 1.05, "hantu")
	b.limb("ekor2", { -0.85, 0.7, 0 }, { -1.95, 0.6, 0 }, 0.72, "hantu")
	b.limb("ekor2", { -1.75, 0.58, 0 }, { -2.2, 1.2, 0 }, 0.45, "hantu")
	b.rig.yaw = PI + 0.4
	b.rig.height = 9.4
	return b.rig
end

---------------------------------------------------------------- ubur listrik (sambaran berantai)
local function setrum(): Rig
	local b = builder()
	b.joint("alas", nil, 0, 0, 0)
	b.joint("badan", nil, 0, 3.6, 0)
	b.joint("kubah", "badan", 0, 4.6, 0, true, true)
	b.joint("alis", "kubah", 2.2, 6.3, 0)
	-- batu karang tempat ia duduk
	b.add("alas", "bola", { 3.6, 1.9, 3.6 }, { 0, 0.55, 0 }, "batu")
	for i = 0, 6 do
		local a = i / 7 * PI * 2 + 0.2
		b.add("alas", "bola", { 1.7, 1.2 + (i % 3) * 0.25, 1.6 }, { math.cos(a) * 1.75, 0.45, math.sin(a) * 1.75 }, if i % 2 == 0 then "batuMuda" else "batuTua", nil, { 0, a, 0.2 })
	end
	for _, p in { { 1.7, 0.95, -0.9 }, { 0.5, 1.15, 1.85 }, { -1.5, 1, 1.2 } } do
		b.add("alas", "bola", { 0.9, 0.5, 0.8 }, p, "lumut")
	end
	local function coral(x: number, z: number, color: string, tall: number)
		b.limb("alas", { x, 0.7, z }, { x, 0.9 + tall, z }, 0.46, color)
		b.limb("alas", { x, 1.1, z }, { x + 0.45, 0.8 + tall * 0.9, z + 0.35 }, 0.36, color)
		b.limb("alas", { x, 1.1, z }, { x - 0.4, 0.8 + tall * 0.8, z - 0.4 }, 0.36, color)
	end
	coral(0.4, -2.1, "karangMerah", 1.5)
	coral(-1.9, -0.8, "karangOranye", 1.1)
	coral(-0.6, 2.15, "karangUngu", 1.1)
	for i = 0, 4 do
		local a = i * PI * 2 / 5 + PI / 2
		b.limb("alas", { 2.35, 0.75, 0.55 }, { 2.4 - math.sin(a) * 0.2, 0.75 + math.sin(a) * 0.62, 0.55 + math.cos(a) * 0.62 }, 0.36, "oranye")
	end
	-- kubah bening dengan tepi berombak
	b.add("kubah", "bola", { 5, 4.2, 5 }, { 0, 6.1, 0 }, "jeli")
	b.add("kubah", "bola", { 5.8, 2.2, 5.8 }, { 0, 5.45, 0 }, "jeli")
	for i = 0, 9 do
		local a = i * PI / 5
		b.add("kubah", "bola", { 1.7, 1.5, 1.7 }, { math.cos(a) * 2.2, if i % 2 == 0 then 4.75 else 5, math.sin(a) * 2.2 }, "jeli")
	end
	for _, s in { -1, 1 } do
		b.add("kubah", "bola", { 0.8, 1.35, 1.4 }, { 2.42, 5.75, 0.95 * s }, "putih", nil, { 0, -0.32 * s, 0 })
		b.add("kubah", "bola", { 0.3, 0.86, 0.84 }, { 2.75, 5.68, 0.82 * s }, "mata", "neon", { 0, -0.2 * s, 0 })
		b.add("kubah", "bola", { 0.24, 0.54, 0.52 }, { 2.86, 5.68, 0.8 * s }, "hitam", nil, { 0, -0.2 * s, 0 })
		b.add("kubah", "bola", { 0.12, 0.2, 0.2 }, { 2.97, 5.86, 0.68 * s }, "putih", "neon")
		b.limb("alis", { 2.95, 6.1, 0.3 * s }, { 2.35, 6.85, 1.7 * s }, 0.52, "jeliMuda")
	end
	b.add("kubah", "bola", { 0.2, 0.16, 0.6 }, { 2.9, 5.02, 0 }, "hitam")
	-- leher, gelang perunggu, dan lilitan tembaga
	b.drum("badan", 2.4, 2.5, { 0, 3.7, 0 }, "jeli")
	b.drum("badan", 0.62, 3.6, { 0, 3.75, 0 }, "perunggu", "logam")
	for i = 0, 5 do
		local a = i * PI / 3
		local c, s = math.cos(a), math.sin(a)
		if i % 2 == 0 then
			for k = -1, 1 do
				local x, z = c * 1.75 - s * k * 0.3, s * 1.75 + c * k * 0.3
				b.add("badan", "tabung", { 0.24, 1.15, 1.15 }, { x, 3.75, z }, "tembaga", "logam", { 0, PI / 2 - a, 0 })
			end
		else
			b.add("badan", "bola", { 0.42, 0.42, 0.42 }, { c * 1.8, 3.75, s * 1.8 }, "emas", "logam")
		end
	end
	-- enam tentakel; nomor 1 dan 2 di depan, terangkat saat menyambar
	for i, a in { -0.5, 0.5, -1.55, 1.55, -2.6, 2.6 } do
		local j = "tentakel" .. i
		local c, s = math.cos(a), math.sin(a)
		b.joint(j, "badan", c * 0.9, 3.3, s * 0.9)
		local function at(r: number, y: number): Vec
			return { c * r, y, s * r }
		end
		b.limb(j, at(0.5, 3.4), at(1.75, 3.2), 0.95, "jeli")
		b.limb(j, at(1.3, 3.35), at(2.45, 2.75), 0.95, "jeli")
		b.limb(j, at(2.1, 3.05), at(2.75, 1.95), 0.95, "jeli")
		b.add(j, "bola", { 1.02, 1.02, 1.02 }, at(2.68, 1.95), "jeli")
	end
	b.rig.muzzle = { 3, 4.6, 0 }
	b.rig.yaw = -PI / 4
	b.rig.height = 8.6
	return b.rig
end

Rigs.LIST = {
	Hantu = hantu(), Setrum = setrum(),
	Tungku = lentera(), Meriam = kepiting(), Ubur = monster(),
	Landak = landak(), Jangkar = batu(), KembangApi = buntal(), Terompet = terompet(),
} :: { [string]: Rig }

return Rigs
