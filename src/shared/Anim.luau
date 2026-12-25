-- Gerakan karakter sebagai fungsi waktu, tanpa API Roblox.
-- Hasil: tabel sendi -> { x, y, z, rx, ry, rz, skala }. Sendi "akar" menggerakkan seluruh badan.
local Anim = {}

export type Pose = { [string]: { number } }
export type Clip = { length: number, loop: boolean, pose: (number) -> Pose }

local TAU = math.pi * 2
local sin, cos, clamp = math.sin, math.cos, math.clamp

local function smooth(t: number, a: number, b: number): number
	local k = clamp((t - a) / (b - a), 0, 1)
	return k * k * (3 - 2 * k)
end
-- naik dari a ke b lalu turun sampai c
local function pulse(t: number, a: number, b: number, c: number): number
	return smooth(t, a, b) * (1 - smooth(t, b, c))
end
-- jatuh dari atas lalu memantul sekali
local function drop(t: number): number
	if t < 0.25 then
		return 7 * (1 - (t / 0.25) ^ 2)
	end
	local k = clamp((t - 0.25) / 0.25, 0, 1)
	return 4 * k * (1 - k) * 0.7
end

local function lanternIdle(t: number): Pose
	local w = t * TAU / 2.4
	local blink = if t > 1.9 and t < 2.05 then 0.15 else 1
	return {
		badan = { 0, sin(w) * 0.12, 0, 0, 0, sin(w) * 0.03 },
		cincin = { 0, 0, 0, 0, 0, sin(w + 1) * 0.22 },
		cahaya = { 0, sin(w * 2) * 0.08, 0, 0, 0, 0, 1 + sin(w * 2) * 0.07 },
		mata = { 0, 0, 0, 0, 0, 0, blink },
	}
end

local function lanternMake(t: number): Pose
	local squat, jump = pulse(t, 0, 0.2, 0.34), pulse(t, 0.26, 0.45, 0.68)
	local y = jump * 1.5
	local pose: Pose = {
		akar = { 0, y, 0, 0, 0, 0 },
		badan = { 0, -squat * 0.6, 0, 0, sin(clamp((t - 0.26) / 0.42, 0, 1) * TAU) * 0.18, 0 },
		cincin = { 0, 0, 0, 0, 0, squat * 0.5 - jump * 0.9 },
		cahaya = { 0, 0, 0, 0, 0, 0, 1 - squat * 0.25 + jump * 0.6 },
	}
	for i = 1, 4 do
		local a = (i - 0.5) * math.pi / 2
		pose["kaki" .. i] = { 0, 0, 0, sin(a) * jump * 0.5, 0, -cos(a) * jump * 0.5 }
	end
	return pose
end

local function crabIdle(t: number): Pose
	local w = t * TAU / 2
	local pose: Pose = {
		badan = { 0, sin(w) * 0.1, 0, 0, 0, 0 },
		cangkang = { 0, 0, 0, sin(w) * 0.03, 0, sin(w + 0.6) * 0.03 },
		mata = { 0, 0, 0, 0, sin(w) * 0.15, sin(w * 2) * 0.08 },
	}
	for i = 1, 2 do
		local s = if i == 1 then -1 else 1
		pose["capit" .. i] = { 0, 0, 0, 0, sin(w + i) * 0.1, 0.06 + sin(w + i * 2) * 0.08 }
		pose["jari" .. i] = { 0, 0, 0, 0, s * math.max(sin(w * 2 + i), 0) * 0.35, 0 }
	end
	return pose
end

local function crabShoot(t: number): Pose
	-- tembakan keluar tepat di awal, jadi hentakan langsung penuh lalu kembali
	local kick = smooth(t, 0, 0.05) * (1 - smooth(t, 0.08, 0.5))
	local pose: Pose = {
		akar = { -kick * 0.5, 0, 0, 0, 0, 0 },
		badan = { 0, -kick * 0.35, 0, 0, 0, kick * 0.1 },
		cangkang = { 0, 0, 0, 0, 0, kick * 0.16 },
		laras = { -kick * 0.85, -kick * 0.25, 0, 0, 0, kick * 0.12 },
		mata = { 0, 0, 0, 0, 0, kick * 0.6 },
	}
	for i = 1, 2 do
		local s = if i == 1 then -1 else 1
		pose["capit" .. i] = { 0, 0, 0, 0, -s * kick * 0.3, kick * 0.55 }
	end
	for i = 1, 6 do
		pose["kaki" .. i] = { kick * 0.3, 0, 0, (if i <= 3 then 1 else -1) * kick * 0.14, 0, 0 }
	end
	return pose
