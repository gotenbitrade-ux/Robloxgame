-- Semua angka keseimbangan game ada di sini. Aman untuk diubah-ubah.
-- Jarak dan kecepatan memakai satuan "petak".
local Config = {}

Config.MAP = "Teras" -- nama peta di Peta.luau: "Teras" atau "Dermaga"
Config.LANES = 5
Config.COLS = 9
Config.CORE_HP = 100
Config.START_BARA = 200
Config.DRIP = { amount = 25, every = 7 } -- Bara gratis untuk semua pemain
Config.FIRST_PREP = 20
Config.PREP = 10
Config.SPAWN_X = 10.6
Config.GOAL_X = 0.4
Config.MAX_LEVEL = 3
Config.LEVEL_BONUS = 0.6 -- tiap level menambah 60% kekuatan
Config.EXTRA_PLAYER_HP = 0.5 -- musuh lebih tebal per pemain tambahan
Config.SELL_RATE = 0.5

Config.UNIT_ORDER = { "Tungku", "Meriam", "Landak", "Jangkar", "Genderang", "KembangApi" }
Config.UNITS = {
	Tungku = { name = "Lentera", cost = 50, hp = 80, info = "Menghasilkan Bara", income = 25, every = 9 },
	Meriam = { name = "Kepiting Meriam", cost = 100, hp = 110, info = "Menembak lurus", damage = 22, every = 1.4 },
	Genderang = {
		name = "Genderang", cost = 125, hp = 160, info = "Memukul & melambatkan 3 jalur",
		damage = 16, every = 1.8, radius = 1.7, slow = 1.5,
	},
	Landak = {
		name = "Landak Laut", cost = 25, hp = 60, info = "Ranjau, siap setelah 10 detik",
		damage = 600, fuse = 10, trigger = 0.7, radius = 1.1, once = true,
	},
	Jangkar = { name = "Batu Kantuk", cost = 60, hp = 800, info = "Penghalang kuat" },
	KembangApi = {
		name = "Buntal Petasan", cost = 150, hp = 200, info = "Meledak sekali, area luas", once = true,
		damage = 450, fuse = 0.9, radius = 1.8,
	},
}

-- Terompet Kabut: satu per jalur, sekali pakai, meniup otomatis saat musuh sampai di ujung jalur
Config.HORN = { speed = 9, damage = 1500 }

Config.ENEMIES = {
	Ubur = { name = "Monster Rumput Laut", hp = 120, speed = 0.3, attack = 18, core = 10, reward = 8 },
	Kepiting = { name = "Kepiting Karat", hp = 380, speed = 0.2, attack = 30, core = 20, reward = 18 },
	-- Belut pindah ke jalur sebelah satu kali di tengah jalan
	Belut = { name = "Belut Kilat", hp = 95, speed = 0.62, attack = 14, core = 10, reward = 10, switchAt = 6 },
	-- Gurita memanggil Ubur di jalur sebelah
	Gurita = { name = "Gurita Kelam", hp = 2600, speed = 0.13, attack = 70, core = 60, reward = 120, summonEvery = 9 },
}

-- gap = jeda antar kemunculan (detik)
Config.WAVES = {
	{ gap = 5.0, Ubur = 4 },
	{ gap = 4.0, Ubur = 7 },
	{ gap = 3.5, Ubur = 8, Belut = 3 },
	{ gap = 3.0, Ubur = 9, Kepiting = 4 },
	{ gap = 2.5, Ubur = 11, Belut = 7, Kepiting = 5 },
	{ gap = 2.0, Ubur = 13, Belut = 8, Kepiting = 10 },
	{ gap = 1.6, Ubur = 18, Belut = 12, Kepiting = 14 },
	{ gap = 1.3, Ubur = 22, Belut = 15, Kepiting = 20 },
	{ gap = 1.1, Ubur = 28, Belut = 20, Kepiting = 27 },
	{ gap = 1.0, Ubur = 30, Belut = 22, Kepiting = 30, Gurita = 3 },
}

return Config
