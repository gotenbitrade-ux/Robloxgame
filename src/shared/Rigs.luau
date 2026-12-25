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
	karatTua = { 104, 66, 54 }, karatMerah = { 200, 48, 44 }, perutKerang = { 206, 160, 112 }, mataKuning = { 255, 214, 96 },
	belut = { 24, 150, 196 }, perutBelut = { 226, 204, 146 }, sirip = { 255, 204, 44 }, kilat = { 255, 214, 40 }, mulut = { 176, 44, 56 }, gigi = { 250, 240, 214 },
	gurita = { 104, 54, 140 }, guritaMuda = { 176, 78, 126 }, penghisap = { 216, 138, 218 }, luka = { 196, 54, 92 },
	pelampung = { 200, 54, 48 }, teritipUngu = { 214, 190, 190 }, mulutUngu = { 104, 32, 112 }, kerangMutiara = { 226, 184, 214 },
	penyu = { 122, 138, 78 }, penyuKrem = { 218, 190, 124 }, tempurung = { 116, 92, 84 }, tempurungTepi = { 182, 138, 92 }, janggut = { 240, 238, 234 }, kayuMerah = { 156, 88, 58 }, besi = { 158, 160, 172 },
	lobster = { 176, 34, 40 }, lobsterMuda = { 246, 116, 48 }, siput = { 188, 142, 214 }, besiTua = { 92, 84, 88 }, magnetMerah = { 206, 34, 38 },
	sungut = { 84, 62, 132 }, siripSungut = { 150, 92, 170 }, karangDuri = { 200, 44, 88 }, duriGading = { 248, 222, 188 }, anemon = { 244, 112, 188 }, sponsJingga = { 240, 150, 40 },
	kulitKerang = { 222, 184, 152 }, mantel = { 40, 178, 204 }, mulutTua = { 116, 24, 76 }, lidah = { 226, 72, 122 }, mutiara = { 240, 222, 240 }, kerikil = { 104, 110, 96 },
	kudaJingga = { 236, 92, 56 }, kudaToska = { 24, 164, 156 }, siripJingga = { 255, 176, 64 }, siripToska = { 124, 222, 196 }, lensa = { 104, 190, 236 },
	cumi = { 126, 178, 230 }, tudung = { 92, 132, 220 }, es = { 92, 186, 224 }, salju = { 206, 232, 255 }, kristal = { 150, 216, 248 }, syal = { 196, 44, 60 },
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

