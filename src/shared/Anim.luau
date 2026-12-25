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

---------------------------------------------------------------- kepiting karat
local function rustWalk(t: number): Pose
	local w = t * TAU / 1.8
	local pose: Pose = {
		akar = { 0, math.abs(sin(w)) * 0.12, 0, sin(w) * 0.035, 0, 0 },
		badan = { 0, 0, 0, 0, sin(w) * 0.05, sin(w * 2) * 0.02 },
		mata = { 0, sin(w * 2) * 0.05, 0, 0, sin(w) * 0.1, 0 },
	}
	for i = 1, 2 do
		local s = if i == 1 then -1 else 1
		pose["capit" .. i] = { 0, 0, 0, 0, sin(w + i) * 0.08, 0.05 + sin(w + i * 2) * 0.07 }
		pose["jari" .. i] = { 0, 0, 0, 0, 0, -0.1 - math.max(sin(w * 2 + i * s), 0) * 0.18 }
	end
	for i = 1, 6 do -- kaki berselang-seling
		local s = if i <= 3 then -1 else 1
		local k = w * 2 + i * math.pi
		pose["kaki" .. i] = { sin(k) * 0.3, math.max(cos(k), 0) * 0.4, 0, -s * math.max(cos(k), 0) * 0.12, 0, 0 }
	end
	return pose
end
-- kedua capit menghantam bergantian sambil menjepit
local function rustHit(t: number): Pose
	local pose = rustWalk(0)
	for i = 1, 2 do
		local o = (i - 1) * 0.65
		local up, down = pulse(t, o, o + 0.24, o + 0.36), pulse(t, o + 0.28, o + 0.38, o + 0.6)
		pose["capit" .. i] = { down * 0.5, up * 0.3, 0, 0, 0, 0.05 + up * 0.85 - down * 0.22 }
		pose["jari" .. i] = { 0, 0, 0, 0, 0, -0.1 - up * 0.75 + down * 0.15 }
		pose.badan[1] += down * 0.3
		pose.badan[5] += (if i == 1 then 1 else -1) * down * 0.12
		pose.badan[6] += up * 0.07 - down * 0.08
		pose.mata[2] += up * 0.12
	end
	return pose
end
local function sunk(idle: (number) -> Pose, depth: number): (number) -> Pose
	return function(t)
		local pose = idle(t)
		local k = smooth(t, 0, 0.75)
		local root = pose.akar or { 0, 0, 0, 0, 0, 0 }
		pose.akar = { root[1], root[2] - (1 - k) * depth, root[3], root[4], root[5], root[6] - (1 - k) * 0.3 }
		return pose
	end
end
-- terbalik, kaki mengejang, lalu tenggelam
local function rustDie(t: number): Pose
	local flip, sink = smooth(t, 0, 0.4), smooth(t, 0.55, 0.98)
	local pose = rustWalk(0)
	pose.akar = { 0, sin(flip * math.pi) * 2 + flip * 4.3 - sink * 6.5, 0, flip * math.pi, 0, 0 }
	for i = 1, 6 do
		pose["kaki" .. i] = { 0, 0, 0, sin(t * 40 + i) * 0.25 * flip, 0, 0 }
	end
	return pose
end

---------------------------------------------------------------- belut kilat
local function eel(w: number, k: number): Pose
	local pose: Pose = {
		akar = { 0, 0.1 + sin(w * 2) * 0.08, 0, 0, 0, 0 },
		kepala = { 0, 0, 0, sin(w) * 0.05, -sin(w + 0.5) * 0.16 * k, sin(w * 2) * 0.04 },
		rahang = { 0, 0, 0, 0, 0, -0.05 - (sin(w * 2) + 1) * 0.05 },
		sirip1 = { 0, 0, 0, 0.1 + sin(w * 2) * 0.25, sin(w) * 0.12, 0 },
		sirip2 = { 0, 0, 0, -0.1 - sin(w * 2) * 0.25, sin(w) * 0.12, 0 },
	}
	for i = 1, 5 do -- gelombang merambat dari kepala ke ekor
		pose["ruas" .. i] = { 0, 0, 0, 0, sin(w - i * 0.95) * (0.08 + i * 0.05) * k, 0 }
	end
	return pose