end

-- ujung rambut rumput laut berayun bergantian; k = seberapa terbuka
local function hair(pose: Pose, w: number, k: number)
	for i = 1, 7 do
		local a = 0.8 + (i - 1) * (TAU - 1.6) / 6
		local out = k + sin(w * 2 - i * 0.9) * 0.13
		pose["rambut" .. i] = { 0, 0, 0, -sin(a) * out, 0, cos(a) * out }
	end
end

local function walk(t: number): Pose
	local w = t * TAU / 1.6
	local pose: Pose = {
		akar = { 0, math.abs(cos(w)) * 0.22, 0, sin(w) * 0.07, 0, 0 },
		badan = { 0, 0, 0, 0, sin(w) * 0.1, -0.06 },
		kepala = { 0, 0, 0, -sin(w) * 0.08, -sin(w) * 0.1, 0.08 + sin(w * 2) * 0.05 },
		helai = { 0, 0, 0, sin(w - 0.8) * 0.09, 0, sin(w * 2 - 0.8) * 0.07 },
	}
	for i = 1, 2 do
		local s = if i == 1 then 1 else -1
		pose["kaki" .. i] = { 0, math.max(cos(w) * s, 0) * 0.35, 0, 0, 0, sin(w) * s * 0.5 }
		pose["lengan" .. i] = { 0, 0, 0, 0, 0, -sin(w) * s * 0.4 }
		pose["tangan" .. i] = { 0, 0, 0, 0, 0, 0.15 + math.max(-sin(w) * s, 0) * 0.35 }
	end
	hair(pose, w, 0.1)
	return pose
end

local function hit(t: number): Pose
	-- angkat kedua tangan, lalu hantam
	local up = pulse(t, 0, 0.42, 0.58)
	local down = pulse(t, 0.46, 0.6, 0.95)
	local pose: Pose = {
		akar = { down * 0.5, 0, 0, 0, 0, 0 },
		badan = { 0, 0, 0, 0, 0, up * 0.2 - down * 0.32 },
		kepala = { 0, 0, 0, 0, 0, up * 0.12 + down * 0.2 },
		helai = { 0, 0, 0, 0, 0, -up * 0.18 + down * 0.3 },
	}
	for i = 1, 2 do
		pose["lengan" .. i] = { 0, 0, 0, 0, 0, up * 2.3 + down * 0.7 }
		pose["tangan" .. i] = { 0, 0, 0, 0, 0, up * 0.5 + down * 0.3 }
	end
	hair(pose, t * TAU, 0.1 + up * 0.15 + down * 0.5)
	return pose
end

local function rise(t: number): Pose
	local pose = walk(t)
	local k = smooth(t, 0, 0.75)
	pose.akar = { 0, (k - 1) * 6, 0, 0, 0, (1 - k) * -0.4 }
	return pose
end

local function die(t: number): Pose
	local back, sink = smooth(t, 0, 0.45), smooth(t, 0.4, 0.95)
	local pose: Pose = {
		akar = { -back * 0.8, back * 0.6 - sink * 5, 0, 0, 0, back * 1.35 },
		kepala = { 0, 0, 0, 0, 0, back * 0.4 },
		helai = { 0, 0, 0, 0, 0, -back * 0.5 },
	}
	for i = 1, 2 do
		local s = if i == 1 then -1 else 1
		pose["lengan" .. i] = { 0, 0, 0, -s * back * 0.7, 0, back * 1.5 }
		pose["kaki" .. i] = { 0, 0, 0, 0, 0, back * (0.4 + 0.3 * i) }
	end
	hair(pose, 0, 0.1 + back * 0.6)
	return pose
end

local function landing(idle: (number) -> Pose): (number) -> Pose
	return function(t)
		local pose = idle(0)
		pose.akar = { 0, drop(t), 0, 0, 0, 0 }
		return pose
	end
end

---------------------------------------------------------------- landak laut
local BURIED = -1.9
local function mineSleep(t: number): Pose
	local w = t * TAU / 2
	return {
		badan = { 0, BURIED + sin(w) * 0.1, 0, sin(w) * 0.03, 0, 0 },
		ujung = { 0, 0, 0, 0, 0, 0, 0.35 },
		mata = { 0, 0, 0, 0, 0, 0, 0.3 },
	}