-- titik halus di sepanjang jalur p (Catmull-Rom); u dari 0 sampai #p - 1
local function along(p: { Vec }, u: number): Vec
	local i = math.clamp(math.floor(u), 0, #p - 2)
	local t = u - i
	local a, b2, c, d = p[math.max(i, 1)], p[i + 1], p[i + 2], p[math.min(i + 3, #p)]
	local out = {}
	for k = 1, #p[1] do
		out[k] = 0.5 * (2 * b2[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b2[k] + 4 * c[k] - d[k]) * t * t + (3 * b2[k] - a[k] - 3 * c[k] + d[k]) * t * t * t)
	end
	return out
end

---------------------------------------------------------------- kepiting karat (tebal dan lambat)
local function karat(): Rig
	local b = builder()
	b.joint("badan", nil, 0, 2, 0)
	b.joint("mata", "badan", 1.7, 2.6, 0)
	-- perut dan mulut cemberut
	b.add("badan", "bola", { 3.9, 2.1, 4.1 }, { -0.1, 1.95, 0 }, "perutKerang")
	b.add("badan", "bola", { 1.2, 1.2, 2.1 }, { 1.75, 1.65, 0 }, "perutKerang")
	for _, s in { -1, 1 } do
		b.limb("badan", { 2.3, 2.05, 0 }, { 2.15, 1.55, 0.95 * s }, 0.42, "perutKerang")
	end
	-- tempurung: kubah besi dengan dua lapis pelat yang saling menumpuk
	b.add("badan", "bola", { 4.7, 3.3, 5.1 }, { -0.4, 3.15, 0 }, "karatTua", "logam")
	local function plate(a: number, r: number, y: number, slope: number, size: Vec)
		b.add("badan", "kotak", size, { math.cos(a) * r - 0.4, y, math.sin(a) * r * 1.08 }, "karat", "logam", { 0, -a, -slope })
	end
	for i = 0, 8 do
		local a = (i + 0.5) * PI * 2 / 9
		plate(a, 2.25, 2.95, 0.75, { 1.5, 0.26, 2 })
		b.add("badan", "bola", { 0.5, 0.5, 0.5 }, { math.cos(a) * 2.35 - 0.4, 3.1, math.sin(a) * 2.55 }, "karat", "logam")
	end
	for i = 0, 6 do
		plate(i * PI * 2 / 7 + 0.2, 1.4, 4.25, 0.46, { 1.5, 0.26, 1.65 })
	end
	plate(0.6, 0.35, 4.8, 0.1, { 1.7, 0.26, 1.5 })
	for i = 0, 3 do
		local a = i * PI / 2 + 0.6
		b.add("badan", "bola", { 0.42, 0.42, 0.42 }, { math.cos(a) * 1.4 - 0.4, 4.5, math.sin(a) * 1.5 }, "karat", "logam")
	end
	-- cincin gantungan kapal
	b.drum("badan", 0.4, 1.2, { -1.5, 4.75, 0.5 }, "karat", "logam").rot = { 0, 0, PI / 2 + 0.3 }
	for i = 0, 7 do
		local a, c = i * PI / 4, (i + 1) * PI / 4
		b.limb("badan", { -1.65 + math.cos(a) * 0.52, 5.5 + math.sin(a) * 0.52, 0.5 }, { -1.65 + math.cos(c) * 0.52, 5.5 + math.sin(c) * 0.52, 0.5 }, 0.32, "karat", "tabung", "logam")
	end
	for i, p in { { 0.5, 4.75, -1.1 }, { 0.05, 4.85, -1.35 }, { 0.45, 4.55, -1.6 }, { 1.2, 3.75, 1.7 }, { 0.8, 3.75, 2 }, { -2.2, 3.7, 1.5 } } do
		b.drum("badan", 0.5, 0.72 - (i % 3) * 0.12, p, "teritip").rot = { p[3] * 0.25, 0, PI / 2 - p[1] * 0.2 }
	end
	b.limb("badan", { 0.2, 4.85, -0.9 }, { 1.6, 3.2, -1.7 }, 0.6, "kelpMuda", nil, nil, 0.25)
	b.limb("badan", { -0.9, 4.75, 1.1 }, { -0.9, 2.7, 2.75 }, 0.65, "lumut", nil, nil, 0.25)
	b.limb("badan", { -1.2, 4.6, -1.3 }, { -1.5, 2.8, -2.7 }, 0.6, "kelpMuda", nil, nil, 0.25)
	-- mata bertangkai di bawah alis besi
	for _, s in { -1, 1 } do
		b.limb("mata", { 1.6, 1.9, 0.68 * s }, { 2.05, 2.75, 0.72 * s }, 0.42, "karatMerah")
		b.add("mata", "bola", { 1.05, 1.1, 1.15 }, { 2.12, 3, 0.74 * s }, "mataKuning")
		b.add("mata", "bola", { 0.2, 0.44, 0.42 }, { 2.62, 2.94, 0.62 * s }, "hitam")
		b.add("mata", "bola", { 0.1, 0.14, 0.14 }, { 2.72, 3.06, 0.52 * s }, "putih", "neon")
		b.add("mata", "kotak", { 0.95, 0.5, 1.4 }, { 2.25, 3.48, 0.78 * s }, "karat", "logam", { -0.3 * s, 0, -0.12 })
		b.add("mata", "bola", { 0.24, 0.24, 0.24 }, { 2.72, 3.55, 1.12 * s }, "karat", "logam")
	end
	-- dua capit perisai; yang di sisi kamera lebih besar
	for i, s in { -1, 1 } do
		local k = if s < 0 then 1.18 else 0.92
		local j, f = "capit" .. i, "jari" .. i
		b.joint(j, "badan", 1.2, 1.9, 1.7 * s)
		b.joint(f, j, 2.9, 1.3, 2.3 * s)
		local function at(x: number, y: number, z: number): Vec
			return { 2.6 + (x - 2.6) * k, 1.5 + (y - 1.5) * k, (2.4 + (z - 2.4) * k) * s }
		end
		b.limb(j, { 0.9, 1.9, 1.5 * s }, { 2, 1.75, 2.5 * s }, 0.95, "karatMerah")
		b.limb(j, at(1.9, 1.6, 2.6), at(3.7, 1.6, 2.2), 2 * k, "karatMerah")
		b.limb(j, at(1.75, 1.65, 2.62), at(2.55, 1.6, 2.5), 2.05 * k, "karat", "tabung", "logam")
		b.limb(j, at(3, 2.15, 2.3), at(4.5, 1.5, 1.4), 0.95 * k, "karatMerah")
		b.limb(f, at(2.7, 1, 2.3), at(4.25, 0.65, 1.35), 0.85 * k, "karatMerah")
		for n = 0, 2 do
			b.limb(j, at(3.45 + n * 0.36, 1.85 - n * 0.14, 2.02 - n * 0.24), at(3.4 + n * 0.36, 1.32 - n * 0.06, 1.95 - n * 0.24), 0.34 * k, "perutKerang")
			b.limb(f, at(3.25 + n * 0.36, 0.9, 1.98 - n * 0.24), at(3.3 + n * 0.36, 1.25, 1.95 - n * 0.24), 0.32 * k, "perutKerang")
		end
		b.add(j, "bola", { 0.36, 0.36, 0.36 }, at(2.2, 2.55, 2.75), "karat", "logam")
		b.add(j, "bola", { 0.36, 0.36, 0.36 }, at(2.2, 1.9, 3.5), "karat", "logam")
		b.drum(j, 0.4, 0.52, at(2.2, 2.65, 2.2), "teritip")
	end
	for i = 1, 6 do
		local s = if i <= 3 then -1 else 1
		local x = ({ 0.6, -0.7, -1.9 })[(i - 1) % 3 + 1]
		local out = x + (x + 0.7) * 0.45
		local j = "kaki" .. i
		b.joint(j, nil, x, 2, 1.8 * s)
		b.limb(j, { x, 2, 1.6 * s }, { out, 2.45, 3 * s }, 0.8, "karat", nil, "logam")
		b.limb(j, { (x + out) / 2, 2.3, 2.4 * s }, { out, 2.35, 3.1 * s }, 0.95, "karat", "tabung", "logam")
		b.limb(j, { out, 2.45, 3 * s }, { out + (x + 0.7) * 0.15, 1.2, 3.55 * s }, 0.78, "karat", "tabung", "logam")
		b.limb(j, { out, 1.6, 3.35 * s }, { out + (x + 0.7) * 0.25, 0, 3.6 * s }, 0.6, "karatMerah")
	end
	b.rig.yaw = PI + 0.4
	b.rig.height = 6.9
	return b.rig
end

---------------------------------------------------------------- belut kilat (cepat, pindah jalur)
local function belut(): Rig
	local b = builder()
	-- x, y, z, tebal: dari leher ke ujung ekor
	local path: { Vec } = {
		{ 2.6, 2.15, 0, 2 }, { 1.7, 2.8, 0.1, 2.05 }, { 0.5, 3.15, 0.35, 2 }, { -0.7, 2.6, 0.3, 1.85 }, { -1.5, 1.6, -0.2, 1.7 },
		{ -2.5, 0.95, -0.6, 1.5 }, { -3.7, 0.8, -0.25, 1.2 }, { -4.8, 0.85, 0.45, 0.85 }, { -5.5, 1.35, 0.6, 0.5 }, { -5.75, 2, 0.3, 0.2 },
	}
	b.joint("ruas1", nil, 1.1, 3, 0.2)
	b.joint("kepala", "ruas1", 2.2, 2.45, 0)
	b.joint("rahang", "kepala", 2.7, 1.65, 0)
	for i = 2, 5 do
		local p = path[({ 0, 4, 5, 6, 7 })[i]]
		b.joint("ruas" .. i, "ruas" .. (i - 1), p[1], p[2], p[3])
	end
	local function jointAt(u: number): string
		return "ruas" .. (if u < 3 then 1 elseif u < 4 then 2 elseif u < 5 then 3 elseif u < 6 then 4 else 5)
	end
	for n = 0, 31 do
		local u = n / 31 * 9
		local p = along(path, u)
		b.add(jointAt(u), "bola", { p[4], p[4], p[4] * 0.96 }, { p[1], p[2], p[3] }, "belut")
	end
	-- garis petir menyala di kedua sisi
	for _, s in { -1, 1 } do
		local last: Vec? = nil
		for n = 0, 15 do
			local u = 0.7 + n * 0.44
			local p, q = along(path, u), along(path, u + 0.05)
			local tx, ty = q[1] - p[1], q[2] - p[2]
			local l = math.sqrt(tx * tx + ty * ty)
			local ux, uy = ty / l, -tx / l -- tegak lurus badan, ke arah punggung
			local h = (if n % 2 == 0 then 0.52 else 0.02) * p[4] / 2
			local side = math.sqrt((p[4] / 2) ^ 2 - h * h) + 0.03
			local at = { p[1] + ux * h, p[2] + uy * h, p[3] + side * s }
			if last then
				b.limb(jointAt(u - 0.22), last, at, 0.17, "kilat", "kotak", "neon")
			end
			last = at
		end
	end
	-- sirip punggung bergerigi seperti petir
	local function fin(joint: string, a: Vec, c: Vec, wide: number, thick: number, color: string)
		local dx, dy, dz = c[1] - a[1], c[2] - a[2], c[3] - a[3]
		local len = math.sqrt(dx * dx + dy * dy + dz * dz)
		b.add(joint, "bola", { len, wide, thick }, { (a[1] + c[1]) / 2, (a[2] + c[2]) / 2, (a[3] + c[3]) / 2 }, color, nil,
			{ 0, math.atan2(-dz, dx), math.asin(math.clamp(dy / len, -1, 1)) })
	end
	fin("ruas1", { 2.5, 2.9, 0.05 }, { 1.2, 4.8, 0.2 }, 1, 0.26, "sirip")
	fin("ruas1", { 1.8, 3.5, 0.15 }, { -0.35, 5.9, 0.35 }, 1.25, 0.28, "sirip")
	fin("ruas1", { 0.7, 4, 0.3 }, { -1.55, 5.1, 0.35 }, 1.05, 0.26, "sirip")
	fin("ruas1", { 2.4, 3.3, 0.1 }, { 0.2, 4.15, 0.35 }, 1.1, 0.3, "sirip")
	fin("ruas2", { -0.2, 3.6, 0.35 }, { -2.2, 3.7, 0.2 }, 0.95, 0.26, "sirip")
	fin("ruas2", { -0.9, 3, 0.25 }, { -2.6, 2.6, 0 }, 0.75, 0.24, "sirip")
	-- kepala lebar menyeringai
	b.add("kepala", "bola", { 2.7, 1.9, 2.5 }, { 2.9, 2.35, 0 }, "belut")
	b.add("kepala", "bola", { 1.9, 0.95, 2.1 }, { 3.85, 2.1, 0 }, "belut")
	b.add("kepala", "bola", { 2.3, 0.8, 1.9 }, { 3.2, 1.65, 0 }, "mulut")
	b.add("rahang", "bola", { 2.9, 0.75, 2.05 }, { 3.35, 0.95, 0 }, "perutBelut", nil, { 0, 0, -0.16 })
	b.add("rahang", "bola", { 1.9, 0.4, 1.3 }, { 3.4, 1.3, 0 }, "mulut", nil, { 0, 0, -0.16 })
	for _, s in { -1, 1 } do
		b.add("kepala", "bola", { 0.95, 0.95, 0.75 }, { 3.5, 2.75, 0.82 * s }, "mataKuning")
		b.add("kepala", "bola", { 0.3, 0.42, 0.3 }, { 3.9, 2.74, 0.95 * s }, "hitam", nil, { 0, -0.5 * s, 0 })
		b.add("kepala", "bola", { 0.12, 0.14, 0.12 }, { 4.04, 2.86, 0.92 * s }, "putih", "neon")
		b.limb("kepala", { 4.2, 2.7, 0.35 * s }, { 3, 3.5, 1.2 * s }, 0.62, "belut")
		for i, t in { { 4.6, 0.32 }, { 4.35, 0.68 }, { 3.85, 0.92 }, { 3.3, 1 } } do
			b.add("kepala", "bola", { 0.26, 0.56 - i * 0.03, 0.26 }, { t[1], 1.6, t[2] * s }, "gigi")
		end
		for _, t in { { 4.45, 0.38 }, { 3.95, 0.72 }, { 3.35, 0.86 } } do
			b.add("rahang", "bola", { 0.24, 0.46, 0.24 }, { t[1], 1.28, t[2] * s }, "gigi")
		end
		local j = if s < 0 then "sirip1" else "sirip2"
		b.joint(j, "kepala", 2.2, 1.7, 1 * s)
		for k = -1, 1 do
			b.limb(j, { 2.3, 1.7, 0.95 * s }, { 1.35 + k * 0.35, 1.75 + k * 0.62, 2.5 * s }, 0.8, "sirip", nil, nil, 0.2)
		end
		b.limb(j, { 2.4, 1.7, 0.9 * s }, { 1.7, 1.75, 1.7 * s }, 0.9, "belut", nil, nil, 0.34)
	end
	b.rig.yaw = PI + 0.25
	b.rig.height = 6.9
	return b.rig
end

---------------------------------------------------------------- gurita kelam (bos)
Rigs.LENGAN = { 0.32, -0.32, 0.98, -0.98, 1.75, -1.75, 2.62, -2.62 } -- arah tentakel; nomor 3 dan 4 terangkat
local function gurita(): Rig
	local b = builder()
	b.joint("badan", nil, 0, 2.8, 0, true, true)
	b.joint("kepala", "badan", 0.2, 4, 0, true, true)
	b.joint("alis", "kepala", 2, 6, 0)
	-- kepala besar condong ke belakang
	b.add("kepala", "bola", { 5.8, 5, 5 }, { -1.5, 7.6, 0 }, "gurita", nil, { 0, 0, -0.35 })
	b.add("kepala", "bola", { 4.4, 4.4, 4.3 }, { 0.25, 5.5, 0 }, "gurita")
	b.add("badan", "bola", { 4.6, 3.2, 4.6 }, { 0, 3.3, 0 }, "gurita")
	for _, p in { { -3.4, 8.6, 1.2 }, { -3.9, 7.4, -0.9 }, { -2.6, 9.4, -1 }, { -2.4, 6.4, 2.1 }, { -2.9, 6.6, -2 }, { -0.6, 9.4, 0.9 } } do
		b.add("kepala", "bola", { 0.8, 0.8, 0.8 }, p, "gurita")
	end
	b.limb("kepala", { 1.2, 8, -0.2 }, { 0.2, 9.35, -1.1 }, 0.3, "luka", nil, nil, 0.2)
	b.limb("kepala", { 0.95, 8.55, -0.95 }, { 0.75, 8.6, -0.25 }, 0.22, "luka", nil, nil, 0.16)
	for _, s in { -1, 1 } do
		b.add("kepala", "bola", { 1.3, 1.3, 1.45 }, { 1.85, 5.85, 0.95 * s }, "mataKuning")
		b.add("kepala", "bola", { 0.24, 0.48, 0.44 }, { 2.46, 5.8, 0.78 * s }, "hitam")
		b.add("kepala", "bola", { 0.1, 0.16, 0.16 }, { 2.57, 5.95, 0.66 * s }, "putih", "neon")
		b.limb("alis", { 2.7, 6.1, 0.12 * s }, { 1.85, 7.05, 1.4 * s }, 1.05, "gurita")
		b.limb("alis", { 2.05, 6.95, 1.2 * s }, { 1.2, 6.5, 2.1 * s }, 0.85, "gurita")
		b.limb("kepala", { 2.35, 5.15, 0.55 * s }, { 1.75, 5.2, 1.6 * s }, 0.55, "gurita")
		-- bibir cemberut
		b.limb("kepala", { 2.55, 4.85, 0 }, { 2.45, 4.5, 0.8 * s }, 0.5, "guritaMuda")
		b.limb("kepala", { 2.48, 4.6, 0.7 * s }, { 2.2, 3.75, 1.05 * s }, 0.48, "guritaMuda")
		b.limb("kepala", { 2.25, 3.8, 1 * s }, { 2.4, 4, 0 }, 0.42, "guritaMuda")
	end
	b.add("kepala", "bola", { 0.6, 0.75, 1.4 }, { 2.2, 4.28, 0 }, "hitam")
	-- tali kapal melilit kepala
	local function ring(count: number, at: (number) -> Vec)
		for i = 0, count - 1 do
			b.limb("kepala", at(i / count * PI * 2), at((i + 1.15) / count * PI * 2), 0.42, "tali", "tabung")
		end
	end
	ring(16, function(a)
		return { -0.55 + math.cos(a) * 0.95, 7.75 + math.cos(a) * 1.9 * 0.96, math.sin(a) * 2.45 }
	end)
	b.add("kepala", "bola", { 0.95, 1, 0.8 }, { -0.75, 7.4, -2.5 }, "tali")
	b.limb("kepala", { -0.8, 7.3, -2.6 }, { -0.35, 5.95, -2.65 }, 0.38, "tali", "tabung")
	b.limb("kepala", { -0.9, 7.3, -2.55 }, { -1.5, 6.2, -2.6 }, 0.38, "tali", "tabung")
	b.limb("kepala", { 0.3, 9.6, -0.6 }, { 0.75, 7.6, -1.9 }, 0.95, "lumut", nil, nil, 0.3)
	b.limb("kepala", { -0.2, 9.5, 1 }, { -0.1, 7.3, 2.3 }, 0.85, "kelpMuda", nil, nil, 0.3)
	for i, p in { { -1.7, 10.1, 0.3 }, { -2.2, 10.05, -0.2 }, { 0.9, 8.4, 1.1 }, { 0.55, 8.8, 1.35 }, { 0.4, 6.9, -2.05 }, { 0, 7.15, -2.2 } } do
		b.drum("kepala", 0.55, 0.85 - (i % 2) * 0.25, p, "teritip").rot = { p[3] * 0.4, 0, PI / 2 - (p[1] + 1) * 0.35 }
	end
	-- delapan tentakel dengan ujung menggulung dan penghisap
	local low: { Vec } = { { 1.1, 2.9, 0, 1.9 }, { 2.2, 2.35, 0, 1.75 }, { 3, 1.35, 0, 1.55 }, { 3.7, 0.65, 0, 1.25 }, { 4.5, 0.62, 0, 0.95 }, { 4.95, 1.15, 0, 0.72 }, { 4.65, 1.65, 0, 0.52 }, { 4.2, 1.4, 0, 0.36 } }
	local high: { Vec } = { { 1.1, 3.1, 0, 1.9 }, { 2.4, 3, 0, 1.75 }, { 3.5, 3.6, 0, 1.55 }, { 4.1, 4.8, 0, 1.3 }, { 3.95, 6.05, 0, 1.02 }, { 3.2, 6.75, 0, 0.78 }, { 2.55, 6.4, 0, 0.55 }, { 2.75, 5.85, 0, 0.36 } }
	for i, a in Rigs.LENGAN do
		local raised = i == 3 or i == 4
		local path = if raised then high else low
		local c, s = math.cos(a), math.sin(a)
		local t, tip = "tentakel" .. i, "ujung" .. i
		local mid = along(path, 2.6)
		b.joint(t, "badan", c * 1.1, path[1][2], s * 1.1)
		b.joint(tip, t, c * mid[1], mid[2], s * mid[1])
		for n = 0, 12 do
			local u = n / 12 * 7
			local p = along(path, u)
			b.add(if u < 2.6 then t else tip, "bola", { p[4], p[4], p[4] }, { c * p[1], p[2], s * p[1] }, "gurita")
		end
		for n = 1, if raised then 7 else 4 do
			local u = if raised then 0.7 + n * 0.78 else 1.9 + n * 0.95
			local p, q = along(path, u), along(path, u + 0.05)
			local tr, ty = q[1] - p[1], q[2] - p[2]
			local l = math.sqrt(tr * tr + ty * ty)
			tr, ty = tr / l, ty / l
			-- menghadap sisi dalam gulungan sekaligus ke depan, supaya terlihat pemain; dibuat tegak lurus terhadap tentakel
			local front = if raised then 1.1 else 0.75
			local nx, ny, nz = -ty * c + front, tr, -ty * s
			local dot = nx * tr * c + ny * ty + nz * tr * s
			nx, ny, nz = nx - dot * tr * c, ny - dot * ty, nz - dot * tr * s
			local m = math.sqrt(nx * nx + ny * ny + nz * nz)
			nx, ny, nz = nx / m, ny / m, nz / m
			local r, d = p[4] * 0.47, p[4] * 0.64
			local at = { c * p[1] + nx * r, p[2] + ny * r, s * p[1] + nz * r }
			local j = if u < 2.6 then t else tip
			b.add(j, "tabung", { d * 0.5, d, d }, at, "penghisap", nil, { 0, math.atan2(-nz, nx), math.asin(math.clamp(ny, -1, 1)) })
		end
		if i % 2 == 1 or raised then
			local p = along(path, 1.7)
			b.drum(t, 0.5, 0.62, { c * p[1], p[2] + p[4] * 0.5, s * p[1] }, "teritip")
			b.drum(t, 0.42, 0.45, { c * (p[1] + 0.5), p[2] + p[4] * 0.36, s * (p[1] + 0.5) }, "teritip")
		end
	end
	b.rig.yaw = PI + 0.4
	b.rig.height = 11.4
	return b.rig
end

---------------------------------------------------------------- kerang pelahap (menelan satu musuh, lalu mengunyah)
local function kerang(): Rig
	local b = builder()
	b.joint("alas", nil, 0, 0, 0)
	b.joint("bawah", nil, -2, 1.7, 0)
	b.joint("mantel", "bawah", -0.6, 2.6, 0)
	b.joint("lidah", "bawah", -0.8, 1.9, 0)
	b.joint("atas", "bawah", -2, 1.9, 0)
	for i = 0, 8 do
		local a = i / 9 * PI * 2
		b.add("alas", "bola", { 1.5 + (i % 3) * 0.2, 0.95 + (i % 2) * 0.2, 1.4 }, { math.cos(a) * 2.1 - 0.2, 0.35, math.sin(a) * 2.3 }, if i % 2 == 0 then "kerikil" else "batuTua", nil, { 0, a * 2, 0 })
	end
	b.add("alas", "bola", { 3.8, 1.2, 4 }, { -0.2, 0.45, 0 }, "batuTua")
	for i = 0, 4 do
		local a = i * PI * 2 / 5 + PI / 2
		b.limb("alas", { 2.35, 0.85, 1.05 }, { 2.5 - math.sin(a) * 0.3, 0.85 + math.sin(a) * 0.68, 1.05 + math.cos(a) * 0.68 }, 0.4, "oranye")
	end
	-- dua belah cangkang berusuk; tiap rusuk memanjang dari engsel di belakang ke bibir di depan
	for step = -6, 6, 2 do -- bentuk dasar; mesh detailnya dipahat sebagai lembaran bergelombang (alat/pahat)
		local i, valley = step / 2, step % 2 ~= 0
		local f, k = i * 0.42, math.abs(i)
		local c, s = math.cos(f), math.sin(f)
		local up: { Vec } = { { 0, 1.9, 0.9 }, { 0.5, 3.4, 1.15 }, { 1.5, 4.7 - k * 0.12, 1.35 }, { 2.9, 5.1 - k * 0.28, 1.35 }, { 4.2, 4.65 - k * 0.32, 1.15 } }
		local down: { Vec } = { { 0, 1.7, 0.9 }, { 1.2, 1.05, 1.15 }, { 2.7, 1.05, 1.25 }, { 4, 1.75, 0.95 } }
		for n = 0, 5 do
			local p = along(up, n / 5 * 4)
			local fall = if valley then p[1] * 0.17 else 0
			b.add("atas", "bola", { p[3] * 1.35, p[3] * 0.66, 0.65 + p[1] * 0.25 }, { -2.1 + c * (p[1] - fall * 0.5) * 0.95, p[2] - fall, s * p[1] * 0.88 }, "kulitKerang", nil, { 0, -f, 0 })
		end
		for n = 0, 3 do
			local p = along(down, n)
			local fall = if valley then p[1] * 0.13 else 0
			b.add("bawah", "bola", { p[3] * 1.6, p[3] * 0.66, 0.65 + p[1] * 0.25 }, { -2.1 + c * p[1], p[2] - fall, s * p[1] * 0.88 }, "kulitKerang", nil, { 0, -f, 0 })
		end
	end
	b.add("atas", "bola", { 1.6, 2.8, 3.3 }, { -1.85, 2.9, 0 }, "kulitKerang")
	-- isi: mantel toska berkerut, lidah, dan mutiara
	b.add("bawah", "bola", { 3.2, 1.5, 4 }, { -0.4, 1.9, 0 }, "mulutTua")
	b.add("mantel", "bola", { 1.7, 1.7, 3.2 }, { -0.7, 3.05, 0 }, "mantel")
	for _, s in { -1, 1 } do
		b.limb("mantel", { 0.1, 2.75, 0 }, { -0.1, 2.85, 1.5 * s }, 0.7, "mantel")
		b.limb("mantel", { -0.1, 2.85, 1.3 * s }, { -0.8, 2.5, 2.3 * s }, 0.6, "mantel")
		b.limb("mantel", { 0.5, 3.5, 0.1 * s }, { -0.05, 4.1, 1.35 * s }, 0.62, "mantel")
		b.add("mantel", "bola", { 0.9, 0.95, 1.05 }, { 0.12, 3.35, 0.68 * s }, "putih")
		b.add("mantel", "bola", { 0.3, 0.56, 0.54 }, { 0.5, 3.3, 0.56 * s }, "mata", "neon")
		b.add("mantel", "bola", { 0.24, 0.36, 0.34 }, { 0.6, 3.3, 0.54 * s }, "hitam")
		b.add("mantel", "bola", { 0.1, 0.13, 0.13 }, { 0.71, 3.42, 0.46 * s }, "putih", "neon")
	end
	b.add("lidah", "bola", { 3, 0.75, 2 }, { 0.5, 2.2, 0 }, "lidah", nil, { 0, 0, -0.1 })
	b.add("lidah", "bola", { 1.2, 0.6, 1.5 }, { 1.6, 2.05, 0 }, "lidah")
	b.add("lidah", "bola", { 1.15, 1.15, 1.15 }, { 1, 2.95, 0 }, "mutiara")
	for i, p in { { -1.4, 5.15, 1 }, { -0.95, 5.35, 0.55 }, { -1.65, 5.05, 0.4 }, { -0.6, 4.9, -1.9 }, { 0.4, 5.55, -0.9 } } do
		b.drum("atas", 0.5, 0.8 - (i % 3) * 0.14, p, "teritip").rot = { p[3] * 0.25, 0, PI / 2 + 0.2 }
	end
	b.limb("atas", { -0.9, 5.5, -0.2 }, { 0.6, 5.7, -0.5 }, 0.85, "kelpMuda", nil, nil, 0.22)
	b.limb("atas", { -0.8, 5.05, 1.3 }, { 0.3, 5, 2.4 }, 0.75, "lumut", nil, nil, 0.22)
	b.limb("bawah", { 1.9, 1.9, -0.9 }, { 2.3, 0.6, -1.1 }, 0.6, "kelpMuda", nil, nil, 0.2)
	b.rig.yaw = -PI / 5
	b.rig.height = 7
	return b.rig
end

---------------------------------------------------------------- kuda laut kembar (menembak dua kali)
local function kudaLaut(): Rig
	local b = builder()
	b.joint("alas", nil, 0, 0, 0)
	b.add("alas", "bola", { 4.8, 1.5, 5 }, { 0, 0.4, 0 }, "batu")
	for i = 0, 7 do
		local a = i / 8 * PI * 2
		b.add("alas", "bola", { 1.6, 1.1 + (i % 2) * 0.2, 1.6 }, { math.cos(a) * 1.9, 0.4, math.sin(a) * 2 }, if i % 2 == 0 then "batuMuda" else "batuTua", nil, { 0, a, 0 })
	end
	-- tambatan kapal kuningan
	b.drum("alas", 0.3, 2.9, { 0, 1.15, 0 }, "kuningan", "logam")
	b.drum("alas", 1.5, 1.2, { 0, 1.9, 0 }, "kuningan", "logam")
	b.drum("alas", 0.4, 1.7, { 0, 2.6, 0 }, "kuningan", "logam")
	b.limb("alas", { 0, 2.45, -2.5 }, { 0, 2.45, 2.5 }, 0.6, "kuningan", "tabung", "logam")
	for _, s in { -1, 1 } do
		b.add("alas", "bola", { 0.95, 0.95, 1.3 }, { 0, 2.45, 2.7 * s }, "kuningan", "logam")
		b.add("alas", "bola", { 0.4, 0.34, 0.4 }, { 1.05, 1.35, 0.7 * s }, "emas", "logam")
	end
	b.limb("alas", { -0.8, 0.9, -2 }, { -0.9, 2.1, -2.3 }, 0.45, "karangMerah")
	b.limb("alas", { -0.8, 1.3, -2.1 }, { -0.3, 1.9, -2.5 }, 0.36, "karangMerah")
	b.limb("alas", { -1, 0.9, 1.9 }, { -1.1, 1.9, 2.2 }, 0.5, "karangUngu")
	b.limb("alas", { 1.7, 0.9, -1.4 }, { 1.8, 1.05, -1.2 }, 1, "lumut")
	for i = 0, 4 do
		local a = i * PI * 2 / 5 + PI / 2
		b.limb("alas", { 2.35, 0.75, 0.2 }, { 2.4 - math.sin(a) * 0.2, 0.75 + math.sin(a) * 0.55, 0.2 + math.cos(a) * 0.55 }, 0.34, "oranye")
	end
	for n, s in { 1, -1 } do -- 1 = jingga di sisi kamera, 2 = toska
		local skin, fin = if n == 1 then "kudaJingga" else "kudaToska", if n == 1 then "siripJingga" else "siripToska"
		local z, up = 1.3 * s, if n == 1 then 0 else 0.45
		local body, head = "badan" .. n, "kepala" .. n
		b.joint(body, nil, 0, 2.7, z)
		b.joint(head, body, 0, 5.1 + up, z)
		local spine: { Vec } = { { -0.35, 2.75, 1.05 }, { 0.2, 3.45 + up * 0.3, 1.35 }, { 0.3, 4.3 + up * 0.6, 1.3 }, { -0.05, 5.2 + up, 1.05 } }
		for i = 0, 6 do
			local p = along(spine, i / 6 * 3)
			b.add(body, "bola", { p[3], p[3], p[3] * 0.9 }, { p[1], p[2], z }, skin)
		end
		local tail: { Vec } = { { -0.35, 2.75, 1 }, { -0.8, 2.15, 0.9 }, { -0.35, 1.6, 0.8 }, { 0.4, 1.65, 0.7 }, { 0.75, 2.2, 0.55 }, { 0.6, 2.6, 0.35 } }
		for i = 1, 9 do
			local p = along(tail, i / 9 * 5)
			b.add(body, "bola", { p[3], p[3], p[3] }, { p[1], p[2], z + (i - 4) * 0.05 * s }, skin)
		end
		for k = 0, 1 do -- sirip samping
			b.limb(body, { -0.2, 4.4 + up * 0.7, z + 0.45 * s }, { -1.2 + k * 0.35, 4.9 + up * 0.7 - k * 0.75, z + 1.05 * s }, 0.75, fin, nil, nil, 0.2)
		end
		local y = 6.05 + up
		b.add(head, "bola", { 2, 1.85, 1.75 }, { 0.15, y, z }, skin)
		b.limb(head, { 0.7, y - 0.25, z }, { 1.9, y - 0.35, z }, 0.85, skin)
		b.limb(head, { 1.75, y - 0.35, z }, { 2.5, y - 0.38, z }, 0.72, "perunggu", "tabung", "logam")
		b.limb(head, { 1.7, y - 0.35, z }, { 1.88, y - 0.35, z }, 0.88, "emas", "tabung", "logam")
		b.limb(head, { 2.4, y - 0.38, z }, { 2.64, y - 0.38, z }, 0.98, "emas", "tabung", "logam")
		b.limb(head, { 2.62, y - 0.38, z }, { 2.7, y - 0.38, z }, 0.66, "hitam", "tabung")
		for _, e in { -1, 1 } do
			b.add(head, "bola", { 0.8, 0.86, 0.5 }, { 0.72, y + 0.2, z + 0.66 * e }, "putih", nil, { 0, 0.35 * e, 0 })
			b.add(head, "bola", { 0.42, 0.5, 0.24 }, { 0.92, y + 0.18, z + 0.82 * e }, "mata", "neon", { 0, 0.35 * e, 0 })
			b.add(head, "bola", { 0.28, 0.34, 0.2 }, { 0.98, y + 0.18, z + 0.88 * e }, "hitam", nil, { 0, 0.35 * e, 0 })
			b.limb(head, { 1.3, y + 0.42, z + 0.5 * e }, { 0.4, y + 0.85, z + 0.78 * e }, 0.36, skin)
			b.limb(head, { -0.1, y - 0.1, z + 0.7 * e }, { -0.8, y + 0.2, z + 1.25 * e }, 0.8, fin, nil, nil, 0.2)
		end
		for k = 0, 3 do -- jambul
			local a = 1.45 + k * 0.52
			b.add(head, "bola", { 1.5 - k * 0.1, 0.72, 0.26 }, { 0.05 + math.cos(a) * 1.3, y + math.sin(a) * 1.25, z }, fin, nil, { 0, 0, a + 0.35 })
		end
		if n == 1 then -- kacamata penyelam
			b.drum(head, 0.3, 1.98, { 0.1, y + 0.62, z }, "perunggu").rot = { 0, 0, PI / 2 - 0.3 }
			for _, e in { -1, 1 } do
				b.limb(head, { 0.65, y + 0.92, z + 0.42 * e }, { 1, y + 1.02, z + 0.44 * e }, 0.7, "emas", "tabung", "logam")
				b.limb(head, { 0.95, y + 1, z + 0.44 * e }, { 1.06, y + 1.03, z + 0.44 * e }, 0.5, "lensa", "tabung")
			end
		else -- topi pelaut
			b.drum(head, 0.32, 1.95, { 0.15, y + 0.68, z }, "perunggu").rot = { 0, 0, PI / 2 - 0.25 }
			b.add(head, "bola", { 1.9, 1.15, 1.85 }, { 0.15, y + 1.05, z }, "jasTua", nil, { 0, 0, -0.2 })
			b.add(head, "bola", { 0.2, 0.55, 0.16 }, { 1.05, y + 1.05, z }, "emas", "logam")
			b.add(head, "bola", { 0.2, 0.16, 0.6 }, { 1.08, y + 0.92, z }, "emas", "logam")
		end
	end
	b.rig.muzzle = { 2.8, 5.7, 1.3 }
	b.rig.yaw = -0.3
	b.rig.height = 8.8
	return b.rig
end

---------------------------------------------------------------- cumi beku (tembakannya memperlambat)
local function cumi(): Rig
	local b = builder()
	b.joint("alas", nil, 0, 0, 0)
	b.joint("kepala", nil, 0, 2.8, 0, true, true)
	b.joint("kelopak", "kepala", 1.4, 4.7, 0)
	b.joint("tudung", "kepala", 0, 4.9, 0)
	b.joint("moncong", "kepala", 1.3, 3.75, 0, true)
	for i = 0, 8 do
		local a = i / 9 * PI * 2
		b.add("alas", "kotak", { 1.6, 0.95, 1.75 }, { math.cos(a) * 1.75, 0.45, math.sin(a) * 1.75 }, "es", nil, { 0, -a, 0.04 })
	end
	b.add("alas", "bola", { 4.8, 0.7, 4.8 }, { 0, 0.95, 0 }, "salju")
	local function crystal(j: string, x: number, y: number, z: number, h: number, tx: number, tz: number)
		b.add(j, "bola", { h * 0.42, h * 1.2, h * 0.42 }, { x, y, z }, "kristal", nil, { tx, 0.7, tz })
	end
	crystal("alas", 2, 1.35, -1.1, 0.9, -0.2, -0.3); crystal("alas", 1.75, 1.25, -1.45, 0.65, -0.5, 0.1)
	crystal("alas", 1.2, 1.3, 1.95, 0.8, 0.4, 0); crystal("alas", -1.9, 1.3, 1.1, 0.9, 0.2, 0.4)
	-- kepala mengantuk
	b.add("kepala", "bola", { 3.4, 2.8, 3.4 }, { 0, 4.05, 0 }, "cumi")
	b.limb("moncong", { 1.3, 3.75, 0 }, { 2.35, 3.7, 0 }, 0.95, "cumi", "tabung")
	b.limb("moncong", { 2.25, 3.7, 0 }, { 2.55, 3.7, 0 }, 1.25, "cumi", "tabung")
	b.limb("moncong", { 2.6, 3.7, 0 }, { 2.72, 3.7, 0 }, 0.74, "hitam", "tabung")
	for _, s in { -1, 1 } do
		b.add("kepala", "bola", { 0.8, 0.95, 1.1 }, { 1.38, 4.4, 0.78 * s }, "putih")
		b.add("kepala", "bola", { 0.26, 0.5, 0.5 }, { 1.72, 4.32, 0.74 * s }, "mata", "neon")
		b.add("kepala", "bola", { 0.22, 0.32, 0.32 }, { 1.79, 4.32, 0.74 * s }, "hitam")
		b.add("kelopak", "bola", { 1.05, 0.8, 1.35 }, { 1.42, 4.82, 0.8 * s }, "cumi")
	end
	-- tudung membeku yang meruncing ke belakang
	b.add("tudung", "bola", { 4.3, 1.6, 4.4 }, { -0.35, 5.25, 0 }, "tudung", nil, { 0, 0, -0.16 })
	local cone: { Vec } = { { -0.4, 5.6, 3.4 }, { -0.9, 6.5, 2.6 }, { -1.6, 7.3, 1.7 }, { -2.3, 8, 0.9 }, { -2.8, 8.5, 0.35 } }
	for i = 0, 8 do
		local p = along(cone, i / 8 * 4)
		b.add("tudung", "bola", { p[3], p[3], p[3] }, { p[1], p[2], 0 }, "tudung")
	end
	for i = 0, 8 do -- es menggantung di tepi
		local a = i / 9 * PI * 2 + 0.2
		b.limb("tudung", { -0.35 + math.cos(a) * 2, 5.05 + math.cos(a) * 0.3, math.sin(a) * 2.05 }, { -0.35 + math.cos(a) * 2.1, 4.2 + (i % 3) * 0.22 + math.cos(a) * 0.3, math.sin(a) * 2.12 }, 0.36, "kristal")
	end
	crystal("tudung", 0.75, 6.75, 0.1, 1.7, 0.05, -0.35); crystal("tudung", 0.55, 6.6, -0.6, 1.25, -0.45, -0.2)
	crystal("tudung", 0.6, 6.55, 0.75, 1.15, 0.5, -0.25); crystal("tudung", 1.05, 6.35, 0, 0.9, 0, -0.9)
	crystal("tudung", -0.5, 5.7, 2.15, 1.1, 0.9, 0); crystal("tudung", -0.5, 5.7, -2.15, 1.1, -0.9, 0)
	-- syal rajut dengan bros salju
	b.drum("kepala", 0.85, 3.3, { 0, 2.85, 0 }, "syal")
	b.drum("kepala", 0.5, 3.55, { 0, 2.95, 0 }, "syal")
	b.add("kepala", "kotak", { 0.35, 1.5, 1.05 }, { 1.85, 2, 0.95 }, "syal", nil, { 0.2, -0.45, 0.25 })
	for i = 0, 2 do
		local a = i * PI / 3
		b.limb("kepala", { 1.85, 2.9 + math.sin(a) * 0.52, 0.8 + math.cos(a) * 0.52 }, { 1.85, 2.9 - math.sin(a) * 0.52, 0.8 - math.cos(a) * 0.52 }, 0.17, "kristal", "tabung")
	end
	for i = 1, 7 do
		local a = (i - 1) / 7 * PI * 2 + 0.45
		local c, s = math.cos(a), math.sin(a)
		local j = "tentakel" .. i
		b.joint(j, nil, c * 0.8, 2.3, s * 0.8)
		local path: { Vec } = { { 0.6, 2.35, 1.25 }, { 1.45, 2.2, 1.2 }, { 2.15, 1.65, 1.1 }, { 2.3, 1.25, 0.9 } }
		for n = 0, 4 do
			local p = along(path, n / 4 * 3)
			b.add(j, "bola", { p[3], p[3], p[3] }, { c * p[1], p[2], s * p[1] }, "cumi")
		end
		b.add(j, "tabung", { 0.3, 0.55, 0.55 }, { c * 2.7 + s * 0.15, 1.45, s * 2.7 - c * 0.15 }, "penghisap", nil, { 0, -a, 0 })
	end
	b.rig.muzzle = { 2.7, 4.7, 0 }
	b.rig.yaw = -PI / 5
	b.rig.height = 9
	return b.rig
end

---------------------------------------------------------------- ikan sungut (menerangi musuh di sekitarnya)
local function sungut(): Rig
	local b = builder()
	b.joint("alas", nil, 0, 0, 0)
	b.joint("badan", nil, -0.2, 1.7, 0, true, true)
	b.joint("mata", "badan", 1.3, 4.2, 0)
	b.joint("ekor", "badan", -2.1, 3.3, 0)
	b.joint("tangkai", "badan", -0.1, 4.9, 0)
	b.joint("lentera", "tangkai", 2.75, 7.1, 0)
	b.add("alas", "bola", { 4.7, 1.8, 4.5 }, { -0.1, 0.85, 0 }, "batuTua")
	for i = 0, 7 do
		local a = i / 8 * PI * 2 + 0.2
		b.add("alas", "bola", { 1.3 + (i % 3) * 0.2, 0.8 + (i % 2) * 0.15, 1.2 }, { math.cos(a) * 2.2, 0.3, math.sin(a) * 2.2 }, if i % 2 == 0 then "kerikil" else "batuTua", nil, { 0, a * 2, 0 })
	end
	for i, p in { { 1.2, 1.6, 1.3, 2, 0.6, 2 }, { -0.2, 1.65, 1.7, -0.3, 0.6, 2.4 }, { 1.4, 1.6, -1, 2.3, 0.7, -1.3 }, { -1.6, 1.6, 0.9, -2.3, 0.7, 1.4 } } do
		b.limb("alas", { p[1], p[2], p[3] }, { p[4], p[5], p[6] }, 1, if i % 2 == 0 then "lumut" else "kelpMuda", nil, nil, 0.22)
	end
	b.limb("alas", { 1.5, 0.6, -1.9 }, { 1.7, 2, -2.3 }, 0.42, "karangMerah")
	b.limb("alas", { 1.6, 1.1, -2 }, { 2.2, 1.9, -1.9 }, 0.34, "karangMerah")
	b.drum("alas", 0.45, 0.62, { 1.95, 0.85, 1.5 }, "teritip")
	b.drum("alas", 0.4, 0.5, { 2.25, 0.8, 1.1 }, "teritip")
	-- badan bulat, wajah ramah, rahang krem
	b.add("badan", "bola", { 4.3, 3.7, 3.9 }, { -0.4, 3.5, 0 }, "sungut")
	b.add("badan", "bola", { 2.7, 2.2, 3.6 }, { 0.75, 3.6, 0 }, "sungut")
	b.add("badan", "bola", { 1.3, 0.8, 2.9 }, { 1.6, 3.35, 0 }, "sungut")
	b.add("badan", "bola", { 3, 1.9, 3.5 }, { 0.6, 2.35, 0 }, "sungut")
	b.add("badan", "bola", { 1.4, 0.75, 2.8 }, { 1.6, 2.85, 0 }, "mulut")
	b.add("badan", "bola", { 1.35, 0.9, 3 }, { 1.65, 2.3, 0 }, "sungut")
	for _, s in { -1, 1 } do
		b.limb("badan", { 1.9, 2.75, 1.05 * s }, { 1.1, 3.35, 1.72 * s }, 0.45, "sungut") -- senyum terangkat di sudut
		for i, t in { { 2.24, 0.22 }, { 2.12, 0.66 }, { 1.85, 1.08 } } do
			b.add("badan", "bola", { 0.3, 0.62 - (i % 2) * 0.16, 0.3 }, { t[1], 2.86, t[2] * s }, "gigi")
		end
		b.add("mata", "bola", { 1, 1.15, 1.15 }, { 1.25, 4.3, 0.92 * s }, "putih")
		b.add("mata", "bola", { 0.3, 0.68, 0.66 }, { 1.66, 4.4, 0.86 * s }, "mata", "neon")
		b.add("mata", "bola", { 0.26, 0.46, 0.44 }, { 1.74, 4.43, 0.85 * s }, "hitam")
		b.add("mata", "bola", { 0.1, 0.17, 0.17 }, { 1.87, 4.58, 0.76 * s }, "putih", "neon")
		b.limb("badan", { 1.55, 4.9, 0.45 * s }, { 0.7, 4.75, 1.65 * s }, 0.5, "sungut")
		-- totol yang berpendar
		for _, p in { { -1.1, 4.45, 1.38, 0.62 }, { -1.7, 3.85, 1.42, 0.5 }, { -0.5, 4.85, 1.18, 0.4 }, { -1.75, 4.5, 1.05, 0.34 }, { -1.05, 3.7, 1.82, 0.36 }, { 0.55, 2.35, 1.68, 0.5 }, { 0.95, 2.65, 1.62, 0.28 }, { 0.15, 2.65, 1.78, 0.28 }, { 0.95, 2.05, 1.5, 0.26 } } do
			b.add("badan", "bola", { p[4], p[4] * 1.15, 0.2 }, { p[1], p[2], p[3] * s }, "hantuMata", "neon", { -math.asin(math.clamp((p[2] - 3.5) / 1.9, -1, 1)) * s, math.atan2(p[1] + 0.4, p[3]) * s, 0 })
		end
		local j = if s < 0 then "sirip1" else "sirip2"
		b.joint(j, "badan", -0.5, 2.8, 1.7 * s)
		for k = -1, 1 do
			b.limb(j, { -0.4, 2.8, 1.65 * s }, { -1.3 + k * 0.55, 2.2 - k * 0.35, 3 * s }, 0.85, "siripSungut", nil, nil, 0.22)
		end
		for k = -1, 1 do
			b.limb("badan", { 0.7, 1.75, 1.05 * s }, { 1.6, 1.5, (1.25 + k * 0.32) * s }, 0.42, "siripSungut", nil, nil, 0.24)
		end
		b.limb("badan", { -0.3, 5, 0.75 * s }, { -0.4, 5.6, 0.95 * s }, 0.45, "sungut")
	end
	local function blade(j: string, x: number, y: number, a: number, len: number, wide: number)
		b.add(j, "bola", { len, wide, 0.24 }, { x + math.cos(a) * len * 0.4, y + math.sin(a) * len * 0.4, 0 }, "siripSungut", nil, { 0, 0, a })
	end
	blade("badan", -0.7, 5, 1.75, 2.2, 0.9)
	blade("badan", -1.1, 4.9, 2.1, 2.5, 1)
	blade("badan", -1.6, 4.6, 2.4, 2.3, 0.9)
	blade("badan", -2, 4.1, 2.7, 1.8, 0.8)
	for k = -2, 2 do
		blade("ekor", -2.1, 3.3, PI + k * 0.36, 2.3 - math.abs(k) * 0.12, 0.75)
	end
	-- tangkai melengkung dengan lentera kapal di ujungnya
	local rod: { Vec } = { { -0.1, 4.8, 1 }, { -0.15, 6, 0.72 }, { 0.55, 7.35, 0.6 }, { 1.75, 7.85, 0.5 }, { 2.7, 7.4, 0.42 } }
	for i = 0, 11 do
		local p = along(rod, i / 11 * 4)
		b.add("tangkai", "bola", { p[3], p[3], p[3] }, { p[1], p[2], 0 }, "sungut")
	end
	for _, u in { 1.5, 2.2, 3, 3.9 } do
		local p, q = along(rod, u), along(rod, u + 0.05)
		local dx, dy = q[1] - p[1], q[2] - p[2]
		local l = math.sqrt(dx * dx + dy * dy)
		b.limb("tangkai", { p[1] - dx / l * 0.1, p[2] - dy / l * 0.1, 0 }, { p[1] + dx / l * 0.1, p[2] + dy / l * 0.1, 0 }, p[3] * 1.35, "emas", "tabung", "logam")
	end
	for i = 0, 5 do
		local a, c = i * PI / 3, (i + 1) * PI / 3
		b.limb("lentera", { 2.75 + math.cos(a) * 0.3, 6.95 + math.sin(a) * 0.3, 0 }, { 2.75 + math.cos(c) * 0.3, 6.95 + math.sin(c) * 0.3, 0 }, 0.16, "emas", "tabung", "logam")
	end
	b.add("lentera", "bola", { 1.35, 0.75, 1.35 }, { 2.75, 6.45, 0 }, "perunggu", "logam")
	b.drum("lentera", 0.22, 1.5, { 2.75, 6.3, 0 }, "kuningan", "logam")
	b.drum("lentera", 1.15, 1.25, { 2.75, 5.65, 0 }, "kaca", "kaca").transparency = 0.45
	local glow = b.add("lentera", "bola", { 0.95, 0.95, 0.95 }, { 2.75, 5.65, 0 }, "cahaya", "neon")
	glow.light = true
	b.drum("lentera", 0.24, 1.35, { 2.75, 5, 0 }, "kuningan", "logam")
	b.add("lentera", "bola", { 0.6, 0.5, 0.6 }, { 2.75, 4.85, 0 }, "perunggu", "logam")
	for i = 0, 5 do
		local a = i * PI / 3
		b.limb("lentera", { 2.75 + math.cos(a) * 0.68, 5, math.sin(a) * 0.68 }, { 2.75 + math.cos(a) * 0.68, 6.3, math.sin(a) * 0.68 }, 0.14, "emas", "tabung", "logam")
	end
	b.rig.yaw = -PI / 5
	b.rig.height = 8.8
	return b.rig
end

---------------------------------------------------------------- karang duri (melukai yang menginjaknya)
local function duri(): Rig
	local b = builder()
	b.joint("alas", nil, 0, 0, 0)
	b.joint("badan", nil, 0, 0.5, 0)
	b.joint("mata", "badan", 2.4, 0.9, 0)
	b.joint("duri", "badan", 0, 0.8, 0)
	for i = 0, 10 do
		local a = i / 11 * PI * 2 + 0.3
		b.add("alas", "bola", { 0.95 + (i % 3) * 0.2, 0.55, 0.9 }, { math.cos(a) * 2.95, 0.18, math.sin(a) * 2.95 }, "kerikil", nil, { 0, a * 3, 0 })
	end
	for i = 0, 4 do
		local a = i * PI * 2 / 5 + PI / 2
		b.limb("alas", { 2.75, 0.55, 1.75 }, { 2.95 - math.sin(a) * 0.3, 0.55 + math.sin(a) * 0.55, 1.75 + math.cos(a) * 0.55 }, 0.32, "oranye")
	end
	b.add("badan", "bola", { 6, 1.9, 6 }, { 0, 0.6, 0 }, "karangDuri")
	for i = 0, 15 do -- tepi berombak
		local a = i / 16 * PI * 2
		b.add("badan", "bola", { 1.35, 0.62, 1.45 }, { math.cos(a) * 2.65, 0.68 + (i % 2) * 0.24, math.sin(a) * 2.65 }, "karangDuri", nil, { 0, -a, 0.1 })
	end
	local function spine(r: number, a: number, h: number)
		local x, z = math.cos(a) * r, math.sin(a) * r
		local y = 0.6 + 0.92 * math.sqrt(math.max(1 - (r / 3.1) ^ 2, 0))
		b.limb("duri", { x * 0.96, y - 0.55, z * 0.96 }, { x * 1.13, y + h, z * 1.13 }, 0.95, "duriGading")
	end
	for i = 0, 8 do spine(2.35, (i + 0.5) / 9 * PI * 2 + 0.05, 1 + (i % 2) * 0.25) end
	for i = 0, 6 do spine(1.4, i / 7 * PI * 2 + 0.3, 1.35 + (i % 3) * 0.15) end
	spine(0.05, 0, 1.6)
	for _, p in { { 1.7, 1.2, 1.25 }, { -0.7, 1.35, -1.5 }, { -1.7, 1.25, 1.1 }, { 0.75, 1.5, 0.35 } } do -- anemon
		for k = 0, 5 do
			local a = k / 6 * PI * 2
			b.limb("badan", p, { p[1] + math.cos(a) * 0.5, p[2] + 0.42, p[3] + math.sin(a) * 0.5 }, 0.17, "anemon")
		end
	end
	for i, p in { { 0.4, 1.45, -2.05 }, { 0.75, 1.3, -2.3 }, { 0.15, 1.3, -2.45 }, { -1.5, 1.35, 2 }, { -1.15, 1.2, 2.3 } } do
		b.drum("badan", 0.6, 0.62 - (i % 3) * 0.1, p, "sponsJingga")
	end
	b.limb("badan", { -1.9, 1, -0.9 }, { -2.2, 2.3, -1.1 }, 0.5, "kelpMuda", nil, nil, 0.2)
	b.limb("badan", { -1.9, 1, -0.9 }, { -1.5, 2.1, -1.2 }, 0.45, "lumut", nil, nil, 0.2)
	b.limb("badan", { 1.9, 1, 1.7 }, { 2.1, 1.9, 1.9 }, 0.42, "kelpMuda", nil, nil, 0.2)
	for _, s in { -1, 1 } do
		b.add("mata", "bola", { 0.72, 0.74, 0.98 }, { 3.15, 0.95, 0.62 * s }, "putih")
		b.add("mata", "bola", { 0.22, 0.46, 0.44 }, { 3.46, 0.95, 0.54 * s }, "mata", "neon")
		b.add("mata", "bola", { 0.2, 0.3, 0.28 }, { 3.52, 0.95, 0.52 * s }, "hitam")
		b.limb("mata", { 3.55, 1.2, 0.05 * s }, { 3, 1.72, 1.25 * s }, 0.46, "karangDuri")
	end
	b.rig.yaw = -PI / 5
	b.rig.height = 4
	return b.rig
end

---------------------------------------------------------------- penyu ketapel (melontar batu jauh ke depan)
local function penyu(): Rig
	local b = builder()
	b.joint("badan", nil, 0, 1.4, 0)
	b.joint("kepala", "badan", 1.6, 2.5, 0)
	b.joint("lengan", "badan", 0.5, 4.4, 0)
	b.joint("batu", "lengan", -2.2, 6.2, 0, true)
	b.add("badan", "bola", { 4.8, 1.7, 4.4 }, { -0.4, 1.7, 0 }, "penyuKrem")
	b.add("badan", "bola", { 5.1, 3.1, 5 }, { -0.6, 2.6, 0 }, "tempurung")
	for i = 0, 11 do
		local a = (i + 0.5) * PI / 6
		b.add("badan", "kotak", { 1.1, 0.42, 1.3 }, { math.cos(a) * 2.45 - 0.6, 2.05, math.sin(a) * 2.4 }, "tempurungTepi", nil, { 0, -a, -0.5 })
	end
	for _, p in { { -1.4, 3.7, 1.5, -1.9, 2.4, 2.4 }, { 0.6, 3.7, 1.4, 1, 2.5, 2.2 }, { -2, 3.4, -1.1, -2.9, 2.2, -1.6 }, { 0.8, 3.6, -1.3, 1.3, 2.4, -2 } } do
		b.limb("badan", { p[1], p[2], p[3] }, { p[4], p[5], p[6] }, 1, if p[1] > 0 then "kelpMuda" else "lumut", nil, nil, 0.24)
	end
	for i = 0, 4 do
		local a = i * PI * 2 / 5 + PI / 2
		b.limb("badan", { -0.4, 2.85, 2.35 }, { -0.4 + math.cos(a) * 0.62, 2.85 + math.sin(a) * 0.62, 2.42 - math.sin(a) * 0.2 }, 0.36, "oranye")
	end
	b.drum("badan", 0.4, 0.55, { -1.9, 3, 1.9 }, "teritip").rot = { 0.8, 0, PI / 2 }
	b.drum("badan", 0.36, 0.44, { -1.5, 2.75, 2.2 }, "teritip").rot = { 0.9, 0, PI / 2 }
	-- kepala tua berjanggut
	b.limb("kepala", { 1.2, 2.2, 0 }, { 2.9, 3, 0 }, 1.75, "penyu")
	b.add("kepala", "bola", { 2.1, 2, 2.05 }, { 3, 3.35, 0 }, "penyu")
	b.add("kepala", "bola", { 1.2, 1.15, 1.35 }, { 3.75, 3.15, 0 }, "penyuKrem")
	for _, s in { -1, 1 } do
		b.add("kepala", "bola", { 0.55, 0.62, 0.66 }, { 3.72, 3.7, 0.58 * s }, "putih")
		b.add("kepala", "bola", { 0.2, 0.4, 0.38 }, { 3.96, 3.68, 0.56 * s }, "mata", "neon")
		b.add("kepala", "bola", { 0.16, 0.24, 0.22 }, { 4.03, 3.68, 0.55 * s }, "hitam")
		b.limb("kepala", { 4.1, 4, 0.2 * s }, { 3.3, 4.3, 1.15 * s }, 0.5, "janggut")
		b.limb("kepala", { 3.9, 2.8, 0.45 * s }, { 3.5, 1.95, 0.8 * s }, 0.55, "janggut")
		b.limb("kepala", { 4.1, 2.7, 0.18 * s }, { 4, 1.6, 0.25 * s }, 0.6, "janggut")
	end
	b.limb("kepala", { 4.05, 1.8, 0 }, { 4.05, 0.85, 0 }, 0.45, "janggut")
	b.drum("kepala", 0.18, 0.5, { 4.05, 1.6, 0 }, "emas", "logam")
	for i, p in { { 1.1, 1.7, 1.5, 2.1, 0.35, 2.9 }, { 1.1, 1.7, -1.5, 2.1, 0.35, -2.9 }, { -1.9, 1.5, 1.4, -2.6, 0.4, 2.3 }, { -1.9, 1.5, -1.4, -2.6, 0.4, -2.3 } } do
		b.joint("kaki" .. i, nil, p[1], p[2], p[3])
		b.limb("kaki" .. i, { p[1], p[2], p[3] }, { p[4], p[5], p[6] }, if i <= 2 then 1.5 else 1.3, "penyu", nil, nil, 0.95)
		b.add("kaki" .. i, "bola", { 1.35, 0.7, 1.2 }, { p[4] + 0.15, 0.36, p[6] }, "penyu")
	end
	-- ketapel kayu
	local function beam(j: string, a: Vec, c: Vec, d: number)
		b.limb(j, a, c, d, "kayuMerah", "kotak")
	end
	for _, s in { -1, 1 } do
		beam("badan", { -2.3, 4.2, 0.95 * s }, { 1.4, 4.2, 0.95 * s }, 0.4)
		beam("badan", { 1.1, 4.2, 0.95 * s }, { 0.45, 6.2, 0.85 * s }, 0.38)
		beam("badan", { -0.7, 4.3, 0.95 * s }, { 0.4, 6.1, 0.85 * s }, 0.32)
		b.add("badan", "kotak", { 0.55, 0.55, 0.52 }, { 1.05, 4.25, 0.97 * s }, "kuningan", "kotak")
		b.rig.parts[#b.rig.parts].material = "logam"
		for _, x in { -1.8, -0.05 } do
			b.limb("badan", { x, 4.05, 1.15 * s }, { x, 4.05, 1.5 * s }, 1.3, "besi", "tabung", "logam")
			b.limb("badan", { x, 4.05, 1.42 * s }, { x, 4.05, 1.58 * s }, 0.85, "kayuMerah", "tabung")
			b.add("badan", "bola", { 0.5, 0.5, 0.2 }, { x, 4.05, 1.62 * s }, "oranye")
		end
	end
	beam("badan", { -2.2, 4.2, -1 }, { -2.2, 4.2, 1 }, 0.36)
	b.limb("badan", { 0.45, 6.2, -1.3 }, { 0.45, 6.2, 1.3 }, 0.62, "kayuMerah", "tabung")
	b.limb("badan", { 0.45, 6.2, -0.55 }, { 0.45, 6.2, 0.55 }, 0.78, "tali", "tabung")
	beam("lengan", { 0.6, 4.4, 0 }, { -1.7, 5.65, 0 }, 0.42)
	b.limb("lengan", { -0.95, 5.25, 0 }, { -1.25, 5.41, 0 }, 0.62, "tali", "tabung")
	b.add("lengan", "bola", { 1.7, 1, 1.7 }, { -2.15, 5.85, 0 }, "kayuMerah", nil, { 0, 0, -0.35 })
	b.add("batu", "bola", { 1.2, 1.15, 1.2 }, { -2.2, 6.35, 0 }, "batu", "batu")
	b.rig.muzzle = { 0.8, 8.2, 0 }
	b.rig.yaw = -PI / 5
	b.rig.height = 8
	return b.rig
end

---------------------------------------------------------------- lobster obor (membakar satu jalur, sekali pakai)
local function lobster(): Rig
	local b = builder()
	b.joint("badan", nil, 0, 1.7, 0, true, true)
	b.joint("kepala", "badan", 0.2, 4.1, 0, true, true)
	b.joint("sungut", "kepala", 0.6, 6, 0)
	b.joint("ekor", "badan", -0.8, 1.9, 0)
	b.add("badan", "bola", { 2.3, 3.5, 2.5 }, { -0.15, 2.9, 0 }, "lobster")
	for i = 0, 3 do
		b.add("badan", "bola", { 1.75, 0.95, 1.75 - i * 0.06 }, { 0.62 + i * 0.04, 1.65 + i * 0.62, 0 }, "perutKerang")
		b.add("badan", "bola", { 2.1, 0.75, 2.7 - math.abs(i - 1.5) * 0.15 }, { -0.4, 1.9 + i * 0.68, 0 }, "lobster", nil, { 0, 0, -0.25 })
	end
	b.add("kepala", "bola", { 2.7, 2.5, 2.7 }, { 0.1, 5.05, 0 }, "lobster")
	b.add("kepala", "bola", { 1.35, 1.75, 1.7 }, { 1.05, 4.35, 0 }, "perutKerang")
	b.add("kepala", "bola", { 0.55, 1.15, 1.15 }, { 1.58, 4.35, 0 }, "mulutTua")
	b.add("kepala", "bola", { 0.4, 0.45, 0.75 }, { 1.72, 4, 0 }, "lidah")
	b.add("kepala", "kotak", { 0.16, 0.22, 0.6 }, { 1.76, 4.82, 0 }, "gigi")
	for i, s in { -1, 1 } do
		b.add("kepala", "bola", { 1.3, 1.25, 1.1 }, { 0.75, 4.55, 1.12 * s }, "lobsterMuda")
		b.add("kepala", "bola", { 0.7, 0.8, 0.95 }, { 1.12, 5.42, 0.6 * s }, "putih")
		b.add("kepala", "bola", { 0.24, 0.44, 0.42 }, { 1.44, 5.36, 0.5 * s }, "mata", "neon")
		b.add("kepala", "bola", { 0.2, 0.28, 0.26 }, { 1.52, 5.36, 0.48 * s }, "hitam")
		b.limb("kepala", { 1.6, 5.6, 0.1 * s }, { 0.95, 6.15, 1.15 * s }, 0.5, "lobster")
		local feeler: { Vec } = { { 0.7, 6, 0.42 }, { 0.6, 7.2, 0.34 }, { 0.1, 8.2, 0.27 }, { -0.8, 8.7, 0.2 }, { -1.5, 8.5, 0.16 } }
		for n = 0, 8 do
			local p = along(feeler, n / 8 * 4)
			b.add("sungut", "bola", { 0.95, p[3], p[3] }, { p[1], p[2], (0.4 + n * 0.11) * s }, "lobster", nil, { 0, 0, if n < 3 then 1.5 elseif n < 6 then 2.2 else 3 })
		end
		b.add("sungut", "bola", { 0.34, 0.34, 0.34 }, { -1.65, 8.45, 1.32 * s }, "cahaya", "neon")
		local arm, fire = "lengan" .. i, "api" .. i
		b.joint(arm, "badan", 0, 3.3, 1.1 * s)
		b.joint(fire, arm, 1, 6, 2.65 * s, true)
		b.limb(arm, { 0, 3.3, 1 * s }, { 0.6, 2.95, 2.2 * s }, 0.8, "lobster")
		b.limb(arm, { 0.5, 2.9, 2.1 * s }, { 0.95, 3.5, 2.6 * s }, 0.85, "lobster")
		b.add(arm, "bola", { 1.75, 1.75, 1.1 }, { 0.65, 4.1, 3 * s }, "lobster")
		b.limb(arm, { 1, 3.7, 2.2 * s }, { 1.55, 4.75, 2.45 * s }, 0.9, "lobster")
		b.limb(arm, { 0.95, 2.9, 2.65 * s }, { 1.05, 5.35, 2.65 * s }, 0.46, "kayu", "tabung")
		b.drum(arm, 0.3, 0.72, { 1.04, 5.05, 2.65 * s }, "tali")
		b.drum(arm, 0.42, 0.95, { 1.05, 5.5, 2.65 * s }, "perunggu", "logam")
		for k = 0, 4 do
			local a = k * PI * 2 / 5
			b.limb(arm, { 1.05 + math.cos(a) * 0.28, 5.5, 2.65 * s + math.sin(a) * 0.28 }, { 1.05 + math.cos(a) * 0.36, 6, 2.65 * s + math.sin(a) * 0.36 }, 0.24, "kayuTua", "kotak")
		end
		local glow = b.add(fire, "bola", { 0.85, 1.2, 0.85 }, { 1.05, 6.35, 2.65 * s }, "cahaya", "neon")
		glow.light = true
		b.add(fire, "bola", { 0.55, 0.95, 0.55 }, { 1, 6.95, 2.6 * s }, "bara", "neon")
		b.add(fire, "bola", { 0.3, 0.55, 0.3 }, { 0.92, 7.5, 2.68 * s }, "bara", "neon")
		for k = 1, 3 do
			local x = 0.9 - k * 0.65
			b.limb("badan", { x, 1.7, 0.7 * s }, { x + (2 - k) * 0.35, 1.95, 1.8 * s }, 0.52, "lobster")
			b.limb("badan", { x + (2 - k) * 0.35, 1.95, 1.75 * s }, { x + (2 - k) * 0.6, 0.05, 2.35 * s }, 0.46, "lobster")
		end
	end
	for k = 0, 3 do
		b.limb("kepala", { -0.4 - k * 0.32, 6 - k * 0.38, 0 }, { -0.8 - k * 0.45, 6.75 - k * 0.55, 0 }, 0.5, "lobster")
	end
	for k = 0, 3 do
		b.add("ekor", "bola", { 1.1, 1.5 - k * 0.16, 1.7 - k * 0.2 }, { -1.1 - k * 0.6, 1.6 - k * 0.12, 0 }, "lobster")
	end
	for k = -2, 2 do
		b.add("ekor", "bola", { 1.8, 0.34, 0.95 }, { -3.7 + math.abs(k) * 0.2, 1.45, k * 0.62 }, "lobsterMuda", nil, { 0, k * 0.38, -0.3 })
	end
	b.rig.yaw = -PI / 5
	b.rig.height = 9
	return b.rig
end

---------------------------------------------------------------- siput magnet (mencabut besi musuh)
local function siput(): Rig
	local b = builder()
	b.joint("badan", nil, 0, 0.3, 0)
	b.joint("cangkang", "badan", -0.9, 1.2, 0)
	b.joint("kepala", "badan", 1.7, 1.6, 0)
	b.joint("tanduk", "kepala", 2.3, 4, 0)
	b.joint("magnet", "cangkang", -0.8, 5, 0)
	b.add("badan", "bola", { 6, 1.1, 3.2 }, { -0.2, 0.5, 0 }, "siput")
	for i = 0, 11 do
		local a = i / 12 * PI * 2
		b.add("badan", "bola", { 1.3, 0.5, 1.1 }, { math.cos(a) * 2.65 - 0.2, 0.26, math.sin(a) * 1.6 }, "siput", nil, { 0, -a, 0 })
	end
	b.limb("kepala", { 1, 0.8, 0 }, { 2.1, 3, 0 }, 2.1, "siput")
	b.add("kepala", "bola", { 2, 1.8, 2 }, { 2.25, 3.25, 0 }, "siput")
	for i = 0, 3 do
		b.add("kepala", "bola", { 1.5, 0.8, 1.55 }, { 2.15 + i * 0.09, 0.65 + i * 0.52, 0 }, "perutKerang")
	end
	b.add("kepala", "bola", { 0.6, 0.85, 1.2 }, { 3, 2.9, 0 }, "mulutTua")
	b.add("kepala", "bola", { 0.4, 0.35, 0.7 }, { 3.14, 2.66, 0 }, "lidah")
	b.drum("kepala", 0.3, 2.1, { 2.2, 3.62, 0 }, "perunggu").rot = { 0, 0, PI / 2 + 0.25 }
	for _, s in { -1, 1 } do
		b.limb("kepala", { 2.85, 3.62, 0.46 * s }, { 3.2, 3.68, 0.48 * s }, 0.82, "emas", "tabung", "logam")
		b.limb("kepala", { 3.14, 3.67, 0.48 * s }, { 3.26, 3.69, 0.48 * s }, 0.58, "lensa", "tabung")
		b.limb("tanduk", { 2.15, 3.9, 0.42 * s }, { 2.3, 5.2, 0.72 * s }, 0.46, "siput")
		b.add("tanduk", "bola", { 1.2, 1.25, 1.2 }, { 2.3, 5.55, 0.78 * s }, "siput")
		b.add("tanduk", "bola", { 0.95, 1, 1 }, { 2.52, 5.57, 0.79 * s }, "putih")
		b.add("tanduk", "bola", { 0.3, 0.58, 0.56 }, { 2.88, 5.6, 0.75 * s }, "mata", "neon")
		b.add("tanduk", "bola", { 0.26, 0.38, 0.36 }, { 2.96, 5.61, 0.74 * s }, "hitam")
		b.add("tanduk", "bola", { 0.1, 0.14, 0.14 }, { 3.08, 5.74, 0.66 * s }, "putih", "neon")
	end
	-- cangkang besi berpilin dengan lilitan tembaga
	b.add("cangkang", "bola", { 4.1, 4, 3.2 }, { -0.9, 2.95, 0 }, "besiTua", "logam")
	local function hoop(d: number, wide: number, color: string, k: number)
		local s = math.sqrt(math.max(1 - (d / 2.05) ^ 2, 0)) * k
		b.add("cangkang", "tabung", { wide, 4 * s, 3.9 * s }, { -0.9 + d, 2.95, 0 }, color, "logam")
	end
	for _, d in { -1.45, -1.25, -1.05, 0.95, 1.13, 1.31 } do hoop(d, 0.15, "tembaga", 1) end
	hoop(-0.05, 0.62, "kuningan", 0.985)
	for i = 0, 5 do
		local a = 0.5 + i * 0.43
		b.add("cangkang", "bola", { 0.34, 0.34, 0.34 }, { -0.95, 2.95 + math.sin(a) * 1.98, math.cos(a) * 1.94 }, "emas", "logam")
	end
	b.limb("cangkang", { -2, 4.2, 0.7 }, { -2.8, 5.3, 1 }, 0.24, "besi", "tabung", "logam")
	b.limb("cangkang", { -2.75, 5.22, 0.98 }, { -2.85, 5.36, 1.02 }, 0.62, "besi", "tabung", "logam")
	b.limb("cangkang", { -2.3, 3.8, -0.5 }, { -3.2, 4.4, -0.8 }, 0.22, "besi", "tabung", "logam")
	b.limb("cangkang", { -3.15, 4.36, -0.78 }, { -3.27, 4.44, -0.82 }, 0.52, "besi", "tabung", "logam")
	-- magnet tapal kuda
	b.limb("magnet", { -0.8, 5, -0.5 }, { -0.8, 5, 0.5 }, 0.85, "tembaga", "tabung", "logam")
	local last: Vec? = nil
	for i = 0, 8 do
		local a = PI + i / 8 * PI
		local at = { -0.75, 6.45 + math.sin(a) * 1.08, math.cos(a) * 1.08 }
		if last then b.limb("magnet", last, at, 0.72, "magnetMerah", "kotak") end
		last = at
	end
	for _, s in { -1, 1 } do
		b.limb("magnet", { -0.75, 6.4, 1.08 * s }, { -0.62, 7.2, 0.98 * s }, 0.74, "magnetMerah", "kotak")
		b.limb("magnet", { -0.62, 7.15, 0.98 * s }, { -0.45, 7.95, 0.78 * s }, 0.76, "besi", "kotak", "logam")
		b.add("magnet", "kotak", { 0.95, 0.42, 0.95 }, { -0.76, 5.85, 0.95 * s }, "kuningan", "logam", { 0.5 * s, 0, 0 })
	end
	b.rig.muzzle = { -0.4, 7.8, 0 }
	b.rig.yaw = -PI / 5
	b.rig.height = 8.6
	return b.rig
end

---------------------------------------------------------------- teritip lima moncong (menembak lima jalur sekaligus)
-- letak, arah, dan besar tiap moncong; arahnya disalin di Anim.luau
local MONCONG = {
	{ { -0.3, 5.9, 0 }, { 0.3, 0.954, 0 }, 2.5 },
	{ { 0, 5.1, -2 }, { 0.45, 0.72, -0.528 }, 2.05 },
	{ { 0, 5.1, 2 }, { 0.45, 0.72, 0.528 }, 2.05 },
	{ { 1.55, 4.95, -1.05 }, { 0.8, 0.56, -0.215 }, 1.6 },
	{ { 1.7, 4.75, 1.05 }, { 0.8, 0.51, 0.316 }, 1.35 },
} :: { any }
local function teritip(): Rig
	local b = builder()
	b.joint("badan", nil, 0, 0, 0, true, true)
	b.add("badan", "bola", { 5.6, 5, 5.6 }, { 0, 2.5, 0 }, "pelampung")
	b.add("badan", "bola", { 4.3, 1.5, 4.3 }, { -0.1, 4.35, 0 }, "besi", "logam")
	b.drum("badan", 0.46, 5.15, { 0, 1.05, 0 }, "tali")
	for i = 0, 7 do
		local a = i * PI / 4 + 0.3
		b.add("badan", "bola", { 0.36, 0.36, 0.36 }, { math.cos(a) * 1.9, 0.62, math.sin(a) * 1.9 }, "kuningan", "logam")
	end
	for _, s in { -1, 1 } do
		b.add("badan", "bola", { 0.7, 1.05, 0.98 }, { 2.36, 3.25, 0.62 * s }, "putih")
		b.add("badan", "bola", { 0.24, 0.6, 0.58 }, { 2.66, 3.28, 0.6 * s }, "mata", "neon")
		b.add("badan", "bola", { 0.2, 0.38, 0.36 }, { 2.74, 3.28, 0.59 * s }, "hitam")
		b.add("badan", "bola", { 0.1, 0.14, 0.14 }, { 2.83, 3.41, 0.5 * s }, "putih", "neon")
	end
	b.add("badan", "bola", { 0.6, 0.95, 1.55 }, { 2.62, 2.12, 0 }, "mulutTua")
	b.add("badan", "bola", { 0.6, 0.7, 1.9 }, { 2.48, 2.62, 0 }, "pelampung")
	b.add("badan", "bola", { 0.4, 0.4, 0.85 }, { 2.78, 1.88, 0 }, "lidah")
	for i = 0, 4 do
		local a = i * PI * 2 / 5 + PI / 2
		b.limb("badan", { 1.5, 2.2, 2.42 }, { 1.5 + math.cos(a) * 0.62, 2.2 + math.sin(a) * 0.7, 2.42 - math.cos(a) * 0.36 }, 0.38, "oranye")
	end
	for _, p in { { 1.9, 1.5, 1.95, 0.6 }, { 2.15, 1.75, 1.6, 0.5 }, { 1.3, 4.7, 0.3, 0.55 }, { -2.2, 3.7, 1.2, 0.6 } } do
		b.drum("badan", 0.42, p[4], { p[1], p[2], p[3] }, "teritip").rot = { 0, -math.atan2(p[3], p[1]), 0.5 }
	end
	for _, p in { { 0.7, 4.4, 2, 0.8, 3, 2.75 }, { -1.2, 4.4, 1.9, -1.4, 2.7, 2.5 }, { 0.6, 4.4, -2, 0.9, 3, -2.7 }, { -2, 4.3, -0.4, -2.75, 2.8, -0.5 }, { -1.5, 4.4, -1.5, -1.9, 3, -2.1 }, { 0.9, 1.2, 2.45, 1, 0.2, 2.2 } } do
		b.limb("badan", { p[1], p[2], p[3] }, { p[4], p[5], p[6] }, 0.75, "kelpMuda", nil, nil, 0.3)
	end
	-- gelang rantai di samping
	for i = 0, 9 do
		local a, c = i * PI / 5, (i + 1) * PI / 5
		b.limb("badan", { -0.3 + math.cos(a) * 0.72, 1.95 + math.sin(a) * 0.72, 2.95 }, { -0.3 + math.cos(c) * 0.72, 1.95 + math.sin(c) * 0.72, 2.95 }, 0.32, "perunggu", "tabung", "logam")
	end
	b.limb("badan", { -0.3, 3, 2.5 }, { -0.3, 2.6, 3.1 }, 0.42, "perunggu", nil, "logam")
	for i, m in MONCONG do
		local at: Vec, d: Vec, s: number = m[1], m[2], m[3]
		local name = "moncong" .. i
		b.joint(name, "badan", at[1], at[2], at[3], true)
		local function on(k: number): Vec
			return { at[1] + d[1] * k * s, at[2] + d[2] * k * s, at[3] + d[3] * k * s }
		end
		b.limb(name, on(-0.52), on(0.48), s, "teritipUngu")
		b.limb(name, on(0.28), on(0.44), s * 0.93, "emas", "tabung", "logam")
		-- dua arah tegak lurus terhadap moncong
		local flat = math.sqrt(d[1] ^ 2 + d[3] ^ 2)
		local u: Vec = { -d[3] / flat, 0, d[1] / flat }
		local w: Vec = { d[2] * u[3], d[3] * u[1] - d[1] * u[3], -d[2] * u[1] }
		for n = 0, 7 do
			local a = n * PI / 4
			local c, z = math.cos(a) * s, math.sin(a) * s
			local function rim(k: number, r: number): Vec
				local p = on(k)
				return { p[1] + (u[1] * c + w[1] * z) * r, p[2] + (u[2] * c + w[2] * z) * r, p[3] + (u[3] * c + w[3] * z) * r }
			end
			b.limb(name, rim(0.3, 0.36), rim(0.78, 0.4), s * 0.34, "teritipUngu")
		end
		b.limb(name, on(0.4), on(0.585), s * 0.62, "mulutUngu", "tabung")
	end
	b.rig.muzzle = { 2.2, 6, 0 }
	b.rig.yaw = -PI / 5
	b.rig.height = 7.8
	return b.rig
end

---------------------------------------------------------------- kubah mutiara (pagar pelindung di sekeliling penjaga lain)
local function kubah(): Rig
	local b = builder()
	b.joint("alas", nil, 0, 0, 0)
	for i = 0, 14 do
		local a = i / 15 * PI * 2
		local r = 3.65 + (i % 3) * 0.12
		b.add("alas", "bola", { 1.25 - (i % 3) * 0.2, 0.62 + (i % 2) * 0.16, 1.1 }, { math.cos(a) * r, 0.24, math.sin(a) * r }, if i % 4 == 0 then "kerikil" else "batuTua", nil, { 0, a * 2, 0 })
	end
	for i = 1, 5 do
		local a = (i - 1) * PI * 2 / 5
		local c, s = math.cos(a), math.sin(a)
		local name = "bilah" .. i
		-- r = jarak dari tengah, y = tinggi, k = geser ke samping
		local function at(r: number, y: number, k: number): Vec
			return { c * r - s * k, y, s * r + c * k }
		end
		b.joint(name, "alas", c * 3.2, 0.4, s * 3.2)
		for j = -3, 3 do
			local f = j * 0.47
			local side, up = math.sin(f), math.cos(f)
			b.limb(name, at(3.3, 0.45, side * 0.4), at(3.85, 0.6 + up * 1.75, side * 1.5), 0.78, "kerangMutiara")
			b.limb(name, at(3.75, 0.55 + up * 1.35, side * 1.25), at(3.5, 0.55 + up * 2.75, side * 1.95), 0.86, "kerangMutiara")
		end
		b.drum(name, 0.24, 0.82, at(3.52, 3.16, 0), "emas", "logam")
		b.add(name, "bola", { 0.78, 0.78, 0.78 }, at(3.52, 3.56, 0), "mutiara")
		-- hiasan emas di kaki bilah
		for _, t in { -1, 1 } do
			b.limb(name, at(3.98, 0.55, 0), at(3.95, 0.8, 1.15 * t), 0.3, "emas", nil, "logam")
		end
		b.add(name, "bola", { 0.52, 0.52, 0.52 }, at(4.08, 0.68, 0), "mutiara")
		-- tali emas pengikat antarbilah
		local g = a + PI / 5
		local gx, gz = math.cos(g), math.sin(g)
		b.limb("alas", { gx * 3.95 + gz * 0.75, 1.35, gz * 3.95 - gx * 0.75 }, { gx * 3.95 - gz * 0.75, 1.35, gz * 3.95 + gx * 0.75 }, 0.62, "emas", nil, "logam")
	end
	-- wajah yang tidur tenang di bilah depan
	for _, t in { -1, 1 } do
		for n = 0, 2 do
			local z, z2 = 0.32 + n * 0.2, 0.52 + n * 0.2
			local y, y2 = 1.98 + math.abs(n - 1.5) * 0.09, 1.98 + math.abs(n - 0.5) * 0.09
			b.limb("bilah1", { 4.22, y, z * t }, { 4.2, y2, z2 * t }, 0.11, "hitam")
		end
		b.limb("bilah1", { 4.26, 1.6, 0 }, { 4.24, 1.68, 0.2 * t }, 0.1, "hitam")
	end
	for _, m in { { 0.62, "karangOranye" }, { -0.62, "karangMerah" }, { 2.5, "karangMerah" } } do
		local a = m[1] :: number
		local x, z = math.cos(a) * 3.95, math.sin(a) * 3.95
		b.limb("alas", { x, 0.3, z }, { x, 1.35, z }, 0.3, m[2] :: string)
		b.limb("alas", { x, 0.7, z }, { x + 0.25, 1.25, z + 0.45 }, 0.26, m[2] :: string)
		b.limb("alas", { x, 0.6, z }, { x - 0.1, 1.15, z - 0.45 }, 0.26, m[2] :: string)
	end
	for i = 0, 4 do
		local a = i * PI * 2 / 5 + PI / 2
		b.limb("alas", { 3.95, 0.55, 1.7 }, { 4 - math.sin(a) * 0.3, 0.6 + math.sin(a) * 0.4, 1.7 + math.cos(a) * 0.55 }, 0.32, "oranye")
	end
	b.rig.yaw = -PI / 5
	b.rig.height = 5
	return b.rig
end

Rigs.LIST = {
	Teritip = teritip(), Mutiara = kubah(),
	Penyu = penyu(), Obor = lobster(), Magnet = siput(),
	Sungut = sungut(), Duri = duri(),
	Kerang = kerang(), KudaLaut = kudaLaut(), Cumi = cumi(),
	Kepiting = karat(), Belut = belut(), Gurita = gurita(),
	Hantu = hantu(), Setrum = setrum(),
	Tungku = lentera(), Meriam = kepiting(), Ubur = monster(),
	Landak = landak(), Jangkar = batu(), KembangApi = buntal(), Terompet = terompet(),
} :: { [string]: Rig }

return Rigs