end
local function eelSwim(t: number): Pose
	return eel(t * TAU / 0.9, 1)
end
-- menarik kepala ke belakang, lalu menerkam
local function eelBite(t: number): Pose
	local back, snap = pulse(t, 0, 0.3, 0.42), pulse(t, 0.34, 0.44, 0.78)
	local pose = eel(t * TAU / 0.8, 0.45)
	pose.akar[1] += snap * 1.1 - back * 0.7
	pose.kepala[6] += back * 0.4 - snap * 0.12
	pose.rahang[6] -= back * 0.55 + smooth(t, 0.3, 0.38) * (1 - smooth(t, 0.4, 0.46)) * 0.3
	pose.ruas1[6] = back * 0.18 - snap * 0.12
	return pose
end
local function eelDie(t: number): Pose
	local roll, sink = smooth(t, 0, 0.35), smooth(t, 0.4, 0.95)
	local pose = eel(0, 1)
	pose.akar = { 0, sin(roll * math.pi) * 1.6 + roll * 1.6 - sink * 6, 0, roll * math.pi * 0.9, 0, 0 }
	pose.rahang[6] = -0.5 * roll
	for i = 2, 5 do
		pose["ruas" .. i][6] = -roll * 0.22
		pose["ruas" .. i][5] = sin(t * 46 + i) * 0.16 * (1 - sink)
	end
	return pose
end

---------------------------------------------------------------- gurita kelam
local ARMS = { 0.32, -0.32, 0.98, -0.98, 1.75, -1.75, 2.62, -2.62 }
-- arm(i) = angkat pangkal, tekuk ujung
local function kraken(w: number, arm: (number) -> (number, number)): Pose
	local pose: Pose = {
		akar = { 0, 0.12 + sin(w) * 0.12, 0, sin(w) * 0.025, 0, 0 },
		badan = { 0, 0, 0, 0, 0, 0, 1 },
		kepala = { 0, 0, 0, -sin(w) * 0.04, sin(w) * 0.05, sin(w * 2) * 0.025, 1 + sin(w * 2) * 0.02 },
		alis = { 0, sin(w * 2) * 0.06, 0, 0, 0, 0 },
	}
	for i, a in ARMS do
		local lift, curl = arm(i)
		lift += sin(w + i * 1.7) * 0.07
		curl += sin(w + i * 1.7 - 0.9) * 0.14
		pose["tentakel" .. i] = { 0, 0, 0, -sin(a) * lift, sin(w + i) * 0.07, cos(a) * lift }
		pose["ujung" .. i] = { 0, 0, 0, -sin(a) * curl, 0, cos(a) * curl }
	end
	return pose
end
local function krakenWalk(t: number): Pose
	local w = t * TAU / 2.4
	return kraken(w, function(i)
		if i == 3 or i == 4 then
			return 0, 0
		end
		local step = math.max(sin(w * 2 + (if i % 4 < 2 then 0 else math.pi)), 0)
		return step * 0.16, step * 0.2
	end)
end
-- dua tentakel depan menghantam lantai bergantian
local function krakenHit(t: number): Pose
	local shakeY, lean = 0, 0
	local pose = kraken(t * TAU / 1.6, function(i)
		if i ~= 3 and i ~= 4 then
			return 0, 0
		end
		local o = if i == 3 then 0 else 0.8
		local up, down = pulse(t, o, o + 0.32, o + 0.48), pulse(t, o + 0.38, o + 0.5, o + 0.78)
		shakeY += down * 0.25
		lean += up * 0.1 - down * 0.16
		return up * 0.3 - down * 1.05, up * 0.35 - down * 0.75
	end)
	pose.akar[2] -= shakeY
	pose.kepala[6] += lean
	pose.alis[2] -= shakeY * 0.5
	return pose
end
local function krakenDie(t: number): Pose
	local up, down = pulse(t, 0, 0.2, 0.45), smooth(t, 0.25, 0.97)
	local pose = kraken(0, function()
		return up * 0.7 - down * 0.25, up * 0.5
	end)
	pose.akar = { 0, up * 1.2 - down * 6, 0, 0, 0, sin(t * 50) * 0.04 }
	pose.kepala[6] = up * 0.3 + down * 0.5
	pose.badan[7] = 1 - down * 0.45
	return pose