end
local function minePlace(t: number): Pose
	local pose = mineSleep(0)
	local dig = smooth(t, 0.25, 0.7)
	pose.badan = { 0, drop(t) + BURIED * dig, 0, 0, sin(t * 40) * 0.35 * pulse(t, 0.22, 0.35, 0.7), 0 }
	return pose
end
local function mineWake(t: number): Pose
	local up = smooth(t, 0.05, 0.3)
	return {
		badan = { 0, BURIED * (1 - up) + pulse(t, 0.15, 0.3, 0.5) * 0.9, 0, 0, sin(t * 45) * 0.25 * (1 - up), 0 },
		duri = { 0, 0, 0, 0, 0, 0, 1 + pulse(t, 0.15, 0.32, 0.5) * 0.2 },
		ujung = { 0, 0, 0, 0, 0, 0, 0.35 + up * 0.65 },
		mata = { 0, 0, 0, 0, 0, 0, 0.3 + up * 0.7 },
	}
end
local function mineReady(t: number): Pose
	local w = t * TAU / 1.2
	return {
		badan = { 0, sin(w) * 0.08, 0, 0, sin(w) * 0.12, 0 },
		duri = { 0, 0, 0, 0, 0, 0, 1 + sin(w * 2) * 0.03 },
		ujung = { 0, 0, 0, 0, 0, 0, 1.15 + sin(w) * 0.45 },
		mata = { 0, 0, 0, 0, 0, 0, 1 },
	}
end
local function minePop(t: number): Pose
	local squat, leap = pulse(t, 0, 0.08, 0.14), smooth(t, 0.1, 0.3)
	return {
		badan = { 0, -squat * 0.7 + leap * 2.4, 0, 0, leap * 3, 0 },
		duri = { 0, 0, 0, 0, 0, 0, 1 - squat * 0.15 + leap * 0.5 },
		ujung = { 0, 0, 0, 0, 0, 0, 1 + leap * 1.4 },
		mata = { 0, 0, 0, 0, 0, 0, 1 + leap * 0.2 },
	}
end

---------------------------------------------------------------- batu kantuk
-- lid: 0 = setengah menutup, 0.6 = terbelalak, -0.5 = terpejam
local function rock(lid: number, crack: number, lean: number, nod: number): Pose
	return {
		badan = { 0, 0, 0, 0, 0, lean },
		kepala = { 0, 0, 0, 0, 0, nod },
		kelopak = { 0, lid, 0, 0, 0, 0 },
		dagu = { 0, 0, 0, 0, 0, -nod * 0.6 },
		retak = { 0, 0, 0, 0, 0, 0, crack },
	}
end
local function rockIdle(t: number): Pose
	local w = t * TAU / 4
	-- terkantuk pelan, lalu tersentak bangun
	local doze = smooth(t, 0.8, 2.6) * (1 - smooth(t, 2.7, 2.95))
	local pose = rock(-doze * 0.5 + pulse(t, 2.7, 3, 3.6) * 0.3, 0.01, 0, -doze * 0.13 + sin(w) * 0.015)
	return pose
end
local function rockTired(t: number): Pose
	local w = t * TAU / 1.4
	local pose = rock(0.6, 1, sin(w) * 0.04, sin(w * 2 + 1) * 0.05)
	pose.badan[3] = sin(w * 7) * 0.05
	return pose
end
local function rockHit(crack: number): (number) -> Pose
	return function(t)
		local k = pulse(t, 0, 0.06, 0.34)
		local pose = rock(0.6 * pulse(t, 0, 0.05, 0.35), crack, k * 0.13, k * 0.1)
		pose.akar = { -k * 0.35, 0, sin(t * 70) * 0.09 * k, 0, 0, 0 }
		return pose
	end
end
local function rockDrop(t: number): Pose
	local pose = rock(pulse(t, 0, 0.1, 0.8) * 0.6, 0.01, 0, 0)
	local fall = if t < 0.25 then 7 * (1 - (t / 0.25) ^ 2) else 0 -- berat, tidak memantul
	pose.akar = { 0, fall, sin(t * 60) * 0.1 * pulse(t, 0.24, 0.28, 0.6), 0, 0, 0 }
	return pose
end

---------------------------------------------------------------- buntal petasan
local function puff(size: number, spikes: number, flap: number, wave: number): Pose
	return {
		badan = { 0, 2.1 * (size - 1), 0, 0, 0, 0, size },
		duri = { 0, 0, 0, 0, 0, 0, spikes },
		sirip1 = { 0, 0, 0, flap, 0, 0 },
		sirip2 = { 0, 0, 0, -flap, 0, 0 },
		ekor = { 0, 0, 0, 0, wave, 0 },
		sumbu = { 0, 0, 0, 0, 0, wave * 0.3 },
		api = { 0, 0, 0, 0, 0, 0, 1 },
	}
