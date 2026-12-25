-- Semua angka keseimbangan game ada di sini. Aman untuk diubah-ubah.
-- Jarak dan kecepatan memakai satuan "petak".
local Config = {}

Config.MAP = "Teras" -- peta pertama; daftar lengkap di Peta.ORDER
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
-- nyawa musuh per peta, dari yang termudah; peta yang tidak tertulis = 1
Config.MAP_HP = { Teras = 1, Kapal = 1.3, Gua = 1.6, Kota = 2, Beku = 2.2, Dermaga = 2.5 }

Config.UNIT_ORDER = { "Tungku", "Meriam", "Landak", "Jangkar", "Genderang", "KembangApi", "Cumi", "KudaLaut", "Kerang", "Setrum", "Sungut", "Duri", "Penyu", "Obor", "Magnet", "Teritip", "Mutiara" }
Config.UNITS = {
	Tungku = { name = "Lentera", cost = 50, hp = 80, info = "Menghasilkan Bara", income = 25, every = 9 },
	Meriam = { name = "Kepiting Meriam", cost = 100, hp = 110, info = "Menembak lurus sejauh 4 petak", damage = 22, every = 1.4, range = 4 },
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
	-- hadiah menang di Teras Karang
	Cumi = {
		name = "Cumi Beku", cost = 125, hp = 110, info = "Memperlambat musuh, 4 petak", unlock = "Teras",
		damage = 14, every = 1.5, range = 4, slow = 2.5,
	},
	KudaLaut = {
		name = "Kuda Laut Kembar", cost = 200, hp = 140, info = "Menembak dua kali, 4 petak", unlock = "Teras",
		damage = 21, every = 1.4, range = 4, shots = 2, gap = 0.22,
	},
	-- hadiah menang di Kapal Karam. Kerang menelan musuh apa pun kecuali bos, lalu lama mengunyah
	Kerang = {
		name = "Kerang Pelahap", cost = 150, hp = 320, info = "Menelan satu musuh, lalu mengunyah", unlock = "Kapal",
		damage = 300, chew = 16, range = 1,
	},
	-- sambarannya melompat ke musuh lain di dekat sasaran
	Setrum = {
		name = "Ubur Listrik", cost = 175, hp = 110, info = "Sambaran melompat ke 3 musuh", unlock = "Kapal",
		damage = 30, every = 1.7, range = 3, jumps = 2, jump = 2.2, fade = 0.75,
	},
	-- hadiah menang di Gua Kristal. Musuh yang tersinari menerima luka lebih besar, dan Hantu tidak bisa menembus batu
	Sungut = {
		name = "Ikan Sungut", cost = 75, hp = 160, info = "Musuh tersinari +30% luka", unlock = "Gua",
		light = 1.6, weaken = 0.3,
	},
	-- terinjak musuh tanpa menahannya; hanya bos yang bisa menghancurkannya
	Duri = {
		name = "Karang Duri", cost = 100, hp = 300, info = "Melukai yang menginjaknya", unlock = "Gua",
		damage = 20, every = 0.9, radius = 0.6, ground = true, crush = 250,
	},
	-- hadiah menang di Kota Tenggelam. Batu Penyu jatuh setelah `flight` detik dan mengenai semua musuh di dekatnya
	Penyu = {
		name = "Penyu Ketapel", cost = 175, hp = 320, info = "Melontar batu sampai 6 petak", unlock = "Kota",
		damage = 45, every = 3, range = 6, near = 1.5, flight = 0.85, radius = 0.9,
	},
	Obor = {
		name = "Lobster Obor", cost = 125, hp = 200, info = "Membakar satu jalur, sekali pakai", unlock = "Kota", once = true,
		damage = 420, fuse = 0.9,
	},
	-- hadiah menang di Teluk Beku. Besi yang dicabut mengurangi nyawa dan serangan musuh
	Magnet = {
		name = "Siput Magnet", cost = 125, hp = 200, info = "Mencabut besi Kepiting dan Hantu", unlock = "Beku",
		every = 7, reach = 3.5, strip = 0.45, dull = 0.4,
	},
	-- satu peluru untuk tiap jalur, sampai dua jalur ke atas dan ke bawah
	Teritip = {
		name = "Teritip Lima Moncong", cost = 250, hp = 200, info = "Menembak 5 jalur, 3 petak", unlock = "Beku",
		damage = 17, every = 1.5, range = 3, spread = 2,
	},
	-- satu-satunya yang dipasang di petak berisi penjaga; musuh harus memecahkannya dulu
	Mutiara = {
		name = "Kubah Mutiara", cost = 100, hp = 650, info = "Dipasang di atas penjaga lain", unlock = "Beku", shell = true,
	},
}

-- Terompet Kabut: satu per jalur, sekali pakai, meniup otomatis saat musuh sampai di ujung jalur
Config.HORN = { speed = 9, damage = 1500 }

Config.ENEMIES = {
	Ubur = { name = "Monster Rumput Laut", hp = 120, speed = 0.3, attack = 18, core = 10, reward = 8 },
	Kepiting = { name = "Kepiting Karat", hp = 380, speed = 0.2, attack = 30, core = 20, reward = 18, metal = true },
	-- Belut pindah ke jalur sebelah satu kali di tengah jalan
	Belut = { name = "Belut Kilat", hp = 95, speed = 0.62, attack = 14, core = 10, reward = 10, switchAt = 6 },
	-- Gurita memanggil Ubur di jalur sebelah
	Gurita = { name = "Gurita Kelam", hp = 2600, speed = 0.13, attack = 70, core = 60, reward = 120, summonEvery = 9, boss = true },
	-- Hantu melayang menembus Batu Kantuk; penjaga lain tetap menahannya
	Hantu = { name = "Hantu Pelaut", hp = 240, speed = 0.26, attack = 26, core = 15, reward = 16, phases = "Jangkar", metal = true },
}

-- musuh khas peta, ditambahkan ke tiap gelombang
Config.MAP_FOES = {
	Kapal = { Hantu = { 1, 4, 7 } },
} :: { [string]: { [string]: { number } } }

-- menang = 1 bintang, mercusuar tidak terluka = 2, dan bila Terompet Kabut yang terpakai paling banyak sekian = 3
Config.STAR_HORNS = 1

-- Satu sesi = tiga gelombang (sekitar 4 menit): pemanasan, campuran, lalu puncak dengan bos.
-- Jumlah gelombang mengikuti panjang daftar ini. gap = jeda antar kemunculan (detik)
Config.WAVES = {
	{ gap = 4.5, Ubur = 7 },
	{ gap = 3.0, Ubur = 12, Belut = 5, Kepiting = 4 },
	{ gap = 2.0, Ubur = 18, Belut = 10, Kepiting = 10, Gurita = 1 },
}

return Config