end

---------------------------------------------------------------- kerang pelahap
-- gape: 1 = terbuka lebar, 0 = tertutup rapat
local function clam(gape: number, bob: number): Pose
	return {
		bawah = { 0, bob, 0, 0, 0, 0 },
		atas = { 0, 0, 0, 0, 0, 0.22 + (gape - 1) * 0.95 },
		mantel = { (gape - 1) * 0.5, (gape - 1) * 0.95, 0, 0, 0, 0 },
		lidah = { (gape - 1) * 0.5, (gape - 1) * 0.35, 0, 0, 0, 0 },
	}
end
local function clamIdle(t: number): Pose
	local w = t * TAU / 2.8
	local pose = clam(1 + sin(w) * 0.09, sin(w) * 0.05)
	pose.lidah[6] = sin(w * 2) * 0.05
	return pose
end
local function clamChew(t: number): Pose
	local w = t * TAU / 0.9
	local pose = clam(0.1 + math.max(sin(w), 0) * 0.2, math.abs(sin(w)) * 0.12)
	pose.bawah[4], pose.bawah[5] = sin(w) * 0.05, cos(w) * 0.04
	return pose
end
-- menerkam ke depan, lalu mengatup
local function clamSnap(t: number): Pose
	local lunge = pulse(t, 0, 0.12, 0.45)
	local pose = clam(1 + pulse(t, 0, 0.08, 0.16) * 0.45 - smooth(t, 0.12, 0.2) * 0.95, pulse(t, 0.16, 0.24, 0.5) * 0.5)
	pose.akar = { lunge * 1.6, lunge * 0.4, 0, 0, 0, -lunge * 0.14 }
	pose.alas = { -lunge * 1.6, -lunge * 0.4, 0, 0, 0, 0 }
	return pose
end

---------------------------------------------------------------- kuda laut kembar
local function twins(w: number, kick1: number, kick2: number): Pose
	local pose: Pose = {}
	for n = 1, 2 do
		local k, o = if n == 1 then kick1 else kick2, (n - 1) * 2.2
		pose["badan" .. n] = { -k * 0.12, 0, 0, sin(w + o) * 0.05, 0, sin(w + o) * 0.04 + k * 0.12 }
		pose["kepala" .. n] = { -k * 0.4, sin(w + o) * 0.06, 0, 0, sin(w + o + 1) * 0.07, sin(w * 2 + o) * 0.03 + k * 0.16 }
	end
	return pose
end
local function twinsIdle(t: number): Pose
	return twins(t * TAU / 2.2, 0, 0)
end
-- jingga menembak di awal, toska menyusul 0,22 detik kemudian
local function twinsShoot(t: number): Pose
	local function kick(s: number): number
		return smooth(s, 0, 0.05) * (1 - smooth(s, 0.08, 0.34))
	end
	return twins(t * TAU / 2.2, kick(t), kick(t - 0.22))
end

---------------------------------------------------------------- cumi beku
local function squid(w: number, puffed: number, lid: number): Pose
	local pose: Pose = {
		kepala = { 0, sin(w) * 0.08, 0, 0, sin(w) * 0.04, 0, 1 + sin(w) * 0.015 },
		tudung = { 0, 0, 0, 0, 0, sin(w - 0.7) * 0.05 },
		kelopak = { 0, lid, 0, 0, 0, 0 },
		moncong = { 0, 0, 0, 0, 0, 0, puffed },
	}
	for i = 1, 7 do
		local a = (i - 1) / 7 * TAU + 0.45
		local k = 0.05 + sin(w - i * 1.1) * 0.06
		pose["tentakel" .. i] = { 0, 0, 0, -sin(a) * k, 0, cos(a) * k }
	end
	return pose
end
local function squidIdle(t: number): Pose
	-- matanya terpejam pelan, lalu terbuka lagi
	return squid(t * TAU / 3, 1, -0.28 * pulse(t, 1, 1.7, 2.4))