end
local function puffIdle(t: number): Pose
	local w = t * TAU / 1.6
	local pose = puff(0.86 + sin(w) * 0.03, 0.86, sin(w * 2) * 0.35, sin(w * 2 + 1) * 0.35)
	pose.akar = { 0, 0.25 + sin(w) * 0.2, 0, 0, 0, 0 }
	pose.api[7] = 1 + sin(w * 5) * 0.3
	return pose
end
-- menghirup lalu mengembang makin cepat sampai meledak
local function puffBlow(t: number): Pose
	local k = smooth(t, 0.2, 0.88)
	local inhale = pulse(t, 0.05, 0.2, 0.32)
	local tremble = sin(t * t * 95) * k
	local pose = puff(0.86 - inhale * 0.14 + k * 0.72 + tremble * 0.05, 0.86 + k * 0.3, sin(t * 50) * 0.6 * (0.4 + k), sin(t * 45) * 0.4)
	pose.akar = { tremble * 0.12, 0.25 * (1 - k), tremble * 0.1, 0, 0, tremble * 0.05 }
	pose.api[7] = 1 + k * 0.35 + sin(t * 60) * 0.25
	return pose
end
local function puffPlace(t: number): Pose
	local pose = puffBlow(t)
	pose.akar[2] += if t < 0.2 then 6 * (1 - (t / 0.2) ^ 2) else 0
	return pose
end

---------------------------------------------------------------- terompet kabut
local function hornIdle(t: number): Pose
	local w = t * TAU / 3
	local blink = if t > 2.4 and t < 2.55 then 0.15 else 1
	return {
		corong = { 0, 0, 0, 0, sin(w) * 0.08, sin(w * 2) * 0.03, 1 },
		mata = { 0, 0, 0, 0, 0, 0, blink },
	}
end
local function hornBlow(t: number): Pose
	local suck, blow = pulse(t, 0, 0.1, 0.2), smooth(t, 0.12, 0.2) * (1 - smooth(t, 0.75, 1.1))
	local shake = sin(t * 80) * blow
	return {
		alas = { -blow * 0.25, 0, shake * 0.04, 0, 0, 0 },
		corong = { -suck * 0.4 - blow * 0.5, 0, shake * 0.07, 0, shake * 0.02, -suck * 0.12 + blow * 0.12, 1 - suck * 0.14 + blow * 0.24 },
		mata = { 0, 0, 0, 0, 0, 0, 1 + blow * 0.35 },
	}
end
-- sudah terpakai: merunduk tertidur
local function hornSpent(t: number): Pose
	local w = t * TAU / 3
	return {
		corong = { 0, 0, 0, 0, 0, -0.62 + sin(w) * 0.03, 0.9 + sin(w) * 0.015 },
		mata = { 0, 0, 0, 0, 0, 0, 0.35 },
	}
end

---------------------------------------------------------------- hantu pelaut
local function ghostFloat(t: number): Pose
	local w = t * TAU / 2.4
	return {
		akar = { 0, 0.55 + sin(w) * 0.28, 0, sin(w) * 0.05, 0, 0 },
		badan = { 0, 0, 0, 0, sin(w) * 0.07, -0.1, 1 },
		kepala = { 0, 0, 0, 0, -sin(w) * 0.1, 0.1 + sin(w * 2) * 0.05 },
		ekor = { 0, 0, 0, 0, sin(w - 0.6) * 0.25, sin(w * 2) * 0.08 },
		ekor2 = { 0, 0, 0, 0, sin(w - 1.4) * 0.45, sin(w * 2 - 0.8) * 0.16 },
		lengan1 = { 0, 0, 0, 0, 0, 0.35 + sin(w) * 0.14 },
		tangan1 = { 0, 0, 0, 0, 0, 0.2 + sin(w * 2) * 0.12 },
		lengan2 = { 0, 0, 0, 0, 0, 0.12 - sin(w) * 0.08 },
		jangkar = { 0, 0, 0, sin(w - 0.5) * 0.12, 0, sin(w * 2 - 0.5) * 0.14 },
	}
