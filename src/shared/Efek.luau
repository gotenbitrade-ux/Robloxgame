-- Resep percikan sebagai angka biasa, tanpa API Roblox. +X = arah tembakan.
-- Tiap butir: posisi awal, kecepatan, gravitasi, ukuran awal -> akhir, umur, warna, jeda, bentuk.
local Efek = {}

export type Grain = {
	pos: { number }, vel: { number }, gravity: number, from: number, to: number,
	life: number, color: { number }, delay: number, shape: string, fade: number,
}

local EMAS, KREM = { 255, 190, 70 }, { 255, 244, 206 }
local UNGU = { 176, 140, 255 }
local ASAP, KELP, KAYU = { 214, 204, 214 }, { 40, 130, 92 }, { 150, 104, 72 }
local AIR = { 214, 232, 244 }
local ARANG = { 44, 38, 38 }

local TAU = math.pi * 2
local function rnd(a: number, b: number): number
	return a + math.random() * (b - a)
end

local function maker(): ({ Grain }, (any) -> ())
	local list: { Grain } = {}
	return list, function(g)
		table.insert(list, {
			pos = g.pos or { 0, 0, 0 }, vel = g.vel or { 0, 0, 0 }, gravity = g.gravity or 0,
			from = g.from, to = g.to or 0, life = g.life, color = g.color, delay = g.delay or 0,
			shape = g.shape or "bola", fade = g.fade or 0,
		})
	end
end