end
local function squidBlow(t: number): Pose
	local kick = smooth(t, 0, 0.06) * (1 - smooth(t, 0.12, 0.5))
	local pose = squid(t * TAU / 3, 1 + kick * 0.22, kick * 0.3)
	pose.kepala[1], pose.kepala[6], pose.kepala[7] = -kick * 0.35, kick * 0.1, 1 - kick * 0.05
	pose.tudung[6] += kick * 0.2
	return pose
end

---------------------------------------------------------------- ikan sungut
local function angler(w: number): Pose
	return {
		badan = { 0, sin(w) * 0.07, 0, 0, 0, sin(w) * 0.02, 1 + sin(w) * 0.018 },
		mata = { 0, 0, sin(w * 0.5) * 0.05, 0, 0, 0 },
		ekor = { 0, 0, 0, 0, sin(w * 2) * 0.28, 0 },
		sirip1 = { 0, 0, 0, 0.1 + sin(w * 2) * 0.2, 0, 0 },
		sirip2 = { 0, 0, 0, -0.1 - sin(w * 2) * 0.2, 0, 0 },
		tangkai = { 0, 0, 0, sin(w) * 0.04, sin(w * 0.5) * 0.16, sin(w - 0.5) * 0.035 },
		lentera = { 0, 0, 0, sin(w - 1) * 0.16, 0, sin(w * 2 - 1) * 0.1 },
	}
end
local function anglerIdle(t: number): Pose
	return angler(t * TAU / 2.5)
end
-- melompat senang sambil mengayunkan lentera
local function anglerWave(t: number): Pose
	local hop = pulse(t, 0, 0.18, 0.5)
	local pose = angler(t * TAU / 2.5)
	pose.badan[2] += hop * 0.9
	pose.tangkai[6] += sin(t * 14) * 0.2 * hop
	pose.lentera[6] += sin(t * 14 - 1) * 0.5 * hop
	return pose
end

---------------------------------------------------------------- karang duri
local function reef(w: number, up: number): Pose
	return {
		badan = { 0, sin(w) * 0.05, 0, 0, 0, 0 },
		duri = { 0, up + sin(w) * 0.05, 0, 0, 0, 0 },
		mata = { 0, sin(w - 0.4) * 0.04, 0, 0, 0, 0 },
	}
end
local function reefIdle(t: number): Pose
	return reef(t * TAU / 2.6, -0.12)
end
local function reefStab(t: number): Pose
	return reef(t * TAU / 2.6, -0.12 + smooth(t, 0, 0.05) * (1 - smooth(t, 0.15, 0.45)) * 0.75)
end

---------------------------------------------------------------- penyu ketapel
local function turtle(w: number): Pose
	return {
		badan = { 0, sin(w) * 0.05, 0, 0, 0, 0 },
		kepala = { 0, sin(w - 0.5) * 0.05, 0, 0, sin(w * 0.5) * 0.12, sin(w) * 0.04 },
		lengan = { 0, 0, 0, 0, 0, 0 },
		batu = { 0, 0, 0, 0, 0, 0, 1 },
	}
end
local function turtleIdle(t: number): Pose
	return turtle(t * TAU / 3)
end
-- lengan melecut ke depan, lalu ditarik kembali dengan batu baru
local function turtleThrow(t: number): Pose
	local fling, back = smooth(t, 0, 0.12), smooth(t, 0.45, 1.2)
	local pose = turtle(0)
	pose.lengan[6] = -1.75 * fling * (1 - back)
	pose.batu[7] = if t < 0.1 then 1 else math.max(0.01, smooth(t, 0.95, 1.2))
	pose.badan[6] = -pulse(t, 0.02, 0.14, 0.45) * 0.07
	pose.kepala[6] = pulse(t, 0.02, 0.14, 0.5) * 0.18
	return pose
end