end
-- mengayun jangkar dari belakang ke atas, lalu menghantam
local function ghostHit(t: number): Pose
	local up, down = pulse(t, 0, 0.5, 0.66), pulse(t, 0.54, 0.7, 1.08)
	local pose = ghostFloat(0)
	pose.akar = { down * 0.7 - up * 0.3, 0.55 + up * 0.35 - down * 0.2, 0, 0, 0, 0 }
	pose.badan = { 0, 0, 0, 0, up * 0.35 - down * 0.35, -0.1 + up * 0.22 - down * 0.32, 1 }
	pose.kepala = { 0, 0, 0, 0, -up * 0.25 + down * 0.25, 0.1 + up * 0.1 + down * 0.2 }
	pose.lengan2 = { 0, 0, 0, 0, 0, 0.12 + up * 2.5 + down * 0.75 }
	pose.tangan2 = { 0, 0, 0, 0, 0, up * 0.5 + down * 0.3 }
	pose.jangkar[6] += up * 0.7 - down * 0.5
	return pose
end
local function ghostRise(t: number): Pose
	local k = smooth(t, 0, 0.85)
	local pose = ghostFloat(t)
	pose.akar[2] -= (1 - k) * 5
	pose.akar[5] = (1 - k) * 3
	pose.badan[7] = 0.35 + k * 0.65
	return pose
end
-- tersentak, lalu tersedot ke atas seperti asap
local function ghostDie(t: number): Pose
	local jolt, gone = pulse(t, 0, 0.12, 0.35), smooth(t, 0.2, 0.95)
	local pose = ghostFloat(0)
	pose.akar = { -jolt * 0.8, 0.55 + gone * 5, 0, 0, gone * 5, jolt * 0.4 }
	pose.badan = { 0, 0, 0, 0, 0, 0.3 * jolt, 1 - gone * 0.95 }
	pose.lengan1[6] += 1.6 * smooth(t, 0, 0.25)
	pose.lengan2[6] += 1.6 * smooth(t, 0, 0.25)
	return pose
end

---------------------------------------------------------------- ubur listrik
local TENTACLES = { -0.5, 0.5, -1.55, 1.55, -2.6, 2.6 }
-- lift[i] = seberapa tinggi tentakel terangkat ke luar
local function jelly(w: number, lift: (number) -> number): Pose
	local breathe = sin(w)
	local pose: Pose = {
		badan = { 0, breathe * 0.12, 0, 0, 0, 0 },
		kubah = { 0, breathe * 0.08, 0, 0, 0, 0, 1 + breathe * 0.035 },
		alis = { 0, 0, 0, 0, 0, 0 },
	}
	for i, a in TENTACLES do
		local k = lift(i) + sin(w - i * 0.8) * 0.13
		pose["tentakel" .. i] = { 0, 0, 0, -sin(a) * k, 0, cos(a) * k }
	end
	return pose
end
local function jellyIdle(t: number): Pose
	return jelly(t * TAU / 2.6, function()
		return 0.1
	end)
end
local function jellyZap(t: number): Pose
	-- sambaran keluar tepat di awal: dua tentakel depan melecut ke atas
	local whip = smooth(t, 0, 0.07) * (1 - smooth(t, 0.3, 0.7))
	local pose = jelly(t * TAU / 2.6, function(i)
		return 0.1 + whip * (if i <= 2 then 1.75 else 0.45)
	end)
	local shake = sin(t * 90) * whip
	pose.badan[1], pose.badan[2] = -whip * 0.3, pose.badan[2] - whip * 0.25
	pose.kubah = { 0, whip * 0.15, shake * 0.05, 0, shake * 0.03, -whip * 0.12, 1 + whip * 0.1 }
	pose.alis = { 0, -whip * 0.12, 0, 0, 0, 0 }
	return pose
end