-- percikan ke segala arah
local function spray(add: (any) -> (), count: number, speed: number, up: number, colors: { { number } }, size: number, life: number, gravity: number, delay: number?)
	for i = 1, count do
		local a, r = (i + math.random()) / count * TAU, rnd(0.55, 1) * speed
		add({
			vel = { math.cos(a) * r, up * rnd(0.4, 1.2), math.sin(a) * r }, gravity = gravity,
			from = size * rnd(0.7, 1.3), life = life * rnd(0.7, 1.1), color = colors[i % #colors + 1], delay = delay,
		})
	end
end

local RECIPES: { [string]: () -> { Grain } } = {
	-- serpihan mesiu menyala di moncong; api dan asapnya digambar tiap platform
	moncong = function()
		local list, add = maker()
		for _ = 1, 5 do
			add({
				vel = { rnd(16, 34), rnd(0, 8), rnd(-6, 6) }, gravity = 40, from = rnd(0.12, 0.24),
				life = rnd(0.25, 0.45), color = if math.random() < 0.5 then { 255, 170, 70 } else ARANG,
			})
		end
		return list
	end,
	-- peluru besi menghantam: serpihan gelap terpental
	kena = function()
		local list, add = maker()
		spray(add, 9, 9, 16, { ARANG, { 96, 82, 72 }, { 40, 110, 80 } }, 0.3, 0.6, 46)
		return list
	end,
	-- bola salju pecah: serpihan es berkilau
	beku = function()
		local list, add = maker()
		spray(add, 12, 9, 13, { { 214, 240, 255 }, { 140, 208, 248 }, { 255, 255, 255 } }, 0.3, 0.6, 34)
		add({ from = 1, to = 5.5, life = 0.35, color = { 190, 230, 255 }, shape = "gelang", fade = 0.45 })
		return list
	end,
	-- bunga api kecil dari bara, melayang naik lalu padam
	bara = function()
		local list, add = maker()
		spray(add, 18, 5, 13, { { 255, 150, 40 }, { 255, 96, 24 }, { 255, 205, 110 } }, 0.32, 1, 12)
		return list
	end,
	mati = function()
		local list, add = maker()
		add({ from = 2, to = 10, life = 0.45, color = UNGU, shape = "gelang", fade = 0.4 })
		spray(add, 12, 10, 14, { KELP, { 74, 146, 74 }, { 14, 80, 70 } }, 0.9, 0.7, 34)
		spray(add, 7, 5, 18, { EMAS, KREM }, 0.8, 0.8, 26, 0.05)
		for i = 1, 6 do
			local a = i / 6 * TAU
			add({ vel = { math.cos(a) * 4, rnd(2, 5), math.sin(a) * 4 }, from = 1.4, to = 3.6, life = rnd(0.5, 0.8), color = UNGU, fade = 0.5 })
		end
		return list
	end,
	hancur = function()
		local list, add = maker()
		spray(add, 14, 11, 14, { KAYU, { 205, 145, 52 }, ASAP }, 0.8, 0.7, 40)
		for _ = 1, 5 do
			add({ vel = { rnd(-4, 4), rnd(1, 4), rnd(-4, 4) }, from = 1.5, to = 4, life = 0.7, color = ASAP, fade = 0.45 })
		end
		return list
	end,
	-- puing ledakan; api, asap, debu, dan kilatnya ada di Efek.LEDAKAN
	ledak = function()
		local list, add = maker()
		spray(add, 16, 24, 26, { ARANG, { 84, 66, 56 }, { 120, 88, 64 } }, 0.6, 1.1, 48)
		return list
	end,
	-- landak laut meledak: duri dan pasir terlempar
	ranjau = function()
		local list, add = maker()
		spray(add, 12, 17, 24, { { 92, 58, 132 }, ARANG }, 0.5, 0.9, 48)
		spray(add, 14, 10, 26, { { 222, 184, 140 }, { 190, 150, 110 } }, 0.32, 0.9, 48)
		return list
	end,
	-- batu digigit: serpihan kecil
	serpih = function()
		local list, add = maker()
		spray(add, 7, 7, 11, { { 158, 148, 154 }, { 92, 86, 102 }, { 96, 138, 62 } }, 0.6, 0.5, 40)
		return list
	end,
	-- tiupan terompet kabut di mulut corong
	-- titik air yang terlempar dari corong; kabutnya digambar tiap platform
	tiup = function()
		local list, add = maker()
		for _ = 1, 12 do
			add({ vel = { rnd(30, 60), rnd(-2, 10), rnd(-10, 10) }, gravity = 28, from = rnd(0.12, 0.25), life = rnd(0.3, 0.6), color = AIR })
		end
		return list
	end,
	-- titik air dan debu yang terangkat saat kabut menyapu jalur
	sapu = function()
		local list, add = maker()
		for i = 1, 4 do
			add({
				pos = { 0, -2.5, rnd(-3.4, 3.4) }, vel = { rnd(26, 52), rnd(6, 20), rnd(-7, 7) }, gravity = 40,
				from = rnd(0.14, 0.3), life = rnd(0.3, 0.65), color = if i == 1 then { 190, 156, 122 } else AIR,
			})
		end
		return list
	end,
}

-- Ledakan sungguhan. besar = jari-jari dalam stud, hangus = lama bekas gosong (detik),
-- sisanya jumlah gumpalan api, asap, debu, bunga api, dan puing berekor asap.
Efek.LEDAKAN = {
	ledak = { besar = 13, api = 34, asapBanyak = 16, debuBanyak = 22, percik = 46, puing = 9, hangus = 7, asap = { 74, 68, 66 }, debu = { 176, 156, 136 } },
	ranjau = { besar = 8, api = 18, asapBanyak = 9, debuBanyak = 24, percik = 24, puing = 5, hangus = 5, asap = { 92, 84, 80 }, debu = { 206, 176, 140 } },
} :: { [string]: any }

Efek.SWEEP_GAP = 2.4 -- jarak antar potong gelombang suara (stud)
Efek.NAMES = { "moncong", "kena", "beku", "bara", "mati", "hancur", "ledak", "ranjau", "serpih", "tiup", "sapu" }

function Efek.make(name: string): { Grain }
	return RECIPES[name]()
end

-- keadaan butir pada umur t (detik sejak dibuat): x, y, z, ukuran, transparansi. nil = belum mulai atau sudah habis
function Efek.at(g: Grain, t: number): (number?, number, number, number, number)
	local k = (t - g.delay) / g.life
	if k < 0 or k >= 1 then
		return nil, 0, 0, 0, 0
	end
	local s = t - g.delay
	local size = g.from + (g.to - g.from) * (if g.to > g.from then 1 - (1 - k) ^ 2 else k * k)
	local clear = if g.fade > 0 then g.fade + (1 - g.fade) * k else 0
	return g.pos[1] + g.vel[1] * s, g.pos[2] + g.vel[2] * s - g.gravity * s * s / 2, g.pos[3] + g.vel[3] * s, size, clear
end

-- lintasan peluru: hampir lurus dengan sedikit lengkungan
function Efek.flight(distance: number): number
	return math.clamp(distance / 95, 0.08, 0.55)
end
function Efek.arc(k: number, distance: number): number
	return 4 * k * (1 - k) * math.min(distance * 0.05, 2.2)
end

return Efek