---------------------------------------------------------------- lobster obor
local function torch(w: number, rage: number): Pose
	local shake = sin(w * 23) * rage
	local pose: Pose = {
		badan = { shake * 0.06, 0, shake * 0.05, 0, 0, -rage * 0.12, 1 + rage * 0.1 },
		kepala = { 0, sin(w) * 0.05, 0, 0, shake * 0.05, rage * 0.12, 1 + rage * 0.16 },
		sungut = { 0, 0, 0, sin(w) * 0.05, 0, sin(w - 0.7) * 0.09 + rage * 0.3 },
		ekor = { 0, 0, 0, 0, sin(w) * 0.2, 0.05 + rage * 0.3 },
	}
	for i = 1, 2 do
		local s = if i == 1 then -1 else 1
		pose["lengan" .. i] = { 0, 0, 0, sin(w + i * 2) * 0.06, 0, sin(w + i) * 0.06 - rage * 0.35 }
		pose["api" .. i] = { 0, 0, 0, 0, 0, sin(w * 3 + s) * 0.1, 1 + sin(w * 5 + s) * 0.16 + rage * 0.6 }
	end
	return pose
end
local function torchIdle(t: number): Pose
	return torch(t * TAU / 1.8, 0)
end
-- marah makin menjadi sampai menyembur
local function torchRage(t: number): Pose
	return torch(t * TAU / 1.8, smooth(t, 0.1, 0.8))
end
local function torchPlace(t: number): Pose
	local pose = torchRage(t)
	pose.akar = { 0, if t < 0.2 then 6 * (1 - (t / 0.2) ^ 2) else 0, 0, 0, 0, 0 }
	return pose
end

---------------------------------------------------------------- siput magnet
local function snail(w: number, pull: number): Pose
	local shake = sin(w * 19) * pull
	return {
		badan = { 0, 0, 0, 0, 0, 0 },
		cangkang = { -pull * 0.2, sin(w) * 0.05, 0, 0, 0, sin(w) * 0.03 + pull * 0.08 },
		kepala = { 0, 0, 0, 0, sin(w * 0.5) * 0.12, sin(w) * 0.05 + pull * 0.1 },
		tanduk = { 0, 0, 0, sin(w) * 0.08, 0, sin(w - 0.8) * 0.1 + pull * 0.2 },
		magnet = { shake * 0.05, 0, shake * 0.06, 0, 0, sin(w - 0.4) * 0.05 - pull * 0.55 },
	}
end
local function snailIdle(t: number): Pose
	return snail(t * TAU / 2.8, 0)
end
local function snailPull(t: number): Pose
	return snail(t * TAU / 2.8, pulse(t, 0, 0.12, 0.8))
end

---------------------------------------------------------------- teritip lima moncong
-- arah tiap moncong, sama dengan MONCONG di Rigs.luau
local BARRELS = { { 0.3, 0.954, 0 }, { 0.45, 0.72, -0.528 }, { 0.45, 0.72, 0.528 }, { 0.8, 0.56, -0.215 }, { 0.8, 0.51, 0.316 } }
local function buoy(w: number, kick: number): Pose
	local puff = 1 + sin(w * 2) * 0.012 - kick * 0.06
	local pose: Pose = { badan = { 0, 0, 0, sin(w) * 0.05, 0, sin(w - 1) * 0.04 + kick * 0.05, puff } }
	for i, d in BARRELS do
		local back = -kick * 0.45 + sin(w * 2 - i) * 0.03
		pose["moncong" .. i] = { d[1] * back, d[2] * back, d[3] * back, 0, 0, 0, 1 + kick * 0.14 }
	end
	return pose
end
local function buoyIdle(t: number): Pose
	return buoy(t * TAU / 3, 0)
end
local function buoyFire(t: number): Pose
	return buoy(0, pulse(t, 0, 0.05, 0.4))
end

---------------------------------------------------------------- kubah mutiara
local function dome(w: number, open: number): Pose
	local pose: Pose = { alas = { 0, 0, 0, 0, 0, 0 } }
	for i = 1, 5 do
		local a = (i - 1) * TAU / 5
		local lean = open + sin(w - i * 1.2) * 0.025
		pose["bilah" .. i] = { 0, 0, 0, sin(a) * lean, 0, -math.cos(a) * lean }
	end
	return pose
end
local function domeIdle(t: number): Pose
	return dome(t * TAU / 4, 0)
