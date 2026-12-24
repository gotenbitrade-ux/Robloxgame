-- Resep percikan sebagai angka biasa, tanpa API Roblox. +X = arah tembakan.
-- Tiap butir: posisi awal, kecepatan, gravitasi, ukuran awal -> akhir, umur, warna, jeda, bentuk.
local Efek = {}

export type Grain = {
	pos: { number }, vel: { number }, gravity: number, from: number, to: number,
	life: number, color: { number }, delay: number, shape: string, fade: number,
}

local EMAS, KORAL, KREM = { 255, 190, 70 }, { 255, 108, 74 }, { 255, 244, 206 }
local TOSKA, UNGU, MERAH_MUDA = { 92, 226, 214 }, { 176, 140, 255 }, { 255, 130, 180 }
local ASAP, KELP, KAYU = { 214, 204, 214 }, { 40, 130, 92 }, { 150, 104, 72 }
local ARANG = { 44, 38, 38 }
local PESTA = { EMAS, KORAL, TOSKA, UNGU, MERAH_MUDA, KREM }
Efek.JEJAK = { KREM, EMAS, KORAL, MERAH_MUDA, UNGU, TOSKA }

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
	moncong = function()
		local list, add = maker()
		add({ from = 1.4, to = 4.4, life = 0.14, color = KREM, fade = 0.2 })
		add({ from = 1, to = 6, life = 0.24, color = EMAS, shape = "cincin", fade = 0.55 })
		add({ pos = { 0.8, 0.2, 0 }, from = 0.6, to = 4, life = 0.3, color = TOSKA, shape = "cincin", fade = 0.55, delay = 0.05 })
		for i = 1, 14 do -- kembang api sempit ke depan
			local a = i / 14 * TAU
			local open = rnd(3, 10)
			add({
				vel = { rnd(20, 40), math.cos(a) * open + 5, math.sin(a) * open }, gravity = 34,
				from = rnd(0.6, 1.1), life = rnd(0.35, 0.6), color = PESTA[i % #PESTA + 1],
			})
		end
		for i = 1, 5 do
			add({
				vel = { rnd(3, 9), rnd(1.5, 4), rnd(-3, 3) }, from = 0.8, to = rnd(2, 3), life = rnd(0.5, 0.8),
				color = ASAP, fade = 0.45, delay = 0.04,
			})
		end
		return list
	end,
	kena = function()
		local list, add = maker()
		add({ from = 1.6, to = 5.5, life = 0.16, color = KREM, fade = 0.15 })
		add({ from = 1, to = 9, life = 0.3, color = EMAS, shape = "gelang", fade = 0.5 })
		spray(add, 14, 17, 19, PESTA, 1, 0.7, 40)
		spray(add, 8, 8, 27, { EMAS, KREM, MERAH_MUDA }, 0.7, 0.85, 40, 0.06) -- semburan kedua ke atas
		spray(add, 6, 10, 14, { TOSKA, KREM }, 0.65, 0.6, 42) -- cipratan air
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
	tiup = function()
		local list, add = maker()
		for i = 0, 3 do
			add({ from = 2.5, to = 9 + i, vel = { 14, 0, 0 }, life = 0.5, color = if i % 2 == 0 then EMAS else KREM, shape = "cincin", fade = 0.5, delay = i * 0.12 })
		end
		spray(add, 10, 10, 14, PESTA, 0.9, 0.7, 30)
		return list
	end,
	-- satu potong gelombang suara yang menyapu jalur
	sapu = function()
		local list, add = maker()
		add({ from = 3.5, to = 9, life = 0.45, color = ({ EMAS, KORAL, TOSKA })[math.random(1, 3)], shape = "cincin", fade = 0.35 })
		for i = 1, 5 do
			add({
				vel = { rnd(4, 14), rnd(6, 18), rnd(-9, 9) }, gravity = 36, from = rnd(0.6, 1.1), life = rnd(0.4, 0.7),
				color = if i % 2 == 0 then TOSKA else KREM,
			})
		end
		add({ pos = { 0, -1.5, 0 }, vel = { 3, 2, rnd(-3, 3) }, from = 1.5, to = 3.5, life = 0.6, color = ASAP, fade = 0.7 })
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
Efek.NAMES = { "moncong", "kena", "bara", "mati", "hancur", "ledak", "ranjau", "serpih", "tiup", "sapu" }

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

-- lintasan mutiara: hampir lurus dengan sedikit lengkungan
function Efek.flight(distance: number): number
	return math.clamp(distance / 95, 0.08, 0.55)
end
function Efek.arc(k: number, distance: number): number
	return 4 * k * (1 - k) * math.min(distance * 0.05, 2.2)
end

-- ekor peluru: satu butir tiap jarak ini
Efek.TRAIL_GAP = 1.1
Efek.TRAIL = {
	pos = { 0, 0, 0 }, vel = { 0, 0, 0 }, gravity = 0, from = 1.25, to = 0, life = 0.42, delay = 0, shape = "bola", fade = 0.1,
}

return Efek