Anim.CLIPS = {
	Hantu = {
		diam = { length = 2.4, loop = true, pose = ghostFloat },
		serang = { length = 1.2, loop = true, pose = ghostHit },
		muncul = { length = 0.95, loop = false, pose = ghostRise },
		mati = { length = 0.95, loop = false, pose = ghostDie },
	},
	Setrum = {
		diam = { length = 2.6, loop = true, pose = jellyIdle },
		aksi = { length = 0.75, loop = false, pose = jellyZap },
		muncul = { length = 0.5, loop = false, pose = landing(jellyIdle) },
	},
	Landak = {
		diam = { length = 2, loop = true, pose = mineSleep },
		siap = { length = 1.2, loop = true, pose = mineReady },
		bangun = { length = 0.5, loop = false, pose = mineWake },
		aksi = { length = 0.3, loop = false, pose = minePop },
		muncul = { length = 0.75, loop = false, pose = minePlace },
	},
	Jangkar = {
		diam = { length = 4, loop = true, pose = rockIdle },
		lelah = { length = 1.4, loop = true, pose = rockTired },
		kena = { length = 0.36, loop = false, pose = rockHit(0.01) },
		kenaLelah = { length = 0.36, loop = false, pose = rockHit(1) },
		aksi = { length = 0.36, loop = false, pose = rockHit(0.01) },
		muncul = { length = 0.8, loop = false, pose = rockDrop },
	},
	KembangApi = {
		diam = { length = 1.6, loop = true, pose = puffIdle },
		aksi = { length = 0.9, loop = false, pose = puffBlow },
		-- sumbunya langsung menyala begitu dipasang, jadi muncul = mengembang
		muncul = { length = 1.2, loop = false, pose = puffPlace },
	},
	Terompet = {
		diam = { length = 3, loop = true, pose = hornIdle },
		habis = { length = 3, loop = true, pose = hornSpent },
		aksi = { length = 1.1, loop = false, pose = hornBlow },
		muncul = { length = 0.5, loop = false, pose = landing(hornIdle) },
	},
	Tungku = {
		diam = { length = 2.4, loop = true, pose = lanternIdle },
		aksi = { length = 0.75, loop = false, pose = lanternMake },
		muncul = { length = 0.5, loop = false, pose = landing(lanternIdle) },
	},
	Meriam = {
		diam = { length = 2, loop = true, pose = crabIdle },
		aksi = { length = 0.5, loop = false, pose = crabShoot },
		muncul = { length = 0.5, loop = false, pose = landing(crabIdle) },
	},
	Ubur = {
		diam = { length = 1.6, loop = true, pose = walk },
		serang = { length = 1, loop = true, pose = hit },
		muncul = { length = 0.8, loop = false, pose = rise },
		mati = { length = 0.95, loop = false, pose = die },
	},
} :: { [string]: { [string]: Clip } }

local BLEND = 0.12

export type Player = { kind: string, base: string, clip: string, time: number, from: Pose?, fade: number, last: Pose }

function Anim.new(kind: string, clip: string?): Player
	return { kind = kind, base = "diam", clip = clip or "muncul", time = 0, from = nil, fade = 0, last = {} }
end

function Anim.play(p: Player, clip: string)
	p.from, p.fade = p.last, BLEND
	p.clip, p.time = clip, 0
end

-- gerakan berulang yang dipakai saat tidak ada aksi sekali jalan
function Anim.setBase(p: Player, base: string)
	if p.base ~= base then
		p.base = base
		if Anim.CLIPS[p.kind][p.clip].loop then
			Anim.play(p, base)
		end
	end
end

-- sesuaikan gerakan penjaga dengan keadaannya: hp dalam persen, armed = ranjau siap, hurt = baru saja digigit
function Anim.syncUnit(p: Player, hp: number, armed: boolean, hurt: boolean)
	local clips = Anim.CLIPS[p.kind]
	if p.kind == "Landak" and armed and p.base ~= "siap" then
		p.base = "siap"
		Anim.play(p, "bangun")
	elseif clips.lelah then
		Anim.setBase(p, if hp <= 50 then "lelah" else "diam")
		if hurt and clips[p.clip].loop then
			Anim.play(p, if hp <= 50 then "kenaLelah" else "kena")
		end
	end
end

function Anim.step(p: Player, dt: number): Pose
	local clip = Anim.CLIPS[p.kind][p.clip]
	p.time += dt
	if p.time >= clip.length then
		if clip.loop then
			p.time %= clip.length
		elseif p.clip == "mati" then
			p.time = clip.length
		else
			Anim.play(p, p.base)
			clip = Anim.CLIPS[p.kind][p.clip]
		end
	end
	local pose = clip.pose(p.time)
	local from = p.from
	if from then
		p.fade -= dt
		if p.fade <= 0 then
			p.from = nil
		else
			local k = p.fade / BLEND
			local mixed: Pose = {}
			for _, source in { from, pose } do
				for name in source do
					if not mixed[name] then
						local a, b, out = from[name], pose[name], {}
						for i = 1, 7 do
							local rest = if i == 7 then 1 else 0
							out[i] = (if a then a[i] or rest else rest) * k + (if b then b[i] or rest else rest) * (1 - k)
						end
						mixed[name] = out
					end
				end
			end
			pose = mixed
		end
	end
	p.last = pose
	return pose
end

return Anim