end
local function domeShut(t: number): Pose
	return dome(0, -pulse(t, 0, 0.12, 0.6) * 0.3)
end
-- bilah merekah dari bawah lantai lalu menutup
local function domeRise(t: number): Pose
	local pose = dome(0, 0.7 * (1 - smooth(t, 0.1, 0.5)))
	pose.alas = { 0, -3.5 * (1 - smooth(t, 0, 0.3)), 0, 0, 0, 0 }
	return pose
end

Anim.CLIPS = {
	Teritip = {
		diam = { length = 3, loop = true, pose = buoyIdle },
		aksi = { length = 0.5, loop = false, pose = buoyFire },
		muncul = { length = 0.5, loop = false, pose = landing(buoyIdle) },
	},
	Mutiara = {
		diam = { length = 4, loop = true, pose = domeIdle },
		aksi = { length = 0.7, loop = false, pose = domeShut },
		muncul = { length = 0.6, loop = false, pose = domeRise },
	},
	Penyu = {
		diam = { length = 6, loop = true, pose = turtleIdle },
		aksi = { length = 1.25, loop = false, pose = turtleThrow },
		muncul = { length = 0.5, loop = false, pose = landing(turtleIdle) },
	},
	Obor = {
		diam = { length = 1.8, loop = true, pose = torchIdle },
		aksi = { length = 0.9, loop = false, pose = torchRage },
		-- sekali pakai: begitu dipasang langsung mengamuk
		muncul = { length = 1.2, loop = false, pose = torchPlace },
	},
	Magnet = {
		diam = { length = 5.6, loop = true, pose = snailIdle },
		aksi = { length = 0.85, loop = false, pose = snailPull },
		muncul = { length = 0.5, loop = false, pose = landing(snailIdle) },
	},
	Sungut = {
		diam = { length = 5, loop = true, pose = anglerIdle },
		aksi = { length = 0.6, loop = false, pose = anglerWave },
		muncul = { length = 0.5, loop = false, pose = landing(anglerIdle) },
	},
	Duri = {
		diam = { length = 2.6, loop = true, pose = reefIdle },
		aksi = { length = 0.5, loop = false, pose = reefStab },
		muncul = { length = 0.5, loop = false, pose = landing(reefIdle) },
	},
	Kerang = {
		diam = { length = 2.8, loop = true, pose = clamIdle },
		kunyah = { length = 0.9, loop = true, pose = clamChew },
		aksi = { length = 0.55, loop = false, pose = clamSnap },
		muncul = { length = 0.5, loop = false, pose = landing(clamIdle) },
	},
	KudaLaut = {
		diam = { length = 2.2, loop = true, pose = twinsIdle },
		aksi = { length = 0.65, loop = false, pose = twinsShoot },
		muncul = { length = 0.5, loop = false, pose = landing(twinsIdle) },
	},
	Cumi = {
		diam = { length = 3, loop = true, pose = squidIdle },
		aksi = { length = 0.55, loop = false, pose = squidBlow },
		muncul = { length = 0.5, loop = false, pose = landing(squidIdle) },
	},
	Kepiting = {
		diam = { length = 1.8, loop = true, pose = rustWalk },
		serang = { length = 1.3, loop = true, pose = rustHit },
		muncul = { length = 0.8, loop = false, pose = sunk(rustWalk, 6) },
		mati = { length = 0.98, loop = false, pose = rustDie },
	},
	Belut = {
		diam = { length = 0.9, loop = true, pose = eelSwim },
		serang = { length = 0.8, loop = true, pose = eelBite },
		muncul = { length = 0.8, loop = false, pose = sunk(eelSwim, 6) },
		mati = { length = 0.95, loop = false, pose = eelDie },
	},
	Gurita = {
		diam = { length = 2.4, loop = true, pose = krakenWalk },
		serang = { length = 1.6, loop = true, pose = krakenHit },
		muncul = { length = 0.8, loop = false, pose = sunk(krakenWalk, 12) },
		mati = { length = 0.97, loop = false, pose = krakenDie },
	},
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
	elseif p.kind == "Kerang" then
		Anim.setBase(p, if armed then "kunyah" else "diam")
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
